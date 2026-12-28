# Q-030 Patch Preparation Receipt — Reviewed Correction Package

## Authorization and scope

- **Queue item:** Q-030
- **Authorization:** CMH authorized patch preparation and independent validation only.
- **Confirmed date:** 2026-12-28
- **Prepared by:** AI-7 / TARS2
- **Validation reviewer:** Spock2 / AI-8
- **Application source modified:** No
- **Tests, builds, jobs, and dispatches executed:** No
- **Unrelated work performed:** No
- **Patch status:** Prepared for later application; not applied

## Package manifest

The later validation handoff must attach:

1. `Dashboard/Engines/AgentResponseProtocolHandler.cs` — unchanged source baseline.
2. `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_InvestigationReceipt.md`
3. `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_IndependentReviewReceipt.md`
4. `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_CorrectionProposalReceipt.md`
5. `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_CorrectionProposalReviewReceipt.md`
6. `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-029_Completion.md`
7. This receipt: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_PatchPreparationReceipt.md`

The source attachment is evidence only. This artifact is the proposed patch, not a persisted source replacement.

## Exact file-level patch

Target: `Dashboard/Engines/AgentResponseProtocolHandler.cs`

### Hunk 1 — replace terminal explicit-chain regex extraction

Replace the current `trailingMatch` block inside `if (closeBoundary != null)` with:

```csharp
var trailingText =
    rawText[(closeBoundary.Value.Index + closeBoundary.Value.Length)..];

if (TryExtractSingleTerminalCommandJson(trailingText, out var candidateJson))
{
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
```

This retains the existing terminal-command deserialization and validation. It changes only boundary extraction.

### Hunk 2 — replace ordinary structured-command raw regex pairing

Replace:

```csharp
var openTagMatches = Regex.Matches(rawText, @"\[COMMAND\]", RegexOptions.IgnoreCase);
for (int i = openTagMatches.Count - 1; i >= 0; i--)
{
    var openTag = openTagMatches[i];
    var searchFrom = openTag.Index + openTag.Length;
    var closeMatch = Regex.Match(rawText[searchFrom..], @"\[\/COMMAND\]", RegexOptions.IgnoreCase);
    if (!closeMatch.Success) continue;

    hadAnyCommandSpan = true;
    var candidate = rawText[searchFrom..(searchFrom + closeMatch.Index)].Trim();
    try
    {
        var candidateCmd = JsonSerializer.Deserialize<BackchannelCommand>(candidate, JsonOptions);
        if (candidateCmd != null &&
            !string.IsNullOrWhiteSpace(candidateCmd.Command) &&
            (!candidateCmd.Command.Equals("chat_request", StringComparison.OrdinalIgnoreCase) ||
             HasActionablePayload(candidateCmd)))
        {
            blockContent = candidate;
            foundRecognizedCommandBlock = true;
            break;
        }
    }
    catch (JsonException)
    {
    }
}
```

with:

```csharp
var commandSpans = FindCommandSpans(rawText);
for (int i = commandSpans.Count - 1; i >= 0; i--)
{
    var span = commandSpans[i];
    hadAnyCommandSpan = true;

    var candidate =
        rawText[span.ContentStart..(span.ContentStart + span.ContentLength)]
            .Trim();

    try
    {
        var candidateCmd =
            JsonSerializer.Deserialize<BackchannelCommand>(
                candidate,
                JsonOptions);

        if (candidateCmd != null &&
            !string.IsNullOrWhiteSpace(candidateCmd.Command) &&
            (!candidateCmd.Command.Equals(
                 "chat_request",
                 StringComparison.OrdinalIgnoreCase) ||
             HasActionablePayload(candidateCmd)))
        {
            blockContent = candidate;
            foundRecognizedCommandBlock = true;
            break;
        }
    }
    catch (JsonException)
    {
    }
}
```

`commandSpans` is source ordered; reverse iteration preserves newest-first selection. `hadAnyCommandSpan` is set only for a complete opening/closing span, preserving the existing missing-close distinction.

### Hunk 3 — add private JSON-lexical span representation and helpers

Add the following private members before `FindStandaloneAppendCloseOutsideFence`:

```csharp
private readonly record struct CommandSpan(
    int ContentStart,
    int ContentLength,
    int EndExclusive);

private static List<CommandSpan> FindCommandSpans(string rawText)
{
    const string openMarker = "[COMMAND]";
    const string closeMarker = "[/COMMAND]";

    var spans = new List<CommandSpan>();
    var insideCandidate = false;
    var inJsonString = false;
    var escaped = false;
    var contentStart = -1;

    for (var i = 0; i < rawText.Length;)
    {
        if (!insideCandidate)
        {
            if (StartsWithMarker(rawText, i, openMarker))
            {
                insideCandidate = true;
                inJsonString = false;
                escaped = false;
                contentStart = i + openMarker.Length;
                i += openMarker.Length;
                continue;
            }

            i++;
            continue;
        }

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
            }

            i++;
            continue;
        }

        if (current == '"')
        {
            inJsonString = true;
            i++;
            continue;
        }

        if (StartsWithMarker(rawText, i, closeMarker))
        {
            spans.Add(new CommandSpan(
                contentStart,
                i - contentStart,
                i + closeMarker.Length));

            insideCandidate = false;
            inJsonString = false;
            escaped = false;
            contentStart = -1;
            i += closeMarker.Length;
            continue;
        }

        i++;
    }

    return spans;

    static bool StartsWithMarker(string text, int index, string marker) =>
        index <= text.Length - marker.Length &&
        text.AsSpan(index, marker.Length)
            .Equals(marker.AsSpan(), StringComparison.OrdinalIgnoreCase);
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
    if (!StartsWithMarkerAt(trailingText, firstNonWhitespace, openMarker))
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

    static bool StartsWithMarkerAt(string text, int index, string marker) =>
        index >= 0 &&
        index <= text.Length - marker.Length &&
        text.AsSpan(index, marker.Length)
            .Equals(marker.AsSpan(), StringComparison.OrdinalIgnoreCase);
}
```

The two local marker comparisons intentionally use ordinal case-insensitive matching, matching the existing regex behavior.

## Behavioral rationale

### Opening and closing delimiters inside strings

The scanner recognizes an opening marker only while it is not already inside a candidate JSON string. Once a real outer opening is found, literal `[COMMAND]` and `[/COMMAND]` text inside quoted payload values is consumed as content. A closing marker is recognized only outside a quoted string.

This prevents a payload's marker-like opening from becoming a newer candidate and prevents a payload's marker-like closing from truncating the enclosing candidate.

### Escapes

Inside a JSON string:

- a backslash consumes exactly the next character as escaped;
- an escaped quote therefore cannot terminate the string;
- an escaped backslash consumes only that backslash, allowing a following quote to terminate the string when the backslash run has even parity.

JSON validity remains the responsibility of `JsonSerializer.Deserialize`.

### Selection and malformed recovery

Completed spans are collected in source order and selected from newest to oldest, preserving existing newest-first behavior.

The existing missing-close distinction is preserved deliberately:

- a complete opening/closing span sets `hadAnyCommandSpan`;
- an opening with no closing delimiter produces no span;
- therefore a missing close follows the same fallback distinction as before;
- malformed JSON inside a complete span still follows the existing deserialization failure and recovery path;
- an unmatched quote can prevent a close from being recognized, making the input non-actionable rather than executable.

No `sawOpeningMarker` substitution is introduced.

### Explicit append-chain shape

`FindStandaloneAppendCloseOutsideFence` is unchanged. The terminal command is considered only after that existing standalone append close has been found.

`TryExtractSingleTerminalCommandJson` requires:

- optional whitespace followed by the first `[COMMAND]`;
- exactly one complete command span;
- a JSON candidate from that first span;
- whitespace only after its closing delimiter.

Thus it covers marker literals and escapes inside the terminal command while preserving the prior terminal-only shape. A second command, trailing prose, or command text before the append close is not accepted. No implicit chaining is added.

## Standalone regression coverage

The independent validator should cover:

1. Ordinary valid structured command.
2. Payload string containing literal `[COMMAND]`.
3. Payload string containing literal `[/COMMAND]`.
4. Payload string containing both markers, repeated.
5. Multiple payload properties containing marker-like openings and closings.
6. Escaped quote before a marker.
7. Escaped backslash before a quote.
8. Odd and even backslash runs before quotes.
9. Real outer close after the JSON object.
10. Multiple real command blocks, asserting newest-first selection.
11. Marker-like opening inside a payload string, asserting it does not displace the outer command.
12. Malformed JSON within a complete span.
13. Unrecognized command field.
14. Opening marker with no closing marker, asserting the pre-existing missing-close distinction and recovery behavior.
15. Unmatched quote before a would-be close, asserting non-actionability and no execution.

## Explicit-chain regression coverage

1. Valid append with no terminal command.
2. Valid append plus one valid terminal command.
3. Terminal payload containing literal `[COMMAND]` and `[/COMMAND]`.
4. Terminal payload containing escaped quotes and escaped backslashes.
5. Terminal command with multiple marker-like strings.
6. Second command after the terminal command, asserting rejection of the terminal shape.
7. Trailing prose after the terminal command, asserting rejection.
8. Command text before the append close, asserting it is not treated as the terminal command.
9. Fenced append content containing command-like text, asserting unchanged append-close behavior.
10. Invalid path and empty append content, asserting unchanged Q-029 rejection.
11. Missing terminal close, asserting `followUpCommandJson` remains null.
12. Confirmation that no implicit follow-up is introduced.

## Non-scope and safety assertions

- `FindStandaloneAppendCloseOutsideFence` is not changed.
- No command schema, filesystem policy, attachment behavior, dispatch scheduling, or ordinary follow-up behavior is changed.
- No source file has been modified.
- This artifact must not be applied automatically.
- Builds, tests, jobs, and runtime execution remain separately authorized work.

## Independent-validation request

Spock2 should review the exact hunks above against the attached unchanged source and receipts, with particular attention to:

1. source-order span collection and newest-first iteration;
2. marker suppression while inside JSON strings;
3. escape parity;
4. unchanged missing-close distinction;
5. structural terminal-chain shape;
6. unchanged append-close and no-implicit-chaining behavior.

## Disposition

Patch preparation is complete and persisted for independent validation. Application remains pending separate authorization and validation acceptance.

Patch-preparation receipt append was issued for:

`Q-030_PatchPreparationReceipt.md`

It contains the exact proposed file-level patch, rationale, standalone and explicit-chain regression coverage, safety boundaries, and attachment manifest. The application source remains unmodified.

Awaiting persistence confirmation before routing the package to Spock2.
# Q-030 Corrected Patch Revision — Recoverable Command-Span Discovery

## Revision status

- **Revision:** Corrected non-applied patch
- **Reason:** The prior single-state scanner could let an incomplete earlier candidate consume a later valid opening, especially when malformed content left string state open.
- **Application source modified:** No
- **Tests, builds, jobs, and patch application:** Not performed
- **Prior patch text:** Retained above as superseded preparation history; this revision is the review target.

## Required correction to Hunk 3

Replace the prior `FindCommandSpans` implementation with a recoverable candidate-window algorithm. The ordinary call site, reverse selection, terminal helper contract, append-close code, and all downstream validation remain as previously specified.

### Exact helper behavior

The replacement helper must:

1. Enumerate literal `[COMMAND]` openings in source order.
2. For each opening, scan a candidate window with fresh JSON lexical state:
   - `inJsonString = false`;
   - `escaped = false`;
   - opening and closing marker text inside a tracked JSON string are content;
   - escaped characters consume exactly one following character.
3. If a closing `[/COMMAND]` is found outside a JSON string, emit a completed span and record the candidate's protected string intervals.
4. If the candidate reaches end-of-input without a usable close, emit no span for that opening and resume discovery at the next raw opening after the failed opening.
5. If a later opening is encountered outside the current candidate string before a close, abandon the incomplete earlier window and retry discovery from that later opening. This prevents an incomplete earlier command from hiding a later command.
6. If a marker-like opening is encountered inside a completed candidate's protected JSON string interval, do not emit or retry it as a command opening.
7. Preserve completed spans in source order. The existing caller continues iterating those spans from last to first.
8. Do not convert an opening-without-close into `hadAnyCommandSpan`; the existing missing-close distinction remains unchanged.
9. If malformed lexical state prevents a usable close for one candidate, that candidate is discarded as non-actionable; later openings not proven to be inside a completed span remain eligible for recovery.

The implementation may use a private candidate-scan helper plus a protected-interval list. The essential invariant is:

> Only a completed candidate can protect marker-like text inside its JSON strings. An incomplete candidate cannot claim the remainder of the response and cannot suppress a later valid candidate.

### Precise replacement pseudocode

The helper's observable implementation must be equivalent to:

```text
spans = []
protectedStringIntervals = []
nextSearch = 0

while nextSearch < rawText.Length:
    opening = next raw [COMMAND] at or after nextSearch
    if none: stop

    if opening lies inside a protected string interval:
        nextSearch = opening + openMarker.Length
        continue

    result = ScanCandidate(rawText, opening + openMarker.Length)

    if result.Completed:
        spans.Add(result.Span)
        protectedStringIntervals.AddRange(result.StringIntervals)
        nextSearch = result.EndExclusive
        continue

    // No usable close: this opening cannot own later text.
    // Resume after this opening so a later valid opening can be found.
    nextSearch = opening + openMarker.Length
```

`ScanCandidate` starts with fresh lexical state and scans forward. It records each quoted-string interval. While outside a string, a later `[COMMAND]` opening is a recovery boundary: the current candidate is incomplete, so `ScanCandidate` returns incomplete and the outer loop retries from that later opening. While inside a string, both marker literals are ordinary content. A `[/COMMAND]` outside a string completes the candidate.

For a completed candidate, the protected intervals are retained only after the close is found. Thus a marker inside a valid enclosing payload is suppressed, while a marker appearing after an incomplete earlier candidate remains eligible.

## Caller and recovery requirements

Retain the corrected prior caller:

```csharp
var commandSpans = FindCommandSpans(rawText);
for (int i = commandSpans.Count - 1; i >= 0; i--)
{
    var span = commandSpans[i];
    hadAnyCommandSpan = true;
    // existing trim, deserialize, actionable-payload validation,
    // selection, and catch behavior remain unchanged
}
```

Do not introduce `sawOpeningMarker` into `hasUnrecognizedCommandBlock`. A missing close still produces no span and follows the original missing-close fallback distinction. A later valid span is selected normally, even when an earlier opening was incomplete.

## Terminal explicit-chain requirements

Keep `TryExtractSingleTerminalCommandJson` and its structural checks from the prior revision, but call the corrected recoverable span helper. The trailing command remains valid only when:

- the trailing region begins with optional whitespace and its first `[COMMAND]`;
- exactly one completed span is produced;
- that span begins at the first opening;
- only whitespace follows its close.

A malformed earlier opening in the trailing region cannot hide a later opening and make it an accepted terminal command: if more than one completed span is recovered, or the first structural span is not the sole span, terminal extraction returns false. No command before the append close is examined, and no implicit chaining is introduced.

## Preserved behavior

- `FindStandaloneAppendCloseOutsideFence` remains byte-for-byte unchanged.
- Literal opening and closing markers inside valid JSON strings remain payload content.
- Escape parity remains character-by-character.
- Completed spans remain source ordered and newest-first selection remains unchanged.
- Missing-close and malformed-command recovery retain the existing distinction.
- Later valid commands recover after incomplete earlier openings.
- Terminal explicit-chain shape remains structurally anchored.
- No command schema, attachment, filesystem, dispatcher, or unrelated behavior changes.

## Added regression cases for this correction

1. An incomplete earlier `[COMMAND]` opening followed by a later valid standalone command: later command is selected.
2. An incomplete earlier candidate with an unmatched quote followed by a later valid command: later command is selected.
3. An earlier candidate with a later opening outside its lexical string before any close: earlier window is abandoned and later valid command is recovered.
4. A valid enclosing command whose payload string contains `[COMMAND]` and `[/COMMAND]`: inner markers remain content and do not create spans.
5. Multiple valid commands after one incomplete opening: spans remain source ordered and the newest valid command wins.
6. Missing-close input with no later valid command: existing missing-close recovery distinction is unchanged.
7. Malformed complete span followed by a valid span: valid later span is recovered and selected.
8. Explicit append terminal region with an incomplete earlier opening followed by another command: structural terminal extraction rejects multiple recovered spans rather than implicitly chaining.
9. Explicit append terminal region with one valid command containing both marker literals in strings: accepted as the sole terminal command.
10. Append-close, fence isolation, invalid append rejection, and no-implicit-chaining regressions remain unchanged.

## Corrected disposition

This revision supersedes only the prior span-helper text in this preparation artifact. It remains a non-applied patch for independent revalidation. The source file is unchanged and no execution was performed.

The corrected revision was appended to:

`Q-030_PatchPreparationReceipt.md`

It now specifies recoverable candidate windows so incomplete earlier command markers cannot hide later valid commands, while completed valid spans protect marker-like payload text and preserve all prior boundaries and recovery distinctions.

Awaiting persistence confirmation before issuing the corrected patch receipt.
# Q-030 Final Conservative-Lexical Regression Revision

## Superseding clarification

The prior regression item expecting recovery after an unmatched quote is superseded. Conservative lexical behavior is mandatory:

- a later marker encountered while an incomplete candidate's JSON string remains open is payload text;
- it is not a recovery opening or closing delimiter;
- it cannot become actionable;
- no aggressive malformed-input resynchronization is introduced.

The recoverable-window behavior applies only when a later opening is encountered outside the incomplete candidate's active string state.

## Required distinguished regression cases

### Standalone command parsing

1. **Incomplete opening without an active quote, then later valid command:** discard the incomplete window, recover the later valid span, and select it.
2. **Incomplete candidate with a closed string, then later valid command:** because the scanner is outside string state, abandon the incomplete window at the later opening, recover the later valid span, and select it.
3. **Unmatched quote, then later marker inside the still-open string:** retain the later marker as incomplete-candidate content; do not recover, emit, or execute it.
4. **Malformed complete span followed by a valid span:** collect both lexical spans in source order; existing deserialization may reject the malformed span, while the valid later span remains selectable.
5. **Valid completed payload markers:** both literal `[COMMAND]` and `[/COMMAND]` inside quoted payload strings remain content and cannot affect boundaries.
6. **Newest-first completed spans:** retain source order and select the newest recognized completed span.
7. **Missing close with no later valid span:** preserve the existing missing-close recovery distinction and do not substitute opening-marker presence for `hadAnyCommandSpan`.

### Explicit terminal append-chain parsing

8. A terminal command with valid payload marker literals and escape sequences uses the shared lexical scanner.
9. An incomplete terminal opening with no active quote followed by another opening fails the first-opening/exactly-one structural terminal shape; it is not implicit chaining.
10. An unmatched quote followed by a terminal marker inside the still-open string remains non-actionable and is not recovered.
11. A malformed complete terminal span followed by another command fails the exactly-one-terminal-span requirement.
12. Trailing prose, a second completed command, or a command before the append close is rejected.
13. Append-close detection and fence isolation remain unchanged.
14. Invalid append paths, empty append content, and no-implicit-chaining behavior remain unchanged.

## Scanner acceptance invariant

The candidate scanner may abandon an incomplete candidate at a later `[COMMAND]` only when it is outside the active JSON string. It must never use a later marker inside an unmatched string as a resynchronization point.

Only completed candidates contribute protected string intervals. Within those completed intervals, both marker forms are ordinary payload text. This retains valid-payload protection while permitting conservative recovery after incomplete candidates whose lexical state is outside a string.

## Patch status

- Non-applied patch only.
- Application source unchanged.
- No tests, builds, jobs, runtime execution, dispatch, or unrelated work performed.
- This section supersedes the prior unmatched-quote recovery expectation in this artifact.
- The corrected companion receipt is `Q-030_CorrectedPatchReceipt.md`.

## Disposition

The patch package and regression plan are corrected for Spock2 revalidation under conservative lexical semantics.

The final conservative-lexical regression revision was appended to:

`Q-030_PatchPreparationReceipt.md`

The package now distinguishes recovery outside an active string from non-recoverable markers inside an unmatched active string, while preserving completed-span protection, newest-first selection, terminal shape, append boundaries, and no implicit chaining.

Awaiting persistence confirmation before routing both corrected receipts to Spock2.
