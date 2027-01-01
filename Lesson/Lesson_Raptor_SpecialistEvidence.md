# Specialist Evidence Lesson

## Purpose

Use a minimal, reusable, metadata-only process for specialist evidence and Manager handoffs. Apply the lightest evidence burden that supports the task; avoid unnecessary paperwork for simple work.

## Artifact naming

- Save run-local artifacts in the selected item's `run_dir`. If your active directory is a different folder, use the complete `Brain/...` path.
- Use clear names containing the queue item and purpose, such as:
  - `Q-017_SpecialistEvidenceProtocol_Proposal.md`
  - `Q-017_Validation.md`
  - `Q-017_Completion.md`
- For another attempt or review round, use a new name, such as `Q-017_Validation_r2.md`. Appending to the earlier file would mix the two results.
- Use one authoritative receipt or result artifact when practical; reference supporting artifacts rather than duplicating them.

## Proportionate evidence

For simple tasks, record only the objective, scope, key observation or result, limitations, and artifact path. For validation or audit work, additionally record:

- The check performed.
- An explicit outcome: `PASS`, `FAIL`, `NOT RUN`, or `NOT PROVEN`.
- Supporting evidence paths.
- Relevant failures, fallout, and recovery.
- Independent reviewer and review scope when applicable.

## Specialist responsibilities

1. Confirm the queue item, objective, scope, authorization, assigned specialist, and return route.
2. Use authorized routing and attach only relevant existing artifacts.
3. Record observations separately from conclusions and recommendations.
4. Preserve failures and limitations; do not silently retry or erase failed attempts.
5. Save the appropriate run-local artifact and verify persistence before claiming it was saved.
6. Return a concise result to the Manager.

## Validation outcomes

State what was checked and report an explicit outcome. A successful recovery may demonstrate that a later attempt worked, but it does not erase an earlier failure or prove unobserved downstream processing.

## Persistence and notification

Saving an artifact and delivering its result are separate events:

- **Persistence:** Confirm the artifact exists at its stated path before claiming it was saved.
- **Notification:** Return to the Manager with `chat_request`. Attach the saved artifact and keep the message to one short line each:
  - item ID and state;
  - outcome;
  - artifact path, plus supporting paths if needed;
  - limitations, confidence boundary and fallout;
  - required follow-up.
- Files carry the work; chat carries the next action. Do not paste the artifact into the message.
- Do not treat an emitted command, conversational response, or receipt alone as proof of delivery or queue reconciliation.

<!-- q028-evidence-recovery -->
## Recovering missing evidence

Dispatch work with the necessary source and evidence. If evidence
is missing, retrieve known files within existing authorization.
Otherwise request the missing evidence from the assigning agent.

Escalate to the human only when judgment, authorization or access
is genuinely required. Saving a result does not deliver it;
confirm persistence and explicitly return it to the Manager.
