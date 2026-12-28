# Q-036 Active-Path Implementation-Ready Proposal — Independent Review

## Review scope

Independently reviewed `Q-036_ActivePath_ImplementationReadyProposal_TARS2.md` against the supplied active source:

- `AgentViewModel.cs`
- `AgentBackchannelCommandHandler.cs`
- `AgentResponseProtocolHandler.cs`
- `BackchannelCommand.cs`
- `FlightDeckRails.cs`

Also reviewed:

- `Q-036_FocusedPatchProposal_Revision2_IndependentReview_Spock2.md`
- `Q-036_ConversationWarningPatchProposal_IndependentReview_Spock2.md`
- `Q-036_Implementation_Evidence_TARS2.md`
- accepted Q-029/Q-030 evidence
- LPFastFix workflow boundaries

The review is limited to Q-036. No other queue item was started or reviewed.

## Outcome

**FAIL**

The proposal correctly identifies the active `AgentViewModel.SendMessageAsync` path and improves the earlier context proposal by addressing boot acknowledgments, `[BOARD]`, explicit malformed commands, and the inactive `ProcessResponseAsync` path.

However, it is not yet implementation-ready. Material gaps remain:

1. context propagation through the actual internal `_sendMessage` callback and all callers is unresolved;
2. marker classification is regex-based and can misclassify literal marker text inside ordinary reports;
3. the stated `[BOARD]` no-file behavior is not implemented by the proposed decision branches;
4. explicit malformed-marker reporting is described but lacks an exact returned command/result contract;
5. the active `BackchannelCommand.Parse` path is not fully integrated into the context and merge ownership design;
6. Revision 2 no-bypass behavior remains unimplemented and unverified.

Production mutation, build/runtime proof, persistence, delivery, human acceptance, completion, and reconciliation remain separately **NOT PROVEN**.

## Active-path verification

### `AgentViewModel.SendMessageAsync` to `ParseEmbeddedCommand`

**PASS AS SOURCE OBSERVATION**

The supplied source confirms the active path:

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

The `ProcessResponseAsync` call is commented out. Therefore, the active behavior is queue creation through `ParseEmbeddedCommand`, not follow-up scheduling through `ProcessResponseAsync`.

The proposal correctly identifies that a non-null fallback is already enqueued even when downstream `HandleChatRequestCommandAsync` remains silent.

### Boot acknowledgment

**PASS AS INTENT, PROPAGATION INCOMPLETE**

The supplied source confirms:

- `BootIdentityPromptMarker` is defined in `AgentBackchannelCommandHandler`;
- `HandleBootIdentityCommandAsync` sends a prompt beginning with that exact marker;
- the `_sendMessage` callback invokes `AgentViewModel.SendMessageAsync`;
- `AgentViewModel` derives `isBootAckTurn` from the outbound `text`.

The proposal correctly treats this as a structural signal rather than response-content heuristics.

However, the proposal changes the third `ParseEmbeddedCommand` argument from the existing boolean suppression flag to an enum context. It must update all callers consistently. The `_sendMessage` callback currently has only `(text, wait)` and calls:

```csharp
SendMessageAsync(text, wait)
```

If the new default is `OrdinaryConversation`, internal command-handler prompts—including append continuation prompts, file failure responses, route rejection feedback, replace acknowledgments, queue-transition acknowledgments, and other generated turns—will inherit ordinary-conversation semantics unless the callback or each call site explicitly supplies `ActionExpected` where required.

The proposal says callers must pass `ActionExpected`, but it does not enumerate or update this actual callback boundary.

## Upstream fallback elimination

**PASS AS INTENT / NOT READY**

Returning `null` for ordinary unmarked responses in the active path is the correct upstream correction. It prevents an ordinary report or acknowledgment from becoming a queue entry.

The proposal must distinguish at least these actual caller classes:

| Caller/source | Required context assessment |
|---|---|
| User-facing ordinary report/acknowledgment | `OrdinaryConversation` or `NormalAcknowledgment` |
| Boot identity response | `BootAcknowledgment` |
| Explicit command expected from an agent-generated turn | `ActionExpected` |
| Internal command-handler prompt that expects a protocol response | Explicitly defined; must not silently inherit the ordinary default |
| `SendBackchannelMessageAsync` command parsing | Explicit command context, with separate `BackchannelCommand.Parse` contract |

Without this inventory, the safe default can suppress intentional recovery or alter existing protocol turns, while an unupdated caller can still retain the old false-warning behavior.

## Marker classification

**FAIL / NEEDS SOURCE-LEVEL CORRECTION**

The proposed `ClassifyMarker` uses broad regular expressions such as:

```csharp
Regex.IsMatch(rawText, @"\[COMMAND\]", RegexOptions.IgnoreCase)
```

This is not sufficiently parser-aware. It will classify literal marker text inside ordinary prose, quoted artifact content, or a JSON string as an explicit command marker. That conflicts with the claimed ordinary-report protection and with the requirement not to infer protocol intent from marker-like words.

The classification must distinguish:

- actual protocol marker positions recognized by the existing parser;
- marker-like text inside protected JSON strings;
- marker-like text inside ordinary report content;
- malformed opening markers that are intentionally treated as explicit protocol attempts.

A single raw-text regex cannot safely provide all four distinctions. The proposal should reuse or extend the existing marker/span scanner, or document precise line/position rules and test them.

### Marker taxonomy

The proposal correctly includes `[BOARD]` in classification but excludes it from `hasExplicitCommandMarker`. That distinction is reasonable if `[BOARD]` is attachment metadata rather than a command marker.

It must nevertheless define behavior for:

- `[BOARD]` with a valid file;
- `[BOARD]` with no valid file;
- `[BOARD]` plus ordinary prose;
- literal `[BOARD]` inside prose;
- `[BOARD]` combined with an explicit command.

The current classification and fallback branches do not fully define those cases.

## Malformed explicit-marker handling

**FAIL / INCOMPLETE**

The proposal says an unmatched or malformed `[COMMAND]` is an explicit invalid-command case and must produce existing explicit rejection/reporting.

The supplied current source does not do that. If `FindCommandSpans` finds no balanced span, `TryParseCommandBlock` can fall through to a generic fallback `chat_request`, which is precisely the behavior under correction.

The proposal needs an exact implementation contract for malformed markers, including:

- returned `BackchannelCommand.Command`;
- payload message or error classification;
- whether the result is queued;
- whether the downstream handler logs or reports it;
- whether it may trigger a response turn;
- how malformed `[APPEND_TO]`, `[REQUEST_FILE]`, `[PASS:]`, and `[BOARD]` differ.

“Existing explicit rejection/reporting result” is not sufficient because the supplied source does not demonstrate such a result for malformed `[COMMAND]`.

## `[BOARD]` behavior

**FAIL / CONTRADICTION**

The proposal states:

- a valid existing `[BOARD]` attachment remains actionable;
- `[BOARD]` without a valid file produces no fallback command and retains existing no-file behavior.

The first behavior is coherent with response-wide attachment discovery. The second is not established by the proposed decision code.

The proposed no-marker/no-attachment return only applies when:

```csharp
markerKind == MarkerKind.None
```

For a `[BOARD]` response with no valid file, `markerKind == MarkerKind.Board`, `hasValidDiscoveredAttachment == false`, and the ordinary-unmarked early return does not apply. Unless a separate `MarkerKind.Board` no-file branch is specified, the parser can still construct a fallback `chat_request`.

The proposal must explicitly define whether a marker-bearing `[BOARD]` no-file response:

- returns null;
- returns a non-actionable diagnostic command;
- preserves an existing board-specific report;
- or follows another established path.

B2 must match that exact implementation contract.

## Explicit command validation

**PASS AS INTENT / NOT READY**

The proposal correctly preserves:

- valid payload-bearing `chat_request` commands;
- valid non-chat commands;
- explicit empty commands as invalid;
- valid attachment-only commands as actionable;
- invalid attachment declarations as non-actionable.

The final `hasUnrecognizedCommandBlock` check is correctly intended to use the Revision 2 actionability predicate.

However, the exact behavior for an explicit empty command is not fully specified. The proposal says “existing explicit rejection/reporting,” but the active source currently returns a command-shaped fallback with a rejection payload in some balanced-span cases and a generic fallback in malformed/unbalanced cases. The corrected design must specify which returned object is queued in each case and how the downstream handler reports it without creating an unintended follow-up loop.

## `BuildEmptyPayloadNudge`

**PASS AS UNCHANGED, NOT REPOSITORY-PROVEN**

The supplied files contain `BuildEmptyPayloadNudge`, but no call site is present in the supplied active source. The proposal appropriately does not activate or modify it.

This should remain a separate evidence statement:

- unchanged helper: observed in supplied source;
- no active caller in supplied files: observed;
- no repository-wide proof that no other caller exists: not proven.

The proposal must not use the unused helper as evidence that explicit empty-command reporting is complete. Explicit invalid-command behavior must be defined through the actual parser/queue/handler path.

## `NonEmptyPayloadRail`

**PASS AS MONITORING-ONLY**

The supplied `FlightDeckRails.cs` and `AgentBackchannelCommandHandler.cs` confirm:

- `NonEmptyPayloadRail` is registered at `BeforeCommand`;
- a failed result is logged through `RAIL_LOG_ONLY`;
- the rail does not block, pause, reject, or authorize execution;
- payload-optional commands are explicitly exempted.

The proposal correctly leaves this behavior unchanged. It must also ensure that ordinary reports are eliminated before queueing so they do not generate irrelevant rail observations. Explicit invalid commands may still produce rail logs, which should remain monitoring evidence rather than rejection authority.

## Revision 2 merge/no-bypass preservation

**PASS AS DESIGN / NOT VERIFIED**

The proposal retains the Revision 2 requirements:

- response-wide discovery before candidate scanning;
- non-mutating candidate actionability;
- local line attachment collection;
- `REQUEST_FILE` metadata separation;
- one handler merge;
- one outer malformed/embedded merge;
- shared case-insensitive `MergeAttachmentsDistinct`;
- valid JSON object/array merge ownership;
- no direct attachment-source `Add`/`AddRange` outside the helper.

The supplied source still visibly contains the pre-patch direct additions:

- `cmd.Attachments.Add(...)` in `AgentResponseProtocolHandler`;
- `embeddedCmd.Attachments.AddRange(...)` in `BackchannelCommand`;
- `cmd.Attachments.AddRange(...)` in both valid JSON branches.

No static check or implementation evidence proves their removal.

## Regression matrix assessment

**PASS IN SCOPE / INCOMPLETE AT SOURCE-CONTRACT LEVEL**

The proposed matrix is broad and appropriately includes:

- ordinary reports;
- acknowledgments;
- boot acknowledgments;
- ActionExpected recovery;
- explicit valid/invalid commands;
- malformed markers;
- attachment-only behavior;
- `[BOARD]`;
- `REQUEST_FILE`;
- merge counts;
- Revision 2 M/F tests;
- Q-029 append behavior;
- Q-030 command boundaries;
- rail monitoring;
- unused-nudge source search.

Required corrections/additions:

1. Add tests for literal `[COMMAND]`, `[BOARD]`, and `[PASS:]` text inside protected JSON strings and ordinary report content.
2. Add tests for the actual `_sendMessage` callback context used by append, route-rejection, file-failure, replace, and queue-transition feedback.
3. Add explicit tests for `SendBackchannelMessageAsync` and its `BackchannelCommand.Parse` context/merge ownership.
4. Define and test the exact malformed `[COMMAND]` returned result and downstream reporting.
5. Add `[BOARD]` no-file behavior matching the final implementation.
6. Add tests for a valid explicit command after an ordinary acknowledgment and for an ordinary response containing a literal marker-like phrase.
7. Add a source-level caller inventory for all `ParseEmbeddedCommand`, `SendMessageAsync`, `ProcessResponseAsync`, `BuildEmptyPayloadNudge`, and `BackchannelCommand.Parse` call sites.
8. Retain static no-bypass verification and actual attachment-count assertions.
9. Verify `ActionExpected` recovery remains available only where explicitly selected, without changing internal command-handler prompt behavior accidentally.

## Evidence separation

| Evidence category | Status |
|---|---|
| Active `AgentViewModel` path | Established from supplied source |
| Ordinary fallback cause | Established |
| Boot structural marker | Established |
| `BuildEmptyPayloadNudge` caller absence in supplied files | Observed; repository-wide absence not proven |
| `NonEmptyPayloadRail` monitoring behavior | Established |
| Context contract coherence | Partial |
| Context propagation completeness | **NOT ESTABLISHED** |
| Marker classification safety | **NOT ESTABLISHED** |
| Malformed explicit-marker handling | **NOT ESTABLISHED** |
| `[BOARD]` no-file behavior | **CONTRADICTORY/NOT ESTABLISHED** |
| Revision 2 merge/no-bypass | Proposal only; source remains pre-patch |
| Production source mutation | NOT RUN |
| Build/runtime | NOT RUN |
| Persistence | NOT PROVEN |
| Delivery to Scotty2 | NOT PROVEN |
| Human acceptance | NOT RUN |
| Completion | NOT RUN |
| Reconciliation | NOT RUN |

## Disagreements

1. I disagree with the proposal’s “implementation-ready” characterization because the actual internal `_sendMessage` context propagation is not specified.
2. I disagree that broad raw-text marker regexes are sufficient for ordinary-report protection; they can misclassify literal marker text.
3. I disagree with the stated `[BOARD]` no-file result unless a separate branch is added.
4. I do not disagree with the active-path diagnosis, the decision to leave `BuildEmptyPayloadNudge` unused, the monitoring-only rail behavior, or the need to preserve Revision 2 merge ownership.

## Confidence boundary

- **High confidence** in the active-path source diagnosis.
- **High confidence** that upstream fallback suppression is the correct correction location.
- **Moderate confidence** in the context-enum direction and regression scope.
- **Low confidence** in implementation readiness because context ownership, marker-safe classification, malformed-marker reporting, and `[BOARD]` no-file behavior remain unresolved.
- **Not proven** for production safety, source mutation, build/runtime results, persistence, delivery, acceptance, completion, or reconciliation.

## Limitations

- No source mutation, repository-wide static search, build, or runtime execution was performed.
- The supplied source is pre-patch and still contains Revision 2 attachment bypasses.
- No complete caller graph was supplied.
- No active `BuildEmptyPayloadNudge` caller was supplied.
- Historical Q-029/Q-030 evidence was not re-executed for this proposal.

## Follow-up

1. Define the context owner and update the actual `_sendMessage` callback plus all protocol-producing callers.
2. Replace broad raw-text marker classification with parser-aware classification that distinguishes literal marker text from actual and malformed protocol markers.
3. Specify exact malformed `[COMMAND]` result/reporting behavior.
4. Add an explicit `[BOARD]` no-file branch or revise B2.
5. Integrate `BackchannelCommand.Parse` into the context and Revision 2 merge ownership contract.
6. Re-run independent review after these corrections.
7. Preserve **FAIL** until the source-level gaps are closed. Keep production mutation, build/runtime, persistence, delivery, acceptance, completion, and reconciliation separate.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
