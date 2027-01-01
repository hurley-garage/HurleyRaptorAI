# LPFastFix Workflow Lesson

## Purpose and authority

This lesson is reusable workflow guidance. It does not itself authorize file changes, queue transitions, specialist dispatch, execution, acceptance, or completion.

Use the current workspace configuration at `Dashboard/WorkspaceConfigs/LPFastFix.json`, the authoritative queue at `Brain/LPFastFix_Pipeline/queue.json`, and the applicable Manager, Raptor, retrieval, action-marker, and specialist-evidence lessons. The queue and workspace configuration are data sources; this lesson is procedural guidance.

## Human gate and one-item rule

A human response that names exactly one queue item and directs continuation authorizes Manager orchestration and, after orchestration checks pass, dispatch of that selected workflow only. A status report, readiness statement, suggestion, mapping, or startup orientation alone is not authorization.

The gate does not authorize another item, an inferred route, an unauthorized queue transition, code or filesystem mutation beyond the explicitly authorized scope, acceptance, or completion. If selection is missing, ambiguous, stale, multiple, or does not direct continuation, stop and request clarification. Leave the queue unchanged.

## LPFastFix role mapping

The current LPFastFix role mapping is:

| Role | Agent | Responsibility |
|---|---|---|
| Manager | `Scotty2` | Load sources; present queue state; receive the precise human gate; select exactly one fresh queue item; perform orchestration validation; dispatch; confirm persistence and delivery; coordinate review and acceptance; reconcile only after confirmed outcomes. |
| Specialist/implementer | `TARS2` | Perform only the mapped objective and scope; self-check; persist the result artifact; return it to Manager. |
| Reviewer/Validator | `Spock2` | Independently assess the specialist result when review is required; persist or return review findings and an explicit outcome. |
| Consultant | `Doc` | Provide authorized consultation or workflow/domain guidance; do not assume implementation, review, routing, or availability unless explicitly mapped. |
| Human/acceptance owner | Human | Name exactly one item and direct continuation; provide required acceptance after result and review evidence. |

In the SDLC documents, Coordinator means Manager, Builder means Specialist/implementer, and independent reviewer and validator mean Reviewer/Validator. This workspace uses one independent reviewer. A second takes part only when the selected-item mapping names one.

The job-sheet pipeline in `Lesson/Lesson_LPFastFix_Pipeline.md` (`do_job` tags, fixed filenames, `ChristianWolff3`) is a separate route. Do not mix it into an item run under this lesson.

Configured membership is not proof of availability. Do not recursively ask a specialist to validate its own availability. Use the existing authorized routing and delivery mechanisms. An accepted/delivered dispatch or return, together with the applicable persistence and acceptance evidence, is the operational confirmation of the route. If routing or delivery fails or is unconfirmed, stop and report the failure as `NOT PROVEN`.

## Workflow mapping

A selected workflow mapping contains:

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

Optional fields are:

- `reviewer_validator`
- `review_artifact_rule`
- `acceptance_owner`
- `consultant`
- `failure_escalation_route`

For this workspace, resolve the default role destinations to the exact names above. A workflow may override a role only through explicit authorized mapping. If no selected-item mapping is supplied, Manager must derive it from the authoritative queue, workspace configuration, and applicable lessons using existing role and evidence contracts. Stop and report only unresolved or contradictory required mapping values; leave the queue unchanged.

## Manager orchestration validation

`Scotty2` validates before dispatch:

1. The workspace configuration, this lesson, and a fresh authoritative queue snapshot were retrieved successfully.
2. The selected item exists exactly once, is the item named by the human, belongs to the configured lane, and retains its exact ID, priority, status, summary, next action, and `run_dir`.
3. The workspace is not paused, or an explicit human override exists.
4. Required mapping fields are nonblank and consistent with the selected item.
5. Specialist, reviewer/validator, consultant when used, and return destination resolve to exact authorized agent names.
6. Required inputs and attachments are relevant, complete repository-relative paths and are available through the existing retrieval mechanism.
7. The evidence paths are within the selected item's `run_dir`.
8. The scope contains only the selected objective and no unrelated queue item.
9. Any queue transition is separately authorized and technically valid.
10. Existing authorization, action-marker, evidence, and handoff contracts remain satisfied.

This is orchestration validation. It is not specialist self-check, independent review, human acceptance, or reconciliation.

## Dispatch and route

When authorized, Manager dispatches only the selected workflow through the existing `chat_request` mechanism, using `routeto` at the top level and relevant complete repository-relative attachments. The request includes the item ID, priority, status, exact summary and next action, lane, run directory, objective, scope, inputs, artifact rules, return destination, authorization boundaries, stop conditions, and an instruction not to start another queue item.

If the item changes C#, XAML, scripts or configuration, or its job says so, it is an SDLC item. Attach `docs/Raptor_SDLC_Raptor_Operating_Profile.md` and `docs/Raptor_Lightweight_LP_Development_Process.md` to the specialist and reviewer dispatches. Independent review is then required. Other items do not need these documents.

Use the role mapping above. Do not route work back to the current agent or guess an alias.

## Specialist self-check

`TARS2` records separately:

- work performed within scope;
- observations and result;
- self-check against the selected objective;
- outcome: `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`;
- limitations, blockers, and fallout;
- persisted artifact path;
- exact return destination and follow-up.

A self-check is not independent review.

**Review-artifact readiness and bounded correction:** When independent review is required, the specialist dispatch must explicitly include authorized persistence of the required run-local evidence, even for analysis-only work, unless the human prohibits evidence writes. Before dispatching the reviewer, Manager must confirm the specialist artifact path, persistence, and delivery, and attach the actual artifact. If the completed result was returned conversationally without an attempted artifact write, Manager must use the existing authorization to request persistence and return of that result from the specialist once, without involving the human. Do not repeat uncertain writes or duplicate evidence. Stop if the follow-up fails, evidence remains unconfirmed, or a genuine authorization, scope, or access blocker arises.

## Independent review/validation

When `reviewer_validator` is mapped or required, Manager must dispatch the confirmed specialist artifact and objective/acceptance criteria to the mapped reviewer `Spock2` under the existing selected-item authorization, without another human gate. `Spock2` independently assesses the result, records checks, outcome, confidence boundary, disagreement, and follow-up, and returns the review evidence through the existing route. Use a separate review artifact when practical.

A failed, conflicting, unavailable, or undelivered review stops acceptance and completion. If independent review is required but cannot be proven, report `NOT PROVEN`. A specialist self-check must never be represented as independent validation.

`Doc` may be consulted only when explicitly mapped or authorized. Consultation does not replace review or acceptance.

## Human acceptance and reconciliation

After specialist evidence and any required independent review are persisted and delivered, Manager presents the results and confidence boundaries for human acceptance. Acceptance is not inferred from readiness, dispatch, persistence, review, or silence.

Manager confirms persistence, delivery, review status, and human acceptance separately. Only then may Manager perform an authorized queue transition or reconcile the authoritative queue and status report under the existing Manager lessons. Do not claim completion without all required evidence, delivery, acceptance, and reconciliation confirmations.

## Orientation loading behavior

The Manager orientation job must load this attached lesson, the current workspace configuration, and the authoritative queue. It must preserve its existing wait-for-direction and no-action safeguards before the human gate.

After the human names exactly one queue item and directs continuation, `Scotty2` must load and apply this lesson to perform orchestration validation and initiate only that selected, authorized workflow. It must use the configured routing and delivery mechanisms; it must not recursively require a specialist to validate its own availability. Do not start, route, transition, execute, accept, reconcile, or complete unrelated or unauthorized work.

## Stop conditions

Stop and report the precise condition, without guessing or automatic retry, when:

- a required source or lesson is missing, partial, stale, malformed, or unconfirmed;
- the human gate is absent, ambiguous, multiple, or incomplete;
- the selected item is missing, duplicated, changed, held, blocked, or stale;
- the mapping is missing, contradictory, or has blank required fields;
- an exact authorized destination is unavailable, rejected, or delivery is unconfirmed;
- required inputs, attachments, evidence paths, or return routes are invalid or outside the permitted run directory;
- authorization for dispatch, execution, transition, acceptance, or completion is missing;
- specialist self-check, review, persistence, notification, or acceptance fails or is `NOT PROVEN`;
- reviewer and specialist results conflict;
- any action would start another queue item or exceed scope.

Preserve confirmed evidence and report fallout. Do not silently retry or erase an earlier failure.

## Evidence and return contract

Artifact naming and the short `chat_request` return are defined in `Lesson/Lesson_Raptor_SpecialistEvidence.md`. The specialist and reviewer save their run-local artifacts and return them to Manager. Manager confirms delivery separately from persistence.

No emitted marker, dispatch, saved artifact, notification, readiness statement, or route membership alone proves completion.
