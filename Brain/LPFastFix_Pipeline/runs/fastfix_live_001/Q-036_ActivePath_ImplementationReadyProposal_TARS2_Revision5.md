# Q-036 Active-Path Compile-Level Proposal — TARS2 Revision 5

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Production source mutation:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

This revision closes the remaining Revision 4 proposal defects. It is a compile-level diff proposal only.

## 1. Corrected compatibility wrapper

The legacy wrapper must use named arguments consistently after the context positional argument:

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
        suppressMarkerRecoveryNudge: suppressMarkerRecoveryNudge);
}
```

No positional argument follows a named argument.

The explicit overload is:

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    EmbeddedResponseContext context,
    bool mergeDiscoveredAttachments = true,
    bool suppressMarkerRecoveryNudge = false)
```

## 2. Concrete command-scan contract

Make the existing command records internal so the parser result is testable without exposing it publicly:

```csharp
internal readonly record struct CommandSpan(
    int ContentStart,
    int ContentLength,
    int EndExclusive);

internal readonly record struct ProtectedStringInterval(
    int Start,
    int EndExclusive);

internal sealed record CommandScanResult(
    IReadOnlyList<CommandSpan> Spans,
    IReadOnlyList<int> MalformedOpeningIndices,
    IReadOnlyList<int> RecoveryOpeningIndices,
    IReadOnlyList<ProtectedStringInterval> ProtectedStringIntervals)
{
    public bool HasMalformedOpening =>
        MalformedOpeningIndices.Count > 0;
}
```

Change:

```csharp
private static List<CommandSpan> FindCommandSpans(string rawText)
```

to:

```csharp
internal static CommandScanResult FindCommandSpans(
    string rawText)
```

### Scanner rules

The scanner retains Q-030’s non-line-anchored semantics:

- `[COMMAND]` may begin at any position outside a protected JSON string;
- balanced spans are returned regardless of line position;
- marker-like text inside JSON strings is protected;
- no new line-start restriction is introduced;
- newest valid span remains the selection rule.

The scanner must:

1. find the next opening marker;
2. skip an opening that lies in a previously recorded protected interval;
3. call `TryScanCommandCandidate`;
4. on a valid close:
   - append the span;
   - append discovered protected intervals;
   - advance to `span.EndExclusive`;
5. on a recovery opening:
   - record the failed opening in `MalformedOpeningIndices`;
   - record the recovery opening in `RecoveryOpeningIndices`;
   - resume scanning at the recovery opening;
6. on end-of-input with no recovery opening:
   - record the failed opening in `MalformedOpeningIndices`;
   - stop scanning because an unmatched JSON/string state must not resynchronize later markers;
7. return all spans and all recorded state.

Conceptual implementation:

```csharp
internal static CommandScanResult FindCommandSpans(
    string rawText)
{
    const string openMarker = "[COMMAND]";
    const string closeMarker = "[/COMMAND]";

    var spans = new List<CommandSpan>();
    var malformedOpenings = new List<int>();
    var recoveryOpenings = new List<int>();
    var protectedStrings = new List<ProtectedStringInterval>();
    var nextSearch = 0;

    while (nextSearch < rawText.Length)
    {
        var opening = FindMarker(
            rawText,
            openMarker,
            nextSearch);

        if (opening < 0)
            break;

        if (IsInsideProtectedString(
                opening,
                protectedStrings))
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

        malformedOpenings.Add(opening);

        if (recoveryOpening >= 0)
        {
            recoveryOpenings.Add(recoveryOpening);
            nextSearch = recoveryOpening;
            continue;
        }

        break;
    }

    return new CommandScanResult(
        spans,
        malformedOpenings,
        recoveryOpenings,
        protectedStrings);
}
```

`TryScanCommandCandidate` retains the accepted Q-030 behavior:

- marker-like text inside an active JSON string cannot close or recover a candidate;
- an outside-string later `[COMMAND]` is a recovery boundary;
- unmatched quote/end-of-input does not resynchronize later markers.

### Selection rules

After scanning:

```csharp
var scan = FindCommandSpans(rawText);
var hadAnyCommandSpan = scan.Spans.Count > 0;
var hasMalformedCommandOpening =
    scan.HasMalformedOpening;
```

Select spans from newest to oldest:

```csharp
for (var i = scan.Spans.Count - 1; i >= 0; i--)
{
    var span = scan.Spans[i];
    ...
}
```

Rules:

- newest actionable valid span wins;
- a malformed opening does not override a later actionable valid span;
- if no actionable valid span exists but malformed openings exist, return the explicit malformed-command diagnostic;
- if multiple malformed openings exist and no valid span exists, one diagnostic result is returned;
- if a malformed opening is followed by a valid span, the valid span is selected;
- if a valid span is followed by a malformed opening, the valid span is still selected;
- protected-string marker text never contributes to malformed state.

## 3. Parser-aware marker classification

`FindCommandSpans` is authoritative for command markers and preserves Q-030 behavior. Other markers retain their existing parser positions:

- `APPEND_TO`: existing line-anchored append regex;
- `REQUEST_FILE`: existing trimmed line-start metadata check;
- `PASS`: trimmed line-start pass syntax;
- `BOARD`: existing trimmed line-start attachment syntax.

Do not use a raw whole-response marker regex.

### Protocol scan result

Add:

```csharp
internal sealed record ProtocolScanResult(
    CommandScanResult CommandScan,
    bool HasAppendMarker,
    bool HasRequestFileMarker,
    bool HasValidPassMarker,
    bool HasMalformedPassMarker,
    bool HasBoardMarker,
    bool HasValidDiscoveredAttachment)
{
    public bool HasExplicitProtocolAttempt =>
        CommandScan.Spans.Count > 0 ||
        CommandScan.HasMalformedOpening ||
        HasAppendMarker ||
        HasRequestFileMarker ||
        HasValidPassMarker ||
        HasMalformedPassMarker ||
        HasBoardMarker;
}
```

The protocol scan is built from:

- `FindCommandSpans(rawText)`;
- existing append match;
- split/trimmed line inspection for REQUEST_FILE, PASS, and BOARD;
- `ParseFileAttachments(rawText)`.

### Classification details

- Balanced `[COMMAND]...[/COMMAND]` outside protected strings: actual command span.
- Unmatched `[COMMAND]` outside protected strings: malformed command opening.
- `[COMMAND]` inside protected JSON strings: neither span nor malformed opening.
- Balanced command text in prose remains a command under Q-030’s existing non-line-anchored contract.
- Inline APPEND text is not APPEND.
- Line-start APPEND is APPEND.
- Line-start REQUEST_FILE is metadata only.
- Line-start valid PASS is PASS.
- Line-start malformed PASS is malformed PASS.
- Line-start BOARD is BOARD.
- Inline BOARD/PASS/REQUEST_FILE text is not independently classified.
- Valid `[BOARD]` attachment is actionable.
- BOARD without a valid file returns null before fallback creation.

## 4. Exact `TryParseCommandBlock` signatures and ordering

Use:

```csharp
private static BackchannelCommand? TryParseCommandBlock(
    string rawText,
    string senderName,
    EmbeddedResponseContext context,
    bool mergeDiscoveredAttachments,
    bool suppressMarkerRecoveryNudge)
```

Compatibility calls may use:

```csharp
private static BackchannelCommand? TryParseCommandBlock(
    string rawText,
    string senderName,
    bool suppressMarkerRecoveryNudge = false)
{
    var context = suppressMarkerRecoveryNudge
        ? EmbeddedResponseContext.BootAcknowledgment
        : EmbeddedResponseContext.OrdinaryConversation;

    return TryParseCommandBlock(
        rawText,
        senderName,
        context,
        mergeDiscoveredAttachments: true,
        suppressMarkerRecoveryNudge:
            suppressMarkerRecoveryNudge);
}
```

Ordering:

1. whitespace guard;
2. `ParseFileAttachments(rawText)` response-wide discovery;
3. parser-aware protocol scan;
4. APPEND handling;
5. command-span newest-first candidate selection;
6. final unrecognized-command validation;
7. malformed explicit-marker handling;
8. BOARD valid/no-file handling;
9. ordinary/ack/boot null decision;
10. ActionExpected recovery decision;
11. `From`/correlation initialization;
12. line scan:
    - collect line attachments locally;
    - process REQUEST_FILE metadata;
    - do not mutate `cmd.Attachments`;
13. build REQUEST_FILE `Payload.paths`;
14. merge all handler-owned attachments once;
15. return.

## 5. APPEND early-return attachment ownership

Valid APPEND responses must still participate in the shared attachment boundary.

After constructing a valid `append_file` command:

```csharp
var appendCommand = new BackchannelCommand
{
    Command = "append_file",
    From = senderName,
    CorrelationId = Guid.NewGuid().ToString("N"),
    Payload = JsonDocument.Parse(
        JsonSerializer.Serialize(new
        {
            path = appendPath,
            content = appendContent,
            followUpCommand = followUpCommandJson
        })).RootElement
};

MergeHandlerAttachmentsIfOwned(
    appendCommand,
    discoveredAttachments,
    mergeDiscoveredAttachments);

return appendCommand;
```

`MergeHandlerAttachmentsIfOwned` must call only:

```csharp
BackchannelCommand.MergeAttachmentsDistinct(
    command,
    discoveredAttachments);
```

No direct command attachment mutation is allowed.

### Terminal follow-up behavior

The existing terminal follow-up behavior is unchanged:

- `TryExtractSingleTerminalCommandJson` remains unchanged;
- follow-up JSON remains stored in the append payload;
- `AgentBackchannelCommandHandler.HandleAppendFileCommandAsync` remains responsible for direct follow-up execution;
- attachment merging does not alter `followUpCommand`;
- no second implicit follow-up is introduced.

### Invalid APPEND

Invalid APPEND returns the existing diagnostic `chat_request`. If discovered attachments exist, they may be merged through `MergeAttachmentsDistinct` before return, but the invalid append remains a diagnostic and no append/follow-up executes.

## 6. Shared no-bypass merge contract

Add or retain:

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

The only command-state `Add` is inside this helper.

Remove/replace:

- line-scan `cmd.Attachments.Add`;
- malformed-path `embeddedCmd.Attachments.AddRange`;
- valid-object `cmd.Attachments.AddRange`;
- valid-array `cmd.Attachments.AddRange`.

Local source-list operations such as `attachList.AddRange(...)` remain legal because they do not mutate command state.

## 7. Exact API and caller edits

### `AgentViewModel`

```csharp
public async Task SendMessageAsync(
    string text,
    bool waitForFollowUp = false,
    EmbeddedResponseContext responseContext =
        EmbeddedResponseContext.OrdinaryConversation)
```

Constructor:

```csharp
_protocolHandler = new AgentResponseProtocolHandler(
    attachFile: AddAttachment,
    sendNextTurn: context =>
        SendMessageAsync(
            string.Empty,
            waitForFollowUp: true,
            responseContext: context));
```

Handler callback:

```csharp
sendMessage:
    (text, wait, context) =>
        System.Windows.Application.Current.Dispatcher
            .InvokeAsync(() =>
                SendMessageAsync(text, wait, context))
            .Task
            .Unwrap()
```

Active response parse:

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
            effectiveContext ==
            EmbeddedResponseContext.BootAcknowledgment);
```

### `AgentBackchannelCommandHandler`

Field and constructor:

```csharp
private readonly Func<
    string,
    bool,
    EmbeddedResponseContext,
    Task> _sendMessage;
```

Every `_sendMessage` call receives an explicit third context:

- append continuation: `ActionExpected`;
- route rejection: `ActionExpected`;
- chat message/attachment feedback: `ActionExpected`;
- failed paths: `ActionExpected`;
- replace success/failure: `ActionExpected`;
- queue-transition success/failure: `ActionExpected`;
- load-artifact feedback: `ActionExpected`;
- do_job prompt: `ActionExpected`;
- load-current-artifact continuation: `ActionExpected`;
- boot identity: `BootAcknowledgment`.

### `BackchannelCommand.Parse`

Public context enum makes the public overload legal:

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

public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments,
    EmbeddedResponseContext context)
```

Malformed/embedded path:

```csharp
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

Valid object/array paths call `MergeAttachmentsDistinct` once per command.

### `SendBackchannelMessageAsync`

Text parse:

```csharp
var commands =
    BackchannelCommand.Parse(
        text,
        attachmentsList,
        EmbeddedResponseContext.ExplicitBackchannel);
```

File-content parse:

```csharp
var commands2 =
    BackchannelCommand.Parse(
        json,
        attachments: null,
        context: EmbeddedResponseContext.ExplicitBackchannel);
```

Retain the separate file-content loop. Use a case-insensitive path set so duplicate pending attachments are read/enqueued once. Passing null to file-content parsing prevents a file from being reintroduced as its own supplied attachment.

## 8. Inactive `ProcessResponseAsync` contract

Signature:

```csharp
public async Task ProcessResponseAsync(
    string response,
    bool waitForFollowUp = false,
    EmbeddedResponseContext context =
        EmbeddedResponseContext.ActionExpected)
```

Field:

```csharp
private readonly Func<
    EmbeddedResponseContext,
    Task> _sendNextTurn;
```

Compatibility constructor:

```csharp
public AgentResponseProtocolHandler(
    Action<AttachmentItem> attachFile,
    Func<Task> sendNextTurn)
    : this(
        attachFile,
        (EmbeddedResponseContext _) => sendNextTurn())
{
}
```

Context-aware constructor:

```csharp
public AgentResponseProtocolHandler(
    Action<AttachmentItem> attachFile,
    Func<EmbeddedResponseContext, Task> sendNextTurn)
```

The inactive path uses the context-aware parser and passes `context` to `_sendNextTurn`. No active behavior is claimed because the `ProcessResponseAsync` call remains commented out in the supplied `AgentViewModel`.

## 9. Explicit result contracts

- Ordinary/normal acknowledgment/boot with no actual protocol result and no valid attachment: `null`.
- ActionExpected long unmarked response: existing recovery diagnostic only when threshold and suppression rules permit.
- Balanced invalid COMMAND: explicit diagnostic `chat_request`, queued once.
- Malformed opening: explicit malformed-command diagnostic, queued once.
- Invalid APPEND: existing invalid-append diagnostic, no write/follow-up.
- REQUEST_FILE: `load_artifact` with paths; downstream failure reporting unchanged.
- Malformed PASS: explicit routing diagnostic, no route.
- BOARD valid file: attachment-only `chat_request`, queued once.
- BOARD no file: `null` before generic fallback.
- BuildEmptyPayloadNudge: unchanged and unused based on supplied-file evidence.
- NonEmptyPayloadRail: unchanged `BeforeCommand`/`LogOnly`.

## 10. Required added tests

### API9

Compile the corrected compatibility wrapper and verify no positional argument follows a named argument.

### SCAN1

Exercise `CommandScanResult` with:

- one malformed opening;
- malformed opening followed by valid span;
- valid span followed by malformed opening;
- multiple malformed openings;
- multiple valid spans;
- malformed recovery opening followed by another recovery opening;
- protected-string markers;
- unmatched quote that must not resynchronize;
- newest actionable span selection.

Expected: all spans/state are returned according to the contract, protected markers are excluded, and newest valid span wins.

### APP1

Test valid APPEND with:

- no attachments;
- a valid BOARD-discovered attachment;
- a valid COMMAND/PASS-discovered attachment;
- terminal follow-up command.

Expected: attachments merge only through `MergeAttachmentsDistinct`; append payload and terminal follow-up behavior remain unchanged.

### PASS1

Test:

- valid line-start PASS;
- malformed line-start PASS;
- PASS text inside protected JSON;
- PASS text at a non-line-anchored position;
- PASS line plus balanced command span.

Expected: command span precedence and existing pass semantics are preserved.

### BOARD1

Test BOARD:

- valid existing file;
- missing file;
- duplicate case-variant files;
- BOARD inside protected JSON;
- BOARD plus balanced COMMAND.

Expected: valid attachment actionability; missing-file null before fallback; no direct merge bypass.

### PA9

Test `SendBackchannelMessageAsync`:

- pending attachments passed to text parse;
- duplicate pending paths read once;
- file-content parse receives null supplied attachments;
- text command and attached-file command remain distinct documents;
- no duplicate command from repeated pending path.

### CTX13

Verify every `_sendMessage` call has an explicit context and that the context reaches `SendMessageAsync` and then `ParseEmbeddedCommand`.

### COMP1

Static source check confirms:

- no command `Attachments.Add` outside `MergeAttachmentsDistinct`;
- no command `Attachments.AddRange` outside the helper;
- append early returns use the helper;
- malformed/valid BackchannelCommand paths use the helper;
- local source-list `AddRange` is not falsely flagged.

Retain all prior API, marker, caller, C/A/E/I/N/B/D, M1–M7, F1–F9, Q-029, Q-030, and rail matrices.

## Evidence boundaries

| Evidence | Status |
|---|---|
| Compatibility wrapper corrected | Defined in proposal |
| CommandScanResult contract | Defined |
| Protected/recovery/multi-span selection | Defined |
| APPEND attachment ownership | Defined |
| API9 | Criteria defined; not run |
| SCAN1 | Criteria defined; not run |
| APP1 | Criteria defined; not run |
| PASS1 | Criteria defined; not run |
| BOARD1 | Criteria defined; not run |
| PA9 | Criteria defined; not run |
| CTX13 | Criteria defined; not run |
| COMP1 | Criteria defined; not run |
| Production source mutation | NOT RUN |
| Compilation/build | NOT RUN |
| Runtime | NOT RUN |
| Persistence/delivery | NOT PROVEN |
| Human acceptance/completion/reconciliation | NOT RUN |

## Limitations and blockers

- No source mutation, static search, compiler, build, or runtime harness is available.
- The proposal is compile-level by signatures and call-site design, not compiler-proven.
- Q-030 non-line-anchored command-span behavior is intentionally retained.
- The supplied source remains pre-patch and still contains the direct attachment mutations targeted by COMP1.
- BuildEmptyPayloadNudge repository-wide caller absence remains unproven.

## Self-check

- Named/positional wrapper defect corrected: **PASS AS PROPOSAL**
- Concrete command scan result supplied: **PASS AS PROPOSAL**
- Protected strings, recovery, malformed and multiple spans defined: **PASS AS PROPOSAL**
- Q-030 non-line-anchored semantics preserved: **PASS AS PROPOSAL**
- APPEND early-return merge ownership defined: **PASS AS PROPOSAL**
- All requested API/callback/caller edits supplied: **PASS AS PROPOSAL**
- Pending attachment/file-content ownership defined: **PASS AS PROPOSAL**
- API9/SCAN1/APP1/PASS1/BOARD1/PA9/CTX13/COMP1 added: **PASS**
- BuildEmptyPayloadNudge unchanged/unused: **PASS**
- NonEmptyPayloadRail unchanged: **PASS**
- Revision 2 no-bypass contract retained: **PASS AS PROPOSAL**
- Production mutation/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision5.md`

## Follow-up

`Scotty2` should obtain independent review of Revision 5, then arrange guarded application and run API9, SCAN1, APP1, PASS1, BOARD1, PA9, CTX13, COMP1, and all retained matrices. Preserve **NOT PROVEN** until source persistence, compilation, static checks, runtime outcomes, attachment counts, and review/delivery evidence are separately confirmed.
