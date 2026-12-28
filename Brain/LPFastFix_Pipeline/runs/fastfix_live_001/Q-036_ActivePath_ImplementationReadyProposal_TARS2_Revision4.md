# Q-036 Active-Path Compile-Complete Proposal — TARS2 Revision 4

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Active response path:** `AgentViewModel.SendMessageAsync` → `ParseEmbeddedCommand` → `_backchannelQueue.Enqueue`
- **Active backchannel path:** `AgentViewModel.SendBackchannelMessageAsync` → `BackchannelCommand.Parse` → `_backchannelQueue.Enqueue`
- **Inactive path:** `ProcessResponseAsync` is not called by the active `AgentViewModel` response flow.
- **Production source mutation:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

This revision is a compile-complete source diff-level proposal. It resolves the Revision 3 review blockers without claiming application or execution.

## 1. Public context API and compatibility overloads

Place the enum in `Dashboard.Engines`, alongside `AgentResponseProtocolHandler`:

```csharp
namespace Dashboard.Engines;

public enum EmbeddedResponseContext
{
    OrdinaryConversation,
    NormalAcknowledgment,
    BootAcknowledgment,
    ActionExpected,
    ExplicitBackchannel
}
```

A public enum is required because the context-bearing `BackchannelCommand.Parse` overload is public.

### `AgentResponseProtocolHandler` fields and constructors

Replace the field:

```csharp
private readonly Func<Task> _sendNextTurn;
```

with:

```csharp
private readonly Func<EmbeddedResponseContext, Task> _sendNextTurn;
```

Provide both constructors:

```csharp
public AgentResponseProtocolHandler(
    Action<AttachmentItem> attachFile,
    Func<Task> sendNextTurn)
    : this(
        attachFile,
        _ => sendNextTurn())
{
}

public AgentResponseProtocolHandler(
    Action<AttachmentItem> attachFile,
    Func<EmbeddedResponseContext, Task> sendNextTurn)
{
    _attachFile = attachFile
        ?? throw new ArgumentNullException(nameof(attachFile));
    _sendNextTurn = sendNextTurn
        ?? throw new ArgumentNullException(nameof(sendNextTurn));
}
```

The first overload preserves existing construction compatibility. The second is the explicit context-aware contract.

### `ProcessResponseAsync`

Use this compile-safe signature:

```csharp
public async Task ProcessResponseAsync(
    string response,
    bool waitForFollowUp = false,
    EmbeddedResponseContext context =
        EmbeddedResponseContext.ActionExpected)
```

The inactive method calls:

```csharp
var embeddedCmd =
    TryParseCommandBlock(
        response,
        "Agent",
        context,
        mergeDiscoveredAttachments: true);
```

When a command is found:

```csharp
if (waitForFollowUp)
{
    await _sendNextTurn(context);
}
else
{
    _ = System.Windows.Application.Current.Dispatcher
        .InvokeAsync(async () =>
        {
            await _sendNextTurn(context);
        });
}
```

The default is `ActionExpected` because this method is a protocol/action-processing API, not the ordinary user-facing response path. It is inactive in the supplied active flow and makes no claim about current runtime behavior.

## 2. `ParseEmbeddedCommand` compatibility overloads

Keep the existing three-argument method so existing internal callers compile:

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    bool suppressMarkerRecoveryNudge = false)
{
    var context = suppressMarkerRecoveryNudge
        ? EmbeddedResponseContext.BootAcknowledgment
        : EmbeddedResponseContext.OrdinaryConversation;

    return ParseEmbeddedCommand(
        rawText,
        senderName,
        context,
        mergeDiscoveredAttachments: true,
        suppressMarkerRecoveryNudge);
}
```

Add the explicit overload:

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    EmbeddedResponseContext context,
    bool mergeDiscoveredAttachments = true,
    bool suppressMarkerRecoveryNudge = false)
{
    if (string.IsNullOrWhiteSpace(rawText))
        return null;

    return TryParseCommandBlock(
        rawText,
        senderName,
        context,
        mergeDiscoveredAttachments,
        suppressMarkerRecoveryNudge);
}
```

The compatibility overload maps the old boot-suppression boolean to `BootAcknowledgment`; it does not silently map internal protocol turns to ordinary conversation because all revised internal callers use the explicit context overload.

## 3. `AgentViewModel` exact edits

### Constructor callback

Replace:

```csharp
_protocolHandler = new AgentResponseProtocolHandler(
    attachFile: AddAttachment,
    sendNextTurn: () =>
        SendMessageAsync(string.Empty, waitForFollowUp: true)
);
```

with:

```csharp
_protocolHandler = new AgentResponseProtocolHandler(
    attachFile: AddAttachment,
    sendNextTurn: context =>
        SendMessageAsync(
            string.Empty,
            waitForFollowUp: true,
            responseContext: context)
);
```

### `AgentBackchannelCommandHandler` callback

Change the handler constructor callback:

```csharp
sendMessage:
    (text, wait, context) =>
        System.Windows.Application.Current.Dispatcher
            .InvokeAsync(() =>
                SendMessageAsync(
                    text,
                    wait,
                    context))
            .Task
            .Unwrap()
```

### `SendMessageAsync`

Use:

```csharp
public async Task SendMessageAsync(
    string text,
    bool waitForFollowUp = false,
    EmbeddedResponseContext responseContext =
        EmbeddedResponseContext.OrdinaryConversation)
```

At the active response parse site:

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
        effectiveContext,
        mergeDiscoveredAttachments: true,
        suppressMarkerRecoveryNudge:
            effectiveContext == EmbeddedResponseContext.BootAcknowledgment);

if (embeddedCmd != null)
{
    _backchannelQueue.Enqueue(embeddedCmd);
}
```

The active default for direct user/report turns is `OrdinaryConversation`, so unmarked ordinary replies return null. Internal generated turns pass an explicit nonordinary context through the callback.

## 4. `AgentBackchannelCommandHandler` exact callback/API edits

Change:

```csharp
private readonly Func<string, bool, Task> _sendMessage;
```

to:

```csharp
private readonly Func<
    string,
    bool,
    EmbeddedResponseContext,
    Task> _sendMessage;
```

Change the constructor parameter identically:

```csharp
Func<string, bool, EmbeddedResponseContext, Task> sendMessage
```

### Required call-site contexts

All calls below must use the third argument:

```csharp
await _sendMessage(
    message,
    false,
    EmbeddedResponseContext.ActionExpected);
```

Apply this to:

- `ReportRouteRejectionAsync`;
- `HandleChatRequestCommandAsync` message feedback;
- `HandleChatRequestCommandAsync` failed-path feedback;
- `HandleReplaceFileCommandAsync` success acknowledgment;
- `ReportReplaceFailureAsync`;
- `ReportQueueTransitionResultAsync`;
- `HandleLoadArtifactCommandAsync` feedback;
- `HandleDoJobCommandAsync` prompt;
- `HandleLoadCurrentArtifactCommandAsync` continuation;
- append continuation nudge.

Boot identity must use:

```csharp
await _sendMessage(
    identityPrompt,
    false,
    EmbeddedResponseContext.BootAcknowledgment);
```

The `HandleChatRequestCommandAsync` ordinary no-message/no-attachment branch remains silent. No new send occurs.

The `NonEmptyPayloadRail` registration and handling remain unchanged:

- hook: `BeforeCommand`;
- failure behavior: `RAIL_LOG_ONLY`;
- no block, pause, reject, or parser suppression.

## 5. `SendBackchannelMessageAsync` pending-attachment ownership

Use the pending attachments in the text parse:

```csharp
var commands =
    BackchannelCommand.Parse(
        text,
        attachmentsList,
        EmbeddedResponseContext.ExplicitBackchannel);
```

This ensures a command in the inbound text can use pending attachments as an actionability source and that supplied/parser-discovered attachments enter the shared merge boundary.

Retain the separate attachment-file loop because it parses command documents contained inside attached files. It is a distinct input source, not a second attachment merge:

```csharp
var parsedAttachmentPaths = new HashSet<string>(
    StringComparer.OrdinalIgnoreCase);

foreach (var attachment in attachmentsList)
{
    if (!parsedAttachmentPaths.Add(attachment.FilePath))
        continue;

    var rootDir = AgentEngine.GetRootDirectory();
    var qualifiedPath =
        Path.Combine(rootDir, attachment.FilePath);

    var json = File.ReadAllText(qualifiedPath);

    var commands2 =
        BackchannelCommand.Parse(
            json,
            attachments: null,
            context: EmbeddedResponseContext.ExplicitBackchannel);

    foreach (var cmd in commands2)
    {
        if (string.IsNullOrWhiteSpace(cmd.From))
            cmd.From = AgentName;

        _backchannelQueue.Enqueue(cmd);
    }
}
```

Rules:

- `attachmentsList` is passed to the text parse exactly once.
- The file-content loop remains because an attachment may itself contain command JSON.
- The file-content parse passes `null` attachments so the file is not reintroduced as its own supplied attachment.
- The `HashSet` prevents the same pending file from being read/enqueued twice when duplicate pending entries differ only by case.
- Text-command processing and attachment-file-content processing are separate input documents; no implicit command deduplication is added across distinct documents.

## 6. `BackchannelCommand.Parse` exact public API

Make the context-bearing overload public because `AgentViewModel` calls it:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments,
    EmbeddedResponseContext context)
```

Retain the existing public two-argument compatibility overload:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments = null)
{
    return Parse(
        json,
        attachments,
        EmbeddedResponseContext.ExplicitBackchannel);
}
```

This default is safe because this API parses explicit backchannel input, not ordinary generated conversational responses.

### Malformed/embedded path

Inside the context-bearing overload:

```csharp
var extractedAttachments =
    AgentResponseProtocolHandler.ParseFileAttachments(json);

var combinedAttachments =
    (attachments?.ToList() ?? new List<AttachmentItem>())
    .Concat(extractedAttachments)
    .ToList();

var embeddedCmd =
    AgentResponseProtocolHandler.ParseEmbeddedCommand(
        json,
        "Agent",
        context,
        mergeDiscoveredAttachments: false);

if (embeddedCmd != null)
{
    MergeAttachmentsDistinct(
        embeddedCmd,
        combinedAttachments);

    list.Add(embeddedCmd);
}
```

The outer `BackchannelCommand.Parse` owns the only final merge for this path.

### Valid JSON object/array paths

Build:

```csharp
var attachList =
    attachments?.ToList() ?? new List<AttachmentItem>();

attachList.AddRange(
    AgentResponseProtocolHandler.ParseFileAttachments(json));
```

`attachList.AddRange` is a local source-list operation, not command attachment state mutation. Then for every non-null deserialized command:

```csharp
MergeAttachmentsDistinct(cmd, attachList);
list.Add(cmd);
```

The command’s `Attachments` collection is never modified by direct `Add` or `AddRange` outside the helper.

## 7. Revision 2 shared merge helper

Add to `BackchannelCommand`:

```csharp
internal static void MergeAttachmentsDistinct(
    BackchannelCommand command,
    IEnumerable<AttachmentItem> incoming)
{
    command.Attachments ??= new List<AttachmentItem>();

    foreach (var attachment in incoming)
    {
        if (attachment == null ||
            string.IsNullOrWhiteSpace(attachment.FilePath))
        {
            continue;
        }

        if (!command.Attachments.Any(existing =>
                !string.IsNullOrWhiteSpace(existing.FilePath) &&
                string.Equals(
                    existing.FilePath,
                    attachment.FilePath,
                    StringComparison.OrdinalIgnoreCase)))
        {
            command.Attachments.Add(attachment);
        }
    }
}
```

The only permitted command-attachment `Add` is the one inside this helper.

## 8. Parser-aware marker classification reconciled with Q-030

### Command spans

Do not add a line-start restriction to `FindCommandSpans`.

Q-030’s accepted behavior remains authoritative:

- `FindCommandSpans` recognizes `[COMMAND]...[/COMMAND]` wherever the opening/closing markers occur outside protected JSON-string intervals;
- literal marker text inside protected JSON strings remains ignored;
- balanced spans found by the existing scanner remain actual protocol spans;
- a balanced marker embedded in prose is therefore protocol content under the existing Q-030 contract, not ordinary prose;
- no silent boundary change is introduced.

A marker-like string outside a protected JSON string but without a closing marker is an actual malformed opening if the existing scanner reaches it. It is not silently reclassified as ordinary prose.

### Append

Use the existing line-anchored `APPEND_TO` match and fence-aware close logic:

- line-start `[APPEND_TO]:` is an append attempt;
- inline prose is not an append marker;
- invalid path/content returns the existing invalid-append diagnostic;
- Q-029 boundaries remain unchanged.

### REQUEST_FILE

Use the existing line-start metadata handling:

- line-start `[REQUEST_FILE]:` creates `load_artifact` path metadata;
- it is excluded from `ParseFileAttachments`;
- missing/invalid paths are reported downstream by `HandleLoadArtifactCommandAsync`;
- it is not an `AttachmentItem`.

### PASS

Replace the broad raw-response PASS regex fallback with a line-aware scan over the same response lines used for metadata:

- a line whose trimmed form begins `[PASS:` and has a valid target is a pass marker;
- malformed line-start `[PASS:` is an explicit malformed-pass diagnostic;
- PASS-like text inside a command JSON string is not separately reclassified;
- PASS text in arbitrary prose not at a recognized line position is not a pass marker.

The balanced command-span scanner is evaluated first. A command span wins over line-level PASS interpretation, preserving newest-first Q-030 command selection.

### BOARD

Use the existing `ParseFileAttachments` line-start behavior:

- line-start `[BOARD]` with an existing file is a valid attachment context;
- line-start `[BOARD]` with no existing file returns null;
- no fallback queue entry is created for BOARD no-file;
- literal `[BOARD]` inside protected JSON content is not independently classified;
- inline prose `[BOARD]` is not a BOARD attachment marker;
- valid BOARD attachment delivery remains unchanged.

## 9. Exact result contracts and parser ordering

### Ordering

`TryParseCommandBlock` uses:

1. whitespace guard;
2. response-wide `ParseFileAttachments`;
3. existing append detection/validation;
4. existing `FindCommandSpans` newest-first scan;
5. null-safe candidate actionability;
6. final unrecognized-span validation;
7. explicit malformed marker handling;
8. ordinary/ack/boot null decision;
9. explicit ActionExpected recovery decision;
10. `From`/correlation initialization;
11. local line scan and REQUEST_FILE metadata processing;
12. one handler-level `MergeAttachmentsDistinct` after line scanning.

### Ordinary/ack/boot no-marker result

If there is:

- no balanced command span;
- no valid append/request/pass command;
- no valid BOARD/discovered attachment; and
- context is `OrdinaryConversation`, `NormalAcknowledgment`, or `BootAcknowledgment`;

return `null`.

No queue entry, follow-up, recovery warning, or empty-payload warning is created.

### ActionExpected unmarked result

For `ActionExpected`, preserve the existing long-unmarked recovery diagnostic only when:

- no actual protocol result exists;
- no valid attachment exists;
- recovery is not suppressed;
- trimmed response length exceeds the existing threshold.

Otherwise return null.

### Balanced invalid command

Return the existing explicit diagnostic `chat_request` result with a non-empty message payload. It is queued once because the response contained a balanced explicit command span. The downstream handler sends the diagnostic once.

### Malformed command opening

When the existing scanner reports an unmatched opening outside protected strings, return an explicit malformed-command diagnostic `chat_request` result. It is queued once and is not treated as ordinary conversation.

### Malformed append/request/pass

- append: existing invalid append diagnostic;
- request file: `load_artifact` with paths, downstream failure feedback;
- pass: explicit malformed-pass diagnostic, no routing.

### BOARD no-file

Return null before generic fallback construction.

### Unused `BuildEmptyPayloadNudge`

Leave the method unchanged. Supplied evidence shows no active caller in the supplied Dashboard files. No repository-wide absence is claimed, and no caller is added.

## 10. Regression additions

### API/compile tests

| ID | Check | Expected |
|---|---|---|
| API1 | Public `EmbeddedResponseContext` used by public `BackchannelCommand.Parse` | Compiles |
| API2 | Existing two-argument `BackchannelCommand.Parse` call | Compiles and maps to `ExplicitBackchannel` |
| API3 | Existing three-argument boolean `ParseEmbeddedCommand` call | Compiles through compatibility overload |
| API4 | Context-aware `ParseEmbeddedCommand` call | Compiles |
| API5 | Both `AgentResponseProtocolHandler` constructors | Compile without overload ambiguity |
| API6 | `_sendMessage` callback and every call site | All pass three arguments |
| API7 | Inactive `ProcessResponseAsync` callback | Context-bearing `Func<EmbeddedResponseContext,Task>` compiles |
| API8 | `_protocolHandler` send-next-turn lambda | Passes context to `SendMessageAsync` |

### Marker/boundary tests

| ID | Expected |
|---|---|
| MK1 | Balanced command marker at prior non-line-anchored position remains recognized, preserving Q-030 |
| MK2 | Literal command marker inside protected JSON string remains ignored |
| MK3 | Unmatched command opening outside protected string produces malformed diagnostic |
| MK4 | Inline APPEND text is not an append marker |
| MK5 | Line-start APPEND uses existing Q-029 behavior |
| MK6 | Line-start valid PASS routes as before |
| MK7 | Inline/literal PASS text is not pass-routed |
| MK8 | REQUEST_FILE remains metadata, not attachment |
| MK9 | BOARD valid existing file is attachment-only actionable |
| MK10 | BOARD no-file returns null and is not queued |
| MK11 | Literal BOARD in protected JSON/prose is not independently extracted |
| MK12 | Marker-like prose with no parser-recognized span remains ordinary under ordinary context |

### Pending attachment and parse ownership tests

| ID | Expected |
|---|---|
| PA1 | `SendBackchannelMessageAsync` passes `attachmentsList` to text parse |
| PA2 | Duplicate pending attachment paths are read once by the file-content loop |
| PA3 | File-content parse receives `null` supplied attachments |
| PA4 | Text command attachment merge is case-insensitive and once-only |
| PA5 | Malformed embedded parse performs one outer merge |
| PA6 | Valid object/array paths perform one distinct merge per command |
| PA7 | Text parsing and attached-file-content parsing remain distinct input documents |
| PA8 | No direct command attachment `Add`/`AddRange` exists outside helper |

### Context/caller tests

| ID | Caller | Expected context |
|---|---|---|
| CT1 | Direct user/report | OrdinaryConversation |
| CT2 | Normal acknowledgment | NormalAcknowledgment |
| CT3 | Boot identity | BootAcknowledgment |
| CT4 | Append continuation | ActionExpected |
| CT5 | Route rejection | ActionExpected |
| CT6 | File failure | ActionExpected |
| CT7 | Replace success/failure | ActionExpected |
| CT8 | Queue-transition acknowledgment | ActionExpected |
| CT9 | Load-artifact feedback | ActionExpected |
| CT10 | do_job prompt | ActionExpected |
| CT11 | load-current-artifact continuation | ActionExpected |
| CT12 | SendBackchannelMessageAsync/Parse | ExplicitBackchannel |

### Existing behavior matrix

Retain and execute:

- ordinary short/long reports;
- short/long acknowledgments;
- boot acknowledgment;
- explicit valid/invalid commands;
- malformed command/append/request/pass;
- valid/no-file BOARD;
- attachment-only and supplied/discovered duplicate cases;
- C/A/E/I/N/B/D;
- M1–M7;
- F1–F9;
- Q-029 append/fence/empty-content/missing-path/explicit-chain;
- Q-030 literal delimiters/recovery/boundary/follow-up;
- `NonEmptyPayloadRail` BeforeCommand/LogOnly observations;
- supplied-file search for `BuildEmptyPayloadNudge` callers.

## Separate evidence boundaries

| Evidence | Status |
|---|---|
| Public/internal API legality | Defined compile-safely in proposal |
| Q-030 span semantics preserved | Defined |
| Parser-aware marker classification | Defined against existing scanner/line semantics |
| Inactive callback contract | Defined |
| Pending attachment ownership | Defined |
| Backchannel context/merge ownership | Defined |
| Revision 2 no-bypass contract | Preserved |
| Production source mutation | NOT RUN |
| Static no-bypass check | NOT RUN |
| Build output | NOT RUN |
| Runtime queue/warning/attachment results | NOT RUN |
| Q-029/Q-030 execution | NOT RUN |
| Rail execution evidence | NOT RUN |
| BuildEmptyPayloadNudge repository-wide absence | NOT PROVEN |
| Human acceptance/completion/reconciliation | NOT RUN |

## Limitations and blockers

- No source mutation, compiler, static search, or runtime harness is available.
- The proposal is compile-complete by signature and call-site design, not compiler-proven.
- Marker semantics intentionally retain Q-030’s non-line-anchored command-span behavior; balanced command markers outside protected strings remain protocol markers.
- Caller inventory is based on supplied files; unprovided callers cannot be ruled out.
- No production behavior or persistence is claimed.

## Self-check

- Public/internal accessibility defect resolved: **PASS AS PROPOSAL**
- Existing Q-030 command-span semantics preserved: **PASS AS PROPOSAL**
- Protected/literal marker behavior defined: **PASS AS PROPOSAL**
- Inactive `ProcessResponseAsync` and callback contracts compile-specified: **PASS AS PROPOSAL**
- Pending attachment and file-content ownership defined: **PASS AS PROPOSAL**
- Exact AgentViewModel/handler/protocol/parse signatures supplied: **PASS AS PROPOSAL**
- Malformed command and BOARD contracts retained: **PASS AS PROPOSAL**
- BuildEmptyPayloadNudge remains unused: **PASS**
- NonEmptyPayloadRail remains BeforeCommand/LogOnly: **PASS**
- Revision 2 no-bypass rules retained: **PASS AS PROPOSAL**
- Production mutation/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision4.md`

## Follow-up

`Scotty2` should obtain independent review of Revision 4, then arrange guarded application and run the API, marker, caller-context, pending-attachment, merge, C/A/E/I/N/B/D, M1–M7, F1–F9, Q-029/Q-030, and rail matrices. Preserve **NOT PROVEN** until source persistence, compilation, static checks, runtime outcomes, attachment counts, and review/delivery evidence are separately confirmed.
