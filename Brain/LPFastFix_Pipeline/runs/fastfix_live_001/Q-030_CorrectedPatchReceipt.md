# Q-030 Corrected Patch Receipt — Recoverable Command Spans

## Receipt metadata

- **Queue item:** Q-030
- **Revision:** Corrected non-applied patch preparation
- **Confirmed date:** 2026-12-28
- **Prepared by:** AI-7 / TARS2
- **Independent revalidation target:** Spock2 / AI-8
- **Application source modified:** No
- **Patch applied:** No
- **Tests, builds, jobs, and runtime execution:** Not performed
- **Unrelated work:** None

## Correction summary

The prior patch-preparation artifact was revised because a single scanner state could allow an incomplete earlier candidate—especially one with an unmatched quote—to consume the remainder of the response and hide a later valid command.

The corrected design uses recoverable candidate windows:

- raw `[COMMAND]` openings are considered in source order;
- each candidate starts with fresh JSON lexical state;
- literal opening and closing markers inside that candidate's tracked JSON strings are content;
- a completed candidate records protected string intervals;
- an incomplete candidate produces no span and cannot claim later text;
- discovery resumes at the next opening after the failed candidate;
- marker-like openings are suppressed only when proven to lie inside a completed candidate's protected string interval;
- completed spans remain source ordered and the caller still selects newest-first.

This preserves the existing missing-close distinction: an opening without a usable close does not set `hadAnyCommandSpan`.

## Review artifact

The complete corrected preparation, including the exact prior hunks, corrected helper algorithm, rationale, and regression additions, is persisted in:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_PatchPreparationReceipt.md`

The corrected revision in that artifact supersedes only the earlier helper implementation text. The application source remains the unchanged baseline.

## Required implementation shape

The eventual source patch remains limited to:

1. replacing ordinary raw regex command-span pairing with the recoverable JSON-lexical span helper;
2. replacing only explicit terminal append-command extraction with the shared helper and structural terminal-shape checks;
3. adding private span and scanning helpers.

The helper must preserve:

- JSON string state and escape parity;
- both literal marker forms as payload content inside strings;
- recovery after incomplete earlier candidates;
- source-order span collection;
- newest-first selection;
- malformed and missing-close recovery distinctions;
- non-actionability of malformed spans.

`FindStandaloneAppendCloseOutsideFence` must remain unchanged.

## Explicit terminal-chain coverage

The corrected shared helper is applied to the terminal command only after the unchanged append close is found. Terminal extraction must require:

- optional whitespace followed by the first opening marker;
- exactly one completed recovered span;
- that span begins at the first opening;
- whitespace only after its close.

An incomplete earlier opening cannot make a later command an implicitly accepted terminal command. Multiple recovered spans, trailing prose, or a second command cause terminal extraction to fail. A single valid terminal command containing marker literals, escaped quotes, or escaped backslashes remains covered.

## Independent revalidation checklist

Spock2 should validate the corrected artifact against the unchanged source, including:

1. incomplete earlier opening followed by a later valid standalone command;
2. incomplete earlier candidate with unmatched quote followed by a later valid command;
3. later opening outside an incomplete candidate before any close;
4. valid enclosing payload containing both literal marker forms;
5. multiple valid spans and newest-first selection;
6. missing-close input with no later command, preserving existing recovery distinction;
7. malformed complete span followed by a valid span;
8. explicit terminal region with incomplete earlier opening and later command, rejecting multiple recovered spans;
9. one valid terminal command with marker literals and escape parity;
10. unchanged append-close, fence isolation, invalid append, and no-implicit-chaining behavior.

## Attachment manifest for revalidation handoff

Attach all of the following:

- `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_PatchPreparationReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_CorrectedPatchReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_InvestigationReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_IndependentReviewReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_CorrectionProposalReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_CorrectionProposalReviewReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_PatchPreparationValidationReceipt.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-029_Completion.md`

## Disposition

Corrected patch receipt persisted for independent revalidation. No application source, tests, builds, jobs, patch application, dispatch, or unrelated work occurred.
Corrected patch receipt append was issued for:

`Q-030_CorrectedPatchReceipt.md`

It records the recoverable command-span correction, preserved behavior, terminal-chain constraints, regression checklist, and full revalidation attachment manifest.

Awaiting persistence confirmation before routing it to Spock2.
# Q-030 Conservative-Lexical Revalidation Revision

## Blocker resolution

The prior revalidation checklist incorrectly expected a later command to be selected after an earlier candidate left an unmatched quote open. That expectation is removed.

The retained conservative rule is:

> Once a candidate has entered an unmatched JSON string, subsequent marker-like text remains inside that candidate's tracked string. It is not a recoverable command opening or closing delimiter.

This preserves valid JSON-string protection and ensures marker-like text cannot become actionable merely because preceding malformed input is incomplete.

The patch remains non-applied. `Dashboard/Engines/AgentResponseProtocolHandler.cs` remains unchanged.

## Corrected command-span semantics

The recoverable scanner now has these explicit semantics:

1. **Incomplete opening, no active quote, later valid opening**
   - The earlier candidate is incomplete.
   - A later `[COMMAND]` encountered while outside the earlier candidate's string is a recovery boundary.
   - The earlier window is discarded.
   - The later valid command is scanned and may be emitted.

2. **Incomplete candidate, string closed, later valid opening**
   - The earlier candidate's quoted string has returned to outside-string state.
   - If no usable close has occurred, a later opening outside that state abandons the earlier window.
   - The later valid command may be emitted.

3. **Incomplete candidate, unmatched quote, later marker inside still-open string**
   - The later marker remains payload text in the incomplete candidate.
   - It is not treated as a recovery opening.
   - No later span is emitted from that marker.
   - The input remains non-actionable under the existing incomplete/missing-close recovery distinction.

4. **Malformed complete span followed by a valid span**
   - The malformed span is complete at the lexical boundary and is collected in source order.
   - Existing deserialization and actionable-payload validation may reject it.
   - The later valid span remains collected and can be selected.

5. **Valid completed payload markers**
   - Both `[COMMAND]` and `[/COMMAND]` inside a completed candidate's JSON string are content.
   - Completed protected string intervals suppress those marker-like texts from span discovery.

6. **Newest-first completed spans**
   - All completed spans are retained in source order.
   - The existing caller iterates from the last span to the first.
   - The newest recognized completed command remains selected.

## Corrected helper requirement

The recoverable helper must not resume at a marker encountered while `inJsonString` is true. Its recovery boundary rule applies only when:

- the current candidate has no usable close;
- the scanner is outside a tracked JSON string;
- a later literal `[COMMAND]` begins.

An unmatched quote therefore intentionally prevents recovery through subsequent marker-like text until end-of-input. This is conservative lexical behavior, not an implicit command recovery feature.

The helper still records protected string intervals only for completed candidates. An incomplete candidate does not protect later text after its failure, except that marker-like text encountered while its active string remains open is consumed as that candidate's content and never becomes a new opening.

## Corrected regression plan

### Standalone structured commands

1. Ordinary valid standalone structured command is recognized.
2. Valid completed payload contains literal `[COMMAND]`; it remains content.
3. Valid completed payload contains literal `[/COMMAND]`; it remains content.
4. Valid completed payload contains both markers repeatedly across multiple string properties; the outer span remains intact.
5. Escaped quotes and escaped backslashes preserve lexical state and marker handling.
6. Incomplete opening with no active quote followed by a later valid command selects the later command.
7. Incomplete candidate with a closed string followed by a later valid command selects the later command.
8. Incomplete candidate with an unmatched quote followed by a marker inside the still-open string does not recover or execute that marker.
9. Missing-close input with no later valid command retains the existing missing-close recovery distinction.
10. Malformed complete span followed by a valid span retains both source order and later valid-command recovery.
11. Multiple completed spans are collected source-order and newest recognized span wins.
12. Unrecognized or non-actionable completed spans retain existing fallback behavior.

### Explicit terminal append-chain commands

13. A valid append with no terminal command remains unchanged.
14. A valid append followed by one valid terminal command remains accepted.
15. Terminal payload markers, escaped quotes, and escaped backslashes use the shared lexical rules.
16. An incomplete terminal opening with no active quote followed by another command does not bypass the first-opening structural requirement.
17. An incomplete terminal candidate with an unmatched quote keeps later marker-like text inside the candidate and is not accepted as an implicit terminal command.
18. A malformed complete terminal span followed by another command fails the exactly-one-terminal-span shape.
19. Trailing prose or a second completed command rejects terminal extraction.
20. Text before the append close is never considered the terminal command.
21. Append-close detection, fence isolation, invalid append rejection, and empty-content behavior remain unchanged.
22. No implicit chaining or ordinary follow-up behavior is introduced.

## Acceptance clarification

Independent revalidation must assert the following distinction rather than a blanket “later command always recovers” rule:

- Recovery is allowed after an incomplete candidate only when the later opening is encountered outside the incomplete candidate's active string state.
- Recovery is forbidden when the later marker is inside an unmatched active string.
- Completed payload string intervals protect marker-like text regardless of whether the embedded marker resembles an opening or closing delimiter.

## Disposition

This revision resolves the revalidation blocker by aligning the regression plan with conservative lexical behavior. It supersedes the prior unmatched-quote/later-command expectation in this receipt and in the corresponding preparation artifact. The patch remains non-applied and is ready for Spock2 revalidation after persistence confirmation.

The conservative-lexical revision was appended to:

`Q-030_CorrectedPatchReceipt.md`

It removes the prior unmatched-quote recovery expectation and distinguishes all required standalone and explicit-chain cases.

Awaiting persistence confirmation before updating the preparation artifact and routing the revision to Spock2.
# Q-030 Final Patch Package — Conservative Recoverable Lexical Scanner

## Final review target

This section supersedes earlier helper and regression text in this receipt. It is the exact non-applied patch design for Spock2 validation.

The unchanged source remains:

`Dashboard/Engines/AgentResponseProtocolHandler.cs`

Only these source regions are proposed for later replacement:

1. ordinary structured-command span extraction;
2. terminal explicit-append command extraction;
3. private command-span helper members.

`FindStandaloneAppendCloseOutsideFence` is not changed.

## Exact ordinary-call-site replacement

Replace the existing raw opening/closing regex loop with:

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

`hadAnyCommandSpan` remains true only for completed lexical spans, preserving the existing missing-close distinction.

## Exact terminal-call-site replacement

Inside the existing `if (closeBoundary != null)` branch, replace the raw terminal regex extraction with:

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

## Exact private helper replacement

Add these private members before `FindStandaloneAppendCloseOutsideFence`:

```csharp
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

        if (IsInsideProtectedString(opening, protectedStrings))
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
```

## Exact lexical and recovery contract

- Both literal marker forms are ignored as boundaries while `inJsonString` is true.
- A backslash consumes exactly the next character while in a string.
- Escaped quotes do not close a string.
- Escaped backslashes preserve parity, so a quote after an even backslash run can close the string.
- A later opening is a recovery boundary only outside the active string.
- An unmatched quote causes subsequent marker-like text to remain inside the incomplete candidate; no recovery span is emitted from it.
- A completed span records its closed string intervals and is retained in source order.
- Reverse iteration at the existing call site preserves newest-first selection.
- A missing close produces no span and does not set `hadAnyCommandSpan`.
- Existing deserialization, actionable-payload validation, malformed recovery, sender, correlation, attachment, and metadata behavior is unchanged.

## Final regression plan

### Standalone structured commands

1. Ordinary valid command parses.
2. Completed payload containing literal `[COMMAND]` remains intact.
3. Completed payload containing literal `[/COMMAND]` remains intact.
4. Completed payload containing both markers across multiple properties remains intact.
5. Escaped quotes and escaped backslashes preserve string state.
6. Incomplete opening with no active quote followed by a valid command recovers the later command.
7. Incomplete candidate whose string closes, followed by a valid command, recovers the later command.
8. Unmatched quote followed by a marker inside the still-open string remains non-actionable; the marker is not recovered.
9. Missing close with no later valid command preserves the existing recovery distinction.
10. Malformed complete span followed by a valid span leaves the valid span selectable.
11. Multiple completed spans remain source ordered and newest recognized span wins.
12. Unrecognized or non-actionable completed spans retain existing fallback behavior.

### Explicit terminal append commands

13. Valid append without a terminal command remains unchanged.
14. Valid append with one valid terminal command remains explicitly chained.
15. Terminal payload marker literals and escape sequences use shared lexical handling.
16. Incomplete terminal opening outside string followed by another opening fails the first-opening/exactly-one structural check.
17. Unmatched quote followed by a terminal marker inside the active string remains non-actionable and is not implicitly chained.
18. Malformed complete terminal span followed by another command fails the exactly-one-span check.
19. Trailing prose or a second completed command rejects terminal extraction.
20. Text before the append close is never treated as the terminal command.
21. Append-close detection, fence isolation, invalid path rejection, and empty-content rejection remain unchanged.
22. No implicit chaining or unrelated follow-up behavior is introduced.

## Final package status

- Non-applied patch only.
- Source baseline unchanged.
- No tests, builds, jobs, runtime execution, dispatch, or unrelated work performed.
- `FindStandaloneAppendCloseOutsideFence` unchanged.
- Historical superseded text remains retained for audit, but this final section is the sole implementation and regression target for Spock2 validation.
- Next step: independent Spock2 validation.

The finalized non-applied patch and conservative regression plan were appended to:

`Q-030_CorrectedPatchReceipt.md`

The final section is the sole review target and contains:

- Exact C# replacement hunks and recoverable lexical helper.
- Recovery only outside active string state.
- Non-actionability after an unmatched quote.
- Literal marker protection in active and completed strings.
- Escape parity handling.
- Missing-close and malformed recovery preservation.
- Source-order/newest-first selection.
- Explicit terminal-chain structural checks.
- Unchanged append-close behavior.
- No implicit chaining.
- Corrected standalone and chained regression expectations.

Application source remains unchanged; no patch, tests, builds, jobs, or unrelated work were performed. Awaiting persistence confirmation before Spock2 validation.
