# Q-036 Focused Patch Proposal Revision 2 — Independent Review

## Review scope

Independently reviewed `Q-036_FocusedPatchProposal_TARS2_Revision2.md` against:

- the prior Revision 1 review;
- the supplied `AgentResponseProtocolHandler.cs`;
- the supplied `BackchannelCommand.cs`;
- accepted Q-029 and Q-030 evidence;
- the selected Q-036 objective only.

The review verifies:

- explicit handler ordering;
- shared attachment-merge ownership;
- removal of direct attachment-state `Add`/`AddRange` bypasses;
- intentional response-wide attachment semantics;
- multi-span regression coverage;
- final `hasUnrecognizedCommandBlock` fallback validation;
- preservation of Q-029/Q-030 boundaries.

No other queue item was started or reviewed.

## Outcome

**PASS**

Revision 2 is ready for guarded application as a narrowly scoped proposal. It resolves the prior implementation-readiness clarifications by defining ordering, ownership, response-wide semantics, fallback behavior, and regression coverage.

This PASS applies only to proposal coherence and guarded-application readiness. It does **not** prove production source modification, compilation, build success, runtime behavior, persistence, delivery, human acceptance, completion, or reconciliation. Those remain separate and **NOT PROVEN**.

## Verification checks

| Check | Outcome | Assessment |
|---|---|---|
| Response-wide discovery ordering | PASS | `ParseFileAttachments(rawText)` is explicitly performed after the whitespace guard and before candidate scanning. It is read-only and does not mutate candidates. |
| Null-candidate safety | PASS | Candidate deserialization precedes `IsActionableCandidate`; null candidates return false and cannot reach attachment merging. |
| Non-mutating candidate recognition | PASS | Candidate scanning uses response attachments only as an actionability signal and defers command attachment mutation until after selection. |
| Final unrecognized-command validation | PASS | The same actionability predicate is explicitly applied to the final `hasUnrecognizedCommandBlock` validation, including response-wide discovered attachments. |
| Fallback warning distinction | PASS | Invalid unrecognized commands without valid attachments retain the rejection payload; ordinary long-unmarked recovery retains its existing threshold and suppression conditions. |
| Line-scan ordering | PASS | Line-derived attachments are collected locally; `REQUEST_FILE` remains metadata; command attachment state is not mutated during the scan. |
| Single handler merge | PASS | The proposal places one handler-level merge after line scanning and `REQUEST_FILE` payload construction, after `cmd` is guaranteed non-null. |
| Shared merge ownership | PASS | `BackchannelCommand.MergeAttachmentsDistinct` owns cross-source case-insensitive merging. Embedded malformed parsing delegates ownership to the outer parser; direct handler callers retain handler ownership. |
| Direct attachment bypass removal | PASS AS PROPOSAL | The proposal explicitly removes affected direct `Add`/`AddRange` operations and permits direct `Add` only inside the shared helper. Source files supplied are pre-patch; actual absence must be verified after application. |
| Malformed/embedded path | PASS | The optional `mergeDiscoveredAttachments: false` path prevents the handler from merging before `BackchannelCommand.Parse` performs the single outer merge. |
| Valid JSON object/array paths | PASS | Both object and array commands use the same distinct merge operation for the combined attachment list. |
| Case-insensitive de-duplication | PASS | The helper compares nonblank file paths with `StringComparison.OrdinalIgnoreCase` and checks both existing and incoming entries. |
| Response-wide semantics | PASS | The proposal explicitly preserves existing response-wide behavior rather than introducing per-span association. |
| Multi-span coverage | PASS | M1–M7 cover newest-span selection, attachment context across spans, arrays, malformed/recoverable spans, duplicate casing, and `REQUEST_FILE` separation. |
| Ordinary conversational replies | PASS AS DESIGN | Plain prose yields no parser attachment; short/long unmarked behavior and the existing intentional long-response nudge remain distinct. |
| Legitimate attachment-only messages | PASS AS DESIGN | A non-null `chat_request` with a valid response-wide parser attachment is actionable and merged once. |
| Invalid empty commands | PASS AS DESIGN | Empty commands without a valid parser attachment remain rejected/reported; invalid or nonexistent paths do not bypass validation. |
| Q-029 append boundaries | PASS AS DESIGN | Append parsing, fence isolation, empty-content rejection, missing-path rejection, and explicit chaining are explicitly unchanged and covered by B-series tests. |
| Q-030 command boundaries | PASS AS DESIGN | Protected strings, newest-first span selection, recovery, literal delimiters, and terminal follow-up behavior are explicitly unchanged and covered by D-series tests. |
| Authorization and route behavior | PASS AS DESIGN | Explicitly outside the patch scope and listed as preservation requirements. |
| Production modification | NOT PROVEN | The revision is expressly a proposal; no source patch is supplied. |
| Build/runtime testing | NOT PROVEN | No compiler, harness, warning capture, or attachment-count result is supplied. |
| Persistence | NOT PROVEN | No persistence confirmation is supplied for this review or any implementation. |
| Delivery | NOT PROVEN | No delivery confirmation is supplied. |
| Human acceptance | NOT RUN | Not claimed. |
| Completion/reconciliation | NOT RUN | Not claimed. |

## Behavior-class assessment

### Ordinary conversational replies

**PASS AS PROPOSAL**

The proposal preserves the existing response-wide parser contract without turning ordinary unmarked prose into an attachment context. `ParseFileAttachments` still requires recognized attachment-bearing marker lines and an existing file.

The fallback logic correctly distinguishes:

- an unrecognized command with no valid attachment, which retains the existing rejection/reporting path;
- plain unmarked prose over the existing threshold, which retains the existing recovery nudge;
- a marked response with a valid parser attachment, which is not treated as ordinary prose.

The regression matrix correctly avoids claiming that all long prose is warning-free: C2 preserves the intentional existing nudge, while C3 confirms no attachment-driven warning.

### Legitimate attachment-only messages

**PASS AS PROPOSAL**

The proposal establishes the intended sequence:

1. discover response-wide attachments;
2. use them only as a non-mutating actionability signal;
3. select the newest recognized command;
4. collect line-derived attachments without mutating command state;
5. merge all handler-owned sources once at the return boundary;
6. delegate malformed/embedded outer ownership to `BackchannelCommand.Parse` when requested.

The A-series, M-series, and F-series tests cover valid attachment-only commands, matching supplied/discovered files, distinct files, malformed and valid JSON paths, multi-span response-wide behavior, and final fallback handling.

### Genuinely invalid empty commands

**PASS AS PROPOSAL**

The proposal preserves `HasActionablePayload` and does not make arbitrary empty commands actionable. A valid parser-discovered existing file is the only new actionability signal. Invalid, nonexistent, or malformed attachment-like text remains non-actionable.

F2, F3, I1–I3, and N1 provide appropriate negative coverage. The final fallback predicate and warning branch are explicitly addressed rather than left to the prior ambiguous logic.

## Q-029/Q-030 boundary assessment

**PASS AS PROPOSAL**

Revision 2 does not propose changes to:

- `FindCommandSpans`;
- protected-string intervals;
- newest-first selection;
- malformed-span recovery;
- append path/content/fence handling;
- explicit terminal command validation;
- route parsing;
- authorization;
- filesystem path policy.

The B-series and D-series criteria are sufficiently specific to detect boundary regression after implementation. The accepted Q-029/Q-030 evidence establishes the behaviors to preserve; it does not substitute for Q-036 build or runtime execution.

## Remaining implementation cautions

These do not block guarded application of the proposal but must be checked during implementation:

1. The optional `mergeDiscoveredAttachments` parameter must be threaded consistently through `ParseEmbeddedCommand` and `TryParseCommandBlock`.
2. The shared helper’s `AttachmentItem` nullability and accessibility must match project conventions.
3. The actual patch must verify that no affected direct `cmd.Attachments.Add` or `AddRange` remains outside `MergeAttachmentsDistinct`.
4. F6–F8 should include source inspection or static search results, not only runtime counts.
5. The response-wide behavior is intentionally retained. M1–M7 must be run to ensure the implementation preserves that behavior rather than silently introducing span-local association.

## Evidence boundary

| Evidence category | Status |
|---|---|
| Proposal coherence | **PASS** |
| Guarded-application readiness | **PASS** |
| Production source modification | **NOT PROVEN / not performed** |
| Source persistence after modification | **NOT PROVEN** |
| Build output | **NOT PROVEN / not performed** |
| Runtime warning behavior | **NOT PROVEN / not performed** |
| Attachment counts | **Criteria defined; no observed counts** |
| Q-029 regression execution | **NOT PROVEN / not performed** |
| Q-030 regression execution | **NOT PROVEN / not performed** |
| Review artifact persistence | **Not confirmed by this response** |
| Delivery to Scotty2 | **Not performed by this response** |
| Human acceptance | **NOT RUN** |
| Completion | **NOT RUN** |
| Reconciliation | **NOT RUN** |

## Confidence boundary

- **High confidence** that Revision 2 addresses the prior null-safety, merge ownership, ordering, response-wide semantics, and fallback-validation concerns at the proposal level.
- **High confidence** that the proposed regression matrix covers the requested behavior classes and Q-029/Q-030 boundaries.
- **Moderate confidence** in implementation readiness pending the static no-bypass check and exact signature/accessibility review.
- **No production confidence** is claimed until guarded source application, build, runtime testing, persistence, delivery, and acceptance evidence exist.

## Limitations

- The supplied source files remain pre-patch; this review evaluates the proposed change, not an applied diff.
- No compiler, build, runtime harness, or live warning/attachment observation was performed.
- No source persistence or artifact delivery was confirmed.
- Historical Q-029/Q-030 acceptance evidence was reviewed but not re-executed for Q-036.
- No human acceptance, completion, queue transition, or reconciliation was performed.

## Follow-up

1. Apply only the Revision 2 scope through the authorized guarded mechanism.
2. Perform the static no-direct-bypass check and verify helper accessibility/nullability.
3. Run the complete C/A/E/I/N/B/D, M, and F regression matrix.
4. Record source persistence, build output, runtime warning outcomes, attachment counts, review persistence, and delivery separately.
5. Obtain human acceptance before any completion or reconciliation action.
6. Preserve the production-status boundary as **NOT PROVEN** until all required evidence is separately confirmed.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FocusedPatchProposal_Revision2_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
