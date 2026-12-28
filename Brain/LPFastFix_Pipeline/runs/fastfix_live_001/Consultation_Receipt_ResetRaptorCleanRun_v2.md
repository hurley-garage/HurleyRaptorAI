# Consultation Receipt — ResetRaptorCleanRun_v2

**Review scope:** Workspace separation, evidence preservation, cleanup safety, and live-use validation. The supplied `.ps1.txt` content was reviewed only; it was not executed or modified.

## Findings

1. **Critical — cleanup race:** The final hash check is not an atomic reservation. A writer can append or replace a log after validation and before `Remove-Item`, allowing newer data to be deleted.
2. **High — partial completion:** Archive creation and deletion occur per lane. A later failure can leave earlier archives present, and deletion failure can clear only part of a lane. There is no transaction, rollback, or durable completion manifest.
3. **Medium — process check is insufficient:** Checking for a process named `Dashboard` does not prove that all Raptor writers are stopped, and it does not prevent a writer from starting after the check.
4. **Medium — evidence scope is permissive:** `Check-LogEntries` rejects cross-workspace `.log` entries but permits additional same-lane log entries in the working evidence ZIP. If the evidence ZIP is intended to be an exact snapshot, this is under-validation.
5. **Medium — archive assumptions need validation:** The design relies on `Compress-Archive` producing entry names matching the flat live-log names. This should be tested with representative paths, long names, Unicode names, and duplicate-name edge cases.
6. **Low — operational clarity:** The file is named `.ps1.txt`; if distributed unchanged, it will not execute as a PowerShell script. The intended extension and launch procedure should be explicit.

## Recommendation

Do not use live cleanup until the race and partial-completion behavior are addressed. At minimum, require an explicit writer-quiescence/lock protocol, revalidate or hold exclusive access through deletion, and add a durable manifest containing source hashes, archive hashes, lane ownership, and completion status. Make validation fail closed if the evidence ZIP must exactly match the expected set.

## Proportionate validation before live use

- Run preview mode against an isolated fixture with two lanes and deliberately mixed/unknown logs.
- Test missing, duplicate, stale, cross-lane, same-lane-extra, modified, read-only, locked, Unicode, long-name, and newly-created-during-run logs.
- Inject failures after each archive and during deletion; confirm no untracked loss and that rerun/recovery behavior is documented.
- Verify archive entry names and SHA-256 hashes independently.
- Test the actual Raptor shutdown/lock mechanism rather than relying only on process-name detection.
- Perform one supervised canary run with backups and confirm restoration from both generated archives.

**Conclusion:** The preflight and hash checks provide useful safeguards, but the live cleanup path is not yet safe against concurrent writers or partial execution.
## Reconciled Review

The peer findings are consistent with my review, with the following risk adjustments:

- **Partial failure:** Fresh millisecond timestamps prevent ordinary archive-name collisions, and `$ErrorActionPreference = 'Stop'` plus pre-deletion verification means failures generally stop further destructive work. However, reporting remains console-only, and a failure during per-lane archive creation or deletion can still leave a mixed, partially completed state. This is an operational recovery concern rather than evidence that the script ignores failures.
- **Concurrent writers:** Under a genuinely supervised offline contract, with Raptor and all log writers stopped, the residual race is substantially reduced. It is not eliminated by the current process-name check, because another writer could start or a non-`Dashboard` writer could remain active.
- **Archive verification:** The script does verify each active workspace's generated log archive and copied evidence archive before any deletion begins. This addresses Gemini's final-verification concern for normal execution. Independent manifest/reporting would improve auditability but is not the smallest required correction.
- **Evidence preservation:** The existing incrementally maintained evidence ZIPs should remain untouched. The current `Copy-Item` behavior preserves each source ZIP byte-for-byte after hash verification; corrections must not rebuild, normalize, or replace those working evidence files.

## Smallest Responsible Corrections Under the Offline Contract

1. **Make the offline precondition explicit and fail closed:** document and require a supervised stop/quiescence step covering every Raptor log writer, not only a `Dashboard` process-name check.
2. **Add a single-instance guard:** prevent two reset invocations from running concurrently, using a lock or uniquely owned guard that is released reliably.
3. **Improve partial-failure reporting:** emit a durable run status/manifest identifying each lane's source hashes, generated archive paths and hashes, evidence-copy hash, verification state, and deletion state. This is reporting and recovery evidence, not a replacement for the existing evidence ZIPs.
4. **Retain the existing all-active-lanes pre-delete verification:** it is proportionate and should remain unchanged.
5. **Optionally stage generated archives before commit:** use a temporary staging location, verify there, then move/rename into final paths before deletion. This is useful if testing shows archive creation can leave incomplete final files, but it is secondary to the offline contract and single-instance guard.

**Reconciled recommendation:** The supervised offline contract is sufficient to avoid a broad redesign. Before live use, add explicit writer quiescence, a single-instance guard, and durable partial-failure reporting. Preserve the current fresh-timestamp behavior, stop-on-error behavior, all-lane pre-delete verification, and byte-preserving copies of incrementally maintained evidence ZIPs. Do not execute or modify the utility until those corrections are separately authorized.
