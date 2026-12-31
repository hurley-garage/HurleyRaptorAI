# Q-003 Design: Duplicate Artifact Prevention

- **Item:** Q-003
- **Objective:** Define idempotent artifact and append checks for pipeline runs.
- **Scope:** Investigation and design only. No application-code changes, execution, promotion, queue transition, or unrelated work.
- **Outcome:** NOT PROVEN pending persistence and delivery confirmation.

## Work performed

Reviewed the supplied LPFastFix workflow, queue-intake, Raptor startup, Living Process, and specialist-evidence lessons; checked the authoritative queue snapshot; requested the existing Q-003 artifact to avoid duplicate creation; and found no existing artifact at the requested path.

## Confirmed observations

1. Q-003 exists exactly once in the supplied queue and is `BACKLOG`.
2. Its run directory is `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`.
3. Specialist artifacts must be run-local.
4. Persistence and notification are separate events.
5. Delivery to Manager must use the authorized route and the saved artifact as an attachment.
6. Queue JSON is a complete document and must not be modified by append operations.
7. The supplied evidence does not include the artifact-writer implementation, append implementation, locking behavior, retry behavior, or concurrency behavior.
8. Runtime duplicate prevention is therefore not confirmed.

## Design recommendation

Use one deterministic identity for every logical artifact:

`artifact_key = run_id + ":" + queue_item_id + ":" + artifact_type + ":" + logical_revision`

For Q-003, use the canonical path:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-003_Design.md`

At the artifact boundary:

1. Validate the exact run ID, queue item ID, artifact type, and run-local path.
2. Compute the deterministic artifact key.
3. Check for an existing artifact or idempotency record with that key.
4. If an existing record has the same content digest, treat the operation as an idempotent replay and do not create another artifact.
5. If an existing record has a different digest, stop with a duplicate/collision result; do not overwrite.
6. For a new key, create the canonical artifact once using exclusive creation or an equivalent serialized write.
7. Record the key, canonical path, digest, producer, and timestamp in a run-local idempotency record.
8. Confirm persisted content before reporting success or notifying Manager.

## Append-boundary checks

Every appendable logical record should have a deterministic record key. Before appending:

- reject a conflicting existing key;
- skip an identical existing key as an idempotent replay;
- serialize concurrent writers;
- never silently truncate or overwrite an existing artifact;
- keep queue replacement and queue transitions outside append handling;
- keep literal action markers inside artifact content from being interpreted as executable commands;
- verify final persisted content after the append.

## Minimum run checks

**Preflight:** validate run/item identity, canonical path, run-directory containment, and existing-key status.

**Write:** use exclusive or serialized creation, preserve existing content, and record a digest.

**Post-write:** confirm path existence, digest match, run-directory containment, persistence status, and exact return path.

## Confirmed versus proposed

- Run-local artifact requirement: **confirmed by lessons**.
- Separate persistence and notification: **confirmed by lessons**.
- Q-003 run directory and queue state: **confirmed by supplied queue**.
- Deterministic artifact key: **proposed**.
- Canonical-path enforcement: **proposed**.
- Exclusive or serialized write: **proposed**.
- Idempotency record and digest comparison: **proposed**.
- Duplicate append suppression: **proposed**.
- Actual implementation behavior: **not inspected**.
- Runtime prevention under retry, crash, or concurrency: **not run and not proven**.

## Limitations and fallout

No application implementation paths were supplied, so existing artifact and append behavior could not be inspected. No runtime or concurrency test was authorized or executed. Crash recovery between artifact creation and idempotency-record creation remains unresolved. Filesystem and provider atomicity remain unproven. This design has not received independent review by Spock2, and human acceptance has not occurred.

## Follow-up

Manager should confirm persistence, route this artifact to Spock2 for independent review, and obtain human acceptance before any queue transition. A later authorized validation should cover first write, identical retry, conflicting retry, duplicate append, interrupted write, and concurrent writers.

## Evidence paths

- `Brain/LPFastFix_Pipeline/queue.json`
- `Lesson/Lesson_LPFastFix_Workflow.md`
- `Lesson/Lesson_LPFastFix_Manager_QueueIntake.md`
- `Lesson/Lesson_Raptor_StartupOrientation.md`
- `Lesson/Lesson_LivingProcess_Foundation.md`
- `Lesson/Lesson_Raptor_SpecialistEvidence.md`

## Return

Exact return destination: **Scotty2**.

Persistence and delivery remain separate. This artifact is not yet claimed as saved until persistence confirmation is received.
