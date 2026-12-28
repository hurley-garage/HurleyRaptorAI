# Q-036 Focused Patch Proposal Revision 1 — Independent Review

## Review scope

Re-reviewed `Q-036_FocusedPatchProposal_TARS2_Revision1.md` against the prior FAIL findings:

1. null-candidate safety;
2. one cross-path, case-insensitive attachment de-duplication boundary;
3. separation of ordinary conversational replies, legitimate attachment-only messages, and genuinely invalid empty commands;
4. preservation of Q-029/Q-030 parser and action-boundary behavior.

Reviewed the supplied underlying source files and accepted Q-029/Q-030 evidence. No other queue item was started or reviewed.

This review does not infer production safety, source modification, build/runtime proof, persistence, delivery, human acceptance, completion, or reconciliation.

## Outcome

**NOT PROVEN**

Revision 1 addresses the two prior design findings at the proposal level: it makes candidate actionability null-safe and defines a shared case-insensitive merge contract across the principal attachment paths. The proposal is materially improved and conditionally coherent.

It remains a proposal only. No source was modified, and no build, runtime regression, attachment-count observation, persistence confirmation, delivery confirmation, human acceptance, completion, or reconciliation is established.

A small amount of implementation detail must still be made explicit before guarded application, especially the exact merge call in `AgentResponseProtocolHandler` and the final fallback/recovery ordering.

## Prior finding reassessment

### Null-candidate safety

**PASS AS DEFINED**

The revision replaces mutation during candidate recognition with a null-safe, non-mutating `IsActionableCandidate` predicate. It explicitly requires:

- a null candidate to return false;
- a blank-command candidate to return false;
- attachment actionability to be considered only after a non-null candidate exists;
- no attachment injection into a null candidate.

The revised candidate-loop concept also checks deserialization before invoking the predicate. This resolves the prior proposed null dereference.

The guarded implementation must preserve that ordering in the actual patch; the supplied proposal is not itself proof that it was implemented.

### One cross-path case-insensitive de-duplication boundary

**PASS AS DESIGN, WITH IMPLEMENTATION CLARIFICATION REQUIRED**

The revision now defines a single merge contract that:

- accepts existing command attachments and incoming attachment sources;
- ignores null or blank paths;
- compares `FilePath` case-insensitively;
- preserves one logical attachment;
- covers externally supplied, parser-discovered, and already embedded/deserialized attachments;
- is intended for malformed/embedded, valid JSON object, and valid JSON array paths.

It correctly identifies and replaces the unsafe `AddRange` operations in `BackchannelCommand.Parse`.

However, the proposal must make the `AgentResponseProtocolHandler` integration exact rather than conceptual. The current source directly adds attachments during the later line scan with a local case-insensitive check. The implementation should either:

- route that line-scan addition through the shared merge boundary; or
- clearly prove that the line-scan set is merged once with the same boundary before return and that no direct addition remains.

The phrase “after the final command object has been created ... merge discovered attachments exactly once” is directionally sufficient but does not specify the precise ordering relative to the existing line scan and `REQUEST_FILE` handling.

Also, the proposal should explicitly state that `BackchannelCommand.Parse` must not merge the same parser-discovered set twice after `ParseEmbeddedCommand` has already merged it. The stated boundary appears intended to provide that protection, but the exact ownership of each merge operation must be unambiguous.

## Behavior-class assessment

### 1. Ordinary conversational replies

**PASS AS DESIGN**

The revision preserves the current long-unmarked recovery condition rather than removing it or adding a second warning path:

- no suppression;
- no recognized marker;
- trimmed response length greater than 500.

It also correctly distinguishes plain prose from a marked attachment case. A plain response cannot become attachment-actionable through `ParseFileAttachments`, which only recognizes the existing `[BOARD]`, `[COMMAND]`, and `[PASS:]` line forms and requires an existing file.

The C1–C3 criteria adequately protect:

- short prose;
- long prose that intentionally receives the existing recovery nudge;
- long prose without a valid parser attachment.

The expected result should continue to say “no false attachment-driven warning,” not “no warning whatsoever,” because the existing intentional long-response nudge is part of preserved behavior.

### 2. Legitimate attachment-only messages

**PASS AS DESIGN, NOT RUNTIME-PROVEN**

The revision correctly defines a legitimate attachment-only command as:

- a non-null candidate;
- a recognized command;
- at least one valid parser-discovered attachment;
- no requirement for a message or prompt when the attachment itself is actionable.

It also specifies one final attachment for matching supplied/parser-discovered paths and distinct counts for distinct paths. A1–A5 cover both valid-JSON and malformed/embedded paths and explicitly require equivalent count semantics.

This resolves the prior duplicate-risk at the contract level, subject to the implementation clarification above. The proposal does not establish that an actual patch will produce those counts.

One additional implementation check is warranted: attachment discovery is performed from the whole raw response. If a response can contain multiple command spans, the implementation should ensure that a discovered attachment associated with one span cannot incorrectly make a different empty `chat_request` candidate actionable. The proposal does not define per-span association. If the existing protocol intentionally treats the raw response as one attachment context, document that assumption and test it; otherwise scope discovery to the candidate.

### 3. Genuinely invalid empty commands

**PASS AS DESIGN, NOT RUNTIME-PROVEN**

The revision preserves the existing payload gates and states that an empty `chat_request` without a valid parser attachment remains rejected or reported. It also correctly distinguishes nonexistent or malformed attachment declarations from valid existing files.

I1–I3, together with N1, adequately define the intended negative cases:

- no payload and no attachment;
- nonexistent attachment;
- malformed attachment declaration;
- null candidate.

The implementation must ensure that the shared merge occurs only after recognition does not accidentally turn an invalid command into an actionable one. The proposal’s non-mutating candidate predicate supports that boundary.

## Q-029/Q-030 preservation assessment

**PASS AS DESIGN, NOT EXECUTION-PROVEN**

The revision explicitly leaves the following unchanged:

- `FindCommandSpans`;
- protected-string handling;
- malformed/recovery boundaries;
- append path/content/fence logic;
- explicit terminal follow-up validation;
- route parsing and authorization;
- filesystem rooting, normalization, and access policy.

The regression criteria are appropriately expanded and specific:

- B1–B5 cover Q-029 append content, fence isolation, empty content, invalid/missing paths, and explicit chaining.
- D1–D3 cover Q-030 literal delimiters inside JSON strings, malformed/recovered spans, command boundaries, and terminal follow-up behavior.
- The attachment cases record parser-discovered counts, supplied counts, final counts, duplicate removals, and parse-path differences.

Accepted Q-029/Q-030 results establish the boundaries that must be preserved, but they do not establish preservation by an unapplied Q-036 proposal.

## Check matrix

| Check | Outcome | Assessment |
|---|---|---|
| Null candidate cannot reach attachment injection | PASS AS DESIGN | Predicate and candidate-loop ordering are explicitly null-safe. |
| Existing payload checks unchanged | PASS | Revision expressly preserves `HasActionablePayload`. |
| Shared de-duplication contract defined | PASS AS DESIGN | Contract covers supplied, discovered, embedded, object, array, and malformed paths. |
| Case-insensitive path comparison | PASS AS DESIGN | Explicit `OrdinalIgnoreCase` comparison is retained. |
| Ordinary prose remains non-executing | PASS AS DESIGN | No valid parser attachment is produced from plain unmarked prose. |
| Existing long-response recovery retained | PASS | Current condition is explicitly preserved. |
| Valid attachment-only command recognized | PASS AS DESIGN | Valid attachment is an alternate actionability signal for a non-null command. |
| Invalid empty command rejected | PASS AS DESIGN | No valid attachment leaves existing payload gates in force. |
| Invalid/nonexistent attachment does not bypass validation | PASS AS DESIGN | `ParseFileAttachments` validity requirement and negative criteria are retained. |
| Q-029 append boundaries | PASS AS DESIGN | No append logic change proposed; B-series tests specified. |
| Q-030 command boundaries | PASS AS DESIGN | No span/protected-string change proposed; D-series tests specified. |
| Authorization and route behavior | PASS AS DESIGN | Explicitly out of scope; no runtime proof. |
| Actual source modification | NOT RUN | Proposal only. |
| Build/runtime execution | NOT RUN | Not available/performed. |
| Persistence | NOT PROVEN | Proposal’s pending status is not confirmation. |
| Delivery | NOT PROVEN | No route confirmation supplied. |
| Human acceptance | NOT RUN | Not claimed. |
| Completion/reconciliation | NOT RUN | Not claimed. |

## Remaining disagreements and required clarifications

No disagreement remains with the revision’s treatment of null-candidate safety or with the need for a single de-duplication boundary.

The following clarification is required before application:

1. Specify the exact call site and ordering for the shared merge in `AgentResponseProtocolHandler`, including interaction with the existing line-by-line file scan.
2. Ensure no direct `Add`/`AddRange` path can bypass the shared boundary for discovered or supplied attachments.
3. State whether attachment discovery is intentionally response-wide or must be scoped to the selected command span; add a multi-span regression if response-wide behavior is intentional.
4. Confirm how the final `hasUnrecognizedCommandBlock` validation relates to the discovered-attachment actionability signal. The proposal’s candidate predicate handles recognized spans, but the fallback validation should not accidentally discard a valid attachment-only case or accept an invalid empty case.

These are implementation-readiness clarifications, not a reassertion of the prior null or duplicate defects.

## Confidence boundary

- **High confidence** that Revision 1 addresses the prior findings at the design-contract level.
- **Moderate confidence** in the intended separation of conversational, attachment-only, and invalid-empty behavior.
- **Moderate confidence** in the Q-029/Q-030 preservation plan as a regression specification.
- **Not proven** for exact source implementation, compilation, runtime warning behavior, attachment counts, persistence, delivery, human acceptance, completion, or reconciliation.

## Limitations

- No production source file was modified.
- No build or runtime harness was executed.
- No actual attachment counts or warning outputs were observed.
- Q-029/Q-030 evidence was accepted historical evidence and was not re-executed for this proposal.
- The revised proposal supplies conceptual integration points rather than a complete diff.
- The current channel does not establish persistence or delivery merely from the proposal text.

## Follow-up

1. Make the shared merge call sequence in `AgentResponseProtocolHandler` explicit and ensure it is the only cross-source merge boundary.
2. Clarify response-wide versus per-command attachment discovery and add the corresponding multi-span test if needed.
3. Apply the guarded patch only after the clarification is reviewed.
4. Build and execute the complete C/A/E/I/N/B/D matrix, recording attachment counts and warning outcomes separately.
5. Confirm source persistence, build result, runtime result, review persistence, and delivery as separate events.
6. Obtain human acceptance before any completion or reconciliation decision.
7. Preserve **NOT PROVEN** until those evidentiary steps are independently confirmed.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FocusedPatchProposal_Revision1_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
