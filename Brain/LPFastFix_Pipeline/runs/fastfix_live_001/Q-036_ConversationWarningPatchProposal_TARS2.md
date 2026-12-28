# Q-036 Conversation-Warning Patch Proposal — TARS2

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Extended objective:** Preserve attachment-only correction while eliminating false recovery warnings after ordinary conversational reports and bogus empty-payload warnings after normal acknowledgments.
- **Production source modified:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

This is an implementation-ready, diff-level proposal based on the supplied source and accepted Revision 2 proposal evidence. It is not a production patch.

## Exact source-level causes

### Cause 1 — ordinary prose is converted into a command candidate

`TryParseCommandBlock` currently creates a fallback `chat_request` whenever command parsing returns null. `ParseEmbeddedCommand` therefore returns a command-shaped result for ordinary prose, and `ProcessResponseAsync` treats any non-null result as a reason to send the next turn.

For long unmarked prose, the fallback also creates the marker-recovery message whenever:

```text
!suppressMarkerRecoveryNudge
&& no recognized marker
&& trimmed response length > 500
```

That condition is intentionally useful when an action was expected, but it has no source-level distinction between an ordinary report and an attempted artifact/command response. Ordinary reports can therefore receive a false recovery warning.

### Cause 2 — normal acknowledgments can enter empty-command handling

A normal acknowledgment may contain no command marker and no actionable payload. The current parser has no explicit “ordinary acknowledgment/conversation” outcome distinct from “invalid command.” Downstream handling can consequently treat the fallback or empty `chat_request` as an empty-payload command and call `BuildEmptyPayloadNudge`.

`BuildEmptyPayloadNudge` itself always constructs an empty-payload warning. The required correction is not to weaken invalid-command detection, but to restrict this nudge to an explicit command context.

### Cause 3 — attachment actionability is separate from conversation handling

A legitimate attachment-only response must remain actionable even without a message/prompt payload. This must be decided only when:

- a non-null recognized candidate exists; and
- a valid parser-discovered attachment exists.

A response with no marker and no valid attachment must not become actionable merely because it is long or nonempty.

## Intent/context contract

Text alone cannot reliably distinguish an ordinary report from a user intending to recover a missing marker. The precise, non-heuristic correction is to make recovery intent explicit at the parser entry point.

Add an internal context enum:

```csharp
internal enum ResponseHandlingContext
{
    ActionExpected,
    OrdinaryConversation,
    NormalAcknowledgment
}
```

Add an overload while preserving compatibility:

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    bool suppressMarkerRecoveryNudge = false,
    bool mergeDiscoveredAttachments = true,
    ResponseHandlingContext context = ResponseHandlingContext.ActionExpected)
```

Thread `context` and `mergeDiscoveredAttachments` through `TryParseCommandBlock`.

Required context semantics:

- `ActionExpected`: preserve the existing long-unmarked recovery behavior.
- `OrdinaryConversation`: do not emit marker-recovery or empty-payload warnings for unmarked prose.
- `NormalAcknowledgment`: do not emit marker-recovery or empty-payload warnings unless an explicit command marker is present.

Existing callers that are processing ordinary reports or normal acknowledgments must pass the corresponding context. Callers that are intentionally recovering a missing action marker must retain `ActionExpected`.

Do not infer these contexts from arbitrary keywords or response length.

## Exact changed methods and ordering

### 1. `ProcessResponseAsync`

Change the entry point to accept the context:

```csharp
public async Task ProcessResponseAsync(
    string response,
    bool waitForFollowUp = false,
    ResponseHandlingContext context =
        ResponseHandlingContext.ActionExpected)
```

Pass `context` into `TryParseCommandBlock`.

The method must send a follow-up only for an actionable parsed command. A null result for ordinary conversation or a normal acknowledgment must not schedule `_sendNextTurn`.

### 2. Marker classification

Add a narrow helper:

```csharp
static bool HasExplicitActionMarker(string rawText) =>
    Regex.IsMatch(
        rawText,
        @"\[APPEND_TO\]:|\[REQUEST_FILE\]:|\[COMMAND\]|\[PASS:",
        RegexOptions.IgnoreCase);
```

This helper only classifies explicit protocol markers. It does not validate a command and does not replace command-boundary parsing.

Also retain a separate command-span test:

```csharp
var commandSpans = FindCommandSpans(rawText);
var hadAnyCommandSpan = commandSpans.Count > 0;
```

### 3. Response-wide attachment discovery

At the start of `TryParseCommandBlock`, after the whitespace guard:

```csharp
var discoveredAttachments = ParseFileAttachments(rawText);
var hasExplicitMarker = HasExplicitActionMarker(rawText);
```

Discovery remains response-wide, as established by Revision 2. It is read-only and does not mutate candidates.

### 4. Null-safe candidate actionability

Use the Revision 2 non-mutating predicate:

```csharp
static bool IsActionableCandidate(
    BackchannelCommand? candidate,
    IReadOnlyCollection<AttachmentItem> responseAttachments)
{
    if (candidate == null ||
        string.IsNullOrWhiteSpace(candidate.Command))
    {
        return false;
    }

    return !candidate.Command.Equals(
               "chat_request",
               StringComparison.OrdinalIgnoreCase)
           || HasActionablePayload(candidate)
           || responseAttachments.Count > 0;
}
```

Candidate deserialization must precede the predicate. No null candidate reaches attachment merging.

### 5. Final `hasUnrecognizedCommandBlock` validation

Use the same predicate:

```csharp
cmd = JsonSerializer.Deserialize<BackchannelCommand>(
    blockContent,
    JsonOptions);

if (hasUnrecognizedCommandBlock &&
    !IsActionableCandidate(cmd, discoveredAttachments))
{
    cmd = null;
}
```

This preserves the distinction:

- explicit empty command with no valid payload/attachment: invalid and rejected;
- explicit attachment-only command: actionable;
- ordinary unmarked prose: not a command;
- normal unmarked acknowledgment: not a command.

### 6. Fallback behavior for ordinary conversation and acknowledgments

When `cmd == null`, do not always construct and return a fallback command.

Use this ordering:

```csharp
if (cmd == null)
{
    if (!hasExplicitMarker &&
        discoveredAttachments.Count == 0 &&
        context != ResponseHandlingContext.ActionExpected)
    {
        return null;
    }

    if (!hasExplicitMarker &&
        discoveredAttachments.Count == 0 &&
        context == ResponseHandlingContext.ActionExpected &&
        suppressMarkerRecoveryNudge)
    {
        return null;
    }

    cmd = new BackchannelCommand
    {
        Command = "chat_request",
        From = senderName
    };

    if (hasUnrecognizedCommandBlock &&
        discoveredAttachments.Count == 0)
    {
        // Existing explicit-command rejection payload only.
    }
    else if (!suppressMarkerRecoveryNudge &&
             context == ResponseHandlingContext.ActionExpected &&
             !hasExplicitMarker &&
             rawText.Trim().Length > 500)
    {
        // Existing intentional long-unmarked recovery nudge.
    }
}
```

Implementation note: the existing long-unmarked recovery branch remains available only in `ActionExpected` context. It is not removed; it is no longer applied to explicitly ordinary reports or normal acknowledgments.

A response-wide valid attachment remains actionable even if the selected command is attachment-only.

### 7. Empty-payload nudge restriction

`BuildEmptyPayloadNudge` must not be called merely because `HasActionablePayload` is false.

The call site must require explicit command context:

```csharp
if (hasExplicitMarker &&
    hadAnyCommandSpan &&
    commandIsExplicitlyInvalidEmpty)
{
    return BuildEmptyPayloadNudge(senderName, correlationId);
}
```

Required negative conditions:

- no marker: never call `BuildEmptyPayloadNudge`;
- ordinary conversation: never call it;
- normal acknowledgment: never call it;
- valid attachment-only response: never call it;
- valid payload-bearing command: never call it;
- invalid explicit empty command: retain the existing rejection/nudge behavior.

The exact existing invalid-command reporting text should be preserved unless the current caller separately authorizes wording changes.

## Revision 2 attachment merge requirements

Retain all Revision 2 merge behavior:

1. `ParseFileAttachments(rawText)` runs before candidate scanning.
2. Candidate actionability uses discovered attachments without mutating candidates.
3. The line scan collects line-derived attachments in a local list.
4. `REQUEST_FILE` remains metadata and is excluded from parser attachment discovery.
5. After line scanning and `REQUEST_FILE` payload construction, handler-owned attachments merge once through `BackchannelCommand.MergeAttachmentsDistinct`.
6. No direct attachment-source `Add` or `AddRange` remains outside the shared helper.
7. `BackchannelCommand.Parse` uses the same helper for malformed/embedded, valid object, and valid array paths.
8. The malformed/embedded path passes `mergeDiscoveredAttachments: false` to the handler and owns the single outer merge.
9. The valid JSON paths merge the combined supplied/parser-discovered list once per returned command.
10. Case-insensitive `FilePath` comparison remains `StringComparison.OrdinalIgnoreCase`.

## Required behavior classes and expected outputs

### 1. Ordinary conversational reports

Input: short or long prose, no protocol marker, context `OrdinaryConversation`.

Expected:

- parser returns `null`;
- no follow-up is scheduled;
- no marker-recovery warning;
- no empty-payload warning;
- no attachment;
- no command execution.

Long prose in `ActionExpected` context retains the existing intentional recovery nudge when its existing threshold and suppression conditions are met.

### 2. Normal acknowledgments

Input: short or long acknowledgment, no protocol marker, context `NormalAcknowledgment`.

Expected:

- parser returns `null`;
- no follow-up is scheduled;
- no marker-recovery warning;
- no empty-payload warning;
- no attachment.

An acknowledgment containing an explicit command marker is not treated as ordinary acknowledgment; it enters explicit command validation.

### 3. Legitimate attachment-only messages

Input: recognized command/attachment marker resolving to an existing file, no message/prompt payload.

Expected:

- non-null candidate recognized;
- command remains actionable;
- final attachment count is one per logical path;
- supplied/parser-discovered case variants deduplicate;
- no recovery warning;
- no empty-payload warning;
- delivery behavior remains unchanged.

### 4. Genuinely invalid empty commands

Input: explicit `[COMMAND]` span with empty/null payload, no valid attachment.

Expected:

- candidate rejected or reported through the existing explicit-command rejection path;
- empty-payload reporting remains available;
- no silent execution;
- no ordinary-conversation suppression applies because explicit marker context is present.

Invalid/nonexistent attachment declarations do not bypass this rejection.

## Source-level regression criteria

### Conversation and acknowledgment tests

| ID | Input/context | Expected output |
|---|---|---|
| CW1 | Short plain report, `OrdinaryConversation` | `null`; no warning/follow-up |
| CW2 | Long plain report, `OrdinaryConversation` | `null`; no false recovery/empty warning |
| CW3 | Short acknowledgment, `NormalAcknowledgment` | `null`; no empty-payload nudge |
| CW4 | Long acknowledgment, `NormalAcknowledgment` | `null`; no marker-recovery or empty-payload warning |
| CW5 | Long unmarked content, `ActionExpected` | Existing intentional marker-recovery behavior retained |
| CW6 | Ordinary report containing marker-like words but no actual marker | Same as CW1/CW2; no regex keyword heuristic |
| CW7 | Normal acknowledgment with explicit malformed command marker | Explicit invalid-command reporting, not ordinary-conversation suppression |

### Attachment and command tests

| ID | Expected output |
|---|---|
| AT1 | Valid parser-discovered attachment-only command: actionable, final count 1, no warning |
| AT2 | Supplied plus discovered same path with case difference: final count 1, duplicate removal 1 |
| AT3 | Distinct supplied/discovered paths: final count 2 |
| AT4 | Malformed/embedded path: one outer merge, no duplicate |
| AT5 | Valid JSON object/array path: one distinct merge per returned command |
| EM1 | Explicit empty command with no attachment: rejected/reported |
| EM2 | Invalid/nonexistent attachment declaration: rejected/reported |
| EM3 | No marker and no attachment: never calls empty-payload nudge |
| EM4 | Attachment-only command: never calls empty-payload nudge |

### Revision 2 and boundary tests

Retain and execute:

- C/A/E/I/N/B/D;
- M1–M7;
- F1–F9;
- Q-029 append, fence, empty-content, missing-path, and explicit-chain cases;
- Q-030 literal-delimiter, recovery, boundary, and explicit-follow-up cases.

Add static source checks:

- no direct attachment-source `Add`/`AddRange` outside `MergeAttachmentsDistinct`;
- no `BuildEmptyPayloadNudge` call lacking explicit marker/span validation;
- no fallback command returned for context-gated ordinary prose/acknowledgments;
- `mergeDiscoveredAttachments` ownership remains single across malformed/embedded paths.

## Separate evidence boundaries

| Evidence | Status |
|---|---|
| Source-level causes | Established from supplied source |
| Implementation-ready diff proposal | Persisted by this artifact |
| Production source mutation | NOT RUN |
| Source persistence after mutation | NOT RUN |
| Static no-bypass check | NOT RUN |
| Build output | NOT RUN |
| Runtime warning outcomes | NOT RUN |
| Attachment counts/duplicate removals | NOT RUN |
| Q-029/Q-030 runtime regressions | NOT RUN |
| Independent review of this extension | NOT RUN |
| Human acceptance | NOT RUN |
| Completion/reconciliation | NOT RUN |

## Limitations and blockers

- The current channel has no guarded source-mutation, static-search, compiler, or runtime-harness capability.
- The supplied source does not include the downstream caller that invokes `BuildEmptyPayloadNudge`; its call site must be located and constrained by the explicit-marker rule during implementation.
- Context propagation to ordinary-report and acknowledgment callers must be implemented at their actual call sites.
- No runtime claim is made.

## Self-check

- Q-036 only: **PASS**
- Four required behavior classes distinguished: **PASS AS PROPOSAL**
- Existing intentional marker recovery preserved: **PASS AS PROPOSAL**
- Ordinary-report false recovery suppression specified: **PASS AS PROPOSAL**
- Normal-ack empty-payload suppression specified: **PASS AS PROPOSAL**
- Invalid explicit empty-command rejection preserved: **PASS AS PROPOSAL**
- Legitimate attachment-only behavior preserved: **PASS AS PROPOSAL**
- Revision 2 merge/no-bypass behavior retained: **PASS AS PROPOSAL**
- Production mutation/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ConversationWarningPatchProposal_TARS2.md`

## Follow-up

`Scotty2` should obtain independent review of this extended proposal, then arrange guarded implementation with explicit context propagation and explicit-marker validation at the `BuildEmptyPayloadNudge` call site. Preserve **NOT PROVEN** until source persistence, static checks, build, runtime warning results, attachment counts, and Q-029/Q-030 regression evidence are separately confirmed.
