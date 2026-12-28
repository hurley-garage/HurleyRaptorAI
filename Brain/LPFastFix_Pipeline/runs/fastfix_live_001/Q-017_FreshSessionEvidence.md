# Q-017 Fresh-Session Evidence

- **Date:** December 27, 2026
- **Queue item:** Q-017
- **Objective:** Validate consistency between the promoted specialist-evidence lesson and the loaded startup orientation.
- **Scope:** Metadata-only review; no permanent lessons, application code, or queue state.
- **Authorization:** CMH authorized the Q-017 fresh-session validation.
- **Assigned specialist:** TARS2 (AI-7, Builder)
- **Return route:** Manager

## Check Performed

Compared `Lesson/Lesson_Raptor_SpecialistEvidence.md` with the loaded `Lesson_Raptor_StartupOrientation.md`, focusing on action protocol, persistence confirmation, routing, evidence handling, and scope controls.

## Observations

- Both documents require recognized action markers and distinguish emitted actions from confirmed persistence.
- Both require persistence confirmation before claiming an artifact was saved.
- The specialist lesson reinforces the startup requirement to use authorized `chat_request` routing and relevant attachments for Manager handoffs.
- The specialist lesson adds proportionate evidence requirements: objective, scope, observations, conclusions, explicit validation outcome, limitations, evidence paths, and fallout.
- The specialist lesson is consistent with the startup prohibition against guessing paths or capabilities and against unauthorized work.
- The requested artifact belongs in the active run directory and does not require changes to permanent lessons, application code, or queue state.

## Outcome

**PASS** — The promoted specialist-evidence lesson is consistent with the loaded startup orientation and provides compatible, more specific guidance for validation artifacts and Manager handoffs.

## Limitations and Fallout

- This is a document-level consistency review only; no filesystem persistence or downstream delivery has yet been confirmed.
- No failures or recovery events were observed during the review.
- The artifact must be confirmed persistent before the result is claimed as saved; Manager notification is a separate subsequent action.

## Artifact Path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-017_FreshSessionEvidence.md`
