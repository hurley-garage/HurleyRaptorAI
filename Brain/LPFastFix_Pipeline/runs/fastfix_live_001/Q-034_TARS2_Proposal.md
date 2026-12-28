# Q-034 TARS2 Proposal

## Proposal status

- Queue item: `Q-034`
- Observed status: `IN_PROGRESS`
- Objective: Eliminate manual procedural startup prompts after Manager item selection.
- Role: `AI-7`
- Agent: `TARS2`
- Scope: Proposal and consultation only.
- Implementation status: **NOT APPLIED**
- Queue status: Unchanged.
- Other queue items: Not started or modified.
- Existing assets: Preserved.
- Authorization boundary: No lesson file, workspace configuration, orientation job, queue, or runtime job was changed.

This proposal uses the existing queue, Manager lessons, action-marker, retrieval, evidence, and handoff contracts. It does not create a new job system.

## Proposed reusable lesson

### Proposed path

`Lesson/Lesson_LPFastFix_Workflow.md`

### Exact proposed file content

```markdown
# LPFastFix Workflow Lesson

## Purpose and authorization

Use this lesson after the Manager has loaded the current workspace configuration and a fresh authoritative queue snapshot. It supplies the minimum reusable mapping needed to proceed from an explicitly selected queue item to the appropriate specialist workflow.

A startup report, readiness, mapping, dispatch, artifact creation, or notification does not by itself authorize execution or establish completion. Continue only after explicit human selection/continuation where required by the Manager lessons. Apply only an explicitly authorized queue transition. Do not start unrelated work or another queue item.

## Authoritative sources

- Workspace configuration: `Dashboard/WorkspaceConfigs/LPFastFix.json`
- Authoritative queue: `Brain/LPFastFix_Pipeline/queue.json`
- Run-local artifacts: the selected item's `run_dir`
- Reusable workflow lesson: `Lesson/Lesson_LPFastFix_Workflow.md`

Treat the authoritative queue as the source of truth. Preserve all queue entries and existing completion receipts.

## Minimal workflow mapping

For the current LPFastFix workspace, use this mapping:

| Field | Required value or rule |
|---|---|
| `lane` | `LPFastFix` |
| `selection_rule` | Process exactly one item explicitly selected by the human from a fresh authoritative queue snapshot |
| `eligible_status` | The item's current status must be confirmed from that fresh snapshot; do not infer eligibility from a stale report |
| `specialist` | Resolve to the exact configured agent name in `LPFastFix.json`; for Q-034's workflow-design consultation, the proposed specialist is `Doc` |
| `objective` | Use the selected item's exact `summary` and `next_action`; preserve the item ID, priority, status, target lane, run directory, and authorization boundaries |
| `scope` | Only the selected item's stated objective and explicitly authorized supporting consultation; no unrelated queue item or expanded work |
| `required_inputs` | Fresh authoritative queue snapshot, current workspace configuration, applicable Manager/evidence lessons, and only relevant existing attachments |
| `evidence` | One run-local artifact under the selected item's `run_dir`, named with the item ID and purpose; record observations, conclusion/recommendation, limitations, and validation outcome where applicable |
| `return_destination` | `Manager` through the authorized `chat_request` route, using the exact runtime-recognized Manager destination; attach the saved artifact by its complete repository-relative path |
| `transition_rule` | Use only an explicitly authorized supported transition; preserve the current status when the work is proposal/consultation only |
| `completion_rule` | Completion requires confirmed artifact persistence, confirmed notification delivery, required validation/acceptance, and any required queue/status reconciliation; dispatch is not completion |

### Specialist resolution

Resolve the specialist only from the exact configured membership in `Dashboard/WorkspaceConfigs/LPFastFix.json`. Configuration membership does not prove runtime availability. Do not guess aliases, substitute the Manager, or route work back to the current agent.

If the mapping requires a specialist not present in the configuration, or the exact destination is not runtime-recognized, stop and report the mapping failure.

## Required context for a dispatch

When dispatch is authorized, include all of the following in the specialist request:

1. Selected queue item ID.
2. Priority and current status from the fresh snapshot.
3. Exact summary and exact next action.
4. Target lane and run directory.
5. Objective and allowed scope.
6. Required source/evidence paths.
7. Required artifact naming and persistence location.
8. Exact return destination.
9. Authorization boundaries and applicable stop conditions.
10. Instruction not to start another queue item.

Use `chat_request` with `routeto` at the top level. Keep `payload.message` for the request and use `payload.attachments` only for relevant existing artifacts, each with a complete repository-relative `path`.

## Loading behavior

At Manager orientation/startup:

1. Load the current `Dashboard/WorkspaceConfigs/LPFastFix.json`.
2. Load `Lesson/Lesson_LPFastFix_Workflow.md`.
3. Load a fresh `Brain/LPFastFix_Pipeline/queue.json`.
4. Present current work, held work, backlog, and completed context according to the existing Manager status-report lesson.
5. Ask the human whether to continue or switch work, as required by the existing Manager orientation behavior.
6. After explicit human selection, locate exactly one selected queue item in the fresh queue snapshot.
7. Validate the item, lane, mapping, specialist membership, destination, attachments, and authorization.
8. Dispatch only the selected mapped workflow when all validation checks pass.
9. Await and separately confirm evidence persistence and Manager notification delivery.
10. Reconcile queue/status reporting only after the applicable authorized and confirmed workflow outcome.

The lesson is guidance loaded by the existing Manager orientation job; it does not authorize file changes, queue transitions, specialist dispatch, or execution on its own.

## Validation rules

Before dispatch, all of these must pass:

- The selected item exists exactly once in the fresh authoritative queue.
- The selected item belongs to lane `LPFastFix`.
- The selected item ID, priority, status, summary, next action, and `run_dir` are preserved exactly.
- The selected item is the item explicitly chosen by the human.
- The mapping contains a nonblank lane, selection rule, specialist, objective, scope, evidence rule, return destination, and transition/completion rule.
- The resolved specialist exactly matches a configured agent name.
- The specialist destination is runtime-recognized and available; configuration membership alone is insufficient.
- Every attachment path is complete, repository-relative, relevant, and known to exist or is explicitly requested through the retrieval contract.
- The proposed evidence path is within the selected item's `run_dir`.
- The requested work is within the selected item's objective and does not include another queue item.
- Any queue transition is explicitly authorized and technically valid for the confirmed current status.
- The Manager's existing authorization and evidence lessons remain applicable.
- The workspace is not paused, unless an explicit human override authorizes the relevant action.

After dispatch, validate separately:

- The request was accepted/delivered to the intended specialist.
- The evidence artifact was actually persisted at the stated path.
- The artifact contains the required result/evidence fields.
- The return notification was delivered to Manager with the saved artifact attached.
- Any completion or queue transition was separately confirmed.
- No completion claim is made from dispatch, intended persistence, or an emitted marker alone.

## Stop conditions

Stop without guessing, retrying automatically, modifying files, transitioning the queue, or starting another item when any of the following occurs:

- Workspace configuration or workflow lesson cannot be loaded.
- The authoritative queue cannot be freshly retrieved or is only partially retrieved.
- The selected item is missing, duplicated, stale, or not explicitly selected.
- The item is paused, blocked, held, or requires a human gate not yet satisfied.
- No mapping exists, mapping fields are blank, or the mapping conflicts with the selected item.
- The mapped specialist is absent, invalid, unavailable, or not runtime-recognized.
- A required destination or return route is unknown.
- An attachment or evidence path is missing, invalid, or outside the permitted run directory.
- Authorization for dispatch, transition, execution, acceptance, or completion is missing.
- Evidence persistence fails or cannot be confirmed.
- Notification delivery fails, is skipped, or cannot be confirmed.
- A command or retrieval response is malformed, rejected, truncated, or ambiguous.
- A blocker or specialist failure prevents the requested workflow.
- Any proposed action would affect an unrelated queue item or exceed the selected scope.

Report the precise stop condition and preserve any confirmed evidence. Do not silently retry or treat a later successful attempt as erasing an earlier failure.

## Evidence and return contract

The specialist saves one run-local artifact using the recognized artifact protocol and awaits persistence confirmation. The Manager receives a concise `chat_request` to the exact authorized destination with the saved artifact attached using its complete repository-relative path.

Report separately:

- observation/result;
- validation outcome: `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`;
- artifact persistence;
- notification delivery;
- limitations, blockers, and fallout;
- required follow-up.

A proposal, dispatch, saved artifact, or notification is not itself proof of completion.
```

## Proposed Manager orientation-job edit

### Target

`Handoff_Orient_LPFastFix_Manager.json`

### Exact proposed edit

Preserve the existing JSON structure, command, route, and existing attachments. In the existing `payload.attachments` array, append exactly this object:

```json
{
  "path": "Lesson/Lesson_LPFastFix_Workflow.md"
}
```

The resulting attachment array would be:

```json
"attachments": [
  {
    "path": "Lesson/Lesson_LPFastFix_Manager_QueueIntake.md"
  },
  {
    "path": "Lesson/Lesson_LPFastFix_Manager_StatusReport.md"
  },
  {
    "path": "Brain/LPFastFix_Pipeline/queue.json"
  },
  {
    "path": "Dashboard/WorkspaceConfigs/LPFastFix.json"
  },
  {
    "path": "Lesson/Lesson_LPFastFix_Workflow.md"
  }
]
```

No existing attachment should be removed or replaced. No route, command, agent name, queue path, or authorization wording should be changed by this minimal loading edit.

### Proposed loading instruction

The existing orientation message should be interpreted with the loaded workflow lesson as follows:

> Load and apply the attached `Lesson/Lesson_LPFastFix_Workflow.md` after presenting the authoritative queue state. After the human explicitly selects one item and directs continuation, use the lesson's mapping, validation rules, evidence contract, and stop conditions to initiate only that selected workflow. Do not start, route, transition, or execute work before the required authorization. Do not begin another queue item.

If changing the orientation message is preferred instead of relying on the attachment order, append that instruction to the existing message without removing its current “wait for direction” and “do not modify files, emit action markers, execute jobs or dispatch specialists” safeguards. The attachment-only edit is the smaller proposal and is recommended.

## Preservation and authorization analysis

- `Brain/LPFastFix_Pipeline/queue.json` remains authoritative and unchanged.
- Existing Manager queue-intake and status-report lessons remain authoritative and unchanged.
- Existing specialist-evidence and Raptor action-marker contracts remain authoritative and unchanged.
- Existing workspace membership remains configuration, not proof of runtime availability.
- Q-034 remains `IN_PROGRESS`; this proposal does not complete it.
- Q-035 remains separate backlog work; this proposal does not start or absorb it.
- No job execution, queue transition, specialist dispatch, file replacement, or workspace configuration change is proposed for application in this response.
- The proposed lesson is intentionally metadata/process-only and does not grant authority to mutate application code or bypass human gates.

## Validation plan for a future authorized implementation

1. Confirm the proposed lesson is persisted exactly at `Lesson/Lesson_LPFastFix_Workflow.md`.
2. Confirm the orientation job retains all original fields and attachments and adds only the proposed lesson attachment.
3. Load the lesson and configuration through the existing Manager orientation path.
4. Verify the Manager can map one explicitly selected item without a manual procedural startup prompt.
5. Verify invalid/missing mapping, unavailable specialist, missing evidence, failed persistence, failed delivery, blocker, and human-gate cases stop as specified.
6. Verify no unrelated item starts and no unauthorized queue transition occurs.
7. Verify persistence and notification separately.
8. Preserve evidence and obtain the required human acceptance before any Q-034 completion transition.

## Evidence outcome and limitations

- Outcome: `NOT RUN` for implementation and runtime validation.
- Consultation result: A minimal reusable lesson plus one attachment-only orientation-job edit is sufficient in principle to load the missing workflow mapping while preserving current assets and boundaries.
- Runtime availability: Not established.
- Persistence of the proposed lesson: Not performed.
- Persistence of the orientation-job edit: Not performed.
- Queue transition: Not performed.
- Specialist dispatch: Not performed.
- Completion: Not proven.

## Return

This artifact is intended for Manager review. After persistence is explicitly confirmed, return it through the authorized Manager route with this complete attachment path:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-034_TARS2_Proposal.md`
