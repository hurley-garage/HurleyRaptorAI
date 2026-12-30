using System.IO;
using System.Net.Http;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using Dashboard.Models;
using Dashboard.Services.AIServices;

namespace Dashboard.Services.AIServices.Gemini;

public abstract class BaseGeminiAIService : IAIService, ITurnHistory
{
    protected readonly HttpClient HttpClient = new();
    protected readonly List<ChatMessagePayload> History = new();
    protected string Model;
    private Action? _acceptTurn;

    protected BaseGeminiAIService(string model)
    {
        Model = model;
    }

    public abstract string ProviderName { get; }
    public string CurrentModel => Model;

    public void SetModel(string model) => Model = model;
    public void ClearHistory()
    {
        History.Clear();
        _acceptTurn = null;
    }

    public void AcceptTurn()
    {
        _acceptTurn?.Invoke();
        _acceptTurn = null;
    }

    public abstract Task<List<string>> GetAvailableModelsAsync();

    protected abstract Task PrepareRequestHeadersAsync(HttpRequestMessage request, CancellationToken cancellationToken);
    protected abstract string BuildGenerateContentUrl();
    protected virtual string BuildStreamGenerateContentUrl() => BuildGenerateContentUrl();

    public async IAsyncEnumerable<string> StreamMessageAsync(
        string userMessage,
        IProgress<string>? progress = null,
        [EnumeratorCancellation] CancellationToken cancellationToken = default)
    {
        _acceptTurn = null;

        if (string.IsNullOrWhiteSpace(userMessage))
        {
            yield break;
        }

        var userPayload = new ChatMessagePayload
        {
            Role = "user",
            Parts = new List<ChatPart> { new() { Text = userMessage } }
        };

        var url = BuildStreamGenerateContentUrl();
        var requestJson = JsonSerializer.Serialize(new { contents = History.Append(userPayload) });

        using var response = await SendWithRetryAsync(url, requestJson, cancellationToken, progress);

        if (!response.IsSuccessStatusCode)
        {
            var err = await response.Content.ReadAsStringAsync(cancellationToken);
            throw new HttpRequestException($"{ProviderName} Error ({response.StatusCode}): {err}");
        }

        using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
        using var reader = new StreamReader(stream);

        var fullReplyBuilder = new StringBuilder();
        string? problem = null;
        var finished = false;

        // Never test EndOfStream here: it blocks the screen until the next part arrives.
        while (await reader.ReadLineAsync(cancellationToken) is { } line)
        {
            if (string.IsNullOrWhiteSpace(line) || !line.StartsWith("data: ")) continue;

            var jsonChunk = line["data: ".Length..].Trim();
            if (string.Equals(jsonChunk, "[DONE]", StringComparison.OrdinalIgnoreCase)) break;

            string? piece = null;
            var stop = false;
            try
            {
                using var doc = JsonDocument.Parse(jsonChunk);
                stop = ReadOutcome(doc.RootElement, ref problem);
                if (doc.RootElement.TryGetProperty("candidates", out var candidates) &&
                    candidates.GetArrayLength() > 0 &&
                    candidates[0].TryGetProperty("content", out var content) &&
                    content.TryGetProperty("parts", out var parts))
                {
                    foreach (var part in parts.EnumerateArray())
                    {
                        if (part.TryGetProperty("thought", out var thoughtProp) && thoughtProp.GetBoolean())
                        {
                            progress?.Report("Thinking...");
                            continue;
                        }

                        if (part.TryGetProperty("functionCall", out var funcProp) &&
                            funcProp.TryGetProperty("name", out var funcNameProp))
                        {
                            var funcName = funcNameProp.GetString();
                            progress?.Report($"Calling tool: {funcName}...");
                            continue;
                        }

                        if (part.TryGetProperty("executableCode", out _))
                        {
                            progress?.Report("Executing generated code...");
                            continue;
                        }

                        if (part.TryGetProperty("text", out var textProp))
                        {
                            piece += textProp.GetString();
                        }
                    }
                }
            }
            catch (JsonException ex)
            {
                throw new InvalidOperationException($"{ProviderName} sent part of a reply that could not be read.", ex);
            }

            // Text after the finish contradicts it for good, even if the provider says STOP again.
            if (finished && !string.IsNullOrEmpty(piece)) problem ??= "text after STOP";
            finished |= stop;

            if (!string.IsNullOrEmpty(piece))
            {
                fullReplyBuilder.Append(piece);
                yield return piece;
            }

            if (problem != null) break;
        }

        PrepareTurn(userPayload, fullReplyBuilder.ToString(), finished, problem);
    }

    public virtual async Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null)
    {
        _acceptTurn = null;

        var parts = new List<ChatPart>();

        if (!string.IsNullOrWhiteSpace(userMessage))
        {
            parts.Add(new ChatPart { Text = userMessage });
        }

        if (attachments != null)
        {
            foreach (var att in attachments)
            {
                try
                {
                    if (att.IsImage)
                    {
                        byte[]? bytes = att.RawBytes;
                        if (bytes == null && !string.IsNullOrWhiteSpace(att.FilePath) && File.Exists(att.FilePath))
                        {
                            bytes = await File.ReadAllBytesAsync(att.FilePath, cancellationToken);
                        }

                        if (bytes != null)
                        {
                            var base64 = Convert.ToBase64String(bytes);
                            parts.Add(new ChatPart
                            {
                                InlineData = new InlineDataPart
                                {
                                    MimeType = string.IsNullOrWhiteSpace(att.MimeType) ? "image/png" : att.MimeType,
                                    Data = base64
                                }
                            });
                        }
                    }
                    else if (!string.IsNullOrWhiteSpace(att.FilePath) && File.Exists(att.FilePath))
                    {
                        var content = await File.ReadAllTextAsync(att.FilePath, cancellationToken);
                        parts.Add(new ChatPart { Text = $"--- FILE: {att.DisplayName} ---\n{content}\n--- END FILE ---" });
                    }
                }
                catch (Exception ex)
                {
                    parts.Add(new ChatPart { Text = $"[Error reading {att.DisplayName}: {ex.ToString()}]" });
                }
            }
        }

        if (parts.Count == 0)
        {
            return string.Empty;
        }

        var userPayload = new ChatMessagePayload
        {
            Role = "user",
            Parts = parts
        };

        var url = BuildGenerateContentUrl();
        var requestJson = JsonSerializer.Serialize(new { contents = History.Append(userPayload) });

        using var response = await SendWithRetryAsync(url, requestJson, cancellationToken, status);

        if (!response.IsSuccessStatusCode)
        {
            var err = await response.Content.ReadAsStringAsync(cancellationToken);
            throw new HttpRequestException($"{ProviderName} Error ({response.StatusCode}): {err}");
        }

        var responseJson = await response.Content.ReadAsStringAsync(cancellationToken);
        var replyText = string.Empty;
        string? problem = null;
        bool finished;

        try
        {
            using var doc = JsonDocument.Parse(responseJson);
            finished = ReadOutcome(doc.RootElement, ref problem);
            if (doc.RootElement.TryGetProperty("candidates", out var candidates) &&
                candidates.GetArrayLength() > 0 &&
                candidates[0].TryGetProperty("content", out var content) &&
                content.TryGetProperty("parts", out var responseParts))
            {
                var sb = new StringBuilder();
                foreach (var part in responseParts.EnumerateArray())
                {
                    if (part.TryGetProperty("text", out var textProp))
                    {
                        sb.Append(textProp.GetString());
                    }
                }
                replyText = sb.ToString();
            }
        }
        catch (JsonException ex)
        {
            throw new InvalidOperationException($"{ProviderName} sent a reply that could not be read.", ex);
        }

        PrepareTurn(userPayload, replyText, finished, problem);

        return replyText;
    }

    // True if this part says the reply finished normally. Keeps the first sign that it did not.
    private static bool ReadOutcome(JsonElement root, ref string? problem)
    {
        problem ??= ReplyJson.Error(root);

        if (root.TryGetProperty("promptFeedback", out var feedback) && ReplyJson.Has(feedback, "blockReason"))
            problem ??= ReplyJson.Text(feedback, "blockReason") ?? "blocked";

        if (!root.TryGetProperty("candidates", out var candidates)
            || candidates.GetArrayLength() == 0
            || !ReplyJson.Has(candidates[0], "finishReason"))
            return false;

        var reason = ReplyJson.Text(candidates[0], "finishReason") ?? "unreadable";
        if (reason != "STOP") problem ??= reason;
        return reason == "STOP";
    }

    // Both sides of a turn join the conversation together, once the caller accepts the reply.
    private void PrepareTurn(ChatMessagePayload userPayload, string replyText, bool finished, string? problem)
    {
        if (!finished || problem != null)
            throw new IncompleteReplyException(ProviderName, problem, replyText);

        if (string.IsNullOrWhiteSpace(replyText))
            throw new InvalidOperationException($"{ProviderName} returned a successful response without any text output.");

        _acceptTurn = () =>
        {
            History.Add(userPayload);
            History.Add(new ChatMessagePayload
            {
                Role = "model",
                Parts = new List<ChatPart> { new() { Text = replyText } }
            });
        };
    }

    private Task<HttpResponseMessage> SendWithRetryAsync(
        string url,
        string requestJson,
        CancellationToken cancellationToken,
        IProgress<string>? status)
    {
        return AIRetryHelper.SendWithRetryAsync(
            HttpClient,
            async ct =>
            {
                var request = new HttpRequestMessage(HttpMethod.Post, url)
                {
                    Content = new StringContent(requestJson, Encoding.UTF8, "application/json")
                };

                await PrepareRequestHeadersAsync(request, ct);
                return request;
            },
            cancellationToken,
            status,
            resolveProviderDelay: TryGetGeminiRetryDelayFromBody);
    }

    // Gemini returns its suggested retry delay inside the error body (error.details[].retryDelay,
    // e.g. "13s") rather than a Retry-After header, so this is checked as a fallback when the
    // shared retry helper doesn't find a Retry-After header on the response.
    private static TimeSpan? TryGetGeminiRetryDelayFromBody(string rawJson)
    {
        try
        {
            using var doc = JsonDocument.Parse(rawJson);
            if (doc.RootElement.TryGetProperty("error", out var error)
                && error.TryGetProperty("details", out var details)
                && details.ValueKind == JsonValueKind.Array)
            {
                foreach (var detail in details.EnumerateArray())
                {
                    if (detail.TryGetProperty("retryDelay", out var retryDelayProp))
                    {
                        var value = retryDelayProp.GetString();
                        if (!string.IsNullOrWhiteSpace(value) && value.EndsWith("s", StringComparison.OrdinalIgnoreCase))
                        {
                            if (double.TryParse(value[..^1], System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out var seconds))
                                return TimeSpan.FromSeconds(Math.Max(0, seconds));
                        }
                    }
                }
            }
        }
        catch { }

        return null;
    }

    public virtual void Dispose() => HttpClient.Dispose();

    protected class ChatMessagePayload
    {
        [JsonPropertyName("role")] public string Role { get; set; } = string.Empty;
        [JsonPropertyName("parts")] public List<ChatPart> Parts { get; set; } = new();
    }

    protected class ChatPart
    {
        [JsonPropertyName("text"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public string? Text { get; set; }

        [JsonPropertyName("inlineData"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public InlineDataPart? InlineData { get; set; }
    }

    protected class InlineDataPart
    {
        [JsonPropertyName("mimeType")] public string MimeType { get; set; } = string.Empty;
        [JsonPropertyName("data")] public string Data { get; set; } = string.Empty;
    }
}