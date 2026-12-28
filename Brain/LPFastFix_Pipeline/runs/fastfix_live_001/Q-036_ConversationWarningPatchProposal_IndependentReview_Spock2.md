# Q-036 Extended Conversation-Warning Proposal — Independent Review

## Review scope

Independently reviewed `Q-036_ConversationWarningPatchProposal_TARS2.md` against:

- the supplied `AgentResponseProtocolHandler.cs`;
- the supplied `BackchannelCommand.cs`;
- `Q-036_FocusedPatchProposal_Revision2_IndependentReview_Spock2.md`;
- `Q-036_Implementation_Evidence_TARS2.md`;
- accepted Q-029/Q-030 evidence;
- the selected Q-036 objective only.

The review addresses:

- ordinary reports without false recovery warnings;
- normal acknowledgments without bogus empty-payload warnings;
- legitimate attachment-only actionability;
- invalid explicit empty-command rejection/reporting;
- retained Revision 2 merge and no-bypass behavior;
- context propagation;
- explicit-marker validation at the `BuildEmptyPayloadNudge` call site;
- preservation of intentional `ActionExpected` recovery;
- required regression criteria.

No other queue item was started or reviewed.

## Outcome

**FAIL**

The proposal identifies credible causes and has a sound high-level context-based direction, but it is not implementation-ready as written. Critical source-level details are missing or inconsistent:

1. the actual `BuildEmptyPayloadNudge` caller is not supplied or identified;
2. the proposed context is not shown propagated through all relevant callers, especially `BackchannelCommand.Parse`;
3. the required explicit-command predicate is underspecified and excludes some malformed explicit-marker cases;
4. the proposal does not define the exact downstream distinction between an invalid explicit command and an ordinary parser result;
5. the Revision 2 no-bypass behavior is restated but remains unimplemented and unverified.

Production mutation, build/runtime proof, persistence, delivery, human acceptance, completion, and reconciliation remain separately **NOT PROVEN**.

## Source-level cause assessment

### Ordinary report fallback

**PASS**

The supplied source supports the stated cause. `TryParseCommandBlock` currently creates a fallback `chat_request` when no command is parsed. `ParseEmbeddedCommand` returns that non-null fallback, and `ProcessResponseAsync` treats any non-null result as sufficient to schedule `_sendNextTurn`.

For long unmarked text, the fallback also creates the existing marker-recovery payload when the current length, marker, and suppression conditions are met. The source does not currently distinguish an ordinary report from an action-expected response.

### Normal acknowledgment and empty-payload handling

**PASS WITH LIMITATION**

The supplied source confirms that ordinary non-command content is represented as a command-shaped fallback. However, the supplied files do not contain any call to `BuildEmptyPayloadNudge`. Therefore, the proposal’s assertion that a normal acknowledgment can reach that nudge is plausible but not independently source-established from the supplied call graph.

The proposal must identify and attach the actual downstream caller or handling method that invokes `BuildEmptyPayloadNudge`, then define the exact data it receives from parsing. Without that, the requested explicit-marker restriction cannot be independently verified.

### Attachment actionability

**PASS AS CONTINUATION OF REVISION 2**

The proposal correctly retains the Revision 2 principle that a valid parser-discovered attachment can make a non-null `chat_request` actionable without a message or prompt. It also correctly avoids using conversation context as a replacement for attachment validation.

The proposal must still ensure that context suppression cannot null out a legitimate attachment-only result. Its intended ordering does this only when `discoveredAttachments.Count > 0`, but that behavior requires implementation and runtime verification.

## Context propagation assessment

**FAIL / INCOMPLETE**

The proposed `ResponseHandlingContext` is a reasonable contract:

- `ActionExpected` retains intentional recovery;
- `OrdinaryConversation` suppresses recovery and empty-payload warnings;
- `NormalAcknowledgment` suppresses those warnings unless an explicit command marker exists.

However, the propagation contract is incomplete.

### Missing caller inventory

The proposal changes `ProcessResponseAsync` and `ParseEmbeddedCommand`, but does not identify every caller that must pass context. In particular:

- `ProcessResponseAsync` currently calls `TryParseCommandBlock` directly;
- `BackchannelCommand.Parse` currently calls `ParseEmbeddedCommand(json, "Agent")` without context;
- any other internal or external caller of `ParseEmbeddedCommand` is not enumerated;
- no source-level mechanism is shown for determining whether a caller is processing an ordinary report, acknowledgment, or action-expected response.

A default of `ActionExpected` preserves compatibility but also preserves the false-warning behavior for any unupdated ordinary-report or acknowledgment caller. The proposal therefore cannot be called implementation-ready until the caller inventory and propagation rules are explicit.

### Context ownership

The proposal does not establish which layer owns the context. It should specify whether:

- the upstream response dispatcher supplies it;
- `ProcessResponseAsync` is the sole context boundary;
- `BackchannelCommand.Parse` accepts and forwards it;
- `ParseEmbeddedCommand` accepts it only for direct callers; or
- a separate command-processing layer handles the distinction.

Without a defined owner, ordinary acknowledgments can still enter the default `ActionExpected` path.

## Explicit-marker and `BuildEmptyPayloadNudge` validation

**FAIL / INSUFFICIENTLY DEFINED**

The proposed call-site condition is:

```csharp
if (hasExplicitMarker &&
    hadAnyCommandSpan &&
    commandIsExplicitlyInvalidEmpty)
{
    return BuildEmptyPayloadNudge(senderName, correlationId);
}
```

This is directionally correct but not sufficient as a source-level contract.

### Actual call site missing

No supplied source shows where `BuildEmptyPayloadNudge` is called. The proposal must identify the exact method and provide the required inputs or helper contract. A statement that the call site “must require” these conditions is not proof that the call site can evaluate them.

### `commandIsExplicitlyInvalidEmpty` undefined

The proposal does not define this predicate. It must explicitly mean something equivalent to:

- a command span or other explicit command marker was present;
- the candidate command is a `chat_request`;
- existing payload checks fail;
- no valid attached or parser-discovered attachment exists;
- the response is not a valid attachment-only command;
- the command is not a valid non-chat command;
- the result is not merely ordinary conversation or a normal acknowledgment.

It must not be inferred solely from `!HasActionablePayload`, because that would recreate the original bogus-nudge problem.

### Malformed explicit marker mismatch

`hadAnyCommandSpan` is described as `FindCommandSpans(rawText).Count > 0`. An unmatched or malformed `[COMMAND]` marker may produce no command span. Under the proposed condition, such a response has an explicit marker but `hadAnyCommandSpan == false`, so `BuildEmptyPayloadNudge` would not be called.

That may be intentional, but it conflicts with CW7’s expected “explicit invalid-command reporting” unless another source path handles malformed markers. The proposal must choose and document one behavior:

- validate/report malformed explicit markers through a separate marker-recovery path; or
- limit the nudge strictly to balanced command spans and change CW7 accordingly.

### Marker-classification completeness

`HasExplicitActionMarker` recognizes:

- `[APPEND_TO]:`;
- `[REQUEST_FILE]:`;
- `[COMMAND]`;
- `[PASS:`.

The existing attachment parser also recognizes `[BOARD]`. The proposal must state whether `[BOARD]` is an explicit protocol marker for this context contract. If it is, the helper is incomplete. If it is metadata only, document why a valid `[BOARD]` attachment context does not qualify as explicit command context.

The helper also should use the same marker definitions and escaping conventions as the established parser rather than creating a parallel marker taxonomy without a compatibility test.

## Behavior-class assessment

### Ordinary conversational reports

**PASS AS DESIGN / NOT READY**

The intended behavior is correct:

- `OrdinaryConversation` returns `null` for unmarked prose;
- no follow-up is scheduled;
- no marker-recovery warning is emitted;
- no empty-payload warning is emitted;
- no attachment or command execution occurs.

The proposal correctly avoids keyword heuristics and preserves the intentional `ActionExpected` recovery branch.

It is not ready because the proposal does not show how actual ordinary-report callers pass `OrdinaryConversation`, and the default remains `ActionExpected`.

### Normal acknowledgments

**PASS AS DESIGN / NOT READY**

The intended behavior is also correct:

- unmarked acknowledgments return `null`;
- no follow-up is scheduled;
- no recovery or empty-payload warning is emitted;
- an acknowledgment containing an explicit command marker enters explicit validation.

The same propagation gap applies. No actual acknowledgment caller is identified, and no source-level call graph proves that acknowledgments will not use the default `ActionExpected`.

### Legitimate attachment-only messages

**PASS AS DESIGN**

The proposal preserves Revision 2 actionability and merge requirements:

- candidate recognition remains null-safe;
- response-wide valid attachments remain an actionability signal;
- attachment-only commands are not treated as ordinary conversation;
- the empty-payload nudge must not run for valid attachment-only messages;
- Revision 2’s shared merge/no-bypass behavior remains required.

Runtime actionability and final attachment counts remain unproven.

### Genuinely invalid explicit empty commands

**PASS AS INTENT / NOT READY**

The proposal correctly preserves rejection/reporting for explicit empty commands and does not suppress invalid-command handling merely because conversation suppression is enabled.

However, the exact distinction is not implementable from the proposal until `commandIsExplicitlyInvalidEmpty` and the actual nudge caller are defined. The malformed-marker case is also unresolved.

## Revision 2 merge and no-bypass preservation

**PASS AS PRESERVED DESIGN / NOT VERIFIED**

The extension correctly carries forward the Revision 2 requirements:

- response-wide discovery before candidate scanning;
- non-mutating candidate actionability;
- local line-attachment collection;
- `REQUEST_FILE` metadata separation;
- one final handler merge;
- one outer merge for malformed/embedded parsing;
- shared valid-object/array merge;
- case-insensitive path comparison;
- no direct attachment-source `Add`/`AddRange` outside the helper.

The supplied `Q-036_Implementation_Evidence_TARS2.md` explicitly confirms these changes were not applied or statically checked. The extension therefore cannot claim more than design preservation.

## Regression criteria assessment

**PASS IN SCOPE, INCOMPLETE IN EXECUTION CONTRACT**

The proposed CW, AT, and EM cases are relevant and appropriately distinguish:

- ordinary reports;
- acknowledgments;
- action-expected recovery;
- valid attachment-only messages;
- explicit invalid empty commands;
- no-marker/no-attachment nudge suppression.

The retained C/A/E/I/N/B/D, M1–M7, and F1–F9 suites appropriately protect Revision 2 and Q-029/Q-030 behavior.

Required additions before application:

1. A caller-propagation matrix identifying the exact caller and context for every `ProcessResponseAsync`, `ParseEmbeddedCommand`, and `BackchannelCommand.Parse` invocation.
2. A direct test of the actual `BuildEmptyPayloadNudge` caller with:
   - no marker;
   - malformed/unbalanced marker;
   - balanced invalid `[COMMAND]`;
   - valid attachment-only command;
   - ordinary conversation;
   - normal acknowledgment.
3. A static source check proving no nudge call can occur without explicit-marker and invalid-command validation.
4. A test covering `[BOARD]` if it is a recognized explicit attachment marker.
5. A test proving `ActionExpected` still emits the intentional long-unmarked recovery nudge and that `suppressMarkerRecoveryNudge` still suppresses it without causing follow-up execution.
6. A test proving default-context compatibility does not silently route ordinary callers through `ActionExpected`.

## Evidence separation

| Evidence category | Status |
|---|---|
| Ordinary-report cause | Established from supplied handler source |
| Acknowledgment nudge cause | Plausible, but actual caller not supplied |
| Context contract coherence | Coherent at design level |
| Context propagation completeness | **NOT ESTABLISHED** |
| Explicit-marker call-site safety | **NOT ESTABLISHED** |
| Revision 2 merge/no-bypass behavior | Design retained; source remains unmodified |
| Production mutation | NOT RUN |
| Static verification | NOT RUN |
| Build | NOT RUN |
| Runtime warning results | NOT RUN |
| Attachment counts | NOT RUN |
| Persistence | NOT PROVEN |
| Delivery to Scotty2 | NOT PROVEN |
| Human acceptance | NOT RUN |
| Completion | NOT RUN |
| Reconciliation | NOT RUN |

## Disagreements

1. I disagree with the proposal’s description as “implementation-ready.” The actual `BuildEmptyPayloadNudge` call site and context-propagation callers are not identified.
2. I disagree that `hasExplicitMarker && hadAnyCommandSpan` alone is an adequate explicit-command validation contract. The undefined `commandIsExplicitlyInvalidEmpty` predicate must be specified and malformed-marker behavior must be resolved.
3. I do not disagree with the underlying ordinary-fallback cause, the context-enum direction, or preservation of Revision 2 attachment behavior.

## Confidence boundary

- **High confidence** in the ordinary fallback source-level cause.
- **Moderate confidence** that explicit context is the correct non-heuristic correction.
- **Moderate confidence** in the intended behavior matrix and retained Revision 2 boundaries.
- **Low confidence** in implementation readiness because actual callers, nudge ownership, and malformed-marker behavior are unresolved.
- **Not proven** for production mutation, build/runtime behavior, persistence, delivery, acceptance, completion, and reconciliation.

## Limitations

- The supplied source does not include a `BuildEmptyPayloadNudge` call site.
- No repository-wide caller search or static source check was performed.
- No context-bearing caller implementation was supplied.
- No source mutation, build, runtime test, warning capture, or attachment-count observation was performed.
- Q-029/Q-030 evidence was historical accepted evidence, not new execution evidence for this extension.

## Follow-up

1. Identify and attach the actual `BuildEmptyPayloadNudge` caller.
2. Define `commandIsExplicitlyInvalidEmpty` in terms of explicit marker/span, command type, existing payload checks, and valid attachment absence.
3. Resolve malformed/unbalanced explicit-marker reporting and update CW7 accordingly.
4. Enumerate and update every context-bearing caller, including `BackchannelCommand.Parse` and any response dispatcher.
5. Define whether `[BOARD]` is an explicit protocol marker for this contract.
6. Re-review the corrected source-level proposal before guarded application.
7. Preserve **FAIL** until those gaps are closed. Keep production mutation, static checks, build/runtime results, persistence, delivery, acceptance, completion, and reconciliation as separate evidence categories.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ConversationWarningPatchProposal_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
