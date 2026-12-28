# Q-037 Consolidated Minimal Correction and Disposable Validation Plan

**Artifact status:** Non-production design for independent Spock2 review  
**Sources:** `ResetRaptorCleanRun_v2.ps1.txt`; `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Proposal_ResetRaptorCleanRun_MinimalCorrection.md`; `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Consultation_Receipt_ResetRaptorCleanRun_v2.md`  
**Prepared by:** TARS2 / AI-7, Builder  
**Execution status:** Static review only. The production `.ps1.txt` was not modified or executed. No live cleanup, queue change, or non-read-only preview artifact was created.

## 1. Consolidated correction

Accept the prior direction on explicit offline quiescence, single-instance protection, staged archives, byte-preserving evidence copies, and apply-run recovery reporting, with these stricter requirements:

1. **Preview is strictly read-only.** Preview may read configuration, directory metadata, log bytes, existing evidence ZIP bytes, and process state. It may write only to console output. It must not create, open-for-write, lock, touch, rename, delete, or update status, manifest, receipt, guard, lock, temporary, incomplete-archive, final-archive, evidence, live-log, workspace, or queue files. No preview status report is permitted unless Spock2 independently proves it is non-mutating in the target environment.

2. **Apply requires explicit quiescence acknowledgement.** Add an apply-only acknowledgement such as `-OfflineAcknowledged`. It represents a supervised precondition that Raptor/Dashboard and every process capable of writing `Dashboard/Agentlogs/*.log` are stopped for the complete operation. A `Dashboard` process-name check is only an additional fail-closed check, never proof of quiescence.

3. **Apply acquires a single-instance guard before mutable work.** Use exclusive create/open in a documented location and release it reliably in `finally`. If acquisition fails, stop before archive or deletion work. Never silently remove a stale guard; require operator review. Do not acquire a filesystem guard during preview because creation and removal would violate strict read-only behavior.

4. **Stage and publish archives.** For each active lane, create:
   - `<lane>_Logs_<stamp>.incomplete.zip`
   - `<lane>_Evidence_<stamp>.incomplete.zip`

   Verify contents and hashes while staged. Only then rename/move each staged file to its final `.zip` name. A failed/interrupted staged artifact remains identifiable as incomplete and must never be treated as verified. A final name means verified output only.

5. **Preserve working evidence ZIPs byte-for-byte.** Treat each incrementally maintained evidence ZIP as an opaque source. Never rebuild, normalize, recompress, append to, replace, delete, or otherwise mutate it. Copy its bytes to the staged evidence archive, compare source and copy SHA-256 values, and verify required entries. The source ZIP’s pre/post hash must be identical. Any source change or copy/verification failure stops the run before deletion.

6. **Retain all-lane pre-delete verification.** No live log is deleted until every active lane has verified staged archives, all required publication steps have succeeded, writer/quiescence is rechecked, and the complete live log set plus each expected log hash still matches the initial snapshot.

7. **Add apply-only durable recovery reporting.** Create a report only for apply, using a temporary report followed by atomic publication where supported. Record run identity, mode, acknowledgement, guard state, lane ownership, source paths/hashes, source evidence hashes, staged/final archive paths/hashes, verification state, final revalidation, deletion result per log, and overall state. On failure, identify verified/incomplete artifacts, deleted logs, remaining logs, and recovery action. Report failure must not be represented as cleanup success.

8. **Do not claim transactional deletion.** If deletion fails after one or more successful deletions, retain verified archives and report `PartialDeletion`/`Failed`, including every deletion result. Do not automatically retry or delete additional files during recovery.

## 2. Apply state model and invariants

Recommended apply states:

`Started` → `QuiescenceAccepted` → `GuardAcquired` → `PreflightVerified` → `ArchivesStaged` → `ArchivesVerified` → `ArchivesPublished` → `FinalLiveSetVerified` → `Deleting` → `Completed`

Failure states include `FailedBeforeDeletion`, `PartialDeletion`, and `UncertainReport` if durable reporting cannot be completed.

Required invariants:

- Preview performs no state-changing filesystem operation and creates no durable artifact.
- The working evidence ZIP is never a write destination.
- No deletion occurs before all active lanes pass archive and final live-set verification.
- A final archive is never published before staged verification.
- Failed quiescence, ownership ambiguity, missing evidence, changed log, archive collision, or verification mismatch stops the operation.
- Existing historical archives and run files are not replaced.
- Stale guards require review rather than silent deletion.

## 3. Disposable validation plan

Use a fixture outside both live lanes and outside the live log directory. Use synthetic logs, configurations, and evidence ZIPs.

### A. Strict preview contract

1. Snapshot fixture listings, sizes, timestamps, and SHA-256 hashes.
2. Run preview normally and against no logs, unknown logs, missing run directory, missing evidence ZIP, stale/extra/duplicate/cross-lane entries, locked inputs, and read-only inputs.
3. Confirm console output is the only output.
4. Confirm no guard, lock, status, manifest, receipt, temporary, incomplete, or final archive exists before or after each run.
5. Confirm fixture contents and hashes remain unchanged.
6. Run concurrent previews and confirm neither creates synchronization artifacts or mutates files.

**Pass criterion:** every preview path, including failure paths, is read-only.

### B. Apply precondition and guard

- Apply without `-OfflineAcknowledged` must fail before mutable work.
- Simulated active writer or failed quiescence proof must fail closed.
- A second apply holding the guard must stop without mutation.
- Test release after success and injected exception.
- A stale guard must require review, not automatic deletion.

### C. Staging and publication

Inject failures during log archive creation, evidence copy, staged verification, and staged-to-final publication. Confirm incomplete artifacts remain marked, no unverified final archive appears, and live logs are not deleted. Test collisions and independently inspect entry names, counts, and hashes for Unicode, long, read-only, and representative paths.

### D. Evidence preservation

Hash each working evidence ZIP before and after successful and failed scenarios. Compare source and staged-copy bytes/hashes. Confirm no code path opens the working evidence ZIP for write or replaces/removes it.

**Pass criterion:** every source evidence ZIP is byte-identical before and after.

### E. Race and final revalidation

Arrange append, replacement, rename, and creation between initial snapshot and final deletion check. Confirm fail-closed behavior and no deletion of unverified/new data. If an exclusive writer protocol exists, test that it remains held through deletion. Test a writer starting after the process-name check.

**Pass criterion:** process-name absence alone is insufficient; the documented quiescence mechanism detects or prevents the race.

### F. Partial completion and recovery

Inject failures after each lane’s archive publication, after the first deletion, and during later deletion. Confirm no automatic retry. Confirm the durable apply report records source hashes, archive states, every deletion result, remaining logs, and recovery action. Confirm reruns do not overwrite existing archives or silently treat partial state as success.

### G. Disposable canary

After A–F pass, run one supervised apply against the fixture only. Independently verify archives, archive hashes and contents, source evidence byte identity, `Completed` report state, intended fixture cleanup, and absence of unintended changes. Confirm no live repository path was touched.

## 4. Static validation result

**STATIC REVIEW PASS WITH BLOCKERS — NOT PRODUCTION-READY.**

The source contains useful safeguards: stop-on-error behavior, ownership checks, preflight validation, archive entry/hash checks, final live-set/hash revalidation, and hash verification of copied evidence archives. The accepted proposal appropriately adds quiescence, single-instance control, staged publication, and recovery reporting.

No disposable fixture was executed in this session, and the production script was neither modified nor run. Therefore this result does not establish that race handling, partial-deletion recovery, archive entry behavior, rename semantics, or reporting behavior work in the target environment.

## 5. Blockers and disagreements for Spock2

1. **Strict preview disagreement:** the earlier proposal allowed a preview/status distinction conceptually. This consolidated correction rejects preview status artifacts by default. Spock2 must prove non-mutating behavior before any exception.
2. **Quiescence blocker:** absence of `Dashboard` does not prove all writers are stopped. An exact writer inventory and enforceable quiescence/lock protocol are missing.
3. **Deletion-race blocker:** final hash checks are non-atomic unless exclusive writer access is held through deletion or an equivalent mechanism is proven.
4. **Partial-deletion blocker:** reporting and archive preservation improve recovery but do not provide rollback. Recovery requires independent operator approval.
5. **Evidence-scope decision:** current checking permits extra same-lane `.log` entries. Spock2 must decide whether the working evidence ZIP is an exact snapshot; if so, exact-set validation is required.
6. **Archive behavior blocker:** `Compress-Archive` entry naming and edge cases are unverified for the target fixture.
7. **Reporting caveat:** apply-only reporting is mutable work and must never justify preview writes or mask report-publication failure.
8. **Packaging blocker:** the reviewed source is named `.ps1.txt`; execution and launch procedure require separate approval.

**Requested Spock2 disposition:** review the strict preview boundary, writer-quiescence mechanism, exact evidence-set rule, staged publication semantics, partial-deletion recovery, and disposable test evidence before any production patch or live run is authorized.
