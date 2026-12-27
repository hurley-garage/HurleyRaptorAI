# Q-023 — Minimal `queue_transition` Recommendation

**Status:** Design evaluation only; pending Spock2 validation and CMH approval  
**Implementation status:** No application or queue changes made

## Recommendation

Approve a narrowly scoped application change introducing a `queue_transition` command with this payload:

```json
{
  "command": "queue_transition",
  "payload": {
    "queue_path": "Brain/LPFastFix_Pipeline/runs/fastfix_live_001/queue.json",
    "item_id": "Q-023",
    "expected_status": "IN_PROGRESS",
    "new_status": "COMPLETED",
    "next_action": "CMH accepted. See .../Q-023_Completion.md"
  }
}
```

`next_action` is optional. The command must read the existing JSON, validate the queue and target, change only `status` and—when supplied—`next_action`, serialize the complete preserved document, and pass that result through the existing safe replacement and feedback machinery.

This is the simplest design consistent with the requested no-journal/no-sidecar/no-second-source-of-truth boundary. It prevents malformed agent-produced full-document replacements by making the application construct the replacement from the authoritative file rather than accepting replacement content from the command.

This recommendation is acceptable only within the explicit concurrency boundary described below. It is not equivalent to a multi-process transaction.

## Why this is safer than current `replace_file`

The current `replace_file` command accepts arbitrary complete content and validates only that JSON is syntactically valid. A syntactically valid but incomplete queue can therefore replace the authoritative document.

`queue_transition` would accept intent and a target, not a replacement document. The application would:

1. resolve and authorize the queue path;
2. read the current file;
3. parse and validate the expected queue shape;
4. locate exactly one target by stable ID;
5. verify the target's current status;
6. modify only the permitted fields;
7. serialize the complete in-memory document;
8. reuse the existing temporary-file, flush, validation, atomic replacement, cleanup, logging, and acknowledgment machinery.

Unrelated queue entries and fields would be carried forward from the same read and not reconstructed by the agent.

## Required validation

### Command payload

Reject with `invalid_payload` when:

- `queue_path`, `item_id`, `expected_status`, or `new_status` is missing, blank, or the wrong type;
- `next_action` is present but not a string;
- values violate configured length or character limits;
- the command contains unsupported mutation fields.

The command should not accept arbitrary replacement content, an array index, or an arbitrary JSON patch.

### Queue path

Resolve `queue_path` using the existing root/path safety rules, not direct unrestricted filesystem access. Require:

- a root-relative path within the approved workspace;
- an existing regular file;
- no absolute path, traversal, reparse-point escape, or directory target;
- JSON extension or an equivalent configured queue-file authorization;
- authorization to target the configured LPFastFix queue rather than any workspace JSON.

The command should not allow an agent to select an unrelated JSON file merely because it is syntactically valid.

### Queue document

Reject without replacement when:

- the file is missing, inaccessible, malformed, or not a JSON object;
- `items` is missing or not an array;
- an item is not an object;
- an item lacks a valid string `id` or `status`;
- more than one item has `item_id`;
- any required queue-shape validation fails.

The supplied queue has a unique `Q-023` item with status `IN_PROGRESS`, so it satisfies the basic target/precondition shape for evaluation. The command must not assume that every future queue has the same shape without validation.

### Transition

- Require exact stable-ID matching.
- Require exact expected-status matching.
- Validate `new_status` against the configured allowed status vocabulary and transition rules.
- Reject a no-op transition unless it is explicitly defined as an idempotent replay.
- Change only `status`.
- Change `next_action` only when the optional field is supplied.
- Leave `lane`, `updated_at`, `priority`, identity, routing, summaries, run directories, unknown properties, unrelated items, and array order unchanged in meaning.
- Do not add, remove, reorder, or deduplicate items.

## Preservation strategy

The application should parse into a mutable JSON representation that retains all properties, rather than deserialize into a narrow queue model that could discard unknown fields. It should mutate only the selected item's `status` and optional `next_action`.

The resulting complete JSON is still written through the existing safe replacement path:

- temporary file created exclusively;
- content flushed to disk;
- temporary path validated;
- existing atomic replacement used;
- existing cleanup/recovery behavior retained;
- existing classified feedback and acknowledgment machinery reused.

Serialization may change whitespace or formatting. Preservation must therefore be defined semantically, not as byte-for-byte identity. A regression test should compare all non-authorized properties and all unrelated items before and after the transition.

## Idempotency and retry behavior

The requested five-field contract contains no transition ID, so strong operation-level idempotency cannot be guaranteed.

Recommended retry semantics:

- If the first attempt fails before replacement, retry is safe because the source file remains unchanged.
- If the transition succeeds, a blind retry normally sees `expected_status` mismatch and must not overwrite the item.
- For useful replay behavior, if the current item already has `new_status` and the optional `next_action` equals the requested value, return `already_applied` without writing. This is a semantic idempotency heuristic, not proof that this exact caller performed the prior transition.
- If the item has `new_status` but a different `next_action`, return `precondition_failed` or `state_conflict`; do not overwrite.
- If the item has changed to another status, return `source_status_mismatch`.
- No automatic retry should occur after an ambiguous replacement failure. The existing replacement feedback must distinguish `not_found`, `invalid_json`, `path_denied`, `access_denied`, `write_failed`, `replace_failed`, and `recovery_required` where applicable.

A future stronger idempotency key would be a separate enhancement, but it is not required for this minimal design and should not be simulated by adding a second state store.

## Concurrency boundary

### What existing serialization provides

`AgentBackchannelQueue` uses an unbounded channel with a single reader. It serializes commands processed by that one queue instance. This helps prevent two commands arriving through the same agent backchannel from executing concurrently.

### What it does not provide

It does not coordinate:

- another agent instance;
- another process;
- direct filesystem writers;
- a restart between read and replacement;
- commands routed through a different queue instance;
- external tools editing `queue.json`.

The proposed command is a whole-file read/modify/write operation. Existing atomic replacement prevents a torn target file, but it does not by itself prevent lost updates:

1. Writer A reads version X.
2. Writer B reads version X.
3. A changes item A and replaces the file.
4. B changes item B from its stale copy and replaces the file.
5. A's change is lost.

Expected current status protects the targeted item against some stale updates, but it does not detect unrelated concurrent changes. Two writers can also both observe the same expected target status and race.

### Required declared boundary

For production use under this minimal design, the application must serialize `queue_transition` operations per queue path within the process and document that `queue.json` must not be edited by competing writers. If the product requires safety across processes or external writers, this design is insufficient without a shared lock or revision/compare-and-swap mechanism—both outside the requested minimal boundary.

The existing `AgentBackchannelQueue` alone must not be advertised as system-wide concurrency control.

## Failure behavior

Failures must be no-op failures: no replacement should occur when validation, precondition, serialization, or temporary-file preparation fails.

Recommended precise classifications:

- `invalid_payload`
- `path_denied`
- `not_found`
- `access_denied`
- `invalid_json`
- `invalid_queue_shape`
- `item_not_found`
- `ambiguous_item_id`
- `source_status_mismatch`
- `invalid_transition`
- `already_applied`
- `state_conflict`
- `write_failed`
- `replace_failed`
- `recovery_required`

Feedback should reuse the existing safe, non-secret acknowledgment pattern. It should identify the queue-relative path and failure classification without exposing full queue content or exception details.

After replacement begins, preserve the existing recovery boundary: an unrecoverable staged temporary artifact must remain available for inspection according to the current machinery rather than being silently discarded.

## Compatibility and capabilities

- Existing `replace_file`, `append_file`, routing, job, and feedback behavior should remain unchanged.
- `queue_transition` must be a new explicit command, not a reinterpretation of generic `replace_file`.
- Existing consumers continue reading one authoritative `queue.json`; no overlay or second source of truth is introduced.
- No queue fields outside the two authorized item fields should be changed.
- The application must test that status reports and lifecycle logic see the same resulting queue they saw before the change.

## Required validation before approval

Spock2 should independently validate:

1. successful `Q-023` status transition;
2. successful transition with and without `next_action`;
3. unrelated item and field preservation;
4. preservation of unknown JSON properties;
5. malformed payload;
6. invalid path, traversal, non-queue JSON, and missing file;
7. malformed JSON and invalid queue shape;
8. missing, duplicate, and unknown item IDs;
9. expected-status mismatch;
10. invalid status transition;
11. no-op and already-applied retry behavior;
12. conflicting `next_action` on replay;
13. write, permission, replacement, and recovery failures;
14. same-process serialized commands;
15. concurrent/stale whole-file writers to demonstrate and document lost-update limits;
16. existing `replace_file` behavior and all unrelated command capabilities.

## Explicit limitations

- This remains a whole-file persistence operation even though the command targets one item.
- Atomic replacement protects file integrity, not logical merge safety.
- The five-field contract cannot provide strong idempotency across crashes or ambiguous acknowledgments.
- Expected status is not a revision token and cannot detect unrelated concurrent changes.
- Existing single-reader command serialization is local to one queue instance.
- Cross-process, cross-agent, and external-writer concurrency remains outside the safety guarantee.
- Serializing the document may change formatting while preserving semantic data.
- The recommendation is not an implementation authorization.

## Recommendation to Scotty2

Return this simpler design for Spock2 independent validation and CMH approval:

> Approve a narrowly scoped `queue_transition` application command that accepts queue path, item ID, expected status, new status, and optional next action; reads and validates the existing JSON; mutates only the authorized item fields; and reuses the existing safe replacement and feedback machinery. Approve it only with the stated same-process/per-queue serialization boundary and explicit acknowledgment that whole-file read/modify/write remains vulnerable to stale external writers and lost unrelated updates. Do not introduce a journal, sidecar, database, or second source of truth. No application or queue changes have been made.
