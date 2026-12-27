# Q-023 — Minimal `queue_transition` Independent Validation Receipt

**Validator:** Spock2  
**Role:** AI-8 / Tester  
**Scope:** Design-only validation before CMH approval  
**Implementation status:** No application or queue changes made

## Disposition

**Conditionally support design approval for implementation planning only; do not approve production implementation or queue mutation yet.**

The revised minimal design is materially safer than unrestricted `replace_file` for a targeted transition because it accepts intent, reads the authoritative document, validates the target, mutates only authorized fields, and reuses the existing safe replacement/feedback machinery. Its stated concurrency boundary is honest **only if it is explicitly limited to one `AgentBackchannelQueue` instance/process and non-competing writers**.

The design must not be presented as multi-process, cross-agent, external-writer, crash-strong, or transactionally idempotent.

## Independently validated

### Payload and mutation boundary

The proposed contract correctly limits input to:

- `queue_path`;
- `item_id`;
- `expected_status`;
- `new_status`;
- optional `next_action`.

It correctly rejects arbitrary replacement content, array indexes, JSON patches, and unsupported mutation fields.

The implementation must enforce exact JSON types, nonblank values, length/character limits, and reject unknown mutation fields rather than silently accepting them. `next_action` must be distinguished between absent and present-null; if present, null should be rejected unless explicitly defined.

The permitted mutation set is appropriately limited to:

- target item `status`;
- target item `next_action`, only when supplied.

No mutation should occur to lane, timestamps, priority, identity, routing, summary, run directory, unknown properties, unrelated items, item order, or queue-level properties.

### Queue path safety

The proposed path rules are necessary, but the supplied `AgentBackchannelCommandHandler` does not currently show a `queue_transition` implementation or a queue-specific path-authorizer. Existing `replace_file` path handling is restricted to root-relative `Brain/...` regular files and checks root/reparse-point conditions, but it does not by itself prove that an arbitrary `Brain/*.json` is the configured LPFastFix queue.

Therefore the design must add an explicit configured-queue authorization check, not merely reuse generic safe file path validation. `queue_path` should be normalized once, compared against the configured queue identity/path, and rejected if it selects another JSON document. Absolute paths, traversal, alternate separators, reparse escapes, directories, missing files, and unauthorized queue paths must fail before reading or writing.

### JSON and queue validation

The proposed read/parse/shape validation is appropriate. It must reject:

- malformed JSON;
- non-object root;
- missing/non-array `items`;
- non-object items;
- missing/non-string/blank IDs;
- missing/non-string/blank statuses;
- duplicate IDs;
- ambiguous target matches;
- unknown target;
- invalid status vocabulary;
- invalid transition graph edge.

The supplied snapshot contains a unique `Q-023` with status `IN_PROGRESS`, so the basic target precondition is present. However, the supplied artifacts do not establish the authoritative status vocabulary or transition graph. `IN_PROGRESS` → `COMPLETED` is plausible but cannot be independently certified as an allowed application transition from these artifacts alone.

The implementation should preserve unknown JSON properties by mutating a JSON DOM or equivalent representation that retains all properties. A narrow deserialize/serialize model would create a preservation risk.

## Preservation and existing capabilities

The preservation claim is credible as a design property if the implementation mutates the parsed complete document rather than reconstructing a reduced queue model.

Validation must compare:

1. every unrelated item semantically;
2. every non-authorized property of the target item;
3. all queue-level properties;
4. item count and array order;
5. unknown properties;
6. existing command behavior before and after the change.

Whitespace and formatting may change because serialization is involved; therefore byte-for-byte preservation is not required, but semantic preservation must be proven.

Reusing the existing replacement machinery is appropriate. The supplied `replace_file` path provides:

- temporary file creation with exclusive creation;
- UTF-8 write and flush;
- `Flush(flushToDisk: true)`;
- temporary path/root/reparse validation;
- Windows `File.Replace` with recovery backup;
- non-Windows overwrite move;
- cleanup/recovery boundary;
- classified feedback and acknowledgment helpers.

However, reuse must be done through a controlled internal path, not by constructing an agent-supplied replacement command containing arbitrary serialized content. The queue command must retain ownership of the read/validate/mutate/serialize sequence and must not expose complete generated content as a new unvalidated command payload.

The current handler has no visible `queue_transition` case or queue-specific feedback. This is a capability gap, not evidence of existing support.

## Retry, replay, and acknowledgment behavior

The recommendation correctly acknowledges that the five-field contract has no operation identity and therefore cannot provide strong operation-level idempotency.

The proposed retry behavior is acceptable with these qualifications:

- failure before replacement should leave the source unchanged;
- a successful retry normally encounters `expected_status` mismatch;
- identical current `new_status` plus matching supplied `next_action` may return `already_applied`;
- matching status with conflicting `next_action` must fail without writing;
- a different current status must produce a source/precondition failure;
- ambiguous replacement failure must not trigger automatic retry.

`already_applied` is only a state-based heuristic. It cannot prove that this caller performed the prior operation, and it cannot distinguish an earlier equivalent transition by another actor. The acknowledgment/retry contract must state this plainly.

The existing `CorrelationId` is not an idempotency key: `AgentResponseProtocolHandler` generates one when absent, and retries/reparsed commands may receive different values. It must not be represented as durable operation identity.

## Failure handling

The proposed no-op-on-validation-failure rule is correct. Parsing, path, queue shape, target, transition, serialization, and temporary-file preparation failures must occur before replacement begins.

Failure classifications are useful, but the implementation must distinguish at least:

- `invalid_payload`;
- `path_denied`;
- `queue_not_authorized`;
- `not_found`;
- `access_denied`;
- `invalid_json`;
- `invalid_queue_shape`;
- `item_not_found`;
- `ambiguous_item_id`;
- `source_status_mismatch`;
- `invalid_transition`;
- `already_applied`;
- `state_conflict`;
- `write_failed`;
- `replace_failed`;
- `recovery_required`.

Feedback should use the existing non-secret pattern and identify only the normalized queue-relative path and classification. It must not expose complete queue content or exception details.

A material limitation is that the existing replacement helper's success/failure boundary does not establish that the caller received an acknowledgment. A crash or communication failure after replacement can leave an ambiguous outcome. The design appropriately rejects automatic retry in that case.

## Concurrency and stale-writer limits

`AgentBackchannelQueue` has a single reader and therefore serializes commands delivered through that one queue instance. This supports the claimed same-instance ordering boundary.

It does **not** coordinate:

- another agent instance;
- another process;
- another queue instance;
- direct filesystem writers;
- external tools;
- restart between read and replacement.

Atomic replacement prevents a torn file, but not logical lost updates. Two writers can both read the same source, validate the same expected target status, and overwrite each other's unrelated changes. Expected status is not a revision token and does not detect unrelated modifications.

The stated boundary is honest if documented exactly as:

> `queue_transition` is serialized only per queue path within the owning `AgentBackchannelQueue`/process, and queue.json must not be concurrently edited by other writers.

It is not honest to claim general queue concurrency safety, stale-writer protection, or multi-process correctness.

A further implementation concern is lock scope: if same-process serialization is required, it must cover the entire read → validate → mutate → serialize → replace sequence for each normalized queue path. Merely relying on the channel's current behavior is insufficient if another code path can invoke the handler concurrently within the process. No cross-process lock should be implied by this local mechanism.

## Fallout

- Introducing the command without an explicit configured-queue authorization check could turn a safer transition API into a controlled arbitrary-JSON rewrite API.
- Using a narrow typed queue model could silently remove unknown fields and violate preservation claims.
- Reusing `replace_file` by passing generated content through the public generic command path could weaken the intended mutation boundary.
- Treating `already_applied` as strong idempotency could cause incorrect caller assumptions after ambiguous acknowledgments.
- Advertising the channel as system-wide concurrency control would conceal lost-update risk.
- No journal, sidecar, database, second source of truth, application change, or queue change is authorized by this validation.

## Blocking evidence gaps before implementation approval

- Exact configured queue identity/path authorization mechanism.
- Existing queue schema and authoritative allowed status-transition graph.
- Confirmation that all same-process queue writers use the same per-path critical section.
- Proof that the chosen JSON representation preserves unknown properties and array order.
- Internal reuse design for safe replacement without re-exposing arbitrary replacement content.
- Test evidence for stale writers, lost unrelated updates, crash/ambiguous acknowledgment, malformed shape, duplicate IDs, invalid transitions, path escapes, unauthorized JSON files, and replacement failures.

## Recommendation to Scotty2 / CMH

Approve only the narrowly scoped design for implementation review, not production execution or queue mutation.

Retain these conditions:

1. accept only the five intended fields;
2. authorize only the configured queue path;
3. parse and validate the complete existing document;
4. mutate only `status` and supplied `next_action`;
5. preserve unknown and unrelated data semantically;
6. reuse safe staged replacement and classified feedback internally;
7. provide state-based, explicitly limited replay behavior;
8. serialize the complete operation per queue path within the same process;
9. document that stale external writers and lost updates remain outside the guarantee;
10. do not introduce a journal, sidecar, database, second source of truth, or generic replacement fallback.

**Final independent finding:** The minimal design is acceptable as a bounded same-process read/modify/write mechanism, but CMH should reject any approval text that implies stronger concurrency, idempotency, or recovery guarantees than the design provides.
