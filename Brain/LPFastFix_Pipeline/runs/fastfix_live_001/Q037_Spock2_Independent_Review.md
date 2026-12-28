## Spock2 Independent Review

**Disposition: PASS WITH BLOCKERS — NOT PRODUCTION-READY.**

The consolidated proposal correctly strengthens the safety boundary and should be treated as the controlling design. The blockers are substantive rather than editorial.

### 1. Strict preview boundary

**Accepted.** Preview must remain console-only. Reading metadata, hashes, ZIP contents, and process state is acceptable only if the target environment confirms those operations do not mutate access metadata or create synchronization state.

Required validation should include:

- Before/after recursive inventory and hashes.
- Confirmation that no guard, lock, status, receipt, manifest, temporary, incomplete, evidence, or final archive is created.
- Failure paths, not only successful preview.
- Concurrent previews.
- Read-only, locked, missing, malformed, and ambiguous inputs.

A preview status file or “last preview” marker would violate the stated contract.

### 2. Writer quiescence

**Blocking.** `-OfflineAcknowledged` is necessary but is only an operator assertion. A process-name check is not enforcement and cannot prove that another process, scheduled task, service, shell, or already-running handle cannot write logs.

Production readiness requires one of the following:

1. A documented cooperative writer protocol in which all writers acquire a shared/exclusive lock or lease, and apply acquires an exclusive maintenance lock that remains held through deletion; or
2. An independently enforceable operating-system mechanism that prevents all relevant writers during the entire operation.

The mechanism must address a writer starting after the initial process check. If no enforceable protocol exists, the apply operation must remain non-production.

### 3. Deletion race

**Blocking.** Final path, size, timestamp, and hash checks are still vulnerable to a time-of-check/time-of-use race. They prove only that the files matched at the instant of verification.

The final verification and deletion must occur while the quiescence/maintenance exclusion remains active. Otherwise, an approved file may be replaced, appended, renamed, or recreated between verification and deletion.

The validation plan correctly identifies append, replacement, rename, creation, and late writer-start scenarios. These tests must demonstrate prevention or reliable detection—not merely detection during a later scan.

### 4. Exact evidence-set semantics

**Decision: require exact-set validation unless the design explicitly documents a weaker contract.**

For each active lane, define a canonical expected set containing:

- Canonical relative path.
- Lane ownership.
- File identity rules.
- Expected hash and size.
- Required evidence entry mapping.

Reject missing, duplicate, cross-lane, malformed, unexpected, and same-lane extra entries if the working evidence ZIP is intended to represent an exact snapshot. Path normalization, case handling, separator rules, Unicode behavior, and duplicate ZIP-entry handling must be explicit.

Allowing arbitrary same-lane extras weakens the evidence guarantee and can conceal stale or newly introduced files.

### 5. Evidence ZIP preservation

**Blocking ambiguity requiring correction.**

“Copy its bytes to the staged evidence archive” must mean an exact byte-for-byte filesystem copy of the working evidence ZIP, not extraction and recompression and not insertion into another wrapper ZIP. The implementation should:

- Open the source only for read.
- Copy bytes to a distinct staged destination.
- Compare source and staged SHA-256 hashes.
- Verify required entries from the staged copy.
- Rehash the source afterward.
- Never replace, append to, normalize, delete, or recreate the working evidence ZIP.

If the staged artifact is intended to be a wrapper archive, that is a different contract and does not satisfy byte-preserving archive-copy semantics without additional specification.

### 6. Staged archive publication

**Accepted with required validation.**

The incomplete-to-final transition must be non-overwriting and collision-safe. A final archive name must never be treated as valid merely because it exists. Publication should fail if the destination already exists, and verification must occur against the exact staged bytes/content before publication.

The fixture must independently inspect:

- Entry names and relative paths.
- Entry count.
- Content hashes.
- Unicode and long paths.
- Read-only files.
- Empty files and empty directories if applicable.
- Hidden files.
- Duplicate or normalization-colliding names.
- Interrupted creation and publication.

`Compress-Archive` behavior must be verified in the target PowerShell/runtime rather than assumed.

### 7. Partial deletion and recovery

**Accepted, but not rollback-capable.**

The proposal correctly rejects transactional-deletion claims. After the first successful deletion, recovery is necessarily operator-directed. The report must distinguish at least:

- `Completed`
- `FailedBeforeDeletion`
- `PartialDeletion`
- `UncertainReport`

Every intended log needs an individual result, including not attempted, deleted, failed, and uncertain. The report must preserve verified archives and identify remaining logs. Recovery must not automatically retry, delete additional logs, or overwrite prior run artifacts.

If durable report publication fails, the operation must enter `UncertainReport`; it must not be represented as success.

### 8. Guard behavior

**Accepted.** The guard must be acquired before any mutable apply work, must not be used by preview, must not be silently removed when stale, and must be released in `finally`.

The test must cover:

- Existing active guard.
- Stale guard.
- Exception after acquisition.
- Failure during archive staging.
- Failure during publication.
- Failure during deletion.
- Guard-release failure.

A stale guard should require explicit operator review and a separately authorized cleanup action.

### 9. Reporting durability

**Blocking until demonstrated.**

A temporary report followed by atomic publication is appropriate, but the target filesystem’s rename and durability behavior must be tested. Report publication failure must itself be reported as uncertainty where possible, without masking the underlying cleanup state.

The report should include the run identifier, immutable source hashes, archive paths and hashes, publication states, final revalidation, per-file deletion results, remaining files, and recovery instructions.

### 10. Packaging and execution

**Blocking.** The reviewed file is `.ps1.txt`, not an executable PowerShell script. Execution and launch behavior require separate approval. The validation plan must ensure that no test accidentally invokes or modifies the production source.

## Final disposition

The proposal is technically sound as a safety-oriented correction and validation design, but the following remain release blockers:

1. Enforceable writer quiescence through deletion.
2. Elimination or controlled prevention of the deletion TOCTOU race.
3. Explicit exact evidence-set semantics.
4. Unambiguous byte-preserving evidence-copy behavior.
5. Target-runtime archive and publication testing.
6. Demonstrated partial-deletion and uncertain-report handling.
7. Approved packaging and execution procedure.

No production patch, live cleanup, or live-run authorization is recommended until all blockers pass disposable-fixture validation.
[//APPEND_TO]
