# Q-036 Active-Path Implementation-Ready Proposal — TARS2 Revision 3

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Active response path:** `AgentViewModel.SendMessageAsync` → `ParseEmbeddedCommand` → `_backchannelQueue.Enqueue`
- **Active backchannel path:** `AgentViewModel.SendBackchannelMessageAsync` → `BackchannelCommand.Parse` → `_backchannelQueue.Enqueue`
- **Inactive response path:** `ProcessResponseAsync` remains commented out at the active `AgentViewModel` response call site.
- **Production source mutation:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

This revision resolves Spock2’s FAIL findings with explicit context ownership, caller propagation, parser-aware marker classification, malformed-marker result contracts, `[BOARD]` behavior, and Revision 2 merge ownership.

## Source-level correction

The defect is upstream fallback creation:

```csharp
ParseEmbeddedCommand(...)
```

currently returns a fallback `chat_request` for ordinary unmarked responses. `AgentViewModel.SendMessageAsync` enqueues every non-null result, so downstream silence in `HandleChatRequestCommandAsync` does not prevent an unwanted queue entry or rail observation.

The correction is:

- ordinary unmarked responses with no valid parser attachment return `null`;
- normal acknowledgments with no valid parser attachment return `null`;
- boot acknowledgments return `null`;
- explicit protocol attempts return either a valid command, an attachment-only command, or an explicit diagnostic/result command;
- internal protocol turns carry an explicit context and never silently inherit ordinary-conversation semantics.

## Context ownership and propagation

### Context type

Add a shared internal enum in the protocol layer:

```csharp
internal enum EmbeddedResponseContext
{
    OrdinaryConversation,
    NormalAcknowledgment,
    BootAcknowledgment,
    ActionExpected,
    ExplicitBackchannel
}
```

The owner of response context is the caller that initiates the outbound turn. Parser methods consume, but do not infer, the context.

### `AgentViewModel.SendMessageAsync`

Change the signature:

```csharp
public async Task SendMessageAsync(
    string text,
    bool waitForFollowUp = false,
    EmbeddedResponseContext responseContext =
        EmbeddedResponseContext.OrdinaryConversation)
```

The default is safe only for direct user/report turns. Internal protocol callers must pass a context explicitly.

At response parsing:

```csharp
var effectiveContext =
    text.StartsWith(
        AgentBackchannelCommandHandler.BootIdentityPromptMarker,
        StringComparison.Ordinal)
        ? EmbeddedResponseContext.BootAcknowledgment
        : responseContext;

var embeddedCmd =
    AgentResponseProtocolHandler.ParseEmbeddedCommand(
        responseText,
        AgentName,
        effectiveContext);

if (embeddedCmd != null)
{
    _backchannelQueue.Enqueue(embeddedCmd);
}
```

The structural boot-marker check remains a defensive override. The boot caller also passes `BootAcknowledgment` explicitly.

### `_sendMessage` callback

Change the handler callback type from:

```csharp
Func<string, bool, Task>
```

to:

```csharp
Func<string, bool, EmbeddedResponseContext, Task>
```

Construct it as:

```csharp
sendMessage: (text, wait, context) =>
    System.Windows.Application.Current.Dispatcher
        .InvokeAsync(() => SendMessageAsync(text, wait, context))
        .Task
        .Unwrap()
```

No internal protocol turn uses an omitted context.

### Complete internal caller inventory

| Caller | Current operation | Required context |
|---|---|---|
| Direct user/report `SendMessageAsync` call | User-facing response | `OrdinaryConversation` unless caller explicitly expects a command |
| `AgentViewModel` boot response | Parse reply to boot prompt | `BootAcknowledgment` |
| `HandleAppendFileCommandAsync` continuation nudge | Requests next protocol action | `ActionExpected` |
| `ReportRouteRejectionAsync` feedback | Reports routing failure and requests correction | `ActionExpected` |
| `HandleChatRequestCommandAsync` message send | Relays explicit command message/attachment | `ActionExpected` |
| `HandleChatRequestCommandAsync` failed `paths` feedback | Requests correction of missing file | `ActionExpected` |
| `HandleReplaceFileCommandAsync` success acknowledgment | Tells agent to continue under authorization | `ActionExpected` |
| `ReportReplaceFailureAsync` failure acknowledgment | Reports failure/no retry | `ActionExpected` |
| `ReportQueueTransitionResultAsync` acknowledgment | Reports transition result/no new authorization | `ActionExpected` |
| `HandleLoadArtifactCommandAsync` success/failure feedback | Reports attachment/failure result | `ActionExpected` |
| `HandleLoadCurrentArtifactCommandAsync` continuation | Requests next turn after attachment | `ActionExpected` |
| `HandleDoJobCommandAsync` job prompt | Sends requested job prompt | `ActionExpected` |
| `HandleDoJobCommandAsync` return path | Executes command directly; any generated prompt uses `ActionExpected` | `ActionExpected` |
| `HandleBootIdentityCommandAsync` | Sends identity prompt | `BootAcknowledgment` |
| `SendBackchannelMessageAsync` | Parses explicit inbound protocol | `ExplicitBackchannel` |
| `BackchannelCommand.Parse` malformed/embedded path | Parses explicit protocol text | Receives explicit `ExplicitBackchannel` context |
| `BackchannelCommand.Parse` valid JSON object/array | Parses already-structured protocol | `ExplicitBackchannel`; no ordinary fallback semantics |
| `ProcessResponseAsync` | Inactive at current AgentViewModel call site | Retain explicit context parameter; no active behavior claim |
| `_protocolHandler` callback | Inactive at current response call site | If reactivated, caller must provide context explicitly; do not default internal turns to ordinary |

The `AgentBackchannelCommandHandler` constructor and every `_sendMessage(...)` call must be updated to pass the third context argument explicitly.

### Exact internal calls

Examples:

```csharp
await _sendMessage(nudge, false, EmbeddedResponseContext.ActionExpected);
await _sendMessage(failureMessage, false, EmbeddedResponseContext.ActionExpected);
await _sendMessage(identityPrompt, false, EmbeddedResponseContext.BootAcknowledgment);
await _sendMessage(promptText, false, EmbeddedResponseContext.ActionExpected);
await _sendMessage(string.Empty, true, EmbeddedResponseContext.ActionExpected);
```

The normal user-facing `SendMessageAsync("...")` API remains ordinary by default. Internal generated turns do not use that default.

## `BackchannelCommand.Parse` context integration

Change the signature:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments = null,
    EmbeddedResponseContext context =
        EmbeddedResponseContext.ExplicitBackchannel)
```

`SendBackchannelMessageAsync` calls:

```csharp
var commands =
    BackchannelCommand.Parse(
        text,
        attachmentsList,
        EmbeddedResponseContext.ExplicitBackchannel);
```

For malformed/embedded text:

1. discover parser attachments;
2. combine supplied and discovered sources;
3. call `ParseEmbeddedCommand` with `mergeDiscoveredAttachments: false`;
4. if a command/result exists, call `MergeAttachmentsDistinct` once at the outer `BackchannelCommand.Parse` boundary.

For valid JSON object/array paths:

- deserialize each command;
- call `MergeAttachmentsDistinct(cmd, attachList)` once per returned command;
- do not use direct attachment `Add`/`AddRange`.

The context is explicit even though valid JSON is already structured. It prevents any future fallback path from treating backchannel input as ordinary conversation.

## Parser-aware marker classification

Do not use broad raw-text marker regexes.

### Existing parser primitives to reuse

- `FindCommandSpans` and its protected-string handling for balanced `[COMMAND]...[/COMMAND]`;
- `FindStandaloneAppendCloseOutsideFence` and existing append line matching;
- `ParseFileAttachments` for line-start `[BOARD]`, `[COMMAND]`, and `[PASS:]` attachment behavior;
- `REQUEST_FILE` line handling as metadata;
- line-start checks using the same trim/split behavior already used by the parser.

### Classification result

Add an internal result record:

```csharp
internal sealed record ProtocolScan(
    MarkerKind Kind,
    bool HasBalancedCommandSpan,
    bool HasMalformedCommandOpening,
    bool HasAppendMarker,
    bool HasRequestFileMarker,
    bool HasValidPassMarker,
    bool HasMalformedPassMarker,
    bool HasBoardMarker,
    bool HasValidDiscoveredAttachment);
```

`MarkerKind` remains:

```csharp
internal enum MarkerKind
{
    None,
    Command,
    Append,
    RequestFile,
    Pass,
    Board
}
```

### Classification rules

1. **Command**
   - A balanced command span returned by `FindCommandSpans` is an actual command marker.
   - A line-start `[COMMAND]` opening with no balanced close is a malformed command attempt.
   - `[COMMAND]` text inside a protected JSON string is not a marker.
   - Marker-like prose not at the protocol line position is not a marker.
   - Literal marker text inside a command JSON string remains protected under Q-030 behavior.

2. **Append**
   - A line-start `[APPEND_TO]:` is an append attempt.
   - Existing append path/content/fence validation decides valid versus malformed.
   - Inline prose containing `[APPEND_TO]:` is not an append marker.

3. **Request file**
   - A line-start `[REQUEST_FILE]:` is metadata.
   - It is never converted into an `AttachmentItem` by `ParseFileAttachments`.
   - Its payload/path success or failure remains handled by `load_artifact`.

4. **Pass**
   - A line-start `[PASS:<agent>]` with the existing valid target grammar is a pass marker.
   - A line-start `[PASS:]` or malformed target is a malformed pass attempt.
   - Literal `[PASS:...]` inside protected JSON content is not a pass marker.

5. **BOARD**
   - A line-start `[BOARD]` is an attachment marker under the existing parser contract.
   - It is not a command marker.
   - A valid existing file produces attachment actionability.
   - No valid file produces a `BoardNoFile` diagnostic result defined below.
   - Literal `[BOARD]` inside ordinary prose or protected JSON content does not classify as a BOARD marker.

The scan must use the parser’s line and span semantics rather than searching the entire raw response for marker substrings.

## Exact result contracts

### Ordinary conversation/acknowledgment result

For `OrdinaryConversation`, `NormalAcknowledgment`, or `BootAcknowledgment` when:

- no actual explicit marker is found;
- no balanced command span exists;
- no valid parser-discovered attachment exists;

return:

```csharp
null
```

No fallback object is queued, no follow-up occurs, and no recovery/empty-payload warning is produced.

### ActionExpected unmarked recovery result

For `ActionExpected` with no actual marker, no valid attachment, and the existing length threshold satisfied:

- preserve the existing marker-recovery `chat_request` diagnostic payload;
- return it for queueing;
- do not call `BuildEmptyPayloadNudge`;
- preserve `suppressMarkerRecoveryNudge` behavior.

If the threshold/suppression conditions are not satisfied, return null.

### Valid explicit command result

Return the parsed command unchanged except for:

- existing `From`/correlation initialization;
- Revision 2 attachment merge;
- existing route and payload handling.

### Balanced invalid `[COMMAND]` result

For a balanced command span whose command is missing/blank or whose `chat_request` has no actionable payload and no valid attachment, return an explicit diagnostic command:

```csharp
new BackchannelCommand
{
    Command = "chat_request",
    From = senderName,
    Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
    {
        message =
            "Invalid [COMMAND] block: provide a recognized command and a non-empty payload, " +
            "or include a valid attachment. Nothing was executed."
    })).RootElement
}
```

This result is queued because it is an explicit protocol attempt. `HandleChatRequestCommandAsync` sends the diagnostic message once. It is not an ordinary fallback.

### Malformed/unbalanced `[COMMAND]` result

For a line-start `[COMMAND]` opening with no balanced span, return:

```csharp
new BackchannelCommand
{
    Command = "chat_request",
    From = senderName,
    Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
    {
        message =
            "Malformed [COMMAND] marker: provide a complete [COMMAND]...[/COMMAND] block. " +
            "Nothing was executed."
    })).RootElement
}
```

This is an explicit diagnostic result and is queued once. It must not enter ActionExpected long-unmarked recovery.

### Malformed append result

Preserve the current invalid append result contract:

- `Command = "chat_request"`;
- existing invalid append message;
- no append;
- no follow-up execution.

### Malformed request-file result

Preserve `REQUEST_FILE` metadata handling:

- `Command = "load_artifact"`;
- `Payload.paths` contains supplied paths;
- downstream `HandleLoadArtifactCommandAsync` reports exact path failures;
- no parser attachment is created from the REQUEST_FILE line itself.

### Malformed pass result

For a line-start malformed `[PASS:]` marker:

```csharp
new BackchannelCommand
{
    Command = "chat_request",
    From = senderName,
    Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
    {
        message =
            "Malformed [PASS:] marker: provide a valid target. Nothing was routed."
    })).RootElement
}
```

This explicit diagnostic is queued once. No implicit self-routing or retry occurs.

### `[BOARD]` valid-file result

- `Command = "chat_request"`;
- parser-discovered attachment is merged once through `MergeAttachmentsDistinct`;
- no message is required;
- command is queued and delivered by existing attachment handling;
- no recovery or empty-payload warning.

### `[BOARD]` no-file result

For a line-start `[BOARD]` with no valid existing file:

```csharp
return null;
```

No fallback command is queued, no follow-up is sent, and no new warning is emitted. Existing BOARD extraction remains unchanged: only existing files become attachments. This explicit no-file disposition prevents the old generic fallback while preserving valid BOARD behavior.

## Exact `TryParseCommandBlock` ordering

1. Return null for whitespace input.
2. Build `ProtocolScan` using parser-aware span/line semantics.
3. Discover response-wide attachments with `ParseFileAttachments`.
4. Process valid/invalid append first, preserving Q-029.
5. Scan balanced command spans newest-first, using null-safe `IsActionableCandidate`.
6. Deserialize the selected span or candidate.
7. Apply final `hasUnrecognizedCommandBlock` validation using the same actionability predicate.
8. If no command is selected:
   - return explicit malformed/diagnostic result for actual malformed explicit markers;
   - return valid BOARD attachment command if attachment exists;
   - return null for BOARD no-file;
   - return null for ordinary/ack/boot unmarked content;
   - use old long-unmarked recovery only for explicit `ActionExpected`.
9. Initialize `From` and correlation.
10. Scan selected `blockContent` lines:
    - collect line-derived attachments locally;
    - do not mutate `cmd.Attachments`;
    - process REQUEST_FILE metadata separately.
11. Build `Payload.paths` for REQUEST_FILE as before.
12. Merge `discoveredAttachments.Concat(lineAttachments)` once through `MergeAttachmentsDistinct`, unless `mergeDiscoveredAttachments == false`.
13. Return the result.

## Revision 2 no-bypass contract

The patch must leave no direct attachment-source operations outside the shared helper:

- remove `cmd.Attachments.Add(...)` from the line scan;
- replace malformed-path `embeddedCmd.Attachments.AddRange(...)`;
- replace valid-object and valid-array `cmd.Attachments.AddRange(...)`;
- permit direct `List.Add` only inside `MergeAttachmentsDistinct`.

Static review must verify the absence of all affected direct calls after mutation.

## BuildEmptyPayloadNudge

The supplied evidence shows the helper exists but no active caller is present in the supplied Dashboard files.

The patch:

- does not activate it;
- does not modify it;
- does not use it as evidence of invalid-command handling;
- records only “no caller in supplied evidence,” not repository-wide absence;
- relies on upstream null/diagnostic result decisions instead.

## NonEmptyPayloadRail

Leave `NonEmptyPayloadRail` and `AgentBackchannelCommandHandler` rail invocation unchanged:

- hook remains `BeforeCommand`;
- failed result remains `RAIL_LOG_ONLY`;
- no blocking, pausing, rejection, or warning suppression is added;
- rail observations remain available for explicit diagnostic commands and other queued commands.

## Regression matrix

### Context/caller propagation

| ID | Caller | Context | Expected |
|---|---|---|---|
| P1 | Direct ordinary `SendMessageAsync` | OrdinaryConversation | Unmarked report returns null |
| P2 | Direct acknowledgment turn | NormalAcknowledgment | Unmarked ack returns null |
| P3 | Boot callback/prompt response | BootAcknowledgment | No fallback queue entry |
| P4 | Append continuation | ActionExpected | Intentional recovery remains available |
| P5 | Route rejection feedback | ActionExpected | Explicit protocol response remains parseable |
| P6 | File failure feedback | ActionExpected | Explicit retry/action response remains parseable |
| P7 | Replace acknowledgment | ActionExpected | No silent context default |
| P8 | Queue-transition acknowledgment | ActionExpected | No silent context default |
| P9 | Load-artifact feedback | ActionExpected | No silent context default |
| P10 | do_job prompt/return | ActionExpected | No silent context default |
| P11 | Load-current-artifact continuation | ActionExpected | No silent context default |
| P12 | SendBackchannelMessageAsync | ExplicitBackchannel | Explicit parse/merge path |
| P13 | Inactive ProcessResponseAsync | Explicit context required if reactivated | No active behavior regression |

### Parser/marker behavior

| ID | Input | Expected |
|---|---|---|
| C1 | Plain short report | null; no queue/warning |
| C2 | Plain long report | null; no false recovery |
| C3 | Short/long normal ack | null; no warning |
| C4 | Boot acknowledgment | null; no warning |
| C5 | ActionExpected long unmarked response | Existing recovery diagnostic |
| C6 | Literal `[COMMAND]` in prose | Not classified as command unless protocol position |
| C7 | Literal marker text inside JSON string | Protected; not classified |
| C8 | Balanced invalid `[COMMAND]` | Explicit diagnostic command queued once |
| C9 | Unbalanced line-start `[COMMAND]` | Malformed diagnostic command queued once |
| C10 | Malformed append | Existing invalid-append diagnostic |
| C11 | Malformed REQUEST_FILE | Existing load-artifact path failure |
| C12 | Malformed PASS | Explicit routing diagnostic; no route |
| C13 | BOARD valid file | Attachment-only command queued |
| C14 | BOARD no file | null; no fallback queue |
| C15 | BOARD plus prose | Existing valid attachment behavior; no generic fallback |
| C16 | BOARD literal in prose/JSON | Not classified |

### Attachment/merge behavior

| ID | Expected |
|---|---|
| A1 | Parser-discovered attachment-only command is actionable |
| A2 | Supplied/discovered case variants produce one attachment |
| A3 | Distinct supplied/discovered files produce two |
| A4 | Malformed embedded path has one outer merge |
| A5 | Valid JSON object/array uses one distinct merge per command |
| A6 | M1–M7 response-wide behavior preserved |
| A7 | R1/F6 static no-bypass check passes |

### Existing boundaries

| ID | Expected |
|---|---|
| B1–B5 | Q-029 append, fence, empty content, missing path, explicit chain preserved |
| D1–D3 | Q-030 literal delimiter, recovery, boundary, follow-up behavior preserved |
| RAIL1 | NonEmptyPayloadRail remains BeforeCommand/LogOnly |
| RAIL2 | Rail failure is observed, never used as blocker or suppressor |
| NUDGE1 | No active BuildEmptyPayloadNudge caller introduced; supplied-file absence only |
| QUEUE1 | Ordinary/ack/boot null results are not enqueued |
| QUEUE2 | Explicit diagnostics/valid commands are enqueued once |

## Separate evidence boundaries

| Evidence | Status |
|---|---|
| Active caller inventory | Established from supplied files |
| Context ownership/propagation proposal | Defined |
| Parser-aware marker design | Defined |
| Exact malformed/BOARD result contracts | Defined |
| Revision 2 merge/no-bypass design | Preserved |
| Production source mutation | NOT RUN |
| Static no-bypass/accessibility check | NOT RUN |
| Build | NOT RUN |
| Runtime queue/warning/attachment results | NOT RUN |
| Q-029/Q-030 execution | NOT RUN |
| Rail execution evidence | NOT RUN |
| BuildEmptyPayloadNudge repository-wide absence | NOT PROVEN |
| Human acceptance/completion/reconciliation | NOT RUN |

## Limitations and blockers

- No source mutation, repository-wide search, compiler, or runtime harness is available.
- The caller inventory is based on supplied source; no unprovided caller can be ruled out.
- The exact implementation must preserve existing public/internal accessibility and nullable conventions.
- `[BOARD]` no-file is explicitly proposed as null/no queue; this must be independently reviewed because current pre-patch behavior can fall through to fallback creation.
- No production behavior is claimed.

## Self-check

- Spock2 context propagation finding resolved: **PASS AS PROPOSAL**
- `_sendMessage` callback ownership made explicit: **PASS AS PROPOSAL**
- All supplied protocol-producing callers inventoried: **PASS AS PROPOSAL**
- Broad raw-text marker classification removed: **PASS AS PROPOSAL**
- Literal marker/protected JSON behavior covered: **PASS AS PROPOSAL**
- Malformed marker result contracts defined: **PASS AS PROPOSAL**
- `[BOARD]` valid/no-file behavior defined: **PASS AS PROPOSAL**
- `BackchannelCommand.Parse` context and merge ownership integrated: **PASS AS PROPOSAL**
- BuildEmptyPayloadNudge left unused: **PASS**
- NonEmptyPayloadRail unchanged: **PASS**
- Production mutation/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision3.md`

## Follow-up

`Scotty2` should obtain independent review of Revision 3, then arrange guarded implementation and execute the complete caller, parser, attachment, Q-029/Q-030, and rail matrix. Preserve **NOT PROVEN** until source persistence, static checks, build, runtime outcomes, attachment counts, and review/delivery evidence are separately confirmed.
