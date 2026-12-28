# Q-036 Focused Patch Proposal — TARS2 Revision 2

## Scope and evidence boundary

- **Queue item:** Q-036 only
- **Objective:** Correct false missing-marker and empty-payload warnings while preserving attachment-only messages and command validation.
- **Production source modified:** No
- **Build/runtime execution:** Not available/performed
- **Outcome:** `NOT PROVEN`
- **Return destination:** `Scotty2`

This revision addresses Spock2’s implementation-readiness clarifications with an explicit diff-level ordering proposal. It is not a production patch.

## Design decision: response-wide attachment discovery

The existing implementation discovers parser attachments with `ParseFileAttachments(rawText)` and `BackchannelCommand.Parse` applies the resulting attachment list to each valid JSON command. This proposal preserves that existing **response-wide** behavior rather than introducing per-command-span association.

Consequences that are intentional and must be tested:

- A parser-discovered attachment anywhere in the response is part of the response attachment context.
- In a valid JSON array, the response-wide attachment set is merged into each returned command through the shared de-duplication boundary.
- In embedded/malformed parsing, the selected command span receives the response-wide attachment set.
- A response containing multiple command spans does not use attachment-line proximity to associate a file with one span.
- The selected command remains subject to newest-recognized-span behavior already established by Q-030.

Changing this to per-command association would be a separate behavior change and is outside Q-036.

## One attachment merge boundary

Define one shared case-insensitive merge operation in `BackchannelCommand`:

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

All supplied, parser-discovered, line-scanned, and embedded attachments must enter command attachment state only through this operation.

After the patch, the affected code must contain no direct attachment-source `Add` or `AddRange` calls:

- no `cmd.Attachments.Add(...)`;
- no `cmd.Attachments.AddRange(...)`;
- no `embeddedCmd.Attachments.AddRange(...)`;
- no `command.Attachments.AddRange(...)`.

The only internal `Add` permitted is inside `MergeAttachmentsDistinct`.

## Exact `AgentResponseProtocolHandler` ordering

### 1. Discover response-wide attachments before candidate scanning

At the beginning of `TryParseCommandBlock`, after the existing whitespace guard:

```csharp
var discoveredAttachments = ParseFileAttachments(rawText);
```

This is a read-only discovery step. It must not mutate a candidate.

### 2. Use a null-safe, non-mutating actionability predicate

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

The command-span loop must deserialize first and invoke this predicate only as:

```csharp
var candidateCmd =
    JsonSerializer.Deserialize<BackchannelCommand>(
        candidate,
        JsonOptions);

if (IsActionableCandidate(candidateCmd, discoveredAttachments))
{
    blockContent = candidate;
    foundRecognizedCommandBlock = true;
    break;
}
```

No attachment is injected into `candidateCmd` during this loop. A null candidate cannot reach a merge call.

### 3. Preserve `hasUnrecognizedCommandBlock` fallback validation

After the newest-first span scan:

```csharp
var hasUnrecognizedCommandBlock =
    hadAnyCommandSpan && !foundRecognizedCommandBlock;
```

Deserialize `blockContent` as currently done. For the unrecognized-span validation, use the same predicate:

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

This produces the required distinction:

- `cmd == null`: remains null and enters the existing fallback construction.
- empty `chat_request` with no response-wide valid attachment: fails and is rejected/reported.
- non-null empty `chat_request` with a valid response-wide parser attachment: remains recognized as legitimate attachment-only context.
- non-chat command with a nonblank command field: retains existing command recognition semantics.
- invalid attachment-like text that does not produce a valid existing file: does not make an empty command actionable.

When `cmd == null` is replaced with the fallback `chat_request`, the existing warning branches must be adjusted only as follows:

```csharp
if (hasUnrecognizedCommandBlock &&
    discoveredAttachments.Count == 0)
{
    // Existing unrecognized-command rejection payload.
}
else if (!suppressMarkerRecoveryNudge &&
         !hasAnyMarker &&
         rawText.Trim().Length > 500)
{
    // Existing intentional long-unmarked recovery nudge.
}
```

A valid discovered attachment suppresses the unrecognized empty-command warning only because it is a legitimate attachment-only response context. It does not suppress the ordinary long-unmarked recovery condition for unmarked prose, because ordinary prose produces zero parser attachments.

The existing marker wording, threshold, and suppression semantics remain unchanged.

### 4. Perform the existing line-by-line scan without mutating attachments

After command/fallback selection and correlation initialization, retain the line scan for route fields and `REQUEST_FILE` metadata.

During the scan:

- `REQUEST_FILE` lines remain metadata only;
- `REQUEST_FILE` lines are not passed to `ParseFileAttachments`;
- requested paths continue to populate `requestedFilePaths`;
- file-like lines continue to use the existing `TryExtractFilepath` and `File.Exists` policy;
- discovered line attachments are collected in a local list, not added directly:

```csharp
var lineAttachments = new List<AttachmentItem>();

// Existing line loop:
if (!isRequestFileLine &&
    TryExtractFilepath(trimmedLine, out var filePath) &&
    File.Exists(filePath))
{
    lineAttachments.Add(AttachmentItem.FromFile(filePath));
}
```

No command attachment mutation occurs inside this loop.

### 5. Process `REQUEST_FILE` payload metadata

Keep the current post-loop behavior:

```csharp
if (requestedFilePaths.Count > 0 && cmd.Payload == null)
{
    cmd.Payload = ... paths = requestedFilePaths ...;
}
```

This remains separate from attachment discovery and does not convert `REQUEST_FILE` metadata into an `AttachmentItem`.

### 6. Merge exactly once at the handler return boundary

After the line scan and after `REQUEST_FILE` payload construction, merge all handler-owned attachment sources in one call:

```csharp
var handlerAttachments =
    discoveredAttachments.Concat(lineAttachments);

BackchannelCommand.MergeAttachmentsDistinct(
    cmd,
    handlerAttachments);
```

This is the only handler-level merge. It occurs after `cmd` is guaranteed non-null and after all metadata parsing is complete.

Because `discoveredAttachments` is response-wide and already includes the existing parser-discovery behavior, line-scanned entries are normally duplicates. The shared boundary removes them case-insensitively. No direct `Add` remains.

## Exact `BackchannelCommand.Parse` ownership and call sequence

To prevent the malformed/embedded path from merging the same parser-discovered set twice, add an internal option to the embedded parser path:

```csharp
internal static BackchannelCommand? ParseEmbeddedCommand(
    string rawText,
    string senderName,
    bool suppressMarkerRecoveryNudge = false,
    bool mergeDiscoveredAttachments = true)
```

Thread this option to `TryParseCommandBlock`.

### Malformed/embedded path

In `BackchannelCommand.Parse`:

1. Discover `extractedAttachments = ParseFileAttachments(json)`.
2. Build `combinedAttachments` from externally supplied plus parser-discovered attachments.
3. Call:

```csharp
var embeddedCmd =
    AgentResponseProtocolHandler.ParseEmbeddedCommand(
        json,
        "Agent",
        suppressMarkerRecoveryNudge: false,
        mergeDiscoveredAttachments: false);
```

4. If non-null, merge `combinedAttachments` once:

```csharp
MergeAttachmentsDistinct(embeddedCmd, combinedAttachments);
```

When `mergeDiscoveredAttachments` is false, the handler still uses the response-wide discovery set for candidate actionability and line processing but does not perform its final handler merge. `BackchannelCommand.Parse` owns the one final merge for this path.

### Direct handler/normal embedded callers

All callers that need the handler-returned command directly use the default `mergeDiscoveredAttachments: true`. The handler performs its single final merge before returning.

### Valid JSON object and array paths

For valid JSON:

1. Build the existing externally supplied plus parser-discovered `attachList`.
2. Deserialize each object/array element.
3. For each non-null command, call:

```csharp
MergeAttachmentsDistinct(cmd, attachList);
```

Replace both existing direct `cmd.Attachments.AddRange(attachList)` calls.

This gives one common merge boundary for:

- malformed/embedded commands;
- valid JSON root objects;
- valid JSON root arrays;
- externally supplied attachments;
- parser-discovered attachments;
- attachments already embedded on the command.

## Multi-span and discovery regressions

Because response-wide semantics are intentionally preserved, add these tests:

| ID | Input | Expected |
|---|---|---|
| M1 | Two command spans, one parser attachment line elsewhere in the response | Newest recognized command is selected under existing Q-030 rules; selected command receives the response-wide attachment once |
| M2 | Two valid JSON spans and one matching supplied/parser-discovered file | Selected embedded command has one attachment; no duplicate |
| M3 | Valid JSON root array with two commands and one response-wide parser attachment | Both returned commands receive one logical attachment, matching existing response-wide contract |
| M4 | First span empty, second span valid, attachment line elsewhere | Newest valid span remains selected; attachment count is one |
| M5 | One span malformed, later span recoverable, attachment line elsewhere | Existing recovery/newest-span behavior preserved; selected command receives response-wide attachment once |
| M6 | Multiple identical attachment lines with case differences | Final attachment count is one |
| M7 | `REQUEST_FILE` line plus parser attachment line | `REQUEST_FILE` contributes only payload path metadata; only the valid parser attachment contributes to attachment count |

These tests explicitly distinguish response-wide behavior from a hypothetical per-span implementation. No per-span association is introduced by this proposal.

## Regression additions and criteria

Retain all prior C/A/E/I/N/B/D tests and add:

- **F1 — final fallback with valid attachment:** `hasUnrecognizedCommandBlock == true`, empty `chat_request`, valid parser attachment present; command is not discarded and final count is one.
- **F2 — final fallback with no attachment:** same empty command without valid attachment; command remains rejected/reported.
- **F3 — final fallback with invalid attachment declaration:** nonexistent/malformed file path; command remains rejected/reported.
- **F4 — null candidate:** deserialization returns null; no merge invocation and no null dereference.
- **F5 — line scan ordering:** line-derived attachment is collected, `REQUEST_FILE` metadata is processed, then one final distinct merge occurs.
- **F6 — no direct bypass:** source inspection confirms no affected direct attachment `Add`/`AddRange` remains outside `MergeAttachmentsDistinct`.
- **F7 — malformed path ownership:** handler merge disabled for `BackchannelCommand.Parse` embedded call; outer parser performs exactly one final distinct merge.
- **F8 — valid object/array ownership:** each command receives one distinct merge of `attachList`.
- **F9 — multi-span response-wide semantics:** M1–M7 pass with recorded supplied, discovered, duplicate-removed, and final counts.

Continue to run the previously specified:

- plain and long conversational replies with intentional recovery semantics;
- valid attachment-only commands;
- supplied-plus-discovered duplicates;
- invalid empty and invalid attachment declarations;
- malformed embedded parsing;
- Q-029 append, fence, empty-content, missing-path, and explicit-chain cases;
- Q-030 literal-delimiter, recovery, boundary, and follow-up cases.

## Preservation requirements

- `HasActionablePayload` payload checks remain unchanged.
- `FindCommandSpans`, protected-string handling, newest-first selection, and recovery remain unchanged.
- Append parsing, fence isolation, empty-content rejection, missing-path rejection, and explicit chaining remain unchanged.
- Route validation, authorization, and follow-up dispatch remain unchanged.
- Existing filesystem path policy remains unchanged.
- No unrelated queue item is started or modified.

## Evidence state

| Evidence | Status |
|---|---|
| Revised proposal persisted | Pending confirmation after this action |
| Production source mutation | NOT RUN |
| Source persistence after mutation | NOT RUN |
| Build output | NOT RUN |
| Runtime warning results | NOT RUN |
| Attachment counts | Criteria defined; no observed counts |
| Q-029 regressions | NOT RUN |
| Q-030 regressions | NOT RUN |
| Independent review | Pending |
| Human acceptance | NOT RUN |
| Completion/reconciliation | NOT RUN |

## Self-check

- Exact handler ordering relative to line scan and `REQUEST_FILE`: **PASS AS PROPOSAL**
- Null candidate cannot reach merge: **PASS AS PROPOSAL**
- No direct attachment-source `Add`/`AddRange` bypass: **PASS AS PROPOSAL**
- Cross-path case-insensitive de-duplication: **PASS AS PROPOSAL**
- Response-wide semantics explicitly stated and multi-span tests added: **PASS AS PROPOSAL**
- Final `hasUnrecognizedCommandBlock` validation specified: **PASS AS PROPOSAL**
- Ordinary conversational and intentional long-unmarked recovery preserved: **PASS AS PROPOSAL**
- Invalid empty commands remain rejected: **PASS AS PROPOSAL**
- Production patch/build/runtime: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Limitations and blockers

- No production source mutation capability was available or used.
- No compiler or runtime harness was available or run.
- No attachment counts, warning outputs, or source-persistence result were observed.
- The optional `mergeDiscoveredAttachments` parameter and shared helper require implementation review against project accessibility and nullable conventions.
- The response-wide behavior is preserved intentionally but may expose a protocol-level association limitation; changing that behavior is outside Q-036.

## Fallout

None observed. No other queue item was started, routed, modified, transitioned, accepted, completed, or reconciled.

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FocusedPatchProposal_TARS2_Revision2.md`

## Follow-up

`Scotty2` should review this complete ordering and diff-level proposal, then arrange guarded implementation and execute the full regression matrix. Preserve `NOT PROVEN` until source persistence, build output, runtime results, attachment counts, and independent review are separately confirmed.
