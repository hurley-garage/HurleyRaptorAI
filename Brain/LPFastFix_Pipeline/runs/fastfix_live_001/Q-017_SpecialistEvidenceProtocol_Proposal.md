# Q-017 Specialist Evidence Protocol Proposal

## Purpose

Provide a minimal, reusable method for capturing specialist observations, validations, audits, completion receipts, and returning results to the Manager without changing application code, promoting permanent lessons, or expanding Q-017 scope.

## Design principles

- Reuse existing queue, roster, routing, run-directory, and receipt conventions.
- Keep specialist work metadata-only unless the authorized item explicitly permits another scope.
- Separate readiness, authorization, execution, validation, acceptance, and persistence.
- Preserve failed attempts as context; do not treat them as successful evidence.
- Use one evidence artifact per specialist handoff or validation when practical.
- Return concise results to the Manager with paths to the authoritative artifacts.
- Never claim persistence until the save is confirmed.

## Minimal lifecycle

1. **Intake**
   - Record queue item ID, priority, lane, run directory, objective, scope, and authorization state.
   - Confirm the assigned specialist and exact return route.

2. **Dispatch**
   - Use the existing `chat_request` capability.
   - Put the recipient in top-level `routeto`.
   - Include the task, boundaries, expected evidence, and return format in `payload.message`.
   - Attach only relevant existing artifacts using attachment objects with `path`.

3. **Specialist observation**
   - Record what was inspected, the source paths, observed facts, and limitations.
   - Distinguish observations from conclusions and recommendations.
   - Record routing, payload, authorization, or execution fallout without silently retrying or changing scope.

4. **Validation or audit**
   - State the validation question and authorized test/check.
   - Record each result as `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`.
   - Preserve relevant failure artifacts and identify whether the failure affected the conclusion.
   - Record independent reviewer identity and review scope when applicable.

5. **Completion receipt**
   - Create a clearly named run-directory artifact containing:
     - Item ID and title.
     - Date, lane, run directory, and authorization context.
     - Scope completed and scope explicitly not completed.
     - Evidence artifact paths.
     - Results and limitations.
     - Fallout or recovered protocol errors.
     - Acceptance status.
     - Queue/status-report reconciliation state.
   - Do not change the queue or status report unless separately authorized.

6. **Return to Manager**
   - Send a concise result containing:
     - Item ID and current work state.
     - Outcome and confidence boundary.
     - Receipt path.
     - Supporting evidence paths.
     - Unresolved limitations or fallout.
     - Any required Manager follow-up.
   - The Manager reconciles the result against the authoritative queue and records any later transition separately.

## Reusable receipt shape

```text
Item:
Priority/Lane:
Run directory:
Authorization:
Specialist:
Objective:

Scope completed:
Scope not completed:

Observations:
- ...

Validation/audit:
- Check:
  Result:
  Evidence:

Failures/fallout:
- ...

Independent review:
- Reviewer:
- Scope:
- Result:

Conclusion:
Limitations:
Receipt path:
Queue/status reconciliation:
Required Manager follow-up:
```

## Stewardship rules

- Do not invent a new registry, database, permanent lesson, or application-code mechanism.
- Do not infer specialist capability from the queue alone; use the configured roster or ask.
- Do not treat a conversational response as persistence.
- Do not treat a completion receipt as proof that queue reconciliation occurred.
- Do not retroactively claim `IN_PROGRESS`, completion, acceptance, or execution that was not recorded.
- Do not automatically begin follow-up work because fallout was observed.
- Keep one authoritative receipt path and reference supporting artifacts rather than duplicating their contents.
- Retain limitations from prior evidence, including manual queue maintenance, uncertain feedback delivery, and unproven authorization or restart behavior.

## Basis in existing completed-work evidence

- **Q-013:** Separate runtime receipts, recovery validation, independent review, and remaining limitations.
- **Q-015:** Fresh authoritative queue snapshot, item-by-item reconciliation, receipt references, and explicit hold/backlog context.
- **Q-016:** Correct top-level routing, supervised round trips, and distinction between readiness and authorization.
- **Q-020:** Metadata-only lifecycle, preserved failed dispatch context, checklist/validation receipt separation, and manual lifecycle boundaries.
- **Q-021:** Explicit test-by-test outcomes, unchanged queue observation, and separation of runtime validation from queue reconciliation.
- **Q-022:** Recovered protocol errors, invalid-route handling, feedback boundaries, and documented unproven behavior.
- **Q-023:** Controlled test evidence, independent verification, external review context, acceptance, and retained limitations.

## Proposed Q-017 outcome

Adopt this as a run-local, metadata-only operating proposal for Q-017. It is intentionally not a permanent lesson, application change, queue transition, or completion of Q-017.
## Persistence Confirmation and Manager Notification

The Q-017 proposal was saved and persistence was confirmed at:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-017_SpecialistEvidenceProtocol_Proposal.md`

Summary: The proposal defines a minimal metadata-only lifecycle for specialist intake, authorized dispatch, observations, validation/audit results, completion receipts, and concise Manager returns. It reuses existing queue, roster, routing, attachment, receipt, and reconciliation conventions; preserves failures and limitations; distinguishes readiness, authorization, execution, validation, acceptance, and persistence; and avoids application changes, permanent lessons, queue transitions, or Q-017 completion.
