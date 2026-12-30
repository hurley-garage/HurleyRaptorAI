using System.Text.Json;
using Dashboard.Models;

namespace Dashboard.Services.AIServices;

public interface IAIService : IDisposable
{
    string ProviderName { get; }
    Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null);
    Task<List<string>> GetAvailableModelsAsync();
    void ClearHistory();
}

/// <summary>
/// A provider that keeps the conversation. A reply joins it only when the caller accepts the turn.
/// A turn that is not accepted is forgotten when the next one starts.
/// </summary>
public interface ITurnHistory
{
    void AcceptTurn();
}

/// <summary>
/// The provider answered, but did not report a finished reply. Nothing in it may be acted on.
/// </summary>
public sealed class IncompleteReplyException(string provider, string? reason, string partialText)
    : InvalidOperationException(
        $"{provider} did not finish this reply (reason: {reason ?? "none given"}). " +
        "Nothing in it was run and it was not added to the conversation.")
{
    // Shown to the human as evidence only.
    public string PartialText { get; } = partialText;
}

internal static class ReplyJson
{
    // The value if it is text; null if it is missing, null or anything else.
    public static string? Text(JsonElement parent, string name) =>
        parent.ValueKind == JsonValueKind.Object
        && parent.TryGetProperty(name, out var value)
        && value.ValueKind == JsonValueKind.String
            ? value.GetString()
            : null;

    public static bool Has(JsonElement parent, string name) =>
        parent.ValueKind == JsonValueKind.Object
        && parent.TryGetProperty(name, out var value)
        && value.ValueKind != JsonValueKind.Null;

    // An error reported inside a reply, whatever else the reply says.
    public static string? Error(JsonElement root)
    {
        if (!Has(root, "error")) return null;
        var error = root.GetProperty("error");
        var kind = Text(error, "status") ?? Text(error, "code") ?? Text(error, "type");
        return $"error {kind} {Text(error, "message")}".TrimEnd();
    }
}