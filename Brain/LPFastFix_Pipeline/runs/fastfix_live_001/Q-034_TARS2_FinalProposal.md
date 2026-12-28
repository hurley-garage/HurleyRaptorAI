# Q-034 TARS2 Final Proposal

## Proposal status

- Queue item: `Q-034`
- Queue status: `IN_PROGRESS` and unchanged.
- Scope: Final reusable proposal incorporating Spock2 review corrections.
- Implementation: **NOT RUN**; no changes applied.
- Runtime validation: **NOT PROVEN**; no workflow was executed.
- Human acceptance: Applies to this proposal only. It does not authorize implementation, dispatch, execution, transition, or completion.
- Other queue items: Not started or modified.
- Existing assets and authorization boundaries: Preserved.

## Proposed reusable lesson

### Proposed path

`Lesson/Lesson_LPFastFix_Workflow.md`

### Exact proposed content

```markdown
# LPFastFix Workflow Lesson

## Purpose and authority

This lesson is reusable workflow guidance. It does not itself authorize file changes, queue transitions, specialist dispatch, execution, acceptance, or completion.

The Manager must use:

- `Dashboard/WorkspaceConfigs/LPFastFix.json` for current workspace configuration;
- `Brain/LPFastFix_Pipeline/queue.json` as the authoritative queue;
- applicable Manager and specialist-evidence lessons for authorization, retrieval, action markers, evidence, and handoff rules.

The queue and workspace configuration are data sources. This lesson is procedural guidance and must be successfully loaded before it is applied.

## Human gate and one-item rule

A human response that names exactly one queue item and directs continuation authorizes Manager orchestration and, only after all checks below pass, dispatch of that selected workflow. A status report, readiness statement, item suggestion, mapping, or startup orientation alone is not authorization.

The authorization covers only the named item and the mapped workflow. It does not authorize another item, an inferred route, a queue transition, code or filesystem mutation, execution beyond the stated scope, human acceptance, or completion. Those remain separate gates.

If the human selection is missing, ambiguous, stale, names multiple items, or does not direct continuation, stop and request clarification. Leave the queue unchanged.

## Roles and responsibilities

| Role | Responsibility | Required boundary |
|---|---|---|
| **Manager** | Load sources; present queue state; receive the precise human gate; select exactly one fresh queue item; perform orchestration validation; resolve destinations; dispatch only after checks pass; confirm persistence and delivery; coordinate review and acceptance; reconcile only after confirmed outcomes. | Must not guess routes, silently retry, start another item, or claim completion from dispatch or intent. |
| **Specialist** | Perform only the mapped objective and scope; confirm item, inputs, authorization, destination, and stop conditions; perform and report a self-check; persist the required result artifact; return it to the exact Manager destination. | Must not mutate queue state, expand scope, self-route, or represent self-check as independent review. |
| **Reviewer/validator** | When mapped or required, independently assess the specialist result against the objective and acceptance criteria; record a separate review result and confidence boundary; report disagreement or failure to Manager. | Must not be treated as independent when it is the specialist's own self-check. |
| **Human/acceptance owner** | Make the explicit selection-and-continuation decision and, when required, provide human acceptance after result/review evidence is available. | Acceptance is not inferred from readiness, dispatch, persistence, review, or silence. |
| **Return route** | The specialist and reviewer send results to the exact runtime-recognized Manager destination using authorized `chat_request`; Manager confirms delivery and records the received artifact paths. | A configured name is not proof of runtime availability or delivery. |

## Workflow mapping

Use one mapping for the selected workflow. Required fields:

- `lane`
- `selection_rule`
- `specialist`
- `objective`
- `scope`
- `required_inputs`
- `specialist_artifact_rule`
- `return_destination`
- `human_acceptance_required`
- `transition_rule`
- `completion_rule`

Optional fields:

- `reviewer_validator`
- `review_artifact_rule`
- `acceptance_owner`
- `failure_escalation_route`

Resolve role names only from exact configured agent names or an explicitly authorized mapping. Do not hard-code a particular agent as the universal specialist. If no mapping exists, report the precise gap and leave the queue unchanged.

A mapping may omit `reviewer_validator` only when independent review is not required for that workflow. If independence is required but no reviewer is mapped and no authorized fallback exists, the result is `NOT PROVEN`; stop before acceptance or completion.

## Manager orchestration validation

Before dispatch, Manager must confirm:

1. The workspace configuration, this lesson, and a fresh authoritative queue snapshot were retrieved successfully.
2. The selected item exists exactly once and its ID, priority, status, summary, next action, lane, and `run_dir` are preserved exactly.
3. The item is the one named by the human and belongs to the configured lane.
4. The workspace is not paused, or an explicit human override exists.
5. All required mapping fields are nonblank and consistent with the selected item.
6. The specialist, optional reviewer/validator, acceptance owner, and return destination are exact configured or explicitly authorized destinations.
7. Runtime availability is explicitly confirmed. Configuration membership alone is insufficient. An accepted/delivered dispatch response is evidence of destination availability for that request; absent that confirmation, availability is `NOT PROVEN`.
8. Required inputs and attachments are relevant, complete repository-relative paths and are retrievable or already confirmed.
9. Proposed evidence paths are within the selected item's `run_dir`.
10. Scope contains only the selected objective and no unrelated queue item.
11. Any queue transition is separately authorized and technically valid for the confirmed current status.
12. The requested operation remains within existing authorization and action-marker contracts.

Manager's orchestration validation is not specialist self-check, independent review, human acceptance, or reconciliation.

## Dispatch context and route

When dispatch is authorized, include:

- selected item ID, priority, and current status;
- exact summary and next action;
- lane and run directory;
- objective, scope, and required inputs;
- artifact and review-artifact rules;
- exact return destination;
- authorization boundaries;
- all applicable stop conditions;
- an instruction not to start another queue item.

Use `chat_request` with `routeto` at the top level. Attach only relevant existing artifacts using complete repository-relative paths. Do not route work back to the current agent or guess an alias.

## Specialist self-check

Before returning, the specialist separately records:

- work performed within scope;
- observations and result;
- self-check against the selected objective;
- outcome: `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`;
- limitations, blockers, and fallout;
- persisted artifact path;
- return destination and required follow-up.

A specialist self-check is evidence of the specialist's assessment, not independent validation.

## Independent review/validation

When `reviewer_validator` is mapped or independent review is required:

1. Manager provides the specialist artifact and objective/acceptance criteria to the reviewer.
2. The reviewer independently assesses the result without silently rewriting the specialist evidence.
3. The reviewer persists a separate review artifact, unless a single artifact explicitly separates authorship, evidence, and conclusions.
4. The review records scope, checks performed, outcome (`PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`), confidence boundary, disagreement, and follow-up.
5. A failed, conflicting, or unavailable review stops acceptance and completion.
6. If the reviewer is unavailable or delivery is unconfirmed, independent validation is `NOT PROVEN`.

Manager may perform a configured fallback review only when explicitly authorized, and must label it Manager review rather than independent review.

## Human acceptance and reconciliation

After specialist evidence and any required review are persisted and delivered, Manager presents the result and confidence boundaries for human acceptance. Manager must confirm:

- the human accepted the applicable result;
- required review status is acceptable;
- evidence and notification delivery are separately confirmed;
- any authorized queue transition is valid and persisted.

Only then may Manager reconcile the authoritative queue and status report under the existing Manager lessons. Reconciliation is not acceptance, and acceptance is not completion. Do not mark an item complete without the required acceptance, evidence, review, delivery, and reconciliation confirmations.

## Orientation loading behavior

The existing Manager orientation job must load this attached lesson and the current workspace configuration and authoritative queue. After presenting the startup report and receiving the human gate, it must apply this lesson to the one selected item.

The orientation instruction must explicitly say:

> Load and apply the attached `Lesson/Lesson_LPFastFix_Workflow.md` after the human names exactly one queue item and directs continuation. Use it to perform orchestration validation and initiate only that selected, authorized workflow. Continue to the mapped specialist only when runtime availability and all validation checks are explicitly confirmed. Do not start, route, transition, execute, accept, reconcile, or complete unrelated or unauthorized work.

This instruction supplements, and must not remove, the existing wait-for-direction and no-action safeguards before the human gate.

## Stop conditions

Stop and report the precise condition, without guessing or automatic retry, when:

- any required source or lesson is missing, partial, stale, malformed, or not confirmed;
- the human gate is absent, ambiguous, multiple, or incomplete;
- the selected item is missing, duplicated, changed, held, blocked, or stale;
- the mapping is missing, contradictory, or has blank required fields;
- a destination is not exact, runtime-recognized, explicitly authorized, or explicitly available;
- a required reviewer/validator is unavailable when independent review is required;
- an attachment, input, evidence path, or return route is invalid or outside the permitted run directory;
- authorization for dispatch, execution, transition, acceptance, or completion is missing;
- specialist self-check, review, persistence, or notification fails or is `NOT PROVEN`;
- reviewer and specialist results conflict;
- a human acceptance gate is pending or rejected;
- any action would start another queue item or exceed scope.

Preserve confirmed evidence and report fallout. Do not erase an earlier failure because a later attempt succeeds.

## Evidence and return contract

Persistence and notification are separate events.

- The specialist saves the required run-local result artifact and awaits persistence confirmation.
- The reviewer, when required, saves a separate review artifact and awaits persistence confirmation.
- Each sender returns through the exact authorized Manager route with complete attachment paths.
- Manager confirms delivery independently of persistence.
- Manager records evidence paths, outcomes, limitations, fallout, and follow-up.
- No emitted marker, dispatch, saved artifact, notification, or readiness statement alone proves completion.

## Validation status

This proposed lesson and orientation edit have not been implemented or exercised:

- Implementation: **NOT RUN**
- Runtime validation: **NOT PROVEN**
- Persistence of the proposed reusable lesson: **NOT PROVEN**
- Persistence of the proposed orientation edit: **NOT PROVEN**
- Queue transition: **NOT RUN**
- Completion: **NOT PROVEN**
```

## Proposed orientation-job correction

### Target

`Handoff_Orient_LPFastFix_Manager.json`

### Exact edit

Preserve the existing command, route, message, and four existing attachments. Add this attachment object to `payload.attachments`:

```json
{
  "path": "Lesson/Lesson_LPFastFix_Workflow.md"
}
```

Add this exact sentence to the existing `payload.message`, without removing its current wait and no-action safeguards:

```text
After the human names exactly one queue item and directs continuation, load and apply the attached Lesson/Lesson_LPFastFix_Workflow.md to perform orchestration validation and initiate only that selected, authorized workflow; confirm runtime availability and all validation checks first, and do not start, route, transition, execute, accept, reconcile, or complete unrelated or unauthorized work.
```

The proposed edit explicitly causes application of the attached lesson after the human gate; attachment presence alone is not treated as behavior.

## Preservation and authorization boundary

- No lesson file is created or replaced by this proposal.
- No orientation job is changed.
- No workspace configuration is changed.
- No queue item is started, transitioned, or completed.
- No runtime job or specialist is dispatched.
- Existing Manager, Raptor, and specialist-evidence lessons remain in force.
- The optional reviewer/validator mapping does not create a new role or imply availability.
- Q-034-specific agent assignments, paths, and outcomes remain examples or implementation data, not reusable contract defaults.

## Proposed future validation

After separate implementation authorization, validate only the selected workflow:

1. Confirm exact persistence of the lesson and orientation edit.
2. Confirm the orientation job still preserves every existing field and attachment.
3. Confirm the Manager waits for a precise human selection-and-continuation gate.
4. Confirm orchestration validation and explicit runtime availability confirmation.
5. Confirm specialist self-check is distinct from independent review.
6. Confirm optional reviewer/validator mapping, review evidence, human acceptance, and reconciliation behavior.
7. Exercise missing mapping, unavailable destination, failed persistence, failed delivery, conflicting review, pending acceptance, and unrelated-item stop conditions.
8. Record each outcome as `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`.
9. Do not transition or complete Q-034 until implementation, runtime validation, acceptance, and reconciliation are separately confirmed.

## Final outcome

- Review incorporation: **PASS WITH PROPOSAL CORRECTIONS**
- Implementation: **NOT RUN**
- Runtime validation: **NOT PROVEN**
- Proposed lesson persistence: **NOT PROVEN**
- Proposed orientation-job persistence: **NOT PROVEN**
- Queue/runtime changes: **NOT RUN**
- Completion: **NOT PROVEN**

Return artifact path after confirmed persistence:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-034_TARS2_FinalProposal.md`
