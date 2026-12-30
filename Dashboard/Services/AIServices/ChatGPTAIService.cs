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
/// OpenAI implementation using the Responses API.
/// Keeps multi-turn state through the API's previous_response_id mechanism.
/// </summary>
public sealed class ChatGPTAIService : IAIService, ITurnHistory
{
    private const string ResponsesUrl = "https://api.openai.com/v1/responses";
    private const string ModelsUrl = "https://api.openai.com/v1/models";

    private readonly HttpClient _httpClient;
    private readonly string _apiKey;
    private readonly ChatGptAIServiceSettings _settings;
    private string? _previousResponseId;
    private Action? _acceptTurn;

    public ChatGPTAIService(AgentSettings settings)
    {
        _apiKey = DpapiHelper.DecryptOrLegacy(settings.ChatGPT.ApiKey ?? string.Empty).Trim();
        _settings = settings.ChatGPT;
        _httpClient = new HttpClient();
        _httpClient.Timeout = TimeSpan.FromMinutes(10);

        if (!string.IsNullOrWhiteSpace(_apiKey))
            _httpClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", _apiKey);
    }

    public string ProviderName => "ChatGPT";

    // Every model OpenAI lists for this account, or null while that is unknown.
    public IReadOnlyList<string>? AccountModels { get; private set; }
    public string DiscoveryProblem { get; private set; } = "The model list is checked when the agent is active.";

    public void Dispose()
    {
        _httpClient.Dispose();
    }

    public void ClearHistory()
    {
        _previousResponseId = null;
        _acceptTurn = null;
    }

    public async Task<List<string>> GetAvailableModelsAsync()
    {
        List<string> Fallback(string problem)
        {
            AccountModels = null;
            DiscoveryProblem = problem;
            return ["gpt-6.2-sol", "gpt-5.6-sol", "gpt-5.6-terra", "gpt-5.6-luna"];
        }

        if (string.IsNullOrWhiteSpace(_apiKey))
            return Fallback("No OpenAI API key is set.");

        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Get, ModelsUrl);
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _apiKey);

            using var response = await _httpClient.SendAsync(request);
            var rawJson = await response.Content.ReadAsStringAsync();
            if (!response.IsSuccessStatusCode)
                return Fallback($"OpenAI refused the model list request (HTTP {(int)response.StatusCode}).");

            using var doc = JsonDocument.Parse(rawJson);
            if (!doc.RootElement.TryGetProperty("data", out var data) || data.ValueKind != JsonValueKind.Array)
                return Fallback("OpenAI's model list could not be read.");

            var models = data.EnumerateArray()
                .Where(x => x.TryGetProperty("id", out var id) && IsChatModel(id.GetString()))
                .Select(x => x.GetProperty("id").GetString()!)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderByDescending(x => x.StartsWith("gpt-6.2-", StringComparison.OrdinalIgnoreCase))
                .ThenByDescending(IsPreferredModel)
                .ThenBy(x => x, StringComparer.OrdinalIgnoreCase)
                .ToList();

            if (models.Count == 0)
                return Fallback("OpenAI listed no GPT models for this account.");

            AccountModels = data.EnumerateArray()
                .Select(x => x.TryGetProperty("id", out var id) ? id.GetString() ?? string.Empty : string.Empty)
                .ToList();
            return models;
        }
        catch
        {
            return Fallback("OpenAI's model list could not be retrieved or read.");
        }
    }

    public void AcceptTurn()
    {
        _acceptTurn?.Invoke();
        _acceptTurn = null;
    }

    public async Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null)
    {
        _acceptTurn = null;

        if (string.IsNullOrWhiteSpace(_apiKey))
            throw new InvalidOperationException("OpenAI API key is not configured.");

        // Read per request, so a change applies to the next message and keeps the conversation.
        var model = _settings.SelectedModel?.Trim() ?? "gpt-5.6-luna";
        var effort = _settings.ReasoningEffort?.Trim().ToLowerInvariant();

        if (string.IsNullOrWhiteSpace(model))
            throw new InvalidOperationException("OpenAI model is not configured.");

        var content = new List<object>();

        if (!string.IsNullOrWhiteSpace(userMessage))
        {
            content.Add(new
            {
                type = "input_text",
                text = userMessage
            });
        }

        if (attachments != null)
        {
            foreach (var attachment in attachments)
            {
                await AddAttachmentAsync(content, attachment, cancellationToken);
            }
        }

        if (content.Count == 0)
            throw new InvalidOperationException("There is no text or supported attachment to send.");

        var input = new[]
        {
            new
            {
                role = "user",
                content
            }
        };

        var requestBody = new Dictionary<string, object>
        {
            ["model"] = model,
            ["input"] = input,
            ["store"] = true
        };

        if (!string.IsNullOrEmpty(effort))
            requestBody["reasoning"] = new { effort };

        if (!string.IsNullOrWhiteSpace(_previousResponseId))
            requestBody["previous_response_id"] = _previousResponseId!;

        var requestJson = JsonSerializer.Serialize(requestBody);

        using var response = await AIRetryHelper.SendWithRetryAsync(
            _httpClient,
            ct =>
            {
                var request = new HttpRequestMessage(HttpMethod.Post, ResponsesUrl)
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
                $"OpenAI Error ({(int)response.StatusCode} {response.ReasonPhrase}): {detail}{requestSuffix}");
        }

        using var document = JsonDocument.Parse(rawJson);
        var root = document.RootElement;

        var replyText = ExtractOutputText(root);

        // Finished only if OpenAI says so and nothing else in the answer disagrees.
        var state = ReplyJson.Text(root, "status");
        var error = ReplyJson.Error(root);
        if (state != "completed" || error != null || ReplyJson.Has(root, "incomplete_details"))
        {
            var reason = root.TryGetProperty("incomplete_details", out var details) ? ReplyJson.Text(details, "reason") : null;
            throw new IncompleteReplyException(ProviderName, error ?? reason ?? state, replyText);
        }

        if (string.IsNullOrWhiteSpace(replyText))
            throw new InvalidOperationException("OpenAI returned a successful response without any text output.");

        if (root.TryGetProperty("id", out var responseId))
        {
            var id = responseId.GetString();
            _acceptTurn = () => _previousResponseId = id;
        }

        return replyText;
    }

    private static async Task AddAttachmentAsync(
        List<object> content,
        AttachmentItem attachment,
        CancellationToken cancellationToken)
    {
        byte[]? bytes = attachment.RawBytes;

        if (bytes == null && !string.IsNullOrWhiteSpace(attachment.FilePath) && File.Exists(attachment.FilePath))
            bytes = await File.ReadAllBytesAsync(attachment.FilePath, cancellationToken);

        if (bytes == null)
            throw new InvalidOperationException($"The attachment '{attachment.DisplayName}' could not be read.");

        var base64 = Convert.ToBase64String(bytes);
        var dataUrl = $"data:{attachment.MimeType};base64,{base64}";

        if (attachment.IsImage)
        {
            content.Add(new
            {
                type = "input_image",
                image_url = dataUrl,
                detail = "auto"
            });
            return;
        }

        if (string.Equals(attachment.MimeType, "application/pdf", StringComparison.OrdinalIgnoreCase))
        {
            content.Add(new
            {
                type = "input_file",
                filename = attachment.DisplayName,
                file_data = dataUrl
            });
            return;
        }

        if (IsTextAttachment(attachment.MimeType))
        {
            var text = Encoding.UTF8.GetString(bytes);
            content.Add(new
            {
                type = "input_text",
                text = $"--- File: {attachment.DisplayName} ---\n{text}\n--- End File ---"
            });
            return;
        }

        throw new InvalidOperationException(
            $"The attachment '{attachment.DisplayName}' is not a supported image, PDF, or text document for OpenAI.");
    }

    private static bool IsTextAttachment(string mimeType)
    {
        return mimeType.StartsWith("text/", StringComparison.OrdinalIgnoreCase)
            || string.Equals(mimeType, "application/json", StringComparison.OrdinalIgnoreCase);
    }

    private static bool IsChatModel(string? model)
    {
        if (string.IsNullOrWhiteSpace(model)) return false;
        if (!model.StartsWith("gpt-", StringComparison.OrdinalIgnoreCase)) return false;

        return !model.Contains("realtime", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("audio", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("image", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("moderation", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("search", StringComparison.OrdinalIgnoreCase)
            && !model.Contains("deprecated", StringComparison.OrdinalIgnoreCase);
    }

    private static bool IsPreferredModel(string model)
    {
        return model.StartsWith("gpt-5.6-", StringComparison.OrdinalIgnoreCase)
            || string.Equals(model, "gpt-5.6", StringComparison.OrdinalIgnoreCase);
    }

    private static string ExtractOutputText(JsonElement root)
    {
        if (root.TryGetProperty("output_text", out var directText)
            && directText.ValueKind == JsonValueKind.String)
        {
            return directText.GetString() ?? string.Empty;
        }

        var builder = new StringBuilder();

        if (root.TryGetProperty("output", out var output) && output.ValueKind == JsonValueKind.Array)
        {
            foreach (var item in output.EnumerateArray())
            {
                if (!item.TryGetProperty("content", out var content) || content.ValueKind != JsonValueKind.Array)
                    continue;

                foreach (var part in content.EnumerateArray())
                {
                    if (part.TryGetProperty("type", out var type)
                        && string.Equals(type.GetString(), "output_text", StringComparison.OrdinalIgnoreCase)
                        && part.TryGetProperty("text", out var text)
                        && text.ValueKind == JsonValueKind.String)
                    {
                        if (builder.Length > 0) builder.AppendLine();
                        builder.Append(text.GetString());
                    }
                }
            }
        }

        return builder.ToString();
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
            // Fall through to the raw response.
        }

        return string.IsNullOrWhiteSpace(rawJson) ? "Unknown OpenAI API error." : rawJson;
    }
}