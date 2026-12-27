# Q-023 — Code Proposal Exact Independent Validation Receipt

**Validator:** Spock2  
**Role:** AI-8 / Tester  
**Scope:** Exact review of the proposed controlled `queue_transition` design  
**Implementation status:** No application or queue changes made

## Disposition

**Do not approve implementation yet.**

The proposal has the correct architectural direction and honestly states most non-guarantees, but it is not yet implementation-ready. The supplied source contains no `queue_transition`, queue-path configuration API, queue lock table, controlled replacement helper, transition policy, or queue-specific feedback implementation. Those are proposal requirements, not existing capabilities.

The blocking gaps are especially material for:

- exact configured queue-path authorization;
- complete shared lock integration with `replace_file`;
- transition validation ordering;
- controlled-helper result/feedback boundaries;
- malformed DOM/error classification;
- optional `next_action` null semantics;
- proof of the claimed preservation and concurrency tests.

## Source and queue evidence

The supplied `queue.json` has:

- `lane: LPFastFix`;
- `updated_at` with date precision only;
- a unique `Q-023` item in `IN_PROGRESS`;
- an `items` array with stable-looking IDs;
- no revision, generation, hash, lease, transition history, or per-item version.

The supplied `AgentBackchannelCommandHandler` has no `queue_transition` case, queue configuration lookup, queue-specific validation, queue lock table, or private controlled replacement helper.

The existing `replace_file` implementation accepts complete agent-provided content. It performs syntax-only JSON validation for `.json` files and has safe staged-write/flush/atomic-replacement mechanics, but it does not provide queue semantics or concurrency control.

`AgentBackchannelQueue` serializes commands only within one queue instance. It does not establish process-wide or cross-process locking.

No supplied artifact exposes the workspace configuration model or an authoritative queue-path property/API. The proposal is correct to identify this as a blocking evidence gap and to reject hard-coded `LPFastFix` or guessed fallback paths.

## Configured queue-path authorization

The proposal correctly rejects hard-coding `LPFastFix` and correctly treats `Brain/LPFastFix_Pipeline/queue.json` as an expected validation value rather than an implementation literal.

However, `ResolveConfiguredQueuePath(request.QueuePath)` remains undefined. Before approval, the exact metadata property/service must be identified and verified for:

1. configured queue identity;
2. configured root-relative path;
3. canonical normalization;
4. caller-path comparison;
5. missing/blank configuration behavior;
6. rejection of arbitrary other `Brain/*.json` files;
7. path existence, regular-file, root, and reparse-point checks.

The design must specify whether `queue_path` is:

- an exact canonical configured path that the caller must supply; or
- merely a selector that is resolved to the configured queue.

Accepting an arbitrary caller path and then only checking that it is syntactically safe would violate the design boundary.

The existing `ResolveReplaceTarget` only proves safe workspace path handling. It does not prove configured queue authorization.

## Exact flow findings

The proposed flow reads and validates inside the per-path gate, which is correct in principle. The entire read → parse → validate → mutate → serialize → replace sequence must remain inside that gate.

Issues requiring resolution:

1. `JsonDocument.Parse(originalJson)` is created and unused before `JsonNode.Parse(originalJson)`. This is redundant and creates two parse paths. It should either be removed or have a clearly defined validation purpose.
2. `JsonNode.Parse`/validation failures beyond `JsonException` may surface as `InvalidOperationException`, `ArgumentException`, or similar when the DOM has an unexpected kind. The snippet does not guarantee conversion to `invalid_queue_shape`; such failures could escape to the outer `AgentBackchannelQueue`, producing generic `QUEUE_ERROR` instead of controlled feedback.
3. The lock-table key is `Path.GetFullPath(target.FullPath)`, not explicitly a canonical queue identity. The design must define normalization for separator aliases, case behavior, relative aliases, and any permitted path indirections. Reparse-point rejection helps, but exact same-path identity must be proven.
4. The static `ConcurrentDictionary<string, SemaphoreSlim>` has no lifecycle cleanup. This is not a queue-state correctness failure, but it creates an unbounded lock-entry resource concern if many paths can ever reach the table. Configured single-queue authorization reduces the risk.
5. `WaitAsync()` has no cancellation strategy and the snippet does not define behavior if waiting or release fails. This needs explicit operational handling.

## Transition and target validation

The proposal correctly requires:

- object payload;
- exact string fields;
- unique ordinal IDs;
- exactly one target;
- string current status;
- expected-status checking;
- explicit permitted-transition policy;
- mutation limited to status and optional next action.

But the supplied source contains no authoritative status vocabulary or transition graph. The proposal's “small explicit application rule” must be specified before implementation approval; an example allowlist is not evidence.

### Important ordering defect

The proposed code checks `already_applied` **before** checking:

- whether `expected_status` is valid;
- whether `new_status` is in the allowed vocabulary;
- whether the expected-to-new transition is permitted.

Thus, if the current item already has `new_status`, an otherwise invalid transition can be accepted as `already_applied`. For example, a request with an invalid expected source state or disallowed destination could succeed merely because the destination currently matches.

Required correction: validate payload values, status vocabulary, and the permitted transition policy before any `already_applied` result. Then define explicitly whether a same-status request is:

- a valid idempotent replay;
- a rejected no-op; or
- permitted only when the expected status and policy explicitly authorize it.

### `next_action` semantics

The proposal allows optional string or explicit JSON null, but the code uses `request.NextAction is null` to mean “not supplied.” Consequently, present JSON null cannot be distinguished from omission and cannot clear an existing `next_action`.

The design must choose one behavior:

- reject null and allow omission/string only; or
- represent presence separately and explicitly define null as clear; or
- define null as equivalent to omission and test/document that behavior.

The current wording and code are ambiguous.

The `already_applied` comparison also treats omitted `next_action` as a wildcard. That may be acceptable for “status already reached without requesting an action change,” but it must be explicitly documented and tested, especially when the current item has a different existing `next_action`.

## JSON preservation

Using `JsonNode` or an equivalent mutable DOM is preferable to a narrow typed model and should preserve unknown properties and array order semantically.

The proposal should nevertheless add evidence/tests for:

- unknown nested objects and arrays;
- numeric, boolean, null, and string unknown values;
- property order where semantic comparison requires it;
- array order at root and item levels;
- duplicate JSON property names;
- unusual JSON escaping and Unicode;
- large values;
- preservation of queue-level unknown fields.

A typical `JsonNode` object model may collapse duplicate property names. If duplicate properties are accepted by `JsonDocument`/`JsonNode`, byte-level preservation of such input is not guaranteed. The design must either reject duplicate property names during validation or explicitly define them as unsupported malformed queue input.

“Semantic preservation” must also identify whether property order is merely tolerated or required by existing consumers. The proposal correctly rejects byte-for-byte claims, but the test oracle must be explicit.

## Controlled safe-replacement helper

The proposal correctly requires a private helper with separate boundaries:

- public `replace_file`: existing unrestricted complete-content contract;
- controlled queue path: internally resolved target and application-generated JSON only.

The controlled path must not manufacture a `replace_file` command or pass generated content back through agent payload validation.

The existing replacement body can supply useful mechanics:

- exclusive temporary creation;
- UTF-8 write;
- flush-to-disk;
- temporary path validation;
- Windows `File.Replace` recovery backup;
- non-Windows overwrite move;
- cleanup behavior.

However, the proposal does not yet define the helper’s return contract. It must return a structured success/failure result to the queue handler rather than emit generic `REPLACE_FILE` feedback blindly. Otherwise the implementation risks:

- incorrect command labels;
- duplicate acknowledgments;
- queue-specific failure codes being lost;
- `recovery_required` being misclassified;
- feedback being emitted while the caller still believes the operation failed or succeeded.

The helper must also make clear whether it performs logging/acknowledgment or only persistence. Queue transition feedback should be emitted exactly once by the queue-transition boundary, using queue-specific success/failure classifications.

## Lock coverage and `replace_file`

The proposal correctly identifies that queue-transition-only locking is insufficient. To protect same-process read/modify/write operations, existing `replace_file` must acquire the same per-canonical-queue-path gate whenever its resolved target is the configured queue.

This is a **blocking integration requirement**, not an implementation detail.

The gate must cover the full `replace_file` persistence operation from before temporary creation through replacement and cleanup. For `queue_transition`, it must cover the full read through replacement sequence. The following are not sufficient:

- locking only `File.Replace`;
- locking only queue-transition mutation;
- relying only on `AgentBackchannelQueue`’s single reader;
- using separate lock tables in different helpers;
- comparing path strings without canonical identity.

The proposal should also identify every other in-process queue writer, not just `replace_file`. The supplied materials show no complete writer inventory. If any direct writer exists, the stated in-process guarantee is incomplete.

A potential operational concern is feedback while holding the gate. Awaiting UI/log/acknowledgment callbacks inside the critical section extends lock duration and could create reentrancy or stall risks. Persistence result determination should be separated from feedback where possible, with the lock released before nonessential notification. If feedback must remain inside the critical section, that decision needs explicit deadlock/reentrancy testing.

## Human authorization separation

The proposal correctly states that transition policy is not human authorization. A permitted `IN_PROGRESS` → `COMPLETED` edge must not itself prove human acceptance.

However, the supplied handler executes commands emitted through the agent protocol and currently has no visible queue-transition authorization gate. “The caller/manager workflow” is not supplied evidence. Before implementation approval, the workflow boundary must identify:

- which component is authorized to invoke the command;
- whether the handler rejects direct unauthorized agent requests;
- how human acceptance is represented and checked;
- whether the queue command is intentionally usable only after an already-enforced gate.

If authorization is deliberately outside this command, the approval record must say so and identify the enforcing component. Otherwise the new command could allow a technically valid transition without the required lifecycle approval.

## Feedback and failure behavior

The proposed classifications are appropriate. Validation failures should be no-op and occur before replacement.

Required additional checks:

- every malformed DOM/type condition maps to a controlled classification;
- configuration failures do not invoke generic replacement feedback;
- path failures do not expose arbitrary path details;
- replacement helper failures preserve `recovery_required` distinctly;
- logging/acknowledgment failure does not change the persistence result;
- success and failure are emitted exactly once;
- ambiguous post-replacement acknowledgment does not trigger automatic retry;
- lock acquisition/cancellation failure has explicit handling.

The current `AgentBackchannelQueue` catches unhandled exceptions and logs `QUEUE_ERROR`; that is not an adequate user-facing queue-transition failure path.

## Non-guarantees

The proposal is correct and should retain these explicit limits:

- no protection from another process;
- no protection from external tools/direct writers;
- no protection after process termination;
- no compare-and-swap against external changes;
- no strong operation idempotency;
- no durable operation identity from `CorrelationId`;
- atomic replacement protects file integrity, not logical merge safety.

The proposed `already_applied` behavior is state-based best-effort replay only. It cannot prove which caller performed a prior transition and cannot resolve ambiguous crashes after replacement.

The proposal must not describe same-process locking as system-wide concurrency control.

## Test review

The proposed tests cover the main categories and are directionally adequate, but they are incomplete for exact approval.

Add or strengthen tests for:

1. exact configuration API/property binding, including absent configuration and selector/path mismatch;
2. canonical path aliases and case/separator variants;
3. duplicate JSON property names and unknown nested values;
4. invalid status/new-status requests that currently trigger the early `already_applied` bypass;
5. same-status/no-op policy;
6. omitted, string, null, and conflicting `next_action` semantics;
7. malformed DOM node kinds producing controlled `invalid_queue_shape`;
8. direct concurrent calls to the handler that bypass `AgentBackchannelQueue`;
9. `queue_transition` versus `replace_file` lock acquisition and full critical-section ordering;
10. all other in-process queue writers, if any;
11. lock wait, cancellation, release, and feedback reentrancy;
12. exactly-once feedback classification;
13. recovery helper return behavior and ambiguous acknowledgment;
14. authorization boundary tests separate from transition-policy tests;
15. a deterministic stale external-writer test that demonstrates lost updates remain outside the guarantee;
16. process restart/cross-process tests that verify non-guarantee documentation rather than falsely reporting protection.

The configuration and helper integration tests cannot be completed from the supplied artifacts because the relevant configuration model and proposed implementation do not exist in the evidence set.

## Limitations and fallout

- Exact configuration metadata/API is unavailable; no queue-path binding can be independently certified.
- No implementation exists to inspect for actual lock coverage or helper behavior.
- The proposal may be mistaken for an executable design despite unresolved API and policy details.
- Implementing the handler before resolving the `already_applied` ordering defect could accept invalid transitions.
- Implementing null `next_action` without presence tracking could silently fail to clear or intentionally preserve action text.
- Locking only the new command would leave a race with existing `replace_file`.
- Generic helper feedback could produce misleading acknowledgments or duplicate notifications.
- No application or queue state was changed during this review.

## Recommendation to Scotty2 / CMH

Return the proposal for correction and additional evidence before implementation approval.

CMH may retain the no-journal/no-sidecar/no-database/no-second-source-of-truth boundary and may approve further design work, but should not authorize implementation until:

1. the real configured queue-path metadata/API is inspected and bound without hard-coded LPFastFix;
2. the permitted transition policy is explicit and separate from human authorization;
3. `already_applied` validation ordering and `next_action` presence/null semantics are corrected;
4. the private replacement helper has a controlled result contract;
5. one canonical per-queue lock table covers queue transition and competing `replace_file` operations for the entire critical sections;
6. preservation and malformed-input tests are expanded;
7. external-writer, cross-process, restart, and strong-idempotency non-guarantees remain explicit.

**Final finding:** directionally correct proposal, but **not yet CMH implementation-ready**.
