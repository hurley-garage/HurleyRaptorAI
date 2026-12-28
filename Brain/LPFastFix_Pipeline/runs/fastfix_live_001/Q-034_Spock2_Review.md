# Q-034 Spock2 Review

## Review scope

Reviewed TARS2's proposal against:

- `Handoff_Orient_LPFastFix_Manager.json`
- `Lesson/Lesson_Raptor_StartupOrientation.md`
- `Lesson/Lesson_Raptor_SpecialistEvidence.md`
- `Lesson/Lesson_LPFastFix_Manager_QueueIntake.md`
- `Lesson/Lesson_LPFastFix_Manager_StatusReport.md`
- `Dashboard/WorkspaceConfigs/LPFastFix.json`
- `Brain/LPFastFix_Pipeline/queue.json`

`Lesson/Lesson_Raptor_SpecialistEvidence.md` was sufficient for this review; Doc consultation was not needed.

## Overall assessment

The proposal is a sound metadata-only direction and is substantially reusable beyond Q-034. It adds useful safeguards for fresh queue selection, exact configured specialist resolution, evidence persistence, notification delivery, stop behavior, and preservation of queue state. It does not, however, fully define a reusable end-to-end responsibility model for Manager, specialist, reviewer/validator, and return-routing roles.

The largest gap is that it defines a workflow mapping and a specialist handoff, but not an explicit independent reviewer/validator responsibility or a general role contract for selecting, performing, validating, accepting, and reconciling work. Consequently, it can reduce manual startup prompts while still leaving procedural ambiguity after dispatch.

## Reusable responsibilities that are defined

### Manager

The proposal gives the Manager a reusable sequence to:

- load workspace configuration, workflow metadata, and a fresh authoritative queue;
- present current, held, backlog, and completed context;
- wait for explicit human selection/continuation;
- validate exactly one selected item and its mapping;
- resolve a specialist from exact configured membership;
- dispatch only the selected workflow;
- await and separately confirm artifact persistence and notification delivery;
- reconcile status only after an authorized and confirmed outcome.

This aligns well with the queue-intake and status-report lessons. It also correctly preserves human authorization, queue authority, and the distinction between dispatch and completion.

### Specialist

The proposal gives the mapped specialist reusable request requirements and evidence duties:

- confirm item, objective, scope, inputs, destination, and boundaries;
- work only on the selected item;
- save one run-local artifact;
- report observations, result, validation outcome, limitations, and follow-up;
- return through `chat_request` to Manager with the complete artifact path;
- stop on missing inputs, invalid routes, authorization failures, or persistence/delivery uncertainty.

This is compatible with the specialist-evidence lesson and is appropriately explicit about persistence and notification being separate events.

### Return routing

The proposal correctly requires:

- exact runtime-recognized Manager routing;
- `routeto` at the top level of `chat_request`;
- a complete repository-relative attachment path;
- separate confirmation of artifact persistence and notification delivery;
- no claim of completion from an emitted marker or dispatch alone.

This is a strong reusable return contract and avoids self-routing or guessed aliases.

## Responsibilities that are missing or underdefined

### Reviewer/validator

No independent reviewer/validator role is defined. The proposal uses “validation” as a collection of pre-dispatch checks, post-dispatch checks, and specialist-reported outcomes, but it does not specify:

- who performs independent result validation;
- whether validation is performed by Manager, a separately mapped agent, or the specialist;
- the required reviewer/validator input and output;
- how reviewer evidence is named and persisted;
- how disagreement between specialist result and validator result is handled;
- whether human acceptance is still required after validation;
- which statuses or transitions are permitted after validation and acceptance.

This is the central omission relative to Q-034's requested “specialist assignment, evidence delivery, and return routing” lifecycle and to the evidence lesson's explicit provision for an independent reviewer when applicable.

### Manager versus validator overlap

The proposed Manager validation list includes semantic and operational checks both before and after dispatch. Some are Manager-owned controls (queue identity, mapping, authorization, path validity); others are result validation (artifact content and workflow outcome). Without role separation, “validation” may be mistaken for independent review.

Smallest improvement: define two named validation layers:

1. **Manager orchestration validation:** queue freshness, item identity, mapping, authorization, destination, scope, and attachment/path checks.
2. **Reviewer/validator result validation:** independently assess the specialist artifact against the selected objective and acceptance criteria, record `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`, and return findings to Manager.

If no separate validator is configured for a particular item, state the fallback explicitly (for example, Manager performs the review but it is not independent) and require `NOT PROVEN` where independence is required but unavailable.

### Specialist versus validator overlap

The specialist is asked to report a validation outcome, but the proposal does not distinguish self-check from independent validation. A specialist may provide a self-check; that should not be represented as independent review.

Smallest improvement: rename the specialist field to “self-check/result status” where appropriate and add separate `reviewer_validator` mapping and evidence requirements.

### Return-routing ownership

The return destination is defined as Manager, but the proposal does not explicitly assign responsibility for:

- detecting a failed or skipped notification;
- requesting/recovering missing evidence;
- escalating a route that is configured but not runtime-recognized;
- forwarding a validator result together with the specialist artifact;
- deciding whether a returned result is sufficient for human acceptance.

The specialist-evidence lesson assigns explicit notification to the returning specialist, while the Manager must confirm delivery. The proposal should preserve that division and state it directly.

## Unsafe assumptions and ambiguities

1. **Attachment-only orientation edit may not cause application.**  
   The current orientation job tells Scotty2 to present status and wait, but does not expressly instruct it to load or apply a newly attached workflow lesson. TARS2's proposal says the attachment-only edit is preferred and relies on interpretation. That is an unsafe assumption for eliminating procedural prompts.

   Smallest improvement: append one explicit sentence to the orientation message stating that, after human selection/continuation, the attached workflow lesson is to be loaded and applied. Preserve the existing wait and no-dispatch safeguards.

2. **“Explicit selection/continuation” is not operationally precise.**  
   The proposal alternates between human selection, continuation, and authorization. It does not define whether selecting an item alone authorizes dispatch, or whether a separate “continue” instruction is required.

   Smallest improvement: define the human gate exactly, such as: “A human response naming one queue item and directing continuation authorizes Manager orchestration and dispatch only when all validation checks pass.” Preserve separate human gates for execution, acceptance, and completion where applicable.

3. **Configured membership is treated correctly as insufficient, but availability is not operationally defined.**  
   The proposal requires runtime recognition and availability, but no reusable check or response contract establishes how availability is confirmed. This can cause a false readiness assumption.

   Smallest improvement: require an explicit accepted/delivered dispatch result before treating the specialist as available; otherwise stop as `NOT PROVEN` and report the route failure.

4. **The mapping is not sufficiently general for heterogeneous items.**  
   The proposed fixed mapping contains one `specialist` and a Q-034-specific example resolving to Doc. It does not define how ordinary work, code-changing work, review-only work, blocked work, or items requiring multiple roles select different specialist and validator assignments.

   Smallest improvement: define per-workflow fields for `specialist`, optional `reviewer_validator`, `acceptance_owner`, and `return_destination`, resolved from configuration or an explicitly authorized mapping. Do not hard-code Doc as a general workflow specialist.

5. **Completion and acceptance remain partly abstract.**  
   The proposal correctly says completion requires acceptance and reconciliation, but it does not assign who records acceptance, what evidence proves it, or how a failed review affects queue status.

   Smallest improvement: state that Manager records no completion transition until the required human acceptance and independent validation (when applicable) are confirmed, with the corresponding receipt paths recorded.

6. **“One artifact” may be insufficient when independent validation is required.**  
   The proposal recommends one run-local artifact, while the evidence lesson permits supporting artifacts and independent reviewer evidence. Combining specialist and validator findings can obscure independence.

   Smallest improvement: allow one specialist result artifact plus one validator/reviewer artifact when independent review is required, or define a clearly separated reviewer section and author identity in a single receipt.

7. **The proposal does not specify behavior for a selected item with no workflow mapping.**  
   It has a stop condition for no mapping, which is safe, but it does not identify who supplies or authorizes the missing mapping without starting another queue item.

   Smallest improvement: report the exact mapping gap to the human/Manager and leave the queue status unchanged; do not infer a specialist from role names or summary text.

8. **The workflow lesson references itself as an authoritative source.**  
   The lesson lists itself among authoritative sources. That is harmless as documentation but can create circular interpretation if the lesson is missing or partially loaded.

   Smallest improvement: identify workspace configuration and authoritative queue as data authorities, and identify the workflow lesson as procedural guidance that must be successfully retrieved before use.

## Smallest reusable improvements

The proposal need not become a new job system. The minimum additions are:

1. Add a compact role-responsibility table:
   - **Manager:** intake, fresh-snapshot selection, orchestration validation, authorized dispatch, delivery confirmation, acceptance gate, reconciliation.
   - **Specialist:** scoped work/self-check, evidence persistence, authorized return, no queue mutation.
   - **Reviewer/validator:** independent result assessment when required, explicit outcome, review artifact, escalation of disagreement.
   - **Human/acceptance owner:** explicit selection/continuation and required acceptance; no inference from readiness.
   - **Return route:** specialist sends to exact Manager destination; Manager confirms delivery and forwards/records validator evidence as needed.

2. Add optional mapping fields:
   - `reviewer_validator`
   - `acceptance_owner` or `human_acceptance_required`
   - `specialist_artifact_rule`
   - `review_artifact_rule`
   - `failure_escalation_route`

3. Add a precise distinction between:
   - Manager pre-dispatch validation;
   - specialist self-check;
   - independent reviewer/validator assessment;
   - human acceptance;
   - queue reconciliation.

4. Add the explicit orientation-message instruction needed to apply the attached workflow lesson after the human gate. Attachment loading alone should not be assumed to alter behavior.

5. Require each role to report its own outcome and confidence boundary, using `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`, with implementation/runtime validation marked **NOT RUN** or **NOT PROVEN** until actually exercised.

6. Keep the proposal's existing stop conditions, exact destination checks, no-unrelated-item rule, persistence confirmation, notification confirmation, and queue-preservation rules.

## Q-034-specific versus reusable content

Reusable:

- fresh authoritative queue selection;
- exact item preservation;
- configuration-based specialist resolution;
- explicit authorization gates;
- scope and no-unrelated-work boundary;
- run-local evidence and complete attachment paths;
- separate persistence and notification confirmation;
- stop conditions and no automatic retry;
- Manager return and queue reconciliation discipline.

Q-034-specific or too narrow for a general lesson:

- resolving the proposed specialist to `Doc` for workflow-design consultation;
- language centered on eliminating startup prompts rather than defining all lifecycle roles;
- the exact orientation attachment edit;
- treating one specialist mapping as sufficient for all future item types.

These should remain examples or item-specific mapping data, not universal role rules.

## Outcome and validation status

- Proposal review: **PASS WITH REQUIRED CLARIFICATIONS**.
- Reusable Manager/specialist/return-routing coverage: **PASS**, subject to the small improvements above.
- Reusable reviewer/validator responsibility coverage: **FAIL / MISSING** as currently specified.
- Implementation validation: **NOT RUN**.
- Runtime validation: **NOT RUN**.
- Persistence of TARS2's proposed lesson: **NOT PROVEN**.
- Persistence of the proposed orientation-job edit: **NOT PROVEN**.
- Queue transition or completion: **NOT RUN** and **NOT PROVEN**.
- Acceptance: **PENDING**.

No files, queue entries, jobs, or workspace configuration were modified by this review.

Artifact write requested. I am awaiting explicit persistence confirmation before routing the review to Manager.
