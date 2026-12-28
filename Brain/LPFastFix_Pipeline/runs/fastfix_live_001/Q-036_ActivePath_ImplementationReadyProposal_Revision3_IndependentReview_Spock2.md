# Q-036 Active-Path Implementation-Ready Proposal Revision 3 — Independent Review

## Review scope

Re-reviewed `Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision3.md` against the prior active-path FAIL findings and supplied sources:

- `AgentViewModel.cs`
- `AgentBackchannelCommandHandler.cs`
- `AgentResponseProtocolHandler.cs`
- `BackchannelCommand.cs`
- `FlightDeckRails.cs`

Also reviewed the prior Q-036 independent reviews, implementation-evidence boundary, accepted Q-029/Q-030 evidence, and LPFastFix workflow rules.

No other queue item was started or reviewed.

## Outcome

**FAIL**

Revision 3 materially improves the proposal. It explicitly assigns context ownership, inventories the principal internal callers, defines malformed-command and `[BOARD]` result contracts, preserves the unused `BuildEmptyPayloadNudge`, retains monitoring-only rail behavior, and carries forward Revision 2 merge/no-bypass requirements.

It is nevertheless not ready for guarded application because several source-level defects or unresolved integration details remain:

1. `BackchannelCommand.Parse` is public while the proposed `EmbeddedResponseContext` is internal, creating a likely C# inconsistent-accessibility compile error.
2. The proposed parser-aware marker rules still conflict with the supplied `FindCommandSpans` behavior, which searches for `[COMMAND]` outside protected strings without requiring a protocol line position.
3. The inactive `ProcessResponseAsync` and `_protocolHandler` callback do not receive the proposed context, despite the proposal requiring explicit context if that path is reactivated.
4. The exact context/attachment call for the existing `SendBackchannelMessageAsync` path is proposed but not reconciled with its current `null` attachment argument and separate attachment-file loop.
5. The proposal defines result contracts, but the exact integration point that converts each `ProtocolScan` result into the returned command is still conceptual rather than a complete source-level diff.

Production source mutation, static verification, build/runtime proof, persistence, delivery, human acceptance, completion, and reconciliation remain separately **NOT PROVEN**.

## Prior FAIL finding reassessment

### Explicit `_sendMessage` context ownership and caller inventory

**PASS AS DESIGN, WITH A COMPILE/API GAP**

Revision 3 correctly identifies the owner as the outbound-turn initiator and explicitly changes the handler callback from:

```csharp
Func<string, bool, Task>
```

to:

```csharp
Func<string, bool, EmbeddedResponseContext, Task>
```

The inventory covers the principal supplied internal callers, including append continuation, route rejection, chat requests, file failures, replace acknowledgments, queue-transition acknowledgments, load-artifact feedback, job prompts, boot, and backchannel parsing.

This is a substantial correction to Revision 2.

#### Accessibility defect

The proposal declares:

```csharp
internal enum EmbeddedResponseContext
```

but also proposes:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments = null,
    EmbeddedResponseContext context =
        EmbeddedResponseContext.ExplicitBackchannel)
```

A public method cannot expose a less-accessible parameter type. Unless `BackchannelCommand.Parse` is made internal or the enum is made public, this is a likely compile-time inconsistent-accessibility error. The proposal must select one legal API design:

- make `EmbeddedResponseContext` public;
- make the context-bearing `Parse` overload internal and retain a public compatibility overload;
- or use a public-facing alternative while keeping the internal enum private to the protocol layer.

This defect blocks guarded application as written.

### Parser-aware marker/span classification

**FAIL / INCOMPLETE**

Revision 3 correctly rejects the prior broad raw-text regex approach in principle and proposes reuse of:

- `FindCommandSpans`;
- append boundary parsing;
- `ParseFileAttachments`;
- line-start metadata checks;
- protected-string handling.

However, its classification rules are not fully consistent with the supplied implementation.

The current `FindCommandSpans` scans for `[COMMAND]` anywhere in the raw text, excluding only positions inside protected JSON-string intervals. It does not require a line-start or other protocol-position condition. Therefore, the proposal’s simultaneous claims that:

- balanced spans returned by `FindCommandSpans` are actual command markers; and
- marker-like prose not at protocol line position is not a marker

are inconsistent unless `FindCommandSpans` itself is changed or wrapped with an additional position rule.

The proposal must define whether Q-030’s existing anywhere-outside-protected-string behavior is authoritative or whether Q-036 introduces a line-position restriction. A line-position change could affect accepted Q-030 behavior and requires explicit regression justification.

The same issue applies to `[PASS:]`: the current `ParseEmbeddedCommand` fallback uses a broad regex over the raw response, while Revision 3 requires line-start/parser-aware pass classification. The exact replacement and compatibility behavior are not supplied.

## Literal-marker protection

**PASS AS INTENT, NOT SOURCE-PROVEN**

The proposal appropriately requires protection for marker-like text inside JSON strings and ordinary content. It also correctly identifies Q-030 protected-string behavior as relevant.

The required tests are present in C6, C7, and C16. However, the actual design must reconcile literal markers with the existing scanner:

- literal markers inside protected JSON strings are protected by the current span scanner;
- literal markers outside protected JSON strings can still be recognized by the current scanner;
- line-start-only rules for append/REQUEST_FILE/BOARD do not automatically constrain command-span recognition.

Until this distinction is resolved, literal-marker protection is not fully defined.

## Exact malformed-command and `[BOARD]` contracts

### Malformed command

**PASS AS CONTRACT, INTEGRATION NOT PROVEN**

Revision 3 now defines explicit results for:

- balanced invalid `[COMMAND]`;
- unbalanced line-start `[COMMAND]`;
- malformed append;
- malformed REQUEST_FILE;
- malformed PASS.

This addresses the previous absence of exact result contracts. It also correctly prevents malformed explicit attempts from entering ordinary long-unmarked recovery.

The remaining gap is integration: the proposal must show where `ProtocolScan.HasMalformedCommandOpening` is evaluated relative to:

- balanced span scanning;
- discovered attachment actionability;
- fallback construction;
- `From` and correlation initialization;
- line scanning and merge;
- downstream queueing.

The result contracts are coherent, but the implementation sequence is not supplied as a complete patch.

### `[BOARD]` behavior

**PASS AS PROPOSAL**

Revision 3 explicitly defines:

- valid `[BOARD]` existing file: attachment-only `chat_request`;
- `[BOARD]` with no valid file: `null`;
- `[BOARD]` is not a command marker;
- literal `[BOARD]` text is not a board marker under the intended line/span rules.

This resolves the prior direct contradiction.

The source implementation must ensure that `BoardNoFile` is handled before generic fallback construction. Otherwise the pre-patch behavior can still create a fallback command. B2 and C14 correctly test the required result.

## `BackchannelCommand.Parse` context and merge ownership

**PASS AS DESIGN, NOT IMPLEMENTATION-READY**

Revision 3 correctly adds an explicit `ExplicitBackchannel` context and assigns outer merge ownership for malformed/embedded parsing:

1. discover parser attachments;
2. combine supplied and discovered attachments;
3. call the embedded parser with merge disabled;
4. merge once at the outer boundary.

It also retains shared distinct merging for valid object and array paths.

Remaining issues:

1. The public/internal accessibility defect described above must be corrected.
2. The supplied `SendBackchannelMessageAsync` currently calls:
   ```csharp
   BackchannelCommand.Parse(text, null);
   ```
   while separately iterating `attachmentsList`. The proposal says the call should receive `attachmentsList`, but it must explicitly state whether the separate file-reading loop remains, is removed, or is intentionally retained. Otherwise the same attachment/file may be processed through two paths.
3. `BackchannelCommand.Parse(json, ...)` calls from the attachment-file loop also need the explicit context contract, or a documented structured-JSON path that cannot invoke ordinary fallback semantics.
4. The proposal should state whether the public compatibility overload defaults to `ExplicitBackchannel` and ensure no ordinary response can accidentally enter that overload.

## Revision 2 merge/no-bypass preservation

**PASS AS DESIGN, NOT VERIFIED**

Revision 3 explicitly retains:

- response-wide discovery;
- null-safe non-mutating actionability;
- local line attachment collection;
- `REQUEST_FILE` metadata separation;
- one handler-level merge;
- one outer malformed/embedded merge;
- shared case-insensitive `MergeAttachmentsDistinct`;
- valid object/array merge ownership;
- no direct attachment-source `Add`/`AddRange` outside the helper.

The supplied pre-patch source still contains all prior direct additions. No static check or production mutation evidence proves their removal.

The proposed no-bypass rule is therefore correctly preserved but remains unexecuted.

## `BuildEmptyPayloadNudge`

**PASS AS UNCHANGED, LIMITED EVIDENCE**

Revision 3 correctly leaves `BuildEmptyPayloadNudge` unchanged and does not activate it.

The supplied files show the helper but no caller. This establishes only:

- helper present;
- no caller in the supplied source;
- no new caller proposed.

Repository-wide caller absence remains unproven. The helper must not be used as evidence that explicit diagnostics are complete.

## `NonEmptyPayloadRail`

**PASS**

The supplied source confirms:

- rail hook remains `BeforeCommand`;
- `NonEmptyPayloadRail` returns a failed result for empty payloads except configured payload-optional commands;
- `AgentBackchannelCommandHandler` logs failures as `RAIL_LOG_ONLY`;
- no block, pause, rejection, or warning suppression occurs.

Revision 3 preserves this behavior and does not use the rail as a parser or context decision mechanism. This is appropriate.

## Context defaults and propagation

**PASS AS DESIGN, INCOMPLETE AT INACTIVE BOUNDARIES**

The default `OrdinaryConversation` is appropriate for direct user/report turns, provided all internal generated turns pass explicit contexts.

The active `AgentViewModel` response call is correctly targeted for replacement. However:

- the supplied `_protocolHandler` is constructed with:
  ```csharp
  sendNextTurn: () => SendMessageAsync(string.Empty, waitForFollowUp: true)
  ```
  and the proposal does not specify how this inactive callback receives context if `ProcessResponseAsync` is reactivated;
- the proposal says `ProcessResponseAsync` must require explicit context if reactivated but does not define its revised signature or callback contract;
- the existing internal handler callback and all `_sendMessage` calls are inventoried conceptually, but the proposal does not provide a complete compile-safe signature update for every call.

These gaps do not invalidate the active-path diagnosis, but they prevent a claim of complete source readiness.

## Regression matrix assessment

**PASS IN SCOPE, WITH REQUIRED CONTRACT TESTS**

Revision 3 provides a comprehensive matrix covering:

- P1–P13 context and caller propagation;
- C1–C16 marker/parser behavior;
- A1–A7 attachment and merge behavior;
- B1–B5 and D1–D3 Q-029/Q-030 boundaries;
- rail behavior;
- unused nudge;
- queue presence/absence.

The matrix is materially stronger than prior revisions.

Required additions or clarifications:

1. Add a compile/API test for public versus internal `EmbeddedResponseContext`.
2. Add a test proving the actual `_sendMessage` callback passes `ActionExpected` for every inventoried internal caller.
3. Add a test for the inactive `_protocolHandler` callback/context contract if reactivation is within stated compatibility scope.
4. Add tests for command markers outside line-start positions and reconcile them with Q-030’s accepted anywhere-outside-protected-string semantics.
5. Add a test for the `SendBackchannelMessageAsync` pending-attachment argument and separate attachment-file loop to detect double processing.
6. Add a direct test of the public compatibility overload, if retained, proving it defaults to `ExplicitBackchannel` only for explicit backchannel parsing.
7. Add a static test proving all direct attachment-source `Add`/`AddRange` operations are removed outside the shared helper.

## Evidence separation

| Evidence category | Status |
|---|---|
| Active response path | Established from supplied source |
| Active backchannel path | Established from supplied source |
| Context ownership design | Defined |
| Caller inventory | Substantially defined from supplied source |
| Public/internal context API legality | **DEFECT IDENTIFIED** |
| Parser-aware marker classification | **INCOMPLETE** |
| Literal-marker protection | Design intent; source behavior reconciliation pending |
| Malformed-command contracts | Defined as proposal; integration unverified |
| `[BOARD]` valid/no-file contracts | Defined as proposal; implementation unverified |
| Backchannel context/merge ownership | Design defined; implementation unverified |
| Revision 2 no-bypass | Proposal retained; source remains pre-patch |
| BuildEmptyPayloadNudge unchanged | Observed in supplied source; repository-wide absence not proven |
| BeforeCommand/LogOnly rail behavior | Established from supplied source |
| Production mutation | NOT RUN |
| Static verification | NOT RUN |
| Build/runtime | NOT RUN |
| Persistence | NOT PROVEN |
| Delivery to Scotty2 | NOT PROVEN |
| Human acceptance | NOT RUN |
| Completion | NOT RUN |
| Reconciliation | NOT RUN |

## Disagreements

1. I disagree with the Revision 3 “implementation-ready” characterization because its public `BackchannelCommand.Parse` signature exposes an internal context type.
2. I disagree that the parser-aware classification is complete while it simultaneously relies on the existing non-line-anchored `FindCommandSpans` and requires non-line-position marker text to remain ordinary prose.
3. I do not disagree with the revised context ownership, explicit result contracts, `[BOARD]` no-file disposition, unused-nudge decision, rail preservation, or Revision 2 merge direction.

## Confidence boundary

- **High confidence** in the active-path diagnosis and the need for upstream fallback elimination.
- **Moderate to high confidence** in the context ownership and caller-inventory direction.
- **Moderate confidence** in the malformed-command and `[BOARD]` contracts as behavioral specifications.
- **Low to moderate confidence** in source implementation readiness because of the accessibility defect, marker/span semantic conflict, inactive callback gap, and unresolved backchannel attachment-call integration.
- **Not proven** for source mutation, static checks, compilation, runtime behavior, persistence, delivery, acceptance, completion, or reconciliation.

## Limitations

- No source mutation, static search, compiler, build, or runtime execution was performed.
- Supplied sources remain pre-patch and contain Revision 2 attachment bypasses.
- No repository-wide caller search was performed beyond the supplied files.
- Historical Q-029/Q-030 results were not re-executed for Revision 3.
- No persistence or route delivery was confirmed.

## Follow-up

1. Resolve the public/internal `EmbeddedResponseContext` API design.
2. Reconcile command marker position rules with the existing Q-030 span scanner and protected-string behavior.
3. Define the exact inactive `ProcessResponseAsync` and `_protocolHandler` context contract.
4. Clarify pending backchannel attachment ownership and eliminate any double-processing ambiguity.
5. Produce a compile-complete source diff for `AgentViewModel`, `AgentBackchannelCommandHandler`, `AgentResponseProtocolHandler`, and `BackchannelCommand`.
6. Re-review after those corrections.
7. Preserve **FAIL** until the source-level defects are resolved. Keep production mutation, static verification, build/runtime, persistence, delivery, acceptance, completion, and reconciliation separate.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_Revision3_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
