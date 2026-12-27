# Q-020 TARS2 Lifecycle Handoff Checklist

**Run-local scope:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`  
**Item:** Q-020  
**Current status:** `IN_PROGRESS`  
**Artifact type:** Metadata-only checklist  
**Scope guardrail:** Do not modify application code, permanent lessons, jobs, the authoritative queue, unrelated queue items, or Q-020 status.

## Lifecycle gates

### 1. Path intake

- **Required inputs:** Human task statement; Q-020 identifier; active run directory; scope and exclusions.
- **Output:** Bounded intake record identifying the requested lifecycle path and deliverable.
- **Human gate:** Human confirms the task is understood and bounded.
- **Evidence location:** `Q-020_LifecycleValidation.md` and this checklist in the active run directory.
- **Pass:** Q-020, run-local destination, metadata-only scope, and exclusions are explicit.
- **Fail:** Any required scope element is missing, ambiguous, or expands beyond the authorized task.

### 2. Human authorization

- **Required inputs:** Bounded intake record; explicit human authorization.
- **Output:** Authorization record permitting work to proceed.
- **Human gate:** Human authorization must precede execution or dispatch.
- **Evidence location:** `Q-020_LifecycleValidation.md` authorization section and the authorizing conversation.
- **Pass:** Authorization is explicit and Q-020 remains `IN_PROGRESS`.
- **Fail:** Authorization is absent, implied only, or paired with an unauthorized status change.

### 3. Queue selection

- **Required inputs:** Authoritative queue snapshot; Q-020 identifier; selected run directory.
- **Output:** Confirmation that Q-020 is the selected item and its queue status is `IN_PROGRESS`.
- **Human gate:** Human-approved item selection and status remain authoritative.
- **Evidence location:** Supplied `queue.json` and `Q-020_LifecycleValidation.md`.
- **Pass:** Q-020 is selected without changing unrelated items or the authoritative queue.
- **Fail:** A different item is acted on, queue data is changed, or Q-020 status is altered without authorization.

### 4. Specialist dispatch

- **Required inputs:** Authorized task; specialist destination; bounded request; run-local evidence destination; relevant attachment paths.
- **Output:** A valid dispatch request and a clearly identified intended specialist.
- **Human gate:** Dispatch must use an authorized specialist route and preserve the scope guardrail.
- **Evidence location:** Dispatch record or conversation record; any resulting artifact must be under the active run directory.
- **Pass:** Request has the correct destination, payload, attachment paths, and no self-routing; dispatch receipt is distinguishable from execution evidence.
- **Fail:** Routing is invalid, payload/schema is malformed, work is routed back to the requester, or receipt is mistaken for completed work.

**Preserved fallout context:** The earlier RLH dispatch returned to the Manager session. No specialist received or executed that request; it is a failed dispatch attempt, not specialist evidence. RLH and CMH are human identifiers, not agent destinations. This checklist preserves that failure for reconciliation and does not treat its result claims as execution evidence.

### 5. Execution evidence

- **Required inputs:** Accepted dispatch; exact task scope; active run directory; execution instructions.
- **Output:** Concrete metadata-only artifact(s), with contents and location recorded.
- **Human gate:** Execution must remain within the authorized scope.
- **Evidence location:** Active run directory only, including this checklist and any specialist-produced evidence.
- **Pass:** Artifact exists in the active run directory, contains only metadata, and records what was actually performed.
- **Fail:** No artifact is produced, evidence is outside the run directory, application/permanent files are changed, or claims exceed observed execution.

### 6. Independent validation

- **Required inputs:** Execution artifact; original authorization and scope; validation criteria.
- **Output:** Independent pass/fail assessment with discrepancies recorded.
- **Human gate:** Validator must be independent of the execution claim and must not silently repair evidence.
- **Evidence location:** A run-local validation record, if authorized and produced.
- **Pass:** Validator confirms lifecycle coverage, scope compliance, evidence location, and fallout handling.
- **Fail:** Validation is absent, non-independent, unsupported by the artifact, or identifies an unresolved scope/evidence defect.

### 7. Human acceptance

- **Required inputs:** Deliverable; independent validation; unresolved-fallout list; current Q-020 status.
- **Output:** Explicit human acceptance or rejection.
- **Human gate:** Acceptance is required before completion or closure.
- **Evidence location:** Human acceptance record and the active run directory.
- **Pass:** Human explicitly accepts the deliverable and any documented limitations.
- **Fail:** Acceptance is implied, missing, or granted while required validation remains unresolved.

### 8. Completion

- **Required inputs:** Human acceptance; passing validation; complete evidence inventory.
- **Output:** Completion record describing the accepted deliverable.
- **Human gate:** Human approval to complete; no automatic closure from artifact creation.
- **Evidence location:** Run-local completion record, if authorized.
- **Pass:** Completion record points to the accepted artifact and validation evidence.
- **Fail:** Completion is recorded without acceptance, validation, or traceable evidence.

### 9. Status reconciliation

- **Required inputs:** Completion decision; authoritative queue; accepted evidence; current Q-020 state.
- **Output:** Reconciled status report that agrees with the authoritative queue.
- **Human gate:** Any queue/status transition requires explicit human authorization.
- **Evidence location:** Run-local reconciliation record and authoritative queue, only if an authorized update occurs.
- **Pass:** Report matches the queue, preserves unrelated items, and leaves Q-020 `IN_PROGRESS` until acceptance and authorized completion.
- **Fail:** Report conflicts with the queue, closes Q-020 prematurely, or changes unrelated queue state.

## Unnecessary manual steps and fallout candidates

- Reproducing the complete authoritative queue for a targeted item transition is unnecessary risk; an atomic, item-scoped transition could preserve the document automatically.
- Separately coordinating dispatch, evidence capture, validation, acceptance, and reconciliation creates avoidable handoff overhead; standardized receipts could reduce repetition without removing human gates.
- Specialist identity and capability discovery should not depend on informal knowledge; a validated roster could prevent failed routing.
- The failed RLH dispatch remains a fallout candidate for routing/schema safeguards. It must remain recorded as failed dispatch context and must not be upgraded to execution evidence.
- No fallout action is initiated by this checklist; these observations preserve the original Q-020 objective for future work.

## Completion condition for this checklist

**Ready for independent validation when:** this file exists in the active run directory, all nine lifecycle stages have required inputs, outputs, human gates, evidence locations, and explicit pass/fail criteria, the failed RLH dispatch is preserved as context, and no protected files or queue state were changed.  
**Not complete:** Q-020 remains `IN_PROGRESS` until independent validation and explicit human acceptance occur.

Requested creation of the metadata-only checklist at:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-020_TARS2_HandoffChecklist.md`

It covers all nine lifecycle stages, required inputs/outputs, human gates, evidence locations, pass/fail criteria, unnecessary manual steps, fallout candidates, and preserves the failed RLH dispatch context. Q-020 status remains `IN_PROGRESS`; persistence is pending confirmation.
