# Q-023 — Targeted Queue-Update Recommendation

**Status:** Investigation complete; recommendation pending Spock2 validation and CMH approval  
**Authorization:** Q-023 is IN_PROGRESS under existing CMH authorization  
**Implementation status:** No application or queue changes made

## Executive recommendation

Do **not** issue another `replace_file` operation against `queue.json`. The inspected source has no existing supported queue-item transition command, queue metadata interface, queue revision protocol, or queue-specific persistence boundary.

Approve, as a separate application change, a narrowly scoped `queue_transition` command backed first by an append-only queue transition journal/metadata sidecar. The authoritative `queue.json` payload must remain unchanged by the targeted operation. Queue readers must apply only valid journal transitions by stable item ID when materializing effective queue state.

If the application cannot make all queue readers honor the sidecar consistently, do not introduce the sidecar as a state mechanism. In that case, report a capability gap rather than fall back to whole-document replacement.

## Evidence inspected

### Authoritative queue

The supplied `queue.json` contains:

- lane `LPFastFix`;
- an `updated_at` date but no monotonic revision, generation, or content hash;
- an `items` array with stable-looking IDs, including `Q-023`;
- unique IDs in the supplied document;
- per-item status and other payload fields;
- no embedded transition history, per-item version, lease, or concurrency token.

The queue is therefore suitable for stable-ID targeting, but it does not currently provide sufficient revision metadata for safe optimistic concurrency by itself.

### `AgentBackchannelCommandHandler`

Relevant findings:

- `ExecuteCommandAsync` dispatches only the existing commands, including `replace_file`, `append_file`, `chat_request`, and job commands. There is no queue-specific command.
- `replace_file` accepts a complete string and is explicitly a whole-file replacement path.
- JSON syntax is validated before replacement.
- The replacement writes a temporary file with exclusive sharing and flushes it to disk.
- Windows uses `File.Replace` with a temporary recovery backup; non-Windows uses `File.Move(..., overwrite: true)`.
- Path, root, regular-file, reparse-point, and temporary-file checks are present.
- Failure classifications and acknowledgment behavior are explicit.
- These protections make replacement safer as a file operation, but do not make a malformed complete queue document safe: a syntactically valid but semantically incomplete document can still replace the authoritative queue.
- `append_file` is generic artifact append behavior. It has no queue schema validation, stable-ID targeting, transition validation, concurrency check, or queue-reader integration.
- No queue load/read/materialization or metadata overlay behavior is present in the supplied handler.

### `AgentResponseProtocolHandler`

- Command blocks are parsed and actionable payloads are required for `chat_request`.
- There is no queue-transition schema or semantic validation.
- Malformed/unrecognized command blocks are rejected or converted to feedback; this does not protect queue persistence from a valid but unsafe full-document replacement.

### `AgentBackchannelQueue`

- The channel is unbounded and configured for a single reader, with multiple writers.
- Commands for one agent are processed sequentially by that reader.
- This serializes commands within that queue instance only.
- It does not coordinate with other agent instances, processes, direct file writers, restarts, or external queue access.
- It provides no durable queue transaction, lock, revision check, idempotency store, or recovery protocol.

## Why metadata-first is preferred

A sidecar transition journal avoids rewriting `queue.json` for a one-item state change and preserves the original queue data and capabilities. It also leaves a durable audit trail and permits an interrupted operation to be retried or reconciled without guessing whether unrelated queue entries were lost.

The sidecar is safe only if effective-state readers are changed or already guaranteed to consume it. The inspected source does not show such readers. This is the principal implementation dependency and limitation.

A journal record should be immutable and contain at least:

```json
{
  "transition_id": "stable-idempotency-key",
  "queue": "LPFastFix",
  "item_id": "Q-023",
  "from_status": "IN_PROGRESS",
  "to_status": "COMPLETED",
  "expected_queue_revision": "verified-revision-or-hash",
  "requested_at": "UTC timestamp",
  "actor": "TARS2",
  "reason": "Q-023 approved transition"
}
```

The final schema should use the application's actual identity and audit conventions. The example is illustrative, not an issued command.

## Proposed command contract

Introduce a dedicated command only as an approved application change:

```json
{
  "command": "queue_transition",
  "payload": {
    "queue": "LPFastFix",
    "item_id": "Q-023",
    "from_status": "IN_PROGRESS",
    "to_status": "COMPLETED",
    "transition_id": "unique-retry-safe-key",
    "expected_revision": "revision-or-content-hash"
  }
}
```

Required behavior:

1. Resolve the queue through configured application metadata; do not accept an arbitrary filesystem path from the agent.
2. Require a nonblank stable `item_id`, source status, destination status, transition ID, and concurrency precondition.
3. Reject unknown IDs, duplicate IDs, missing source status, invalid status transitions, stale revisions, and ambiguous matches.
4. Validate the transition against the application's allowed state graph.
5. Under one persistence-level critical section, verify the expected queue revision and current item state, then durably append one journal record.
6. Treat an existing identical `transition_id` with identical contents as an idempotent success.
7. Treat a reused `transition_id` with different contents as a conflict, never as a new transition.
8. Never regenerate or replace the full queue document as part of this command.
9. Return precise, non-secret failure codes such as:
   - `invalid_payload`
   - `queue_not_found`
   - `item_not_found`
   - `ambiguous_item_id`
   - `invalid_transition`
   - `stale_revision`
   - `source_state_mismatch`
   - `transition_conflict`
   - `journal_unavailable`
   - `journal_recovery_required`
10. Return success only after the journal record is durably persisted and readable.
11. Make effective-state reads deterministic: apply records in journal order, reject malformed records, and surface recovery state instead of silently ignoring corruption.
12. Define restart recovery: an acknowledged durable record is replayed exactly once by `transition_id`; an unacknowledged record is reconciled from the journal rather than guessed from queue-file differences.

## Concurrency and atomicity assessment

The current `AgentBackchannelQueue` sequential reader is insufficient as the sole concurrency control. It does not cover multiple processes or writers.

The proposed application change needs a persistence-level mechanism covering both validation and journal append, such as an OS/application lock plus a durable append protocol, or a transactional store already used by the application. The exact mechanism cannot be selected from the supplied source.

A journal append must not be considered atomic merely because a single process handles commands sequentially. The implementation must define behavior for partial writes, process termination, disk-full conditions, concurrent writers, and restart replay.

`queue.json` has no revision token. The application must derive and persist a stable revision/hash under its own controlled protocol, or add a metadata revision without altering existing item data. Comparing only `updated_at` is insufficient because it has date precision and is not demonstrably changed atomically with queue mutations.

## Validation and rollout requirements

Before production authorization, the implementation proposal must be tested against:

- one valid transition for `Q-023`;
- all unrelated queue items preserved byte-for-byte or semantically proven unchanged;
- unknown, duplicate, and ambiguous item IDs;
- source-state mismatch;
- invalid transition;
- stale revision;
- duplicate identical retry;
- conflicting reuse of a transition ID;
- malformed journal record;
- truncated journal append;
- restart after durable append and before acknowledgment;
- concurrent writers/processes;
- disk-full or permission failure;
- reader behavior when the sidecar is unavailable;
- preservation of existing queue capabilities and status reporting.

A migration/compatibility plan is required so existing queue readers cannot silently disagree with sidecar-aware readers. Until that plan is complete, the sidecar must not be treated as production queue state.

## Alternatives rejected

### Whole-document `replace_file`

Rejected for Q-023. Its atomic file mechanics do not prevent semantic loss from a malformed or incomplete replacement. It also has no item ID, source-state, revision, or idempotency precondition.

### Generic `append_file`

Rejected as a queue update mechanism. It lacks queue semantics, validation, concurrency control, durable transition identity, and reader integration.

### In-memory locking around the backchannel queue

Rejected as the sole safeguard. It does not span processes, restarts, direct writers, or other agents.

### Immediate item-level rewrite of `queue.json`

Not recommended as the first production solution. Even with a parser and atomic replacement, it remains a full-document persistence cycle and would require a robust revision/lock/recovery design not present in the inspected source. It may be considered only as a separately approved design if metadata-first is proven infeasible.

## Limitations

- The supplied source does not include queue readers, queue services, status-report reconciliation, or any existing queue persistence abstraction.
- The exact application-wide concurrency and storage model is unknown.
- No existing metadata-first interface was found in the supplied source.
- The supplied queue has no revision or hash, so a concrete optimistic-concurrency value cannot be issued.
- The recommendation is architectural and conditional; it is not an implementation authorization or an executable queue command.
- Spock2 must independently validate the source interpretation, sidecar consistency risks, and preservation claims.

## Fallout and operational boundary

- The current `replace_file` path should not be used for targeted queue transitions.
- Introducing a sidecar without updating every effective-state reader could create divergent queue interpretations; this is a blocking risk, not an acceptable fallback.
- If the application cannot provide a shared persistence-level critical section and durable recovery, Q-023 should remain a capability-gap finding.
- No queue data, source code, or application behavior was changed during this investigation.

## Recommendation returned for approval

Return to Scotty2 and, through the normal review path, CMH:

> Approve investigation and design of a dedicated `queue_transition` command using an existing supported metadata/item-level facility if one is found. Based on the supplied source, none is currently visible. Therefore any implementation requires a separately approved application change: an idempotent, stable-ID transition journal with reader integration, revision/precondition checks, persistence-level concurrency control, durable recovery, precise failures, and no full-document queue replacement. Do not authorize implementation until Spock2 validates these findings and the missing queue-reader/persistence materials are inspected.
