# Q-034 Doc Consultation Receipt

## Queue item

- Item: Q-034
- Status observed: IN_PROGRESS
- Objective: Eliminate manual procedural startup prompts after Manager item selection.
- Assigned consultant: Doc
- Scope: Recommend the smallest reusable current LPFastFix workflow description and its loading behavior.
- Authorization boundary: Consultation only. No file, queue, job, or workspace configuration changes were implemented. No other queue item was started.

## Current sources examined

- `Dashboard/WorkspaceConfigs/LPFastFix.json`
- `Lesson/Lesson_LPFastFix_Manager_QueueIntake.md`
- `Lesson/Lesson_LPFastFix_Manager_StatusReport.md`
- `Lesson/Lesson_Raptor_StartupOrientation.md`
- `Lesson/Lesson_Raptor_SpecialistEvidence.md`
- `Brain/LPFastFix_Pipeline/queue.json`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`

Legacy job sheets and historical pipeline lessons are not treated as current workflow requirements. The current workspace configuration identifies these agents: `TARS2`, `Spock2`, `Scotty2`, and `Doc`. Membership does not prove runtime availability.

## Missing reusable knowledge

The current sources establish queue authority, human authorization boundaries, action-marker syntax, evidence persistence, and specialist handoff requirements. They do not provide one compact mapping that tells the Manager:

1. Which specialist handles a selected LPFastFix item.
2. What item context and objective must be dispatched.
3. Which evidence artifact and return route are required.
4. What stop conditions apply when mapping, access, delivery, or authorization is missing.
5. How the Manager distinguishes dispatch, persistence, delivery, and completion.

## Smallest recommended workflow description

Use one workspace-level workflow definition for LPFastFix:

> On explicit human selection of an eligible item from a fresh authoritative queue snapshot, load the LPFastFix workspace configuration and workflow mapping. Resolve the selected item to one configured specialist, objective, evidence requirement, return destination, and stop conditions. Preserve the item ID, priority, status, summary, exact next action, run directory, and authorization boundaries. Apply only an explicitly authorized queue transition. Dispatch the mapped specialist with that complete context. Require a run-local evidence artifact and a concise return to the Manager. Verify artifact persistence and notification separately. Stop on a missing mapping, unavailable or invalid destination, missing evidence, failed delivery, blocker, or human gate. Never guess a route, start unrelated work, or treat readiness, dispatch, or artifact creation as completion.

The mapping needs only these reusable fields:

- `lane` or workflow name
- item-selection rule
- specialist/agent name
- objective and allowed scope
- required inputs or attachment paths
- evidence artifact naming/location rule
- exact return destination
- permitted transition or human-gate rule
- blocker and failure stop behavior

This is deliberately smaller than a new job system. It preserves the existing queue, evidence, handoff, and status-report lessons.

## Recommended loading behavior

At Manager startup, load the current workspace configuration from:

- `Dashboard/WorkspaceConfigs/LPFastFix.json`

The configuration should either contain the minimal workflow mapping as a dedicated workflow field or explicitly reference one companion workflow metadata file. The Manager should retrieve that current source using the recognized file-retrieval mechanism before presenting or acting on a selected item. It should then validate the mapping against the configured agent names and the selected queue item.

The loading sequence should be:

1. Retrieve the current workspace configuration and workflow mapping.
2. Retrieve a fresh `Brain/LPFastFix_Pipeline/queue.json` snapshot.
3. Validate the selected item, mapping, destination, and authorization.
4. Ask for human selection/continuation where the Manager lesson requires it.
5. Dispatch only the selected mapped workflow.
6. Await and separately verify evidence persistence and return notification.

The supplied current configuration contains membership and pause state but no visible workflow mapping. Therefore, the mapping is the missing knowledge; this consultation recommends its shape but does not add it.

## Status-report reconciliation guidance

After an accepted and authorized workflow/configuration change, the Manager must:

1. Take a fresh snapshot of `Brain/LPFastFix_Pipeline/queue.json`.
2. Compare every item by ID, priority, status, summary, and exact next action.
3. Reconcile `Brain/LPFastFix_Pipeline/status_report.md`.
4. Preserve every queue entry and completion-receipt reference.
5. Keep held work out of the active-work category.
6. Record a reliable confirmed current date; do not derive it from `queue.json.updated_at`.
7. Verify persistence before claiming reconciliation succeeded.

Q-034 must not be marked complete from this proposal alone. Completion requires confirmed implementation/validation evidence and the appropriate completion receipt. This consultation receipt is evidence of the recommendation, not proof of workflow implementation or status-report reconciliation.

## Limitations and follow-up

- No implementation was performed.
- No queue transition was performed.
- No specialist was dispatched.
- Runtime availability of configured agents was not established.
- The exact companion workflow metadata path, if one exists, remains unconfirmed.

Receipt path: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-034_DocConsultation.md`

The consultation receipt append was issued for:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-034_DocConsultation.md`

I am awaiting explicit persistence confirmation. I will then return the confirmed receipt to Manager through the authorized route with the artifact attached.
