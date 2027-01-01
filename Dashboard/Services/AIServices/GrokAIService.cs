using System.IO;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Dashboard.Models;
using Dashboard.Models.Settings;
using Dashboard.Services.Configuration;

namespace Dashboard.Services.AIServices;

/// <summary>
/// Grok (xAI) implementation using the OpenAI-compatible Chat Completions API.
/// Maintains multi-turn conversation state locally.
/// Base URL: https://api.x.ai/v1
/// Canonical provider identifier: "Grok"
/// Public display name: "Grok (xAI)"
/// </summary>
public sealed class GrokAIService : IAIService, ITurnHistory
{
    private const string ChatCompletionsUrl = "https://api.x.ai/v1/chat/completions";
    private const string ModelsUrl = "https://api.x.ai/v1/models";

    private readonly HttpClient _httpClient;
    private readonly string _apiKey;
    private readonly GrokAIServiceSettings _settings;
    private readonly List<GrokMessage> _history = new();
    private Action? _acceptTurn;

    public GrokAIService(AgentSettings settings)
    {
        _apiKey = DpapiHelper.DecryptOrLegacy(settings.Grok.ApiKey ?? string.Empty).Trim();
        _settings = settings.Grok;
        _httpClient = new HttpClient
        {
            Timeout = TimeSpan.FromMinutes(10)
        };

        if (!string.IsNullOrWhiteSpace(_apiKey))
            _httpClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", _apiKey);
    }

    public string ProviderName => "Grok (xAI)";

    public void Dispose() => _httpClient.Dispose();

    public void ClearHistory()
    {
        _history.Clear();
        _acceptTurn = null;
    }

    public void AcceptTurn()
    {
        _acceptTurn?.Invoke();
        _acceptTurn = null;
    }

    public async Task<List<string>> GetAvailableModelsAsync()
    {
        var fallback = new List<string>
        {
            "grok-4.7",
            "grok-4.3",
            "grok-4.20",
            "grok-4.6",
            "grok-4.5"
        };

        if (string.IsNullOrWhiteSpace(_apiKey))
            return fallback;

        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Get, ModelsUrl);
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _apiKey);

            using var response = await _httpClient.SendAsync(request);
            var rawJson = await response.Content.ReadAsStringAsync();
            if (!response.IsSuccessStatusCode)
                return fallback;

            using var doc = JsonDocument.Parse(rawJson);
            if (!doc.RootElement.TryGetProperty("data", out var data) || data.ValueKind != JsonValueKind.Array)
                return fallback;

            var models = data.EnumerateArray()
                .Where(x => x.TryGetProperty("id", out var id) && IsGrokChatModel(id.GetString()))
                .Select(x => x.GetProperty("id").GetString()!)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderByDescending(IsPreferredModel)
                .ThenBy(x => x, StringComparer.OrdinalIgnoreCase)
                .ToList();

            return models.Count > 0 ? models : fallback;
        }
        catch
        {
            return fallback;
        }
    }

    public async Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null)
    {
        _acceptTurn = null;

        if (string.IsNullOrWhiteSpace(_apiKey))
            throw new InvalidOperationException("xAI (Grok) API key is not configured.");

        var model = _settings.SelectedModel?.Trim() ?? "grok-4.7";

        if (string.IsNullOrWhiteSpace(model))
            throw new InvalidOperationException("Grok model is not configured.");

        var userContent = new List<object>();

        if (!string.IsNullOrWhiteSpace(userMessage))
        {
            userContent.Add(new
            {
                type = "text",
                text = userMessage
            });
        }

        if (attachments != null)
        {
            foreach (var attachment in attachments)
                await AddAttachmentAsync(userContent, attachment, cancellationToken);
        }

        if (userContent.Count == 0)
            throw new InvalidOperationException("There is no text or supported attachment to send.");

        object contentForApi;
        if (userContent.Count == 1
            && userContent[0].GetType().GetProperty("type")?.GetValue(userContent[0])?.ToString() == "text")
        {
            contentForApi = userContent[0].GetType().GetProperty("text")?.GetValue(userContent[0])?.ToString()
                ?? userMessage;
        }
        else
        {
            contentForApi = userContent;
        }

        var messages = new List<object>(_history.Count + 1);
        messages.AddRange(_history.Select(x => new { role = x.Role, content = x.Content }));
        messages.Add(new { role = "user", content = contentForApi });

        var requestBody = new Dictionary<string, object>
        {
            ["model"] = model,
            ["messages"] = messages
        };

        var requestJson = JsonSerializer.Serialize(requestBody);

        using var response = await AIRetryHelper.SendWithRetryAsync(
            _httpClient,
            ct =>
            {
                var request = new HttpRequestMessage(HttpMethod.Post, ChatCompletionsUrl)
                {
                    Content = new StringContent(requestJson, Encoding.UTF8, "application/json")
                };
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _apiKey);
                return Task.FromResult(request);
            },
            cancellationToken,
            status);

        var rawJson = await response.Content.ReadAsStringAsync(cancellationToken);

        if (!response.IsSuccessStatusCode)
        {
            var requestId = response.Headers.TryGetValues("x-request-id", out var requestIds)
                ? requestIds.FirstOrDefault()
                : null;
            var detail = ExtractApiError(rawJson);
            var requestSuffix = string.IsNullOrWhiteSpace(requestId)
                ? string.Empty
                : $" Request ID: {requestId}.";

            throw new HttpRequestException(
                $"xAI (Grok) Error ({(int)response.StatusCode} {response.ReasonPhrase}): {detail}{requestSuffix}");
        }

        using var document = JsonDocument.Parse(rawJson);
        var root = document.RootElement;

        var replyText = ExtractOutputText(root);
        var finishReason = ExtractFinishReason(root);
        var error = ReplyJson.Error(root);

        if (error != null
            || !string.Equals(finishReason, "stop", StringComparison.OrdinalIgnoreCase)
            || string.IsNullOrWhiteSpace(replyText))
        {
            var reason = error
                ?? (string.Equals(finishReason, "length", StringComparison.OrdinalIgnoreCase)
                    ? "length (max tokens)"
                    : string.Equals(finishReason, "content_filter", StringComparison.OrdinalIgnoreCase)
                        ? "content_filter (refusal)"
                        : finishReason ?? "incomplete or empty");
            throw new IncompleteReplyException(ProviderName, reason, replyText ?? string.Empty);
        }

        _acceptTurn = () =>
        {
            _history.Add(new GrokMessage("user", contentForApi));
            _history.Add(new GrokMessage("assistant", replyText));
        };

        return replyText;
    }

    private static async Task AddAttachmentAsync(
        List<object> content,
        AttachmentItem attachment,
        CancellationToken cancellationToken)
    {
        var (bytes, text) = await attachment.ReadAsync(allowBmp: false, cancellationToken);

        if (attachment.IsImage)
        {
            var base64 = Convert.ToBase64String(bytes);
            content.Add(new
            {
                type = "image_url",
                image_url = new
                {
                    url = $"data:{attachment.MimeType};base64,{base64}"
                }
            });
            return;
        }

        if (text == null)
        {
            throw new AttachmentRejectedException(
                attachment.DisplayName,
                "is not a supported image or text file for Grok (xAI); convert to text or PNG/JPEG");
        }

        content.Add(new
        {
            type = "text",
            text = $"--- File: {attachment.DisplayName} ---\n{text}\n--- End File ---"
        });
    }

    private static bool IsGrokChatModel(string? model)
    {
        if (string.IsNullOrWhiteSpace(model)) return false;
        return model.StartsWith("grok-", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("imagine", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("voice", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("image", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("video", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("transcribe", StringComparison.OrdinalIgnoreCase);
    }

    private static bool IsPreferredModel(string model)
    {
        return model.StartsWith("grok-4.7", StringComparison.OrdinalIgnoreCase)
            || model.StartsWith("grok-4.3", StringComparison.OrdinalIgnoreCase);
    }

    private static string ExtractOutputText(JsonElement root)
    {
        if (root.TryGetProperty("choices", out var choices) && choices.ValueKind == JsonValueKind.Array)
        {
            foreach (var choice in choices.EnumerateArray())
            {
                if (choice.TryGetProperty("message", out var message)
                    && message.TryGetProperty("content", out var content)
                    && content.ValueKind == JsonValueKind.String)
                {
                    return content.GetString() ?? string.Empty;
                }
            }
        }

        if (root.TryGetProperty("output_text", out var direct) && direct.ValueKind == JsonValueKind.String)
            return direct.GetString() ?? string.Empty;

        return string.Empty;
    }

    private static string? ExtractFinishReason(JsonElement root)
    {
        if (root.TryGetProperty("choices", out var choices) && choices.ValueKind == JsonValueKind.Array)
        {
            foreach (var choice in choices.EnumerateArray())
            {
                if (choice.TryGetProperty("finish_reason", out var fr) && fr.ValueKind == JsonValueKind.String)
                    return fr.GetString();
            }
        }
        return null;
    }

    private static string ExtractApiError(string rawJson)
    {
        try
        {
            using var doc = JsonDocument.Parse(rawJson);
            if (doc.RootElement.TryGetProperty("error", out var error))
            {
                if (error.TryGetProperty("message", out var message))
                    return message.GetString() ?? rawJson;
            }
        }
        catch
        {
        }

        return string.IsNullOrWhiteSpace(rawJson) ? "Unknown xAI (Grok) API error." : rawJson;
    }

    private sealed record GrokMessage(string Role, object Content);
}
