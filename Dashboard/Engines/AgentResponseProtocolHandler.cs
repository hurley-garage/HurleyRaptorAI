using System.IO;
using System.Text.Json;
using System.Text.RegularExpressions;
using Dashboard.Engines.Rails;
using Dashboard.Models;
using Dashboard.Models.Backchannel;

namespace Dashboard.Engines;

public sealed class AgentResponseProtocolHandler
{
    private readonly Action<AttachmentItem> _attachFile;
    private readonly Func<Task> _sendNextTurn;
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };
    private static readonly IRaptorRail[] _beforeAcceptanceRails =
    [
        new CommandJsonRail()
    ];

    // Raptor's own correction prompts start with these. AgentViewModel recognizes the
    // turn it is about to run by them, the same way it recognizes the boot prompt.
    internal const string JsonRejectedMarker = "Raptor rejected a command before acceptance";
    internal const string FollowUpRejectedMarker =
        JsonRejectedMarker + ": your append was saved, but its follow-up command has invalid JSON.";

    public AgentResponseProtocolHandler(Action<AttachmentItem> attachFile, Func<Task> sendNextTurn)
    {
        _attachFile = attachFile ?? throw new ArgumentNullException(nameof(attachFile));
        _sendNextTurn = sendNextTurn ?? throw new ArgumentNullException(nameof(sendNextTurn));
    }

    public async Task ProcessResponseAsync(string response, bool waitForFollowUp = false)
    {
        if (string.IsNullOrWhiteSpace(response)) return;

        var embeddedCmd = TryParseCommandBlock(response, "Agent");

        if (embeddedCmd != null)
        {
            if (waitForFollowUp)
            {
                await _sendNextTurn();
            }
            else
            {
                _ = System.Windows.Application.Current.Dispatcher.InvokeAsync(async () =>
                {
                    await _sendNextTurn();
                });
            }
        }
    }

    internal static BackchannelCommand? ParseEmbeddedCommand(string rawText, string senderName, bool suppressMarkerRecoveryNudge = false)
    {
        if (string.IsNullOrWhiteSpace(rawText))
            return null;

        var commandFromBlock = TryParseCommandBlock(rawText, senderName, suppressMarkerRecoveryNudge);
        if (commandFromBlock != null)
            return commandFromBlock;

        var passMatch = Regex.Match(rawText, @"(?m)^[ \t]*\[PASS:\s*([A-Za-z0-9_-]+)\]", RegexOptions.IgnoreCase);
        if (passMatch.Success)
        {
            var targetAgent = passMatch.Groups[1].Value.Trim();
            return new BackchannelCommand
            {
                Command = "chat_request",
                RouteTo = targetAgent,
                From = senderName,
                Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
                {
                    message = rawText
                })).RootElement
            };
        }

        return null;
    }

    internal static bool HasActionablePayload(BackchannelCommand cmd)
    {
        if (cmd.Attachments is { Count: > 0 })
            return true;

        if (!cmd.Payload.HasValue || cmd.Payload.Value.ValueKind != JsonValueKind.Object)
            return false;

        var p = cmd.Payload.Value;
        return HasText(p, "message") || HasText(p, "prompt") || HasItems(p, "paths") || HasItems(p, "attachments");

        static bool HasText(JsonElement obj, string name) =>
            obj.TryGetProperty(name, out var el) && el.ValueKind == JsonValueKind.String && !string.IsNullOrWhiteSpace(el.GetString());

        static bool HasItems(JsonElement obj, string name) =>
            obj.TryGetProperty(name, out var el) && el.ValueKind == JsonValueKind.Array && el.GetArrayLength() > 0;
    }

    // The single deserialization used for agent-emitted command JSON.
    internal static BackchannelCommand? DeserializeCandidate(string json) =>
        JsonSerializer.Deserialize<BackchannelCommand>(json, JsonOptions);

    // Returns the first BeforeAcceptance failure, or null when every rail passes.
    private static RailResult? RejectBeforeAcceptance(string candidate, string senderName)
    {
        var context = new RailContext(
            "local", senderName, RailHook.BeforeAcceptance,
            null, candidate, new Dictionary<string, string>());

        return _beforeAcceptanceRails
            .Select(rail => rail.Evaluate(context))
            .FirstOrDefault(result => !result.Passed);
    }

    // rejection is null when the JSON is valid but names no actionable command.
    private static bool TryAcceptCandidate(
        string candidate, string senderName, out RailResult? rejection)
    {
        rejection = RejectBeforeAcceptance(candidate, senderName);
        if (rejection != null)
            return false;

        var command = DeserializeCandidate(candidate);
        return command != null &&
            !string.IsNullOrWhiteSpace(command.Command) &&
            (!command.Command.Equals("chat_request", StringComparison.OrdinalIgnoreCase) ||
             HasActionablePayload(command));
    }

    private static BackchannelCommand BuildJsonRejection(string senderName, RailResult rejection) => new()
    {
        Command = "chat_request",
        From = senderName,
        CorrelationId = Guid.NewGuid().ToString("N"),
        JsonRejection = rejection,
        Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
        {
            message = $"{JsonRejectedMarker}: its JSON is invalid. {rejection.Reason} " +
                      "Nothing in that reply was executed. Send one corrected command under the existing " +
                      "authorization. If it is also rejected, Raptor will stop and report to the human."
        })).RootElement
    };

    internal static BackchannelCommand BuildEmptyPayloadNudge(string senderName, string? correlationId) => new()
    {
        Command = "chat_request",
        From = senderName,
        RouteTo = string.Empty,
        CorrelationId = string.IsNullOrWhiteSpace(correlationId) ? Guid.NewGuid().ToString("N") : correlationId,
        Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
        {
            message = "Empty payload detected on your last [COMMAND] block. Resend a single valid [COMMAND] with a non-empty payload."
        })).RootElement
    };

    private static BackchannelCommand? TryParseCommandBlock(string rawText, string senderName, bool suppressMarkerRecoveryNudge = false)
    {
        if (string.IsNullOrWhiteSpace(rawText))
            return null;

        var appendToMatches = Regex.Matches(
            rawText,
            @"^\[APPEND_TO\]:[ \t]*(?<path>[^\r\n]*?)[ \t]*(?:\r\n|\n|$)",
            RegexOptions.IgnoreCase | RegexOptions.Multiline);
        if (appendToMatches.Count > 0)
        {
            var appendToMatch = appendToMatches[0];
            var appendPathToken = appendToMatch.Groups["path"].Value.Trim();
            var contentStart = appendToMatch.Index + appendToMatch.Length;

            var closeBoundary = FindStandaloneAppendCloseOutsideFence(rawText, contentStart);
            var contentEnd = closeBoundary?.Index ?? rawText.Length;
            var appendContent = rawText[contentStart..contentEnd].Trim('\r', '\n');

            // Marker-level validation only. Preserve the existing filesystem path
            // policy; do not add access, rooting, normalization, or filesystem checks.
            var hasBalancedOuterQuotes =
                (appendPathToken.StartsWith("\"", StringComparison.Ordinal) &&
                 appendPathToken.EndsWith("\"", StringComparison.Ordinal)) ||
                (!appendPathToken.StartsWith("\"", StringComparison.Ordinal) &&
                 !appendPathToken.EndsWith("\"", StringComparison.Ordinal));

            var appendPath = appendPathToken.Trim('"');
            var hasValidAppendPath =
                hasBalancedOuterQuotes &&
                !string.IsNullOrWhiteSpace(appendPath);

            if (!hasValidAppendPath || string.IsNullOrWhiteSpace(appendContent))
            {
                return new BackchannelCommand
                {
                    Command = "chat_request",
                    From = senderName,
                    CorrelationId = Guid.NewGuid().ToString("N"),
                    Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
                    {
                        message =
                            "Invalid append marker: provide a non-empty path and non-empty content. Nothing was appended or executed."
                    })).RootElement
                };
            }

            string? followUpCommandJson = null;
            RailResult? followUpRejection = null;
            if (closeBoundary != null)
            {
                var trailingText =
                    rawText[(closeBoundary.Value.Index + closeBoundary.Value.Length)..];

                if (TryExtractSingleTerminalCommandJson(trailingText, out var candidateJson))
                {
                    if (TryAcceptCandidate(candidateJson, senderName, out followUpRejection))
                        followUpCommandJson = candidateJson;
                }
            }

            return new BackchannelCommand
            {
                Command = "append_file",
                From = senderName,
                CorrelationId = Guid.NewGuid().ToString("N"),
                JsonRejection = followUpRejection,
                Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
                {
                    path = appendPath,
                    content = appendContent,
                    followUpCommand = followUpCommandJson,
                    followUpRejection = followUpRejection?.Reason
                })).RootElement
            };
        }

        string blockContent = rawText.Trim();
        var foundRecognizedCommandBlock = false;
        var hadAnyCommandSpan = false;
        RailResult? commandRejection = null;
        var commandSpans = FindCommandSpans(rawText);
        for (int i = commandSpans.Count - 1; i >= 0; i--)
        {
            var span = commandSpans[i];
            hadAnyCommandSpan = true;

            var candidate =
                rawText[span.ContentStart..(span.ContentStart + span.ContentLength)]
                    .Trim();

            if (TryAcceptCandidate(candidate, senderName, out var rejection))
            {
                blockContent = candidate;
                foundRecognizedCommandBlock = true;
                break;
            }

            // Never fall back to an older command past a newer malformed one. Text with
            // no JSON punctuation is a mention of the markers, not a command attempt.
            if (rejection != null && candidate.IndexOfAny(['{', '[', '"']) >= 0)
            {
                commandRejection = rejection;
                break;
            }
        }

        var hasUnrecognizedCommandBlock = hadAnyCommandSpan && !foundRecognizedCommandBlock;

        BackchannelCommand? cmd = null;
        if (RejectBeforeAcceptance(blockContent, senderName) == null)
        {
            cmd = DeserializeCandidate(blockContent);
            if (hasUnrecognizedCommandBlock)
            {
                if (cmd == null || string.IsNullOrWhiteSpace(cmd.Command) ||
                    (cmd.Command.Equals("chat_request", StringComparison.OrdinalIgnoreCase) && !HasActionablePayload(cmd)))
                {
                    cmd = null;
                }
            }
        }

        // A JSON command with a broken or missing marker is a failed attempt, not chat or an empty message.
        if (cmd == null && !hadAnyCommandSpan && HasUnfinishedCommand(rawText))
        {
            return BuildJsonRejection(senderName, RailResult.Fail(
                "A [COMMAND] or [/COMMAND] marker is missing or incomplete, or an unmatched quote hides it."));
        }

        // Conversation alone must not enter the legacy command parser.
        if (cmd == null && !hasUnrecognizedCommandBlock &&
            !Regex.IsMatch(rawText,
                @"^[ \t]*\[(?:APPEND_TO\]:|REQUEST_FILE\]:|COMMAND\]|PASS:|BOARD\])",
                RegexOptions.IgnoreCase | RegexOptions.Multiline))
        {
            return null;
        }
        if (cmd == null)
        {
            // Return before the line scan below so text in a rejected reply
            // cannot redirect the feedback or change its command.
            if (commandRejection != null)
                return BuildJsonRejection(senderName, commandRejection);

            cmd = new BackchannelCommand
            {
                Command = "chat_request",
                From = senderName
            };

            if (hasUnrecognizedCommandBlock)
            {
                cmd.Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
                {
                    message = "Your [COMMAND]{...}[/COMMAND] block didn't include a recognized 'command' field or actionable payload, so nothing was executed. Use the real schema, e.g. {\"command\": \"chat_request\", \"routeto\": \"...\", \"payload\": {\"message\": \"...\"}} - resend with a valid command."
                })).RootElement;
            }
        }
        else if (string.IsNullOrWhiteSpace(cmd.From))
        {
            cmd.From = senderName;
        }

        if (string.IsNullOrWhiteSpace(cmd.CorrelationId))
        {
            cmd.CorrelationId = Guid.NewGuid().ToString("N");
        }

        var lines = blockContent.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
        var requestedFilePaths = new List<string>();
        foreach (var line in lines)
        {
            var trimmedLine = line.Trim();

            var isRequestFileLine =
                trimmedLine.StartsWith(
                    "\u005BREQUEST_FILE]:",
                    StringComparison.OrdinalIgnoreCase);

            // Keep parser-side attachment behavior for all unrelated command lines.
            // REQUEST_FILE is metadata and is resolved only by load_artifact handling.
            if (!isRequestFileLine &&
                TryExtractFileReference(trimmedLine, out var filePath))
            {
                cmd.Attachments ??= new List<AttachmentItem>();
                if (!cmd.Attachments.Any(a =>
                        string.Equals(
                            a.FilePath,
                            filePath,
                            StringComparison.OrdinalIgnoreCase)))
                {
                    cmd.Attachments.Add(FileReference(filePath));
                }
            }

            var colonIndex = line.IndexOf(':');
            if (colonIndex <= 0) continue;

            var key = line[..colonIndex].Trim().ToUpperInvariant();
            var val = line[(colonIndex + 1)..].Trim();

            switch (key)
            {
                case "TO":
                case "ROUTETO":
                case "TARGET":
                case "PASS":
                    cmd.RouteTo = val;
                    break;

                case "[REQUEST_FILE]":
                    cmd.Command = "load_artifact";
                    requestedFilePaths.Add(val.Trim('"'));
                    break;

                case "[BOARD]":
                case "[COMMAND]":
                case "[PASS":
                case "ACTION":
                case "MESSAGE":
                    break;
                case "CORRELATIONID":
                case "CORRELATION_ID":
                    cmd.CorrelationId = val;
                    break;
            }
        }

        if (requestedFilePaths.Count > 0 && cmd.Payload == null)
        {
            cmd.Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
            {
                paths = requestedFilePaths
            })).RootElement;
        }

        if (string.IsNullOrWhiteSpace(cmd.Command))
        {
            cmd.Command = "chat_request";
        }


        return cmd;
    }

    private readonly record struct CommandSpan(
        int ContentStart,
        int ContentLength,
        int EndExclusive);

    private readonly record struct ProtectedStringInterval(
        int Start,
        int EndExclusive);

    private static List<CommandSpan> FindCommandSpans(string rawText)
    {
        const string openMarker = "[COMMAND]";
        const string closeMarker = "[/COMMAND]";

        var spans = new List<CommandSpan>();
        var protectedStrings = new List<ProtectedStringInterval>();
        var nextSearch = 0;

        while (nextSearch < rawText.Length)
        {
            var opening = FindMarker(rawText, openMarker, nextSearch);
            if (opening < 0)
                break;

            if (IsInsideProtectedString(opening, protectedStrings) ||
                IsMarkerMention(rawText, opening, openMarker.Length))
            {
                nextSearch = opening + openMarker.Length;
                continue;
            }

            if (TryScanCommandCandidate(
                    rawText,
                    opening + openMarker.Length,
                    openMarker,
                    closeMarker,
                    out var span,
                    out var stringIntervals,
                    out var recoveryOpening))
            {
                spans.Add(span);
                protectedStrings.AddRange(stringIntervals);
                nextSearch = span.EndExclusive;
                continue;
            }

            // A later opening is a recovery boundary only when the failed
            // candidate was outside its active JSON string. An unmatched quote
            // returns recoveryOpening == -1 and therefore hides later markers.
            if (recoveryOpening >= 0)
            {
                nextSearch = recoveryOpening;
                continue;
            }

            break;
        }

        return spans;

        static bool IsInsideProtectedString(
            int index,
            List<ProtectedStringInterval> intervals)
        {
            foreach (var interval in intervals)
            {
                if (index >= interval.Start &&
                    index < interval.EndExclusive)
                {
                    return true;
                }
            }

            return false;
        }
    }

    // Text that only talks about the marker is not a command attempt. A marker that starts
    // its own line always is. Later in a line, it is one only when a JSON object follows
    // and it is not inside an inline code span.
    private static bool IsMarkerMention(string text, int opening, int markerLength)
    {
        var lineStart = text[..opening].LastIndexOf('\n') + 1;
        if (string.IsNullOrWhiteSpace(text[lineStart..opening]))
            return false;

        if (!text[(opening + markerLength)..].TrimStart().StartsWith('{'))
            return true;

        // An inline code span closes with the same number of backticks, before any blank line.
        return Regex.Matches(text, @"(?<!`)(`+)(?!`)(?:(?!\n\s*\n)[\s\S])+?(?<!`)\1(?!`)")
            .Any(span => span.Index < opening && opening < span.Index + span.Length);
    }

    // Also covers "[COMMAND" without its bracket, but only at the start of a line.
    private static bool HasUnfinishedCommand(string text) =>
        Regex.Matches(text, @"\[COMMAND\]\s*\{|^[ \t]*\[COMMAND\s*\{",
                RegexOptions.IgnoreCase | RegexOptions.Multiline)
            .Any(attempt => !IsMarkerMention(text, attempt.Index, "[COMMAND]".Length));

    private static bool TryScanCommandCandidate(
        string rawText,
        int contentStart,
        string openMarker,
        string closeMarker,
        out CommandSpan span,
        out List<ProtectedStringInterval> stringIntervals,
        out int recoveryOpening)
    {
        stringIntervals = new List<ProtectedStringInterval>();
        recoveryOpening = -1;

        var inJsonString = false;
        var escaped = false;
        var stringStart = -1;

        for (var i = contentStart; i < rawText.Length;)
        {
            var current = rawText[i];

            if (inJsonString)
            {
                if (escaped)
                {
                    escaped = false;
                    i++;
                    continue;
                }

                if (current == '\\')
                {
                    escaped = true;
                    i++;
                    continue;
                }

                if (current == '"')
                {
                    inJsonString = false;
                    stringIntervals.Add(new ProtectedStringInterval(
                        stringStart,
                        i + 1));
                    stringStart = -1;
                }

                i++;
                continue;
            }

            if (current == '"')
            {
                inJsonString = true;
                stringStart = i;
                i++;
                continue;
            }

            if (StartsWithMarker(rawText, i, closeMarker))
            {
                span = new CommandSpan(
                    contentStart,
                    i - contentStart,
                    i + closeMarker.Length);
                return true;
            }

            // This is deliberately checked only outside a string. It allows
            // recovery from an incomplete candidate without allowing marker-like
            // text inside an active JSON string to resynchronize parsing.
            if (StartsWithMarker(rawText, i, openMarker))
            {
                recoveryOpening = i;
                break;
            }

            i++;
        }

        span = default;
        return false;
    }

    private static bool TryExtractSingleTerminalCommandJson(
        string trailingText,
        out string candidateJson)
    {
        candidateJson = string.Empty;

        var firstNonWhitespace = 0;
        while (firstNonWhitespace < trailingText.Length &&
               char.IsWhiteSpace(trailingText[firstNonWhitespace]))
        {
            firstNonWhitespace++;
        }

        const string openMarker = "[COMMAND]";
        if (!StartsWithMarker(trailingText, firstNonWhitespace, openMarker))
            return false;

        var spans = FindCommandSpans(trailingText);
        if (spans.Count != 1)
            return false;

        var span = spans[0];
        if (span.ContentStart != firstNonWhitespace + openMarker.Length ||
            trailingText[span.EndExclusive..].Trim().Length != 0)
        {
            return false;
        }

        candidateJson =
            trailingText[span.ContentStart..(
                span.ContentStart + span.ContentLength)].Trim();

        return candidateJson.Length > 0;
    }

    private static int FindMarker(
        string text,
        string marker,
        int startIndex)
    {
        for (var i = Math.Max(0, startIndex);
             i <= text.Length - marker.Length;
             i++)
        {
            if (StartsWithMarker(text, i, marker))
                return i;
        }

        return -1;
    }

    private static bool StartsWithMarker(
        string text,
        int index,
        string marker) =>
        index >= 0 &&
        index <= text.Length - marker.Length &&
        text.AsSpan(index, marker.Length)
            .Equals(marker.AsSpan(), StringComparison.OrdinalIgnoreCase);

    private static (int Index, int Length)? FindStandaloneAppendCloseOutsideFence(
        string rawText,
        int searchStart)
    {
        // The alternatives explicitly consume CRLF, LF, or end-of-input.
        // This avoids relying on RegexOptions.Multiline/$ behavior for CRLF.
        var closeMatches = Regex.Matches(
            rawText[searchStart..],
            @"(?m)^[ \t]*\u005B/APPEND_TO\][ \t]*(?:\r\n|\n|$)");

        foreach (Match closeMatch in closeMatches)
        {
            var absoluteIndex = searchStart + closeMatch.Index;
            var appendContentPrefix = rawText[searchStart..absoluteIndex];

            // Count only fences in append content. Text before contentStart must not
            // affect whether this append close is outside a fenced region.
            var fenceCount = Regex.Matches(
                appendContentPrefix,
                @"(?m)^[ \t]*```[^\r\n]*(?:\r\n|\n|$)")
                .Count;

            if (fenceCount % 2 == 0)
            {
                return (absoluteIndex, closeMatch.Length);
            }
        }

        return null;
    }

    internal static List<AttachmentItem> ParseFileAttachments(string response)
    {
        var attachments = new List<AttachmentItem>();
        if (string.IsNullOrWhiteSpace(response)) return attachments;

        var lines = response.Split(
            new[] { "\r\n", "\r", "\n" },
            StringSplitOptions.None);

        foreach (var rawLine in lines)
        {
            var line = rawLine.Trim();
            if (string.IsNullOrEmpty(line)) continue;

            // REQUEST_FILE paths are metadata only. load_artifact handling owns
            // repository-root resolution and all read-boundary checks.
            if (line.StartsWith(
                    "\u005BREQUEST_FILE]:",
                    StringComparison.OrdinalIgnoreCase))
            {
                continue;
            }

            // Preserve existing parser attachment behavior for unrelated markers.
            if (line.StartsWith("\u005BBOARD]", StringComparison.OrdinalIgnoreCase) ||
                line.StartsWith("\u005BCOMMAND]", StringComparison.OrdinalIgnoreCase) ||
                line.StartsWith("\u005BPASS:", StringComparison.OrdinalIgnoreCase))
            {
                if (TryExtractFileReference(line, out var filePath))
                {
                    attachments.Add(FileReference(filePath));
                }
            }
        }

        return attachments;
    }

    // The name only. Whether the file is allowed, exists and can be read is decided when the command runs.
    private static AttachmentItem FileReference(string filePath) =>
        new() { DisplayName = Path.GetFileName(filePath), FilePath = filePath };

    // Decided from the text alone, so the disk is never touched for a path that may not be allowed:
    // only a full absolute path is a file reference. "//" is what remains of a web address.
    private static bool TryExtractFileReference(string line, out string filePath)
    {
        static bool IsFullPath(string path) => Path.IsPathFullyQualified(path) &&
            !path.StartsWith("//", StringComparison.Ordinal);

        filePath = line;
        return IsFullPath(filePath) || TryExtractFilepath(line, out filePath) && IsFullPath(filePath);
    }

    private static bool TryExtractFilepath(string line, out string filePath)
    {
        filePath = string.Empty;
        var firstQuote = line.IndexOf('"');
        var lastQuote = line.LastIndexOf('"');

        if (firstQuote >= 0 && lastQuote > firstQuote)
        {
            filePath = line.Substring(firstQuote + 1, lastQuote - firstQuote - 1).Trim();
            return !string.IsNullOrEmpty(filePath);
        }

        var colonIndex = line.IndexOf(':');
        if (colonIndex >= 0 && line.Length > colonIndex + 1)
        {
            filePath = line[(colonIndex + 1)..].Trim().Trim('"');
            return !string.IsNullOrEmpty(filePath);
        }

        return false;
    }
}
