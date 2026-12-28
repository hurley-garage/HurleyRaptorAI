# Q-045 — LPFastFix Living Process Metadata and Contracts

- **Queue item:** Q-045
- **Lane:** LPFastFix
- **Status:** `IN_PROGRESS`
- **Priority:** `P1`
- **Run directory:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`
- **Objective:** Define reusable metadata and contracts for agent focus, workspace process roles, job-specific responsibilities, bounded curiosity, acceptance criteria, and evidence handoffs.
- **Exact return destination:** `Scotty2`
- **Artifact path:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-045_Design.md`
- **Scope boundary:** Design and contract definition only. Do not modify workspace configuration, lessons, application code, queue state, or status report.

## Correction result

The authoritative queue identifies Q-045 as `P1`; this corrected artifact records `P1`. The prior action-marker and persistence-status residue has been removed from the artifact body. The substantive design, role mappings, bounded-curiosity contract, Q-017 lifecycle reuse, acceptance criteria, unresolved questions, limitations, fallout, outcome boundaries, and Q-035 human hold are preserved.

## Consultation inputs

- `Dashboard/WorkspaceConfigs/LPFastFix.json`
- `Lesson/Lesson_LPFastFix_Workflow.md`
- `Lesson/Lesson_Raptor_SpecialistEvidence.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-017_Completion.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-043_EvidenceBriefing.md`
- Doc consultation requirements supplied in the Q-045 authorization.

The supplied configuration identifies LPFastFix membership as `TARS2`, `Spock2`, `Scotty2`, and `Doc`. Membership is not evidence of runtime availability or authority.

## Observations

1. The workflow lesson defines exact default mappings: `Scotty2` Manager, `TARS2` specialist/implementer, `Spock2` independent reviewer/validator, `Doc` consultant, and human authorization/acceptance owner.
2. The workflow lesson distinguishes orchestration validation, specialist self-check, independent review, human acceptance, queue transition, and reconciliation.
3. The specialist-evidence lesson requires proportionate evidence, explicit outcomes, persistence confirmation, separate notification, and preservation of failures.
4. Q-017 records a reusable specialist-evidence lifecycle and demonstrates that persistence and routing are separate events.
5. Q-043 records that accumulated workflow knowledge can improve later supervised behavior, while autonomous authorization and universal reliability remain unproven.
6. Q-035 remains on human hold. This artifact preserves that hold and does not start, route, transition, execute, accept, reconcile, or complete Q-035. No Q-035 details beyond that hold are established here.

## Conclusions and proposed model

### 1. Three distinct responsibility dimensions

These dimensions must not be collapsed:

- **Agent focus:** A stable contribution style or designation, such as Builder, Reviewer, Manager, or Consultant. Focus describes how an agent contributes; it grants neither availability nor authority.
- **Workspace process role:** The agent's role in a named workspace workflow, such as Manager, specialist/implementer, reviewer/validator, or consultant. The role determines expected workflow responsibilities only when the workflow mapping authorizes it.
- **Job-specific responsibility:** The concrete responsibility for one selected item, including objective, scope, inputs, artifact rule, reviewer mapping, return destination, and stop conditions. Job responsibility is bounded by the selected workflow and does not expand from general role or focus.

Proposed metadata represents these separately:

```text
agent.identity
agent.focus
workspace.name
workspace.process_role
job.item_id
job.responsibility
```

A focus value must never be interpreted as proof of availability, route eligibility, authorization, or queue ownership.

### 2. Exact LPFastFix role mapping

| Process role | Agent | Bounded responsibility |
|---|---|---|
| Manager | `Scotty2` | Load current sources, present queue state, receive the human gate, validate one selected workflow, dispatch, confirm persistence and delivery, coordinate review and acceptance, and reconcile only after confirmed outcomes. |
| Specialist/implementer | `TARS2` | Perform only the selected objective and scope, self-check, persist the result artifact, and return it to `Scotty2`. |
| Reviewer/validator | `Spock2` | Independently assess the specialist result when required, record checks and confidence boundaries, and return review evidence. |
| Consultant | `Doc` | Provide explicitly authorized consultation or workflow/domain guidance; do not assume implementation, review, routing, or availability. |
| Human authorization/acceptance owner | Human | Name exactly one item and direct continuation when dispatch is authorized; later provide acceptance when required. |

Configured membership is an observation, not a runtime availability guarantee. Exact mappings must be resolved from authorized workflow metadata rather than guessed aliases.

### 3. Reusable workflow and job metadata

A selected workflow should expose:

```text
identity:
  item_id
  lane
  priority
  status
  summary
  next_action
  run_dir

agent:
  identity
  focus
  workspace_process_role

workflow:
  workspace
  selection_rule
  manager
  specialist
  reviewer_validator
  consultant
  acceptance_owner
  human_acceptance_required

job:
  objective
  responsibility
  scope
  required_inputs
  attachments
  inquiry
  bounded_curiosity
  specialist_artifact_rule
  review_artifact_rule
  return_destination
  stop_conditions

authorization_state:
  human_instruction
  dispatch_authorized
  execution_authorized
  review_required
  acceptance_required
  transition_authorized
  reconciliation_authorized

evidence_state:
  observations
  result
  outcome
  artifact_paths
  persistence_confirmed
  delivery_confirmed
  review_status
  acceptance_status
  transition_status
  reconciliation_status
```

These fields describe required state and evidence; they do not themselves grant authorization. Missing, contradictory, stale, or unconfirmed required metadata is a stop condition.

### 4. Bounded curiosity contract

Bounded curiosity is authorized inquiry within the selected queue item, exact objective and job responsibility, selected `run_dir`, relevant supplied or authorized inputs, and stated stop conditions.

The specialist may investigate an uncertainty necessary to answer the selected objective, compare relevant evidence, and identify a limitation or fallout. It may not start adjacent work, modify another item, expand the objective, infer authorization, or silently change the return route.

An adjacent issue may be recorded as a recommendation:

```text
recommendation.topic
recommendation.reason
recommendation.evidence_paths
recommendation.scope_status = "OUT_OF_SCOPE"
recommendation.authorization_needed
```

A recommendation is not execution, queue intake, routing, acceptance, transition, or completion. Human direction is required before it becomes separate work.

### 5. Acceptance criteria contract

Acceptance criteria must be testable and item-specific. A workflow should state the exact behavior or artifact required; demonstrating evidence; independent review requirements; outcome vocabulary; acceptance owner; persistence and delivery confirmations; separate transition and reconciliation conditions; and stop conditions for missing, failed, conflicting, or unconfirmed evidence.

Use explicit outcome vocabulary:

- `PASS` — defined checks passed within the stated scope.
- `FAIL` — a required check failed.
- `NOT RUN` — the check was not performed.
- `NOT PROVEN` — evidence is missing, conflicting, unavailable, or insufficient.

Readiness, dispatch, persistence, delivery, review, acceptance, transition, reconciliation, and completion remain distinct states. No one state implies another.

### 6. Evidence handoff contract

Reuse Q-017's specialist-evidence lifecycle rather than creating a competing lifecycle:

1. Confirm item identity, objective, scope, authorization, assigned specialist, and return route.
2. Perform only the selected responsibility.
3. Record observations separately from conclusions and recommendations.
4. Record self-checks, outcome, limitations, blockers, fallout, and follow-up.
5. Persist one authoritative run-local result artifact when practical.
6. Confirm persistence before claiming the artifact was saved.
7. Return the result explicitly to `Scotty2` through the authorized route.
8. If review is required, provide the artifact and acceptance criteria to `Spock2`.
9. Keep specialist self-check separate from independent review.
10. Confirm delivery separately from persistence.
11. Present evidence for human acceptance.
12. Keep transition, reconciliation, and completion as later distinct gates.

Required handoff fields:

```text
handoff.item_id
handoff.objective
handoff.scope
handoff.observations
handoff.result
handoff.outcome
handoff.artifact_path
handoff.supporting_paths
handoff.limitations
handoff.fallout
handoff.follow_up
handoff.return_destination = "Scotty2"
handoff.persistence_confirmed
handoff.delivery_confirmed
handoff.review_status
handoff.acceptance_status
```

A command emission, route membership, notification, saved-file statement, or receipt alone does not prove persistence, delivery, review, acceptance, reconciliation, or completion.

## Acceptance criteria for Q-045

Q-045 can be evaluated against these design criteria:

1. Separately define stable focus, workspace process role, and job-specific responsibility.
2. Record that focus does not grant availability or authority.
3. Use the exact configured LPFastFix mapping.
4. Define bounded curiosity and convert adjacent work into recommendations rather than scope expansion.
5. Reuse the Q-017 evidence lifecycle.
6. Define metadata for identity, role, job, workflow, inputs, inquiry, evidence, and authorization/state boundaries.
7. Make acceptance criteria testable and use explicit outcome vocabulary.
8. Distinguish persistence, delivery, review, acceptance, transition, reconciliation, and completion.
9. Preserve observations separately from conclusions and recommendations.
10. Record unresolved questions, limitations, fallout, artifact path, return destination, and follow-up.
11. Preserve Q-035's human hold and claim no work on Q-035 or any other item.

These are design-artifact criteria. They do not establish runtime implementation, availability, persistence, delivery, independent review, human acceptance, or completion.

## Unresolved questions

- How is runtime agent availability confirmed without treating configured membership as proof?
- Which metadata fields are mandatory for every workflow, and which are conditional?
- How are stale queue, workspace, mapping, or role snapshots detected and handled?
- Who owns schema evolution, compatibility, versioning, and migration?
- How are adjacent-work recommendations recorded, reviewed, and authorized without becoming hidden scope?
- Which acceptance decisions remain human-only, and which mechanical checks may support but never replace human acceptance?
- How are persistence, delivery, and exceptional handoff failures correlated and reported?
- How should conflicting specialist and reviewer outcomes be represented?
- How should focus changes be versioned without changing historical job responsibility?
- What evidence is sufficient to establish availability, delivery, or acceptance in a later session?

Each question remains unresolved; no answer is inferred by this design.

## Limitations and fallout

- This is a metadata and contract design, not an implementation or runtime validation.
- Existing workspace configuration, lessons, application code, queue state, and status report were not modified by this artifact.
- No runtime availability, persistence, delivery, review, acceptance, transition, reconciliation, or completion is claimed.
- Q-017's unresolved guaranteed acknowledgment/delivery concern remains.
- Human authorization enforcement, automatic restart/resume, schema evolution, stale-snapshot handling, and universal workflow reliability remain unproven.
- Repository-wide security or cross-lane fallout remains outside Q-045 scope.
- Q-035's human hold is preserved exactly as a boundary; its reason, duration, and release condition are not established here.

## Outcome

**PASS — Design artifact prepared within scope.** The proposed metadata and contracts satisfy the stated design objective at the documentation level. Runtime availability, implementation, persistence, delivery, independent review, human acceptance, queue transition, reconciliation, and completion remain **NOT PROVEN** pending separate authorized evidence.

This documentation/design PASS does not imply a runtime or lifecycle PASS, human acceptance, queue transition, reconciliation, or completion.

## Correction and follow-up

- **Correction result:** Authoritative priority corrected to `P1`; action-marker and persistence-status residue removed.
- **Artifact path:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-045_Design.md`
- **Return destination:** `Scotty2`
- Return this artifact through the existing authorized handoff mechanism after persistence confirmation.
- Request human and, where authorized, independent review against the stated acceptance criteria.
- Keep implementation, configuration, lesson, queue, status-report, or schema changes as separately authorized work.
- Preserve Q-035's human hold and do not start or modify Q-035.
- Do not infer acceptance, delivery, transition, reconciliation, or completion from this artifact.
## Proposed foundational lesson: Agent Focus, Role, Curiosity, and Evidence Boundaries

This proposed lesson is a design input only; it does not modify the reusable lesson, grant authority, or establish runtime behavior.

### Three layers

Keep these layers distinct:

1. **Stable agent focus** — the agent's durable contribution style or designation. Focus describes how the agent contributes; it does not grant availability, authority, route eligibility, or queue ownership.
2. **Workspace process role** — the agent's role in the named workspace workflow. For LPFastFix, the exact mapping remains `Scotty2` Manager, `TARS2` specialist/implementer, `Spock2` independent reviewer/validator, `Doc` consultant, and human authorization/acceptance owner.
3. **Selected job responsibility** — the objective, scope, inputs, artifact rules, review requirements, return destination, and stop conditions for the one authorized queue item. A job responsibility does not expand merely from focus or workspace role.

### Bounded curiosity

Bounded curiosity is authorized freedom to discover within the selected job. The responsible agent may investigate relevant evidence, identify useful adjacent discoveries, compare alternatives, and propose alternatives or follow-up when those activities help explain or complete the current objective.

It may not execute adjacent work, modify another queue item or artifact outside scope, expand the objective, infer authorization, select a new route, or convert a discovery into an assignment. Adjacent work remains a recommendation requiring separate human direction and authorization.

### Visible pinned-discovery record

A proportionate pinned-discovery record may contain:

```text
discovery.topic
discovery.summary
discovery.evidence_paths
discovery.relevance
discovery.scope_status
discovery.impact_risk
discovery.follow_up_owner
discovery.authorization_needed
discovery.recorder
discovery.confirmed_timestamp
```

`confirmed_timestamp` is included only when an authoritative time is actually available; otherwise it is omitted or marked `NOT PROVEN`. A pinned discovery is a visible observation or recommendation. It is **not** a queue item, assignment, authorization, route, execution, acceptance, transition, reconciliation, or completion.

The storage location, ownership, correlation identifier, retention policy, and authoritative timestamp source remain unresolved design questions. Until defined and authorized, no pinned-discovery record is claimed to be persisted or delivered.

### Finish-current-work rule

Record relevant discoveries before finishing the selected job, then complete only the current authorized responsibility. The agent must either:

- finish the defined responsibility within scope; or
- report `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`, with the blocker, evidence boundary, and follow-up.

Recording a discovery does not authorize pursuing it. If the current job cannot finish because of the discovery or another blocker, preserve the observation and report the explicit outcome rather than silently expanding scope or retrying.

### Proportionate acceptance and evidence

Use the minimum acceptance criteria and evidence burden that can support the selected job. Reuse Q-017's existing specialist-evidence lifecycle; do not create a competing receipt lifecycle. Observations remain separate from conclusions and recommendations. Persistence, delivery, independent review, human acceptance, transition, reconciliation, and completion remain separate confirmations.

## Additional wording hazards and unresolved questions

The following wording hazards must be avoided:

- “Curiosity” must not imply permission to execute adjacent work.
- “Pinned” must not imply queue ownership, assignment, persistence, delivery, or acceptance.
- “Relevant” must be tied to the selected objective and evidence boundary, not personal discretion without limits.
- “Confirmed timestamp” must not be invented from an unverified local clock.
- “Role” must not imply availability or authorization.
- “Discovery” must not be presented as a completed task or queue transition.
- “Finish” must not imply human acceptance or lifecycle completion.

Unresolved questions include:

- Where is visible discovery storage located, and what access and retention rules apply?
- Who owns a pinned discovery, who may edit it, and who may close or supersede it?
- How is a discovery correlated to the selected job, artifact, review, and later recommendation without becoming a new queue item?
- How are stale evidence paths, stale role mappings, stale queue snapshots, or changed workflow contracts marked and handled?
- What is the authoritative time source for `confirmed_timestamp`, and how are unavailable or conflicting times represented?
- Which metadata is mandatory versus conditional for a discovery, and what is the minimum proportionate record?
- How are delivery failures, duplicate discoveries, conflicting reviewers, and unresolved follow-up owners reported?

## Revision outcome and boundaries

**PASS — Design extension prepared within Q-045 scope.** The proposed foundational lesson adds the requested three-layer model, bounded-discovery behavior, visible discovery fields, finish-current-work rule, proportionate acceptance/evidence guidance, wording hazards, and unresolved questions. It does not modify the reusable lesson or establish runtime behavior.

Runtime availability, persistence, delivery, review, human acceptance, transition, reconciliation, and completion remain **NOT PROVEN**. Q-035 remains on human hold exactly as previously recorded; no Q-035 work is started or modified.

Artifact path: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-045_Design.md`

Follow-up: after persistence confirmation, return the revised artifact to `Scotty2` through the existing authorized handoff mechanism. Preserve all existing authorization and state boundaries; do not infer acceptance or completion.
