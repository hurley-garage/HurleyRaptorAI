# Specialist Evidence Lesson

## Purpose

Use a minimal, reusable, metadata-only process for specialist evidence and Manager handoffs. Apply the lightest evidence burden that supports the task; avoid unnecessary paperwork for simple work.

## Artifact naming

- Save run-local artifacts in the active run directory.
- Use clear names containing the queue item and purpose, such as:
  - `Q-017_SpecialistEvidenceProtocol_Proposal.md`
  - `Q-017_Validation.md`
  - `Q-017_Completion.md`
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
- **Notification:** Explicitly notify the Manager through the authorized route, including the item state, result, confidence boundary, receipt path, supporting evidence paths, limitations, fallout, and required follow-up.
- Do not treat an emitted command, conversational response, or receipt alone as proof of delivery or queue reconciliation.

## Recommended common-orientation addition

Add a short startup note:

> Specialist handoffs must distinguish saved artifacts from delivered results. Return concise outcomes to the Manager with confirmed artifact paths, relevant evidence, limitations, and preserved failures or recovery context. Load detailed evidence-format guidance only when the assigned task requires it.

This recommendation is not a permanent-lesson change; it is a draft for later human review.
