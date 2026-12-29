# Flight Deck Architectural Investigation — KISS Intervention Recommendation

## Objective and scope

Design a minimal, safe intervention when autonomous machine activity becomes excessive, while preserving completed work and keeping human operation available. Scope covers the supplied Flight Deck rails/gate, backchannel admission and execution, protocol parsing, file/queue mutations, partial operations, restart/recovery, and human/machine boundaries. No production code or queue item was modified.

## Observations

- `AgentBackchannelQueue` is an unbounded in-memory channel with one reader. `Enqueue` has no durable acceptance result; disposal cancels waiting/processing, so not-yet-read commands are not restart-safe.
- The queue logs `QUEUE_EXEC` immediately before handler invocation and `QUEUE_COMPLETE` only after it returns. There is no durable command state machine, idempotency check, admission record, or explicit held/rejected state.
- `AgentViewModel` prevents overlapping model turns with `IsBusy`, but commands can continue to be admitted while work is active. `IsPaused` is persisted and blocks boot/model loading, yet it is not a complete backchannel admission barrier.
- Protocol parsing can produce commands from agent responses, including an append followed by a terminal follow-up command. The handler currently executes that follow-up immediately after the append, which is a consequential continuation edge.
- Routing rejection is a useful boundary: an unresolved nonblank destination is rejected without local execution and without automatic retry.
- File replacement has a strong existing local boundary: validate, write/flush a temporary file, then atomically replace; failures after replacement starts retain recovery evidence. Queue transitions use validation, expected-status checks, and the same replacement mechanism.
- `TurnActivityRail` and `TurnActivityGate` demonstrate deterministic observation, a latch, independent-agent scope, human access preservation, and explicit recovery. Their receipts report nine rail checks and ten gate checks passing, but they are research evidence, not an architectural constraint.
- The current gate's `LogOnly` mode does not intervene, and its in-memory latch/history do not survive restart. Threshold detection at `BeforeTurn` cannot by itself govern already queued commands or a command mid-operation.

## Proposed intervention state model and boundaries

Use one small, durable per-workspace/agent controller with these states:

`RUNNING -> HOLDING -> DRAINING -> PAUSED -> RECOVERING -> RUNNING`, with `ABORTED` as a terminal human-selected outcome for held work.

- **RUNNING:** admit commands subject to normal validation and execute one operation at a time.
- **HOLDING:** atomically stop admission of new machine-originated work, preserve accepted commands durably as `HELD`, and allow the current safe operation to reach a defined boundary. Human commands remain available.
- **DRAINING:** optional explicit state used only to finish the current atomic operation and record its outcome; do not start the next machine turn.
- **PAUSED:** stable human-visible latch. No machine-generated model turn, follow-up, or backchannel command may execute. Human inspection, logs, artifact retrieval, cancellation, and recovery actions remain available.
- **RECOVERING:** human has selected a recovery plan; reconcile durable command and operation records, inspect retained temporary/backup artifacts, and decide per held/in-flight item.
- **ABORTED:** held commands are retained as rejected/aborted evidence, not silently deleted or retried.

Persist state transitions and reason/correlation/time. The controller must be consulted both before queue insertion (admission) and immediately before command execution (execution fence), because commands may already be queued when intervention begins. A single controller is preferable to distributing policy across 19 deterministic checks.

Trigger policy should be configurable: activity threshold is one signal, supplemented by queue age/depth, repeated follow-ups, provider timeouts/errors, or explicit human pause. Triggering must latch; elapsed time alone must not resume work.

## Pending and incoming commands

Assign every command a correlation/message ID and durable lifecycle:

`RECEIVED -> ADMITTED -> EXECUTING -> COMMITTED`  
or `RECEIVED -> HELD`, `REJECTED`, `FAILED_RECOVERABLE`, `FAILED_FINAL`, `ABORTED`.

- On `HOLDING`/`PAUSED`, machine-originated commands are recorded as `HELD` without execution. Do not silently drop them. Manual human commands should be explicitly classified and may be admitted only for control/recovery/read-only actions; ordinary mutation commands require the same human gate.
- Commands already in the in-memory channel must encounter the execution fence and become `HELD`, not execute after the latch.
- A command arriving during `RECOVERING` remains held unless it is an explicitly authorized recovery/control command.
- Use bounded durable storage/backpressure rather than an unbounded channel. If storage is unavailable, reject with a durable/logged reason; never claim admission.
- Follow-up commands embedded in an append response must pass admission again; they must not bypass the controller merely because parsing occurred in an already executing handler.
- Preserve the existing unresolved-route rejection behavior. Do not route held work locally as a fallback.

## Partial-operation handling

Define the operation boundary as the smallest safe unit:

1. **Before side effect:** cancellation/hold may prevent execution; mark `HELD` or `REJECTED`.
2. **Side effect prepared:** retain the temporary/recovery artifact and mark `EXECUTING`/`FAILED_RECOVERABLE`.
3. **Atomic commit completed:** mark `COMMITTED` before any continuation or next-turn trigger.
4. **Outcome uncertain:** mark `UNKNOWN_REQUIRES_RECONCILIATION`; never blindly retry.

For `replace_file` and `queue_transition`, retain and index the existing `.replace_tmp`/`.replace_backup` evidence and correlate it to the command. A successful file commit must not be undone merely because acknowledgment or follow-up failed. A failed replacement must remain visible. Queue status mutation and next-action dispatch should be separate records so a restart cannot mistake a committed status for a dispatched continuation.

## Restart and recovery

Use an append-only durable command/operation journal plus the existing logs/artifacts. On startup:

1. Load the persisted intervention state; default to `PAUSED`/recovery-required if the prior state or journal is incomplete.
2. Reconcile `RECEIVED`, `ADMITTED`, `EXECUTING`, and `UNKNOWN_REQUIRES_RECONCILIATION` entries against target files, queue state, temporary files, backups, and completion records.
3. Mark each item `COMMITTED`, `FAILED_RECOVERABLE`, `HELD`, or `ABORTED` with evidence. Do not infer completion from a log line alone.
4. Leave machine activity latched until a human reviews the reconciliation and explicitly chooses resume, hold, or abort.
5. Resume only newly authorized work; require idempotency/correlation checks to prevent duplicate mutation.

The current in-memory channel and `Dispose` behavior are insufficient to preserve pending commands across restart; this is a primary architectural gap.

## Human gates and interaction boundaries

- The human pause/hold control is an immediate safety gate and must remain usable while machine work is blocked.
- Resume requires explicit human action after seeing reason, current operation, held count, partial-operation outcomes, and restart reconciliation. No timer, model response, or successful later attempt clears the latch.
- Human conversation/read-only inspection must not count as machine activity or be blocked by the machine latch.
- Human mutation/recovery commands need explicit action labeling and confirmation; they must not be confused with autonomous follow-ups.
- Preserve route and authorization boundaries: no agent role, configuration membership, delivery, or receipt implies authority to resume, accept, transition, or complete work.

## Evidence and limitations

**Outcome: PASS for architectural investigation; NOT RUN for implementation/runtime validation.**

Evidence reviewed: `FlightDeckRails.cs`, `TurnActivityRail.cs`, `TurnActivityGate.cs`, `AgentBackchannelQueue.cs`, `AgentBackchannelCommandHandler.cs`, `AgentResponseProtocolHandler.cs`, `AgentViewModel.cs`, `AgentEngine.cs`, `FlightDeck_TurnActivity_TestReceipt.txt`, `FlightDeck_TurnActivityGate_TestReceipt.txt`, `Lesson_LivingProcess_Foundation.md`, and `Lesson_LPFastFix_Workflow.md` as supplied attachments.

The receipts report passing deterministic checks and no external AI calls; they do not prove production behavior under restart, concurrent arrival, process termination, crash during replacement, provider timeout, storage failure, or UI dispatch failure. The exact repository paths of the supplied source attachments were not included in the attachment display, so evidence-path precision is limited. No code, runtime, or queue mutation was performed.

## Risks and follow-up

Risks include journal corruption, storage exhaustion, ambiguous external side effects, stale held commands, human misclassification of control versus mutation, and recovery logic accidentally duplicating a committed operation. Follow-up should be a separately authorized design/test item:

1. Specify the durable journal schema, fsync/atomicity guarantees, retention, and bounded inbox policy.
2. Add concurrency tests for hold racing with enqueue, dequeue, follow-up emission, provider completion, and process termination.
3. Test crash points before/after temporary write, atomic replacement, queue mutation, acknowledgment, and restart.
4. Define command classes and human confirmation UX.
5. Add idempotency/reconciliation tests and independent review before any production implementation.

## Return

Exact destination: Manager `Scotty2`. Artifact is intended for human review; persistence and delivery remain separate confirmations.
