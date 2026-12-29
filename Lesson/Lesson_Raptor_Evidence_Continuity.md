# Lesson: Raptor evidence continuity and reset preflight

**Origin:** CMH-supervised LPFastFix / shared evidence operations, December 29, 2026  
**Status:** v1 candidate for CMH approval and positive live documentation capture.  
**Intended production path:** `Lesson/Lesson_Raptor_Evidence_Continuity.md`

## What we learned

A refresh utility and a reset utility form one evidence continuity contract. A working ZIP is not a complete repository copy. It contains current-cycle operational evidence and a supporting-file delta, plus a cumulative SHA-256 index that carries known supporting versions across reset boundaries.

- Keep current live workspace logs, queue and status report outside cross-cycle suppression.
- Enumerate run files eligible under the current reset cutoff and shared Jobs, Lesson and docs assets. Compare supporting files against current-cycle entry hashes and the cumulative index. Capture only new/changed supporting content; retain previously captured entries during the cycle.
- The timestamp cutoff for run files remains existing behavior. The index is not a reconstruction of historical evidence and cannot establish what was never captured. Preserve historical archives; do not change the cutoff or attempt reconstruction as part of this flight.
- A reset may not establish a new cutoff unless the current working evidence is ready. Checking live log hashes alone is insufficient: a stale or absent queue, report or eligible supporting file could otherwise be omitted from the archived evidence.
- Use the same source enumeration and verification rules for refresh and reset. Refresh `-VerifyOnly` requires a current-cycle ZIP with a consistent index and no missing or stale eligible entries. It never writes. Reset calls verification before creating receipts or archiving/deleting logs, and rejects incompatible refresh scripts.
- If either lane has live logs, both lanes must pass evidence verification; only lanes with live logs advance on reset. No-live-logs reset remains a no-op. It does not constitute a successful live reset test.

## Operational lifecycle

1. C: remains authoritative. Work can be reviewed using G: copies, but do not reset or refresh real evidence on the reference copy.
2. Allow genuine agent activity to settle. Ensure no unrelated real work is pending. Before any mutable live test, retain a separate verified checkpoint of the affected working ZIPs in local TEMP.
3. Refresh the authoritative working ZIPs and verify their current cycle, operational entries and supporting deltas.
4. Preview reset. A successful preview writes nothing and does not authorize deletion. Only CMH authorizes real reset, with Raptor and all log writers closed.
5. On offline apply, archive and verify the log and evidence ZIPs and successful receipt before clearing the applicable live logs. Preserve historical evidence and the still-existing working ZIPs. Do not confuse publication artifacts with independent rollback checkpoints.
6. Refresh the new cycle. The active lane starts with current operational files; already indexed supporting files do not recur unless changed. Inactive lanes retain their existing cycle. Verify both and confirm an immediate unchanged refresh leaves the ZIP bytes alone.
7. Prove both unchanged suppression and positive new/modified supporting capture separately. Use legitimate documentation changes rather than artificial production artifacts. Stop and investigate discrepancies before further reset, refresh or publication.

## Demonstrated evidence (December 29, 2026)

- The original reset preview accepted missing supporting evidence with correct live logs. The disposable harness reproduced that defect.
- v1 reset/refresh candidates passed 23 Windows checks, including old-refresh dependency rejection, stale run/shared/queue/report/log rejection, bad index/cycle/missing ZIP rejection, controlled reset, no-log no-op, cross-cycle continuity, the prior eight refresh regressions and original production hash preservation.
- Gemini reviewed the exact package: PASS WITH LIMITATIONS, no promotion blockers. Review was source/receipt inspection, not independent execution.
- Approved candidate hashes were independently verified through promotion to C:, with original copies stored in a verified TEMP checkpoint. All eight post-promotion refresh regression groups passed.
- Real Raptor startup generated two Spock2 logs in LPFastFix. Both lane preflights passed. Offline reset `20261229_162355_346` archived and cleared two logs, verified the new reset receipt and both new archives, preserved 45 matching historical artifacts and confirmed zero remaining live logs. Both working ZIPs and independent rollback copies retained exact pre-reset hashes.
- After the actual reset, LPFastFix refresh captured two operational entries, HurleyRaptorAISDLC remained unchanged at two, both lanes passed VerifyOnly and a repeated refresh reported both unchanged.

The positive real-repository added/modified documentation capture remains to be established; this lesson and the v3 process guide are the intended genuine changes for that check. Disposable positive capture was already demonstrated. The live reset exercised one active lane, not simultaneous activity in both lanes. A verified backup is not a tested restore. CMH acceptance and Git publication are still pending.

## Receipt references

Private Drive collaboration Downloads (do not publish unreviewed receipts):

- `ResetRaptorPreflight_v1_DisposableTest_20261229_155202.md`
- `Raptor_ResetPreflight_ReviewPackage_v1.md`
- `ResetRaptorPreflight_v1_Promotion_20261229_160707_453.md`
- `ResetPreflight_PostPromotion_20261229_160901.md`
- `ResetPreflight_LivePreview_20261229_162013.md`
- `ResetPreflight_LiveApply_20261229_162355_075.md`
- `ResetPreflight_NextCycle_20261229_162532.md`

Authoritative run-folder artifacts (LPFastFix):

- `LPFastFix_Reset_20261229_162355_346.status.txt`
- `LPFastFix_Logs_20261229_162355_346.zip`
- `LPFastFix_Evidence_20261229_162355_346.zip`

## Scope

This lesson is reusable knowledge, not authorization to reset, recover, transition a queue, rewrite history, publish evidence, or modify application runtime state. Historical omissions, scanner improvements, Drive synchronization automation and intervention/Hold/Recover application validation remain separately scoped work.
