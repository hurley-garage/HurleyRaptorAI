# Q-036 Focused Patch Proposal — TARS2 Revision 1

## Scope and authority

- **Queue item:** Q-036 only
- **Objective:** Correct false missing-marker and empty-payload warnings while preserving attachment-only messages and command validation.
- **Production source modified:** No
- **Build/runtime execution:** Not available in this action channel
- **Return destination:** `Scotty2`
- **Outcome:** `NOT PROVEN`

This revision incorporates Spock2’s findings. It is a guarded source-level proposal, not a production patch or runtime result.

## Applied review corrections

1. No attachment helper is called with a null candidate.
2. Attachment recognition and attachment assignment are separate:
   - parser-discovered attachments are used as an actionability signal only after `candidateCmd != null`;
   - attachments are merged into a confirmed command through one case-insensitive de-duplication boundary.
3. The single merge boundary covers:
   - externally supplied attachments;
   - parser-discovered attachments; and
   - attachments already present on an embedded/deserialized command;
   across both valid-JSON and malformed/embedded paths.
4. Existing payload checks remain unchanged.
5. The existing long-unmarked conversational recovery semantics remain unchanged.
6. No command-boundary, append, route, authorization, or follow-up logic is changed.

## Corrected source-level design

### A. `AgentResponseProtocolHandler.cs`

At the start of `TryParseCommandBlock`, after the existing whitespace guard:

```csharp
var discoveredAttachments = ParseFileAttachments(rawText);
```

Use a null-safe actionability predicate. This predicate must not mutate the candidate:

```csharp
static bool IsActionableCandidate(
    BackchannelCommand? candidate,
    IReadOnlyCollection<AttachmentItem> discovered)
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
           || discovered.Count > 0;
}
```

Use it in the command-span candidate loop only after deserialization has produced a non-null candidate. Conceptually:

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

This explicitly satisfies the null-safety requirement. It does not inject attachments into a null candidate and does not alter `HasActionablePayload`.

After the final command object has been created or the fallback object has been created, merge discovered attachments exactly once through the shared de-duplication boundary described below. Do not use an early mutation helper inside candidate recognition.

The fallback logic must preserve the existing long-unmarked recovery condition. Specifically:

- plain unmarked prose remains governed by the existing `!suppressMarkerRecoveryNudge && !hasAnyMarker && rawText.Trim().Length > 500` condition;
- a valid parser-discovered attachment may make a marked attachment-only response actionable;
- a valid attachment must not cause ordinary unmarked prose to become a new command;
- invalid empty commands without a valid attachment remain rejected/reported through the existing path.

### B. `BackchannelCommand.cs`

Introduce one case-insensitive merge boundary for all attachment sources. The exact implementation may be an internal helper or instance method, but its contract must be equivalent to:

```csharp
internal static void MergeAttachmentsDistinct(
    BackchannelCommand command,
    IEnumerable<AttachmentItem> attachments)
{
    command.Attachments ??= new List<AttachmentItem>();

    foreach (var attachment in attachments)
    {
        if (attachment == null ||
            string.IsNullOrWhiteSpace(attachment.FilePath))
        {
            continue;
        }

        if (!command.Attachments.Any(existing =>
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

If nullable annotations make `attachment == null` inapplicable to the project’s `AttachmentItem` type, retain the equivalent path validation without changing behavior.

Use this boundary in every `BackchannelCommand.Parse` return path:

#### Malformed/embedded path

Replace the current unprotected append operation:

```csharp
embeddedCmd.Attachments.AddRange(combinedAttachments);
```

with the shared distinct merge operation.

The `combinedAttachments` input may contain externally supplied and parser-discovered entries; the merge boundary removes case-insensitive duplicates against both entries already attached by `ParseEmbeddedCommand` and entries within the incoming set.

#### Valid JSON object and array paths

Replace each direct:

```csharp
cmd.Attachments.AddRange(attachList);
```

with the same shared distinct merge operation.

This covers both valid JSON root-object and root-array parsing and ensures the externally supplied/parser-discovered combination is deduplicated consistently.

#### Embedded handler path

When `TryParseCommandBlock` attaches parser-discovered files after a command is confirmed, it must use the same shared merge boundary rather than direct `Add`/`AddRange`. This prevents the later malformed/embedded `BackchannelCommand.Parse` merge from creating duplicates.

No direct `AddRange` of attachment sources remains in the affected parse paths.

## Invalid empty-command rule

A `chat_request` is actionable only when one of the existing payload checks succeeds or when at least one valid parser-discovered attachment exists.

Therefore:

- null candidate: never passed to actionability or attachment injection;
- empty command with no valid attachment: remains non-actionable and reported/rejected;
- attachment-only command with an existing valid parser attachment: actionable;
- attachment-like text for a nonexistent or invalid path: not an attachment and does not bypass empty-command rejection.

## Three required behavior classes

### 1. Ordinary conversational replies

- Plain prose remains non-executing.
- Short and long unmarked prose retain current behavior.
- The intentional long-unmarked recovery nudge remains when its existing conditions are met.
- The patch adds no attachment-driven warning to prose without a recognized parser attachment.
- A conversational message containing a recognized marker and an existing file is tested as a marked attachment case, not classified as plain prose.

### 2. Legitimate attachment-only messages

- A recognized valid parser attachment makes a non-null `chat_request` candidate actionable.
- The attachment is merged exactly once.
- Externally supplied and parser-discovered matching files result in one logical attachment using case-insensitive `FilePath` comparison.
- Valid-JSON and malformed/embedded paths produce the same attachment-count semantics.
- No false empty-payload or missing-marker warning is emitted for this legitimate case.

### 3. Genuinely invalid empty commands

- Empty/null payload with no valid attachment remains rejected or reported by the existing command-validation path.
- Invalid, nonexistent, or malformed attachment declarations do not make the command actionable.
- Existing checks for `message`, `prompt`, non-empty `paths`, and non-empty payload `attachments` remain unchanged.

## Regression matrix and executable criteria

| ID | Regression | Expected result |
|---|---|---|
| C1 | Plain short conversational reply | No command execution, no attachment |
| C2 | Long unmarked conversational reply meeting current threshold | Existing intentional recovery nudge remains; no new attachment-driven warning |
| C3 | Long prose containing no valid parser attachment | Same C2 semantics; no command/attachment |
| A1 | Valid attachment-only command with parser-discovered existing file | Actionable command; attachment count 1; no false warning |
| A2 | Externally supplied attachment plus matching parser-discovered attachment | Actionable command; attachment count 1, case-insensitive path comparison |
| A3 | Distinct supplied and discovered attachments | Actionable command; attachment count 2 |
| A4 | Valid JSON command path with supplied/discovered attachments | Same distinct counts as malformed path |
| A5 | Malformed/embedded command path with supplied/discovered attachments | Same distinct counts as valid JSON path |
| E1 | Valid command with `message` payload and no attachment | Existing payload actionability preserved |
| E2 | Valid command with `prompt`, `paths`, or non-empty payload `attachments` | Existing payload actionability preserved |
| I1 | Empty `chat_request` with no attachment | Rejected/non-actionable; existing report preserved |
| I2 | Empty command with nonexistent attachment path | Rejected/non-actionable |
| I3 | Malformed attachment declaration | Rejected/non-actionable unless another existing payload check succeeds |
| N1 | Null deserialization candidate during command-span scan | No null dereference; candidate skipped/recovery preserved |
| B1 | Q-029 append with valid content | Existing append result preserved |
| B2 | Q-029 fenced append close | Fence isolation preserved |
| B3 | Q-029 empty append content | Rejected; nothing appended/executed |
| B4 | Q-029 missing/invalid append path | Rejected; nothing appended/executed |
| B5 | Q-029 explicit terminal chain | Valid explicit follow-up preserved |
| D1 | Q-030 literal delimiters inside JSON strings | Content preserved; no unintended boundary |
| D2 | Q-030 malformed/recovered command spans | Existing recovery preserved |
| D3 | Q-030 command-boundary and terminal follow-up cases | Exactly the existing authorized behavior; no extra execution |

Record separately for every attachment case:

- parser-discovered count;
- externally supplied count;
- final command attachment count;
- case-insensitive duplicate removals;
- valid-JSON versus malformed/embedded path.

## Preservation criteria

- `HasActionablePayload` implementation and payload checks unchanged.
- `FindCommandSpans`, protected-string handling, and recovery boundaries unchanged.
- Append path/content/fence logic unchanged.
- Explicit terminal follow-up validation and execution behavior unchanged.
- Route parsing, authorization, and queue boundaries unchanged.
- No new filesystem rooting, normalization, or access policy.
- No unrelated queue item started or modified.

## Source persistence, build, and runtime evidence

| Evidence | Status |
|---|---|
| Revised proposal persisted | Pending confirmation after this action |
| Production source mutation | NOT RUN |
| Source persistence after mutation | NOT RUN |
| Build output | NOT RUN |
| Focused runtime output | NOT RUN |
| Attachment counts | Criteria defined; no observed counts |
| Q-029 regression execution | NOT RUN |
| Q-030 regression execution | NOT RUN |
| Independent review of this revision | Pending |
| Human acceptance | NOT RUN |
| Completion/reconciliation | NOT RUN |

## Self-check

- Spock2 null-candidate finding applied: **PASS**
- One cross-path case-insensitive de-duplication boundary defined: **PASS**
- Existing payload checks preserved: **PASS**
- Ordinary conversational and intentional long-unmarked recovery semantics preserved: **PASS AS DESIGN**
- Legitimate attachment-only recognition preserved: **PASS AS DESIGN**
- Invalid empty-command rejection preserved: **PASS AS DESIGN**
- Command, append, authorization, and follow-up behavior preserved: **PASS AS DESIGN**
- Production patch applied: **NOT RUN**
- Build/runtime evidence: **NOT RUN**
- Unrelated queue work: **PASS — none started**

## Limitations and blockers

- The current action channel provides artifact persistence and routing markers but no guarded source mutation, compiler, or runtime harness capability.
- No source file was changed.
- No build, warning capture, attachment delivery, or regression execution was performed.
- The proposed shared merge helper requires implementation review for the project’s exact `AttachmentItem` nullability and accessibility conventions.
- No production behavior is claimed.

## Fallout

No fallout observed. No unrelated queue item was started, routed, transitioned, modified, accepted, completed, or reconciled.

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FocusedPatchProposal_TARS2_Revision1.md`

## Return destination

`Scotty2`

## Follow-up

Scotty2 should arrange guarded implementation of this corrected proposal, then record source persistence, build output, runtime results, and attachment counts separately. Preserve `NOT PROVEN` until those evidentiary steps and required independent review are complete.
