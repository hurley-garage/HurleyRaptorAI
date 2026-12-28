# Q-029 Minimal Parser Patch — Corrected Design Artifact

## Status

- Patch type: proposed source patch; not applied.
- Application source changes: none.
- Repository-relative source: `Dashboard/Engines/AgentResponseProtocolHandler.cs`.
- Related unchanged execution path: `Dashboard/Engines/AgentBackchannelCommandHandler.cs`.
- Historical evidence: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-008_QueueIntakeLesson.md`; `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-028_Completion.md`.
- Independent review accepted: Spock2 findings via Scotty2.

## Required behavior

- Recognize a standalone append closing boundary only outside triple-backtick fenced examples.
- Explicitly support both CRLF and LF line endings in the closing-boundary and fence regexes.
- Without the boundary, preserve marker-looking text as literal structured append `content`.
- Accept a follow-up only when a complete validated command is terminal after the boundary.
- Preserve the existing `path`, `content`, and optional `followUpCommand` append payload.
- Leave `AgentBackchannelCommandHandler` chaining unchanged.
- Migrate producers away from ambiguous implicit chaining.

## Exact replacement block 1

In `AgentResponseProtocolHandler.TryParseCommandBlock`, replace the block beginning with `Match? nextMarkerMatch = null;` and ending immediately before the existing append-path/content condition with:

```csharp
            var closeBoundary = FindStandaloneAppendCloseOutsideFence(rawText, contentStart);
            var contentEnd = closeBoundary?.Index ?? rawText.Length;
            var appendContent = rawText[contentStart..contentEnd].Trim('\r', '\n');
```

## Exact replacement block 2

Inside the existing nonblank append-path/content condition, replace the current follow-up extraction with:

```csharp
                string? followUpCommandJson = null;
                if (closeBoundary != null)
                {
                    var trailingMatch = Regex.Match(
                        rawText[(closeBoundary.Value.Index + closeBoundary.Value.Length)..],
                        @"^\s*\u005BCOMMAND\]([\s\S]*?)\u005B/COMMAND\]\s*$",
                        RegexOptions.IgnoreCase);

                    if (trailingMatch.Success)
                    {
                        var candidateJson = trailingMatch.Groups[1].Value.Trim();
                        try
                        {
                            var candidateCommand =
                                JsonSerializer.Deserialize<BackchannelCommand>(
                                    candidateJson,
                                    JsonOptions);

                            if (candidateCommand != null &&
                                !string.IsNullOrWhiteSpace(candidateCommand.Command) &&
                                (!candidateCommand.Command.Equals(
                                     "chat_request",
                                     StringComparison.OrdinalIgnoreCase) ||
                                 HasActionablePayload(candidateCommand)))
                            {
                                followUpCommandJson = candidateJson;
                            }
                        }
                        catch (JsonException)
                        {
                        }
                    }
                }
```

Keep the existing structured payload construction unchanged:

```csharp
                    Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
                    {
                        path = appendPath,
                        content = appendContent,
                        followUpCommand = followUpCommandJson
                    })).RootElement
```

## Exact replacement block 3

Add this helper immediately before `internal static List<AttachmentItem> ParseFileAttachments`:

```csharp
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
            var prefix = rawText[..absoluteIndex];

            // Fence lines likewise consume CRLF, LF, or end-of-input explicitly.
            var fenceCount = Regex.Matches(
                prefix,
                @"(?m)^[ \t]*```[^\r\n]*(?:\r\n|\n|$)")
                .Count;

            if (fenceCount % 2 == 0)
            {
                return (absoluteIndex, closeMatch.Length);
            }
        }

        return null;
    }
```

## Why the regex correction is required

The prior patterns relied on multiline anchors and a horizontal-whitespace tail. In CRLF input, a carriage return can remain between the line body and the line-ending position, so acceptance was not explicitly specified. The corrected patterns contain explicit `(?:\r\n|\n|$)` alternatives for both the standalone close line and each fence line. LF and CRLF are therefore deliberate accepted forms, including an end-of-input boundary.

## Protocol and migration rule

New producers must emit an append opening marker and path, arbitrary literal artifact content, a standalone append closing boundary outside any fence, and one complete terminal command block only when intentional chaining is required. Marker-looking text without that boundary is data in `content`; implicit chaining is not inferred. The handler continues to execute only validated `followUpCommand` metadata, so intentional chaining remains available after the explicit separator.

## Validation status

- Repository-relative source identification: PASS.
- Spock2 finding accepted: PASS.
- Standalone closing-boundary regex explicitly accommodates CRLF, LF, and end-of-input: PASS by inspection.
- Triple-backtick fence regex explicitly accommodates CRLF, LF, and end-of-input: PASS by inspection.
- Literal marker-looking content without a boundary: PASS by design.
- Validated terminal follow-up behavior: PASS by design.
- `AgentBackchannelCommandHandler` chaining unchanged: PASS by scope review.
- Build validation: NOT RUN; patch not applied.
- Runtime validation: NOT RUN.
- Persistence of this replacement: PENDING confirmation.
- Explicit no-application-source-changes confirmation: PASS.

## Cross-lane fallout

Assigned to `HurleyRaptorAISDLC`: unsupported `.diff` attachment delivery failure and missing exception logging. These are recorded as fallout only and are outside this design artifact's application patch scope.

## Explicit no-source-changes confirmation

`Dashboard/Engines/AgentResponseProtocolHandler.cs` and `Dashboard/Engines/AgentBackchannelCommandHandler.cs` were reviewed only. No application source files were modified. This Markdown artifact contains proposed replacement blocks only.
