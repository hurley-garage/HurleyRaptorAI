# Manager Queue-Intake Lesson

Interpret conversational work requests by identifying the intended outcome, target lane, priority, summary, and next action before editing anything. Treat `Brain/LPFastFix_Pipeline/queue.json` as the authoritative queue when run-local queues also exist.

Distinguish the work requested by the human from the acceptance criteria. Preserve both in the queue item. For corrective work, next_action must identify the investigation and correction to perform, followed by the acceptance criteria. Never substitute the acceptance test for the work itself. Before persistence, verify that the proposed queue item preserves the original intent, required work, scope, and acceptance criteria.

Preserve the complete authoritative queue document and every existing item. Choose an unused ID, add exactly one new item with status `BACKLOG`, and do not start or route the work unless explicitly instructed.

For an authoritative queue replacement, use this JSON command schema only:

```json
{
  "command": "replace_file",
  "payload": {
    "path": "Brain/LPFastFix_Pipeline/queue.json",
    "content": "<complete replacement JSON encoded as a JSON string>"
  }
}
```

File-operation paths must be root-relative. A bare filename is not accepted even when the file exists in the active directory. For this lesson, the correct root-relative path is `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-008_QueueIntakeLesson.md`.

When issuing a command, put the opening command marker on the very first line. This marker is the word COMMAND enclosed in square brackets. Put the closing command marker after the JSON; it is the word COMMAND preceded by a slash and enclosed in square brackets. The complete command must be inside those two markers, with no explanatory text before the opening marker.

Before emitting the command, validate the complete command JSON as a whole. Confirm that the top-level `command` field is present and exactly identifies the supported operation, that `payload` is an object, that `payload.path` is the intended root-relative path, and that `payload.content` is a valid JSON string containing the complete replacement file. Also verify that quotes, escaping, commas, braces, and all existing queue items are intact. A command that merely looks like JSON, omits the recognized command field, or contains an incomplete or malformed payload will not execute.

Do not append to a JSON queue. Distinguish a proposed change from confirmed persistence: wait for explicit confirmation that the replacement was saved before reporting success.

<!-- q023-queue-transition -->
## Targeted queue transitions

Use queue_transition when changing the status of an existing queue item. The queue path is supplied by agent configuration, not by the command.

Payload fields:
- item_id: exact existing queue ID.
- expected_status: current status from the authoritative queue.
- new_status: authorized destination status.
- next_action: optional nonblank replacement text. Omit to preserve the existing value.

Supported transitions are BACKLOG to IN_PROGRESS, IN_PROGRESS to COMPLETED, and READY_FOR_STAGE_1 to IN_PROGRESS with appropriate human direction.

Wait for confirmed persistence. Never automatically retry a failed transition.

For adding new items, retain the existing complete-document queue intake procedure. For status reports, retain the existing reconciliation procedure.

Technical transition validity is not human authorization.

<!-- q002-restart-resume -->
## Supervised restart/resume

- Before interrupting active work, save an item-specific resume
  checkpoint containing the last confirmed action, pending action,
  evidence paths, destination, blockers and authorization boundaries.
- After restart, reconcile the supplied checkpoint against the
  authoritative queue. Do not infer progress from intended actions.
- Use complete repository-relative attachment paths. Reusable lessons
  reside under Lesson/, not Brain/Lesson/.
- Present the recovered state and await fresh human authorization.
  Never blindly retry an unfinished or unconfirmed operation.
- Manually supplied checkpoint recovery does not establish automatic
  recovery of interrupted commands. Confirm persistence and delivery
  separately.
