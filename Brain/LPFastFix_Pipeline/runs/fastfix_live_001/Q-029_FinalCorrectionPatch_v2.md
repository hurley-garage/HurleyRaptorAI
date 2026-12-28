# Q-029 Final Correction Patch v2

## Scope

Parser-only correction proposal for:

`Dashboard/Engines/AgentResponseProtocolHandler.cs`

No application source changes or unrelated work are authorized.

## Exact source locations

1. `TryParseCommandBlock`, beginning at the `appendToMatches` declaration and continuing through the valid `append_file` return, immediately before:

```csharp
string blockContent = rawText.Trim();
```

2. `FindStandaloneAppendCloseOutsideFence`, inside the candidate-close loop where fence state is counted.

## Replacement 1 — recognize missing-path append attempts with explicit line endings

Replace the current opening-marker declaration:

```csharp
var appendToMatches = Regex.Matches(rawText, @"^\[APPEND_TO\]:[ \t]*(.+?)[ \t]*$", RegexOptions.IgnoreCase | RegexOptions.Multiline);
```

with this exact block:

```csharp
var appendToMatches = Regex.Matches(
    rawText,
    @"^\[APPEND_TO\]:[ \t]*(?<path>[^\r\n]*?)[ \t]*(?:\r\n|\n|$)",
    RegexOptions.IgnoreCase | RegexOptions.Multiline);
```

This recognizes an append attempt when the path is missing and explicitly accommodates CRLF, LF, and end-of-input.

## Replacement 2 — terminate invalid append attempts without fall-through

Replace the complete current block beginning with:

```csharp
if (appendToMatches.Count > 0)
```

and ending immediately before:

```csharp
string blockContent = rawText.Trim();
```

with:

```csharp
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

    return new BackchannelCommand
    {
        Command = "append_file",
        From = senderName,
        CorrelationId = Guid.NewGuid().ToString("N"),
        Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
        {
            path = appendPath,
            content = appendContent,
            followUpCommand = followUpCommandJson
        })).RootElement
    };
}
```

This ensures that:

- A completely missing path is recognized as an append attempt.
- Missing, empty, whitespace-only, and empty-quoted paths terminate append parsing.
- Incompletely quoted paths terminate append parsing.
- Empty or whitespace-only content terminates append parsing.
- Invalid append input cannot fall through into generic executable command parsing.
- The existing filesystem path policy is preserved. No `File.Exists`, path rooting, canonicalization, access check, or broader file-access security change is introduced.
- Successful explicit chaining remains available only after a valid append.
- Literal append content remains preserved by the existing boundary and content extraction logic.

## Incomplete malformed-path validation condition

The incomplete malformed-path condition is an unmatched outer quote:

- The token starts with `"` but does not end with `"`.
- The token ends with `"` but does not start with `"`.

The condition is implemented by `hasBalancedOuterQuotes`. It is marker syntax validation only and does not impose a new filesystem path policy.

## Replacement 3 — count fences only from `contentStart`

In `FindStandaloneAppendCloseOutsideFence`, replace:

```csharp
var prefix = rawText[..absoluteIndex];

// Fence lines likewise consume CRLF, LF, or end-of-input explicitly.
var fenceCount = Regex.Matches(
    prefix,
    @"(?m)^[ \t]*```[^\r\n]*(?:\r\n|\n|$)")
    .Count;
```

with:

```csharp
var appendContentPrefix = rawText[searchStart..absoluteIndex];

// Count only fences in append content. Text before contentStart must not
// affect whether this append close is outside a fenced region.
var fenceCount = Regex.Matches(
    appendContentPrefix,
    @"(?m)^[ \t]*```[^\r\n]*(?:\r\n|\n|$)")
    .Count;
```

This preserves the existing CRLF, LF, and end-of-input handling for fence lines while ensuring that fence state begins at `contentStart`.

## Rationale

The opening-marker regex must recognize `[APPEND_TO]:` even when no path is present. Explicitly consuming `(?:\r\n|\n|$)` prevents line-ending ambiguity and preserves correct content boundaries.

Invalid append attempts must terminate as non-executable recovery results instead of entering generic `[COMMAND]` parsing. Fence state belongs only to append content, so text before `contentStart` must not affect recognition of the standalone append close.

The valid branch preserves:

- Existing append path handling after marker-level validation.
- Existing literal-content extraction.
- Existing standalone append-close behavior.
- Existing actionable-payload checks.
- Successful explicit `[COMMAND]...[/COMMAND]` chaining.

Implicit-chaining instructions require migration. Comprehensive error feedback and advanced Markdown fence handling remain separate work.

## Validation considerations

Validate all of the following:

1. `[APPEND_TO]:` with no path and no content.
2. `[APPEND_TO]:` with CRLF, LF, and end-of-input termination.
3. Empty, whitespace-only, and empty-quoted paths.
4. Incomplete paths such as:
   - `[APPEND_TO]: "file.md`
   - `[APPEND_TO]: file.md"`
5. Empty, whitespace-only, CRLF-only, and LF-only append content.
6. Invalid append attempts do not fall through to executable command parsing.
7. A fence before `contentStart` does not affect append-close recognition.
8. Fences inside append content continue to control whether a standalone close is inside or outside a fenced region.
9. Command-like text and append-close-like text inside a fenced append body remain literal content.
10. Valid append content followed by a valid explicit `[COMMAND]...[/COMMAND]` block still preserves `followUpCommand`.
11. Invalid or non-actionable explicit follow-up JSON remains non-executable.
12. Existing filesystem path policy remains unchanged.
13. No implicit chaining is introduced.
14. No application source or unrelated behavior is changed.
