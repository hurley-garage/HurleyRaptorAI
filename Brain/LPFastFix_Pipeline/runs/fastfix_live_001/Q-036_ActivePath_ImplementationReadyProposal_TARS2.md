# Q-036 Active-Path Implementation-Ready Proposal — TARS2

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Active path:** `AgentViewModel.SendMessageAsync` → `ParseEmbeddedCommand` → `_backchannelQueue.Enqueue`
- **Inactive path:** `ProcessResponseAsync` is commented out in `AgentViewModel.SendMessageAsync`
- **Production source mutation:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

This revision replaces the hypothetical downstream-nudge assumption with the supplied active call path.

## Established active-path causes

### Cause A — fallback command is created upstream

The active code is:

```csharp
var embeddedCmd =
    AgentResponseProtocolHandler.ParseEmbeddedCommand(
        responseText,
        AgentName,
        isBootAckTurn);

if (embeddedCmd != null)
{
    _backchannelQueue.Enqueue(embeddedCmd);
}
```

`ParseEmbeddedCommand` currently delegates to `TryParseCommandBlock`. When no command is parsed, `TryParseCommandBlock` constructs a fallback `chat_request` rather than returning null. Therefore ordinary reports and acknowledgments become queue entries even though `AgentBackchannelCommandHandler.HandleChatRequestCommandAsync` later stays silent.

The downstream silence does not solve the defect: the unwanted fallback command has already been enqueued and may be logged/railed.

### Cause B — long unmarked recovery is evaluated without active-path intent

The existing fallback creates a marker-recovery payload for unmarked responses longer than 500 characters unless the third argument is true. The active caller passes `isBootAckTurn` as that third argument, so boot acknowledgments are suppressed, but ordinary reports and normal acknowledgments are not structurally distinguished from action-expected responses.

### Cause C — `BuildEmptyPayloadNudge` is not active

The supplied Dashboard source contains `BuildEmptyPayloadNudge`, but no active caller was supplied or identified. The active response path does not call it. The Q-036 correction must therefore not invent or modify a nonexistent nudge call site.

`BuildEmptyPayloadNudge` remains unused and unchanged. Empty-command correction occurs upstream by preventing ordinary fallback creation. Explicit invalid command reporting remains in the parser’s explicit-marker path.

### Cause D — monitoring rail is intentionally non-blocking

`NonEmptyPayloadRail` is registered at `BeforeCommand` and returns `LogOnly` behavior through `AgentBackchannelCommandHandler`:

```csharp
if (!result.Passed)
{
    await LogAsync("RAIL_LOG_ONLY", $"[{rail.Name}] {result.Reason}");
}
```

This monitoring behavior must remain unchanged. Q-036 must not convert it into a blocker, pause, rejection, or warning-suppression mechanism.

## Active-path decision contract

Add an explicit parser decision context. Do not infer intent from response length or keywords.

```csharp
internal enum EmbeddedResponseContext
{
    ActionExpected,
    OrdinaryConversation,
    NormalAcknowledgment,
    BootAcknowledgment
}
```

### `AgentViewModel.SendMessageAsync`

Extend the method with an optional response context whose default is ordinary conversation:

```csharp
public async Task SendMessageAsync(
    string text,
    bool waitForFollowUp = false,
    EmbeddedResponseContext responseContext =
        EmbeddedResponseContext.OrdinaryConversation)
```

At the active parse call, derive boot context from the existing structural prompt marker and pass it explicitly:

```csharp
var responseContext =
    text.StartsWith(
        AgentBackchannelCommandHandler.BootIdentityPromptMarker,
        StringComparison.Ordinal)
        ? EmbeddedResponseContext.BootAcknowledgment
        : responseContext;

var embeddedCmd =
    AgentResponseProtocolHandler.ParseEmbeddedCommand(
        responseText,
        AgentName,
        responseContext);
```

The existing boot structural check remains the authority for boot acknowledgment. It is not a content heuristic.

Callers that intentionally expect a protocol command or intentionally want the legacy long-unmarked recovery behavior must pass `ActionExpected` explicitly. Ordinary user/report turns and normal acknowledgments use the default `OrdinaryConversation` or explicitly pass `NormalAcknowledgment`.

No caller may treat parser membership or a non-null fallback as authorization.

## Exact marker classification

Define one parser-side classification helper using the existing marker forms:

```csharp
private enum MarkerKind
{
    None,
    Command,
    Append,
    RequestFile,
    Pass,
    Board
}

private static MarkerKind ClassifyMarker(string rawText)
{
    if (Regex.IsMatch(rawText, @"\[COMMAND\]", RegexOptions.IgnoreCase))
        return MarkerKind.Command;

    if (Regex.IsMatch(rawText, @"\[APPEND_TO\]:", RegexOptions.IgnoreCase))
        return MarkerKind.Append;

    if (Regex.IsMatch(rawText, @"\[REQUEST_FILE\]:", RegexOptions.IgnoreCase))
        return MarkerKind.RequestFile;

    if (Regex.IsMatch(rawText, @"\[PASS:\s*[A-Za-z0-9_-]+\]", RegexOptions.IgnoreCase))
        return MarkerKind.Pass;

    if (Regex.IsMatch(rawText, @"\[BOARD\]", RegexOptions.IgnoreCase))
        return MarkerKind.Board;

    return MarkerKind.None;
}
```

Classification rules:

- `[COMMAND]` is an explicit command marker, including an unmatched/malformed opening marker.
- `[APPEND_TO]:` is an explicit append marker; existing append validation/reporting remains unchanged.
- `[REQUEST_FILE]:` is explicit load-artifact metadata; existing path failure reporting remains unchanged.
- `[PASS:<agent>]` is an explicit routing marker; existing pass conversion remains unchanged.
- `[BOARD]` is an attachment-bearing marker, not a command marker. Existing `[BOARD]` attachment extraction and delivery behavior remains unchanged.
- A valid existing attachment discovered from `[BOARD]`, `[COMMAND]`, or `[PASS:]` makes an otherwise empty `chat_request` actionable.
- A marker with no valid attachment does not create an ordinary fallback command.
- A malformed explicit `[COMMAND]` remains an explicit invalid-command case, not ordinary conversation.
- An unmarked response with no valid attachment is ordinary conversation or acknowledgment according to the supplied context.

## Exact `ParseEmbeddedCommand` contract

Replace the current boolean-only signature with:

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    EmbeddedResponseContext context,
    bool mergeDiscoveredAttachments = true)
```

Compatibility wrappers may map existing internal callers to `OrdinaryConversation`; they must not silently map ordinary active responses to `ActionExpected`.

At the start of `TryParseCommandBlock`:

```csharp
var markerKind = ClassifyMarker(rawText);
var hasExplicitCommandMarker =
    markerKind is MarkerKind.Command
        or MarkerKind.Append
        or MarkerKind.RequestFile
        or MarkerKind.Pass;

var discoveredAttachments = ParseFileAttachments(rawText);
var hasValidDiscoveredAttachment =
    discoveredAttachments.Count > 0;
```

`[BOARD]` is intentionally excluded from `hasExplicitCommandMarker` but included in attachment discovery.

## Exact parser ordering

### 1. Preserve append handling first

Keep the existing append branch before command-span parsing:

- valid append path/content returns `append_file`;
- invalid append path/content returns the existing invalid-append report;
- explicit terminal follow-up extraction remains unchanged;
- Revision 2 attachment merge ownership remains applied if append responses carry attachments.

### 2. Candidate scan is null-safe and non-mutating

Use the Revision 2 response-wide discovery and actionability predicate:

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

Deserialize before calling the predicate. Do not mutate or merge into a null candidate.

### 3. Explicit command fallback validation

After newest-first span scanning:

```csharp
var hasUnrecognizedCommandBlock =
    hadAnyCommandSpan && !foundRecognizedCommandBlock;
```

Use the same predicate for the final deserialized object:

```csharp
if (hasUnrecognizedCommandBlock &&
    !IsActionableCandidate(cmd, discoveredAttachments))
{
    cmd = null;
}
```

If `markerKind == MarkerKind.Command` but no balanced command span exists, treat it as malformed explicit command input and produce the existing explicit-command rejection/reporting result. Do not classify it as ordinary conversation and do not create a silent fallback.

### 4. No-marker/no-attachment decision

Before constructing the old fallback `chat_request`:

```csharp
var hasNoProtocolMarker =
    markerKind == MarkerKind.None;

var isOrdinaryUnmarkedResponse =
    hasNoProtocolMarker &&
    !hasValidDiscoveredAttachment &&
    context is EmbeddedResponseContext.OrdinaryConversation
        or EmbeddedResponseContext.NormalAcknowledgment
        or EmbeddedResponseContext.BootAcknowledgment;

if (isOrdinaryUnmarkedResponse)
{
    return null;
}
```

This is the central correction. `AgentViewModel` will therefore not enqueue a fallback command, and no follow-up or parser recovery warning occurs.

### 5. Preserve intentional recovery only by explicit context

For an unmarked response with no valid attachment:

```csharp
var mayUseIntentionalRecovery =
    context == EmbeddedResponseContext.ActionExpected &&
    !suppressMarkerRecoveryNudge;
```

Only when `mayUseIntentionalRecovery` and the existing length threshold are true may the existing long-unmarked recovery payload be returned.

The recovery branch remains available for callers that explicitly use `ActionExpected`. It is not emitted for ordinary reports, normal acknowledgments, or boot acknowledgments.

### 6. Valid attachment-only behavior

If `hasValidDiscoveredAttachment` is true and the selected command is a non-null `chat_request`, retain it as actionable even when there is no message/prompt payload.

A `[BOARD]` response with a valid existing file follows this path and remains actionable. A `[BOARD]` response without a valid existing file does not produce a fallback command; its existing no-file behavior remains unchanged.

### 7. Explicit invalid behavior

An explicit marker must not be suppressed by conversation context:

- balanced `[COMMAND]` with empty payload and no valid attachment: existing explicit rejection/reporting;
- malformed/unbalanced `[COMMAND]`: explicit malformed-command rejection/reporting;
- invalid `[APPEND_TO]`: existing append rejection/reporting;
- `[REQUEST_FILE]` with missing paths: existing `load_artifact` failure reporting;
- invalid `[PASS:]`: existing pass/routing validation behavior.

These cases are never converted into ordinary-conversation silence merely because the caller context is `OrdinaryConversation`.

## Revision 2 shared merge/no-bypass requirements

Retain Revision 2 exactly:

- response-wide discovery before candidate scanning;
- local line-attachment collection;
- `REQUEST_FILE` metadata exclusion;
- one handler-level merge after line scanning and metadata processing;
- one outer merge for malformed/embedded `BackchannelCommand.Parse`;
- shared `MergeAttachmentsDistinct`;
- case-insensitive `FilePath` comparison;
- no direct attachment-source `Add` or `AddRange` outside the helper;
- valid JSON object and array paths use the same merge boundary;
- no change to attachment delivery in `AgentBackchannelCommandHandler`.

## Why `BuildEmptyPayloadNudge` remains unused

The active `AgentViewModel` path does not call `ProcessResponseAsync`, and no active Dashboard caller of `BuildEmptyPayloadNudge` is present in the supplied source.

Therefore:

- do not add a new caller;
- do not route ordinary acknowledgments into it;
- do not modify its text or semantics;
- leave it available as an unused helper for explicit future use;
- prevent the upstream fallback command that previously made normal replies appear command-like.

Explicit invalid command reporting is handled by the parser’s existing explicit-marker result and downstream command handling, not by activating this unused helper.

## Why `NonEmptyPayloadRail` remains unchanged

- It remains `BeforeCommand`.
- It remains `LogOnly`.
- Its observations remain visible through `RAIL_LOG_ONLY`.
- It does not block, pause, reject, suppress, or authorize commands.
- Empty-payload rail observations for explicit or internally generated commands remain monitoring evidence.
- Q-036 changes parser queue creation; it does not alter rail evaluation.

## Complete regression matrix

### Ordinary, acknowledgment, and boot paths

| ID | Input/context | Expected result |
|---|---|---|
| O1 | Short ordinary report, `OrdinaryConversation` | `ParseEmbeddedCommand` returns null; no queue entry/follow-up/warning |
| O2 | Long ordinary report, `OrdinaryConversation` | Null; no false recovery or empty-payload warning |
| O3 | Short normal acknowledgment, `NormalAcknowledgment` | Null; no queue entry/follow-up/warning |
| O4 | Long normal acknowledgment, `NormalAcknowledgment` | Null; no recovery or empty-payload warning |
| O5 | Boot identity acknowledgment using exact boot prompt marker | Null; no queue entry/follow-up/recovery warning |
| O6 | Long unmarked response, `ActionExpected` | Existing intentional recovery behavior retained |
| O7 | Same O6 with recovery suppression | Null; no recovery warning |
| O8 | Ordinary prose containing marker-like words but no actual marker | Null; no keyword heuristic |

### Explicit protocol behavior

| ID | Input | Expected result |
|---|---|---|
| X1 | Valid `[COMMAND]` with message payload | Queued and actionable |
| X2 | Valid `[COMMAND]` with prompt/paths/payload attachments | Existing payload actionability preserved |
| X3 | Valid non-chat command with valid payload | Existing command validation preserved |
| X4 | Balanced empty `[COMMAND]` with no attachment | Explicit rejection/reporting; not silently discarded |
| X5 | Unbalanced/malformed `[COMMAND]` | Explicit malformed-command rejection/reporting |
| X6 | Invalid `[APPEND_TO]` | Existing append rejection/reporting |
| X7 | Valid append with explicit terminal command | Q-029 explicit follow-up preserved |
| X8 | `[REQUEST_FILE]` with valid/missing path | Existing load-artifact success/failure reporting |
| X9 | Valid `[PASS:<agent>]` | Existing pass routing behavior preserved |

### Attachment and BOARD behavior

| ID | Input | Expected result |
|---|---|---|
| A1 | Valid parser-discovered attachment-only command | Queued/actionable; final attachment count 1; no warning |
| A2 | Supplied plus discovered same path with case difference | One attachment after shared merge |
| A3 | Distinct supplied/discovered attachments | Two attachments |
| A4 | Malformed/embedded attachment path | One outer merge; no duplicate |
| A5 | Valid JSON object/array attachment path | Shared merge behavior preserved |
| B1 | Valid `[BOARD]` existing-file attachment | Existing BOARD extraction/delivery unchanged; actionable attachment-only result |
| B2 | `[BOARD]` with nonexistent file | No fallback command; existing no-file behavior/logging unchanged |
| B3 | BOARD plus normal message payload | Existing attachment and message behavior preserved |
| B4 | REQUEST_FILE line plus BOARD line | REQUEST_FILE remains metadata; BOARD remains attachment behavior |

### Revision 2, Q-029, Q-030, and rails

| ID | Coverage | Expected result |
|---|---|---|
| R1 | No direct attachment Add/AddRange outside shared helper | Static check passes |
| R2 | Response-wide M1–M7 | Existing response-wide semantics and counts preserved |
| R3 | F1–F9 fallback/ordering/ownership checks | All pass after implementation |
| R4 | Q-029 append/fence/empty-content/missing-path/explicit-chain | Existing accepted behavior preserved |
| R5 | Q-030 literal delimiters/recovery/boundaries/follow-up | Existing accepted behavior preserved |
| R6 | NonEmptyPayloadRail empty payload | `RAIL_LOG_ONLY` observation only; command execution semantics unchanged |
| R7 | NonEmptyPayloadRail optional commands | Existing pass behavior unchanged |
| R8 | `BuildEmptyPayloadNudge` source search | No active caller introduced; helper remains unused |

## Separate evidence boundaries

| Evidence | Status |
|---|---|
| Active caller path established from supplied source | PASS AS OBSERVATION |
| Source-level fallback cause | Established |
| BuildEmptyPayloadNudge active caller | None supplied/identified |
| Rail behavior | Established as BeforeCommand/LogOnly |
| Implementation-ready active-path proposal | Persisted by this artifact |
| Production source mutation | NOT RUN |
| Source persistence after mutation | NOT RUN |
| Static no-bypass check | NOT RUN |
| Build | NOT RUN |
| Runtime warning/queue outcomes | NOT RUN |
| Attachment counts/duplicate removals | NOT RUN |
| Q-029/Q-030 execution | NOT RUN |
| Human acceptance/completion/reconciliation | NOT RUN |

## Limitations and blockers

- Guarded source mutation, repository-wide static search, build, and runtime execution are unavailable.
- No production caller outside the supplied active path was searched.
- The proposal requires updating the actual `AgentViewModel.SendMessageAsync` call and `ParseEmbeddedCommand`/`TryParseCommandBlock` signatures.
- Existing callers of `SendMessageAsync` that intentionally expect marker recovery must explicitly pass `ActionExpected`; otherwise the safe default is ordinary conversation.
- No behavior is claimed as applied or runtime-proven.

## Self-check

- Active path used instead of hypothetical `ProcessResponseAsync`: **PASS**
- Ordinary fallback command eliminated by explicit null decision: **PASS AS PROPOSAL**
- Normal acknowledgments protected: **PASS AS PROPOSAL**
- Boot acknowledgment protected structurally: **PASS AS PROPOSAL**
- Legitimate attachment-only actionability preserved: **PASS AS PROPOSAL**
- `[BOARD]` behavior preserved: **PASS AS PROPOSAL**
- Explicit valid/invalid command handling preserved: **PASS AS PROPOSAL**
- `BuildEmptyPayloadNudge` remains unused: **PASS**
- `NonEmptyPayloadRail` remains monitoring-only: **PASS**
- Revision 2 merge/no-bypass behavior retained: **PASS AS PROPOSAL**
- Production mutation/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_TARS2.md`

## Follow-up

`Scotty2` should obtain independent review of this active-path proposal, then arrange guarded implementation and run the complete matrix. Preserve **NOT PROVEN** until source persistence, static checks, build results, runtime queue/warning results, attachment counts, Q-029/Q-030 boundaries, and rail monitoring evidence are separately confirmed.
