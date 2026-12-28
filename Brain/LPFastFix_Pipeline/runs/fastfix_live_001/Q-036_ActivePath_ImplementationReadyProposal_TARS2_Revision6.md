# Q-036 Active-Path Compile-Level Proposal — TARS2 Revision 6

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Production source mutation:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

This revision closes the Revision 5 call-site migration, protected-state, and APPEND ownership gaps.

## 1. Complete `FindCommandSpans` migration

The scanner return type is:

```csharp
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

The complete source caller inventory is:

1. `TryParseCommandBlock`
2. `TryExtractSingleTerminalCommandJson`
3. scanner tests and any internal test helpers

No caller may treat the result as `List<CommandSpan>`.

### `TryParseCommandBlock`

Replace list semantics:

```csharp
var commandSpans = FindCommandSpans(rawText);

for (var i = commandSpans.Count - 1; i >= 0; i--)
{
    var span = commandSpans[i];
}
```

with:

```csharp
var commandScan = FindCommandSpans(rawText);

for (var i = commandScan.Spans.Count - 1; i >= 0; i--)
{
    var span = commandScan.Spans[i];
}
```

Use:

```csharp
var hadAnyCommandSpan =
    commandScan.Spans.Count > 0;

var hasMalformedCommandOpening =
    commandScan.HasMalformedOpening;
```

### `TryExtractSingleTerminalCommandJson`

Replace the current list-based implementation:

```csharp
var spans = FindCommandSpans(trailingText);

if (spans.Count != 1)
    return false;

var span = spans[0];
```

with:

```csharp
var commandScan =
    FindCommandSpans(trailingText);

if (commandScan.Spans.Count != 1)
    return false;

var span =
    commandScan.Spans[0];
```

The remaining checks remain unchanged:

```csharp
if (span.ContentStart !=
        firstNonWhitespace + openMarker.Length ||
    trailingText[span.EndExclusive..]
        .Trim()
        .Length != 0)
{
    return false;
}

candidateJson =
    trailingText[span.ContentStart..(
        span.ContentStart + span.ContentLength)]
        .Trim();

return candidateJson.Length > 0;
```

This preserves Q-029 explicit terminal extraction and Q-030 command-span semantics.

## 2. Concrete scanner contract and protected-state boundary

### Records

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
    IReadOnlyList<ProtectedStringInterval>
        ProtectedStringIntervals)
{
    public bool HasMalformedOpening =>
        MalformedOpeningIndices.Count > 0;
}
```

### Protected-state meaning

`ProtectedStringIntervals` are not a general raw-response JSON string map.

They represent only string intervals discovered while scanning a specific command candidate with `TryScanCommandCandidate`.

Therefore:

- a marker inside an active candidate JSON string is protected;
- those intervals are retained in the result after that candidate scan;
- a marker before the first successful span is protected only if it is encountered inside an active candidate scan that records the interval;
- arbitrary JSON-like prose before any candidate scan does not receive presumed protection;
- marker-like text inside a failed candidate is protected only until the scanner’s actual lexical state reaches an outside-string recovery opening or end-of-input;
- a failed candidate’s recorded intervals are retained in the result, but they do not create a global raw-response protection map;
- later candidates are scanned with their own fresh lexical state and their own intervals;
- an unmatched quote in a candidate prevents recovery into later markers and records the candidate opening as malformed;
- a recovery opening outside the failed candidate’s active string is recorded and becomes the next scan position;
- markers in ordinary prose outside protected candidate strings remain subject to the accepted Q-030 non-line-anchored scanner semantics.

This deliberately avoids overclaiming that all JSON-looking content in the entire response is protected.

### Scanner implementation contract

```csharp
internal static CommandScanResult FindCommandSpans(
    string rawText)
{
    const string openMarker = "[COMMAND]";
    const string closeMarker = "[/COMMAND]";

    var spans = new List<CommandSpan>();
    var malformedOpenings = new List<int>();
    var recoveryOpenings = new List<int>();
    var protectedStrings =
        new List<ProtectedStringInterval>();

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
            nextSearch =
                opening + openMarker.Length;
            continue;
        }

        if (TryScanCommandCandidate(
                rawText,
                opening + openMarker.Length,
                openMarker,
                closeMarker,
                out var span,
                out var candidateStrings,
                out var recoveryOpening))
        {
            spans.Add(span);
            protectedStrings.AddRange(candidateStrings);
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

        // An unmatched quote or end-of-input prevents
        // unsafe resynchronization.
        break;
    }

    return new CommandScanResult(
        spans,
        malformedOpenings,
        recoveryOpenings,
        protectedStrings);
}
```

Selection remains newest-first over `result.Spans`. Malformed state is diagnostic state only; it does not supersede a later actionable valid span.

## 3. Marker classification and Q-030 preservation

### Command markers

Do not add line anchoring to `FindCommandSpans`.

The accepted Q-030 behavior remains:

- balanced `[COMMAND]...[/COMMAND]` spans may begin anywhere outside the scanner’s protected intervals;
- literal marker text inside an active candidate JSON string is not a close or recovery marker;
- newest valid span wins;
- malformed openings are recorded without changing valid-span selection.

A balanced command-looking block in prose is protocol content under the existing Q-030 contract. This proposal does not silently redefine it as ordinary prose.

### APPEND

Use the existing line-anchored APPEND match and fence-aware close finder.

### REQUEST_FILE

Use the existing trimmed line-start metadata handling. REQUEST_FILE remains metadata and is not passed to `ParseFileAttachments`.

### PASS

Use a trimmed line scan for valid and malformed PASS lines. Command spans are selected before PASS fallback interpretation.

### BOARD

Use the existing trimmed line-start attachment behavior:

- valid existing BOARD file: attachment context;
- missing BOARD file: null before generic fallback;
- protected/inactive prose BOARD text: not independently extracted.

## 4. APPEND attachment ownership and ordering

The APPEND branch must not precede attachment discovery.

At the start of `TryParseCommandBlock`, after the whitespace guard:

```csharp
var discoveredAttachments =
    ParseFileAttachments(rawText);
```

This list is the complete response-wide line-derived attachment set under the existing parser contract.

### Valid APPEND

1. Discover attachments.
2. Parse APPEND path/content/fence.
3. Extract the optional terminal follow-up exactly as before.
4. Construct the `append_file` command.
5. If `mergeDiscoveredAttachments` is true, merge `discoveredAttachments` through `MergeAttachmentsDistinct`.
6. Return the append command.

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

if (mergeDiscoveredAttachments)
{
    BackchannelCommand.MergeAttachmentsDistinct(
        appendCommand,
        discoveredAttachments);
}

return appendCommand;
```

### Invalid APPEND

1. Discover attachments before APPEND validation.
2. Construct the existing invalid-append diagnostic.
3. If handler ownership is enabled, merge discovered attachments through the shared helper.
4. Return the diagnostic.
5. Do not append and do not execute the terminal follow-up.

This ensures line-derived attachments are not silently omitted before either APPEND early return.

### Outer Backchannel ownership

When `BackchannelCommand.Parse` calls:

```csharp
ParseEmbeddedCommand(
    json,
    "Agent",
    context,
    mergeDiscoveredAttachments: false)
```

the handler performs no APPEND attachment merge. The outer `BackchannelCommand.Parse` call then merges its combined supplied/parser-discovered set exactly once.

Thus:

- direct handler callers own the APPEND merge;
- outer malformed/embedded `BackchannelCommand.Parse` owns the APPEND merge;
- no APPEND path is merged twice;
- no command attachment bypass exists.

### Terminal follow-up

`TryExtractSingleTerminalCommandJson` uses `CommandScanResult.Spans` and otherwise remains unchanged. `followUpCommand` remains payload data, and `HandleAppendFileCommandAsync` remains responsible for the existing direct follow-up execution.

## 5. Exact signatures and caller migration

### Public context

```csharp
public enum EmbeddedResponseContext
{
    OrdinaryConversation,
    NormalAcknowledgment,
    BootAcknowledgment,
    ActionExpected,
    ExplicitBackchannel
}
```

### `AgentResponseProtocolHandler`

```csharp
public AgentResponseProtocolHandler(
    Action<AttachmentItem> attachFile,
    Func<Task> sendNextTurn)
    : this(
        attachFile,
        (EmbeddedResponseContext _) =>
            sendNextTurn())
{
}

public AgentResponseProtocolHandler(
    Action<AttachmentItem> attachFile,
    Func<EmbeddedResponseContext, Task>
        sendNextTurn)
```

```csharp
public async Task ProcessResponseAsync(
    string response,
    bool waitForFollowUp = false,
    EmbeddedResponseContext context =
        EmbeddedResponseContext.ActionExpected)
```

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
        suppressMarkerRecoveryNudge:
            suppressMarkerRecoveryNudge);
}
```

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    EmbeddedResponseContext context,
    bool mergeDiscoveredAttachments = true,
    bool suppressMarkerRecoveryNudge = false)
```

### `AgentViewModel`

```csharp
public async Task SendMessageAsync(
    string text,
    bool waitForFollowUp = false,
    EmbeddedResponseContext responseContext =
        EmbeddedResponseContext.OrdinaryConversation)
```

Constructor callback:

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

Active response parser call:

```csharp
var effectiveContext =
    text.StartsWith(
        AgentBackchannelCommandHandler
            .BootIdentityPromptMarker,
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

```csharp
private readonly Func<
    string,
    bool,
    EmbeddedResponseContext,
    Task> _sendMessage;
```

Constructor parameter uses the same type.

Every `_sendMessage` call receives a third argument:

- append continuation: `ActionExpected`;
- route rejection: `ActionExpected`;
- chat feedback: `ActionExpected`;
- file failure: `ActionExpected`;
- replace acknowledgment: `ActionExpected`;
- queue-transition acknowledgment: `ActionExpected`;
- load-artifact feedback: `ActionExpected`;
- do_job prompt: `ActionExpected`;
- load-current-artifact continuation: `ActionExpected`;
- boot identity: `BootAcknowledgment`.

### `BackchannelCommand.Parse`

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

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments,
    EmbeddedResponseContext context)
```

Malformed/embedded parsing calls the handler with merge ownership disabled and performs one outer shared merge.

Valid JSON object/array parsing performs one shared merge per command.

### `SendBackchannelMessageAsync`

Text document:

```csharp
var commands =
    BackchannelCommand.Parse(
        text,
        attachmentsList,
        EmbeddedResponseContext.ExplicitBackchannel);
```

Attached-file document:

```csharp
var commands2 =
    BackchannelCommand.Parse(
        json,
        attachments: null,
        context: EmbeddedResponseContext.ExplicitBackchannel);
```

Retain the separate file-content loop and deduplicate pending file reads with a case-insensitive path set.

## 6. Protected-state test boundary

Add explicit tests documenting the actual, limited protection model:

| Scenario | Expected |
|---|---|
| Marker inside active candidate JSON string | Protected; not close/recovery |
| Marker before first successful span but outside any active candidate string | Not presumed protected; scanner semantics determine result |
| Marker inside a failed candidate before an outside-string recovery opening | Protected only while lexical scan is inside the string; recovery opening is recorded |
| Marker inside a failed candidate with unmatched quote | No later resynchronization |
| Marker in later candidate string | Protected by that candidate’s own intervals |
| Marker after a completed span | Evaluated by later scan state, not by a global raw map |
| Multiple malformed/valid spans | All scan state returned; newest actionable valid span wins |

## 7. Required new tests

### API9

Corrected compatibility wrapper compiles with named arguments.

### API10

Static/source inspection confirms every `FindCommandSpans` caller uses `CommandScanResult.Spans`, including `TryExtractSingleTerminalCommandJson`.

### SCAN1

Basic malformed, recovery, protected-string, and newest-span cases.

### SCAN2

`TryExtractSingleTerminalCommandJson`:

- one terminal span succeeds;
- multiple spans fail;
- a malformed opening plus one valid terminal span uses `Spans`;
- literal delimiters inside terminal JSON strings remain protected;
- Q-029 explicit-chain behavior remains unchanged.

### SCAN3

Protected-state boundary cases before first successful span, inside failed candidates, later candidates, unmatched quotes, and recovery openings. Expected results must match the bounded scanner contract and must not claim global raw-response protection.

### APP1

Valid APPEND with no attachments, BOARD/COMMAND/PASS-discovered attachment, and terminal follow-up.

### APP2

Line-derived attachments are included before both valid and invalid APPEND early returns:

- valid APPEND receives discovered attachments through the shared helper;
- invalid APPEND diagnostic receives discovered attachments only when handler ownership is enabled;
- outer malformed/embedded `BackchannelCommand.Parse` owns the merge when handler ownership is disabled;
- no duplicate attachment appears after outer merge;
- terminal follow-up payload is unchanged.

### PASS1

Valid/malformed line PASS, PASS inside protected command JSON, non-line-anchored command precedence, and literal PASS text.

### BOARD1

Valid BOARD file, missing BOARD file, duplicate paths, protected BOARD, and BOARD plus balanced COMMAND.

### PA9

Pending attachments are passed once to text parsing; file-content parsing receives null; duplicate pending paths are read once; text and file documents remain distinct.

### CTX13

Every `_sendMessage` call supplies an explicit context.

### CTX14

The complete context path is verified:

```text
handler call
→ _sendMessage(text, wait, context)
→ AgentViewModel.SendMessageAsync(..., responseContext: context)
→ effective boot override
→ ParseEmbeddedCommand(..., context)
```

Verify boot identity, append continuation, route rejection, file failure, replace acknowledgment, queue acknowledgment, load-artifact feedback, do_job prompt, and load-current-artifact continuation.

### COMP1

No command attachment `Add`/`AddRange` remains outside `MergeAttachmentsDistinct`.

Retain all prior API, marker, caller, C/A/E/I/N/B/D, M1–M7, F1–F9, Q-029, Q-030, and rail matrices.

## Evidence boundaries

| Evidence | Status |
|---|---|
| All `FindCommandSpans` callers migrated in proposal | Defined |
| `TryExtractSingleTerminalCommandJson` migration | Defined |
| Protected-state boundary | Explicitly bounded |
| APPEND valid/invalid early-return ownership | Defined |
| API9/API10 | Criteria defined; not run |
| SCAN1/SCAN2/SCAN3 | Criteria defined; not run |
| APP1/APP2 | Criteria defined; not run |
| PASS1/BOARD1 | Criteria defined; not run |
| PA9/CTX13/CTX14 | Criteria defined; not run |
| COMP1 | Criteria defined; not run |
| Production source mutation | NOT RUN |
| Compilation/build | NOT RUN |
| Runtime | NOT RUN |
| Persistence/delivery | NOT PROVEN |
| Human acceptance/completion/reconciliation | NOT RUN |

## Limitations and blockers

- No source mutation, static search, compiler, build, or runtime harness is available.
- This is compile-level by explicit signatures and caller migration, not compiler-proven.
- Protected-string intervals are candidate-scan intervals, not a general raw-response JSON map.
- The supplied source remains pre-patch and retains the direct attachment mutations targeted by COMP1.
- Repository-wide caller absence for `BuildEmptyPayloadNudge` remains unproven.

## Self-check

- All `FindCommandSpans` callers migrated: **PASS AS PROPOSAL**
- Terminal command extraction uses `.Spans`: **PASS AS PROPOSAL**
- Protected-state scope bounded without overclaiming: **PASS**
- APPEND line-derived attachment inclusion defined: **PASS AS PROPOSAL**
- APPEND outer ownership/nonduplication defined: **PASS AS PROPOSAL**
- API10/SCAN2/SCAN3/APP2/CTX14 added: **PASS**
- Prior matrices retained: **PASS**
- BuildEmptyPayloadNudge unchanged: **PASS**
- NonEmptyPayloadRail unchanged: **PASS**
- Revision 2 no-bypass rules retained: **PASS AS PROPOSAL**
- Production mutation/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision6.md`

## Follow-up

`Scotty2` should obtain independent review of Revision 6, then arrange guarded application and execute API9/API10, SCAN1–SCAN3, APP1/APP2, PASS1, BOARD1, PA9, CTX13/CTX14, COMP1, and all retained matrices. Preserve **NOT PROVEN** until source persistence, compilation, static checks, runtime outcomes, attachment counts, and review/delivery evidence are separately confirmed.
