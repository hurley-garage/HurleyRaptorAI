# HurleyRaptorAI — Current Gemini Handoff
Date: December 29, 2026
Owner and acceptance authority: Charlie Hurley (CMH)
Status: Active development checkpoint; no final acceptance implied.

## Start here — CMH's next decision

**The next task is to investigate, review and fix reset preflight evidence verification in ResetRaptorCleanRun.ps1, then test that fix in isolation and in a controlled live cycle with the already promoted refresh utility.**

Do not restart with Raptor intervention, redo the successful refresh migration, reconstruct historical evidence, redesign the scanner, or close the refresh task prematurely. The pending positive live test of new/changed supporting files can be combined with the next authorized reset validation after the reset fix.

Read the following existing project files for orientation:
- `docs/Raptor_Lightweight_LP_Development_Process.md` — training for the external LLM; workflow, human authority, baseline, scope, recovery, independent review, closeout.
- `Brain/PinnedDiscoveries.md` — especially Discovery 5 (security) and Discovery 6 (evidence continuity across reset boundaries).
- `docs/architecture.md` — application and operational context.
- `docs/Raptor_Updated_TODO.md` and `docs/Raptor_Session_Handoff.md` — older detailed intervention record. This dated handoff and its companion TODO supersede their immediate priority and historical Git instructions, not the deferred application backlog.
- Root: `RefreshRaptorEvidence.ps1`, `Test-RefreshRaptorEvidence.ps1`, `ResetRaptorCleanRun.ps1`, `ScanRaptorSecurity.ps1`.

CMH operates Git and PowerShell locally using VS Code. Do not access or change GitHub on CMH's behalf. Public repo; no blanket staging, force pushes, history rewriting, or cleanup commands. First verify actual state (read-only) rather than assume it.

## Current technical baseline

The refresh script now enumerates both workspace-specific sources and shared Jobs/, Lesson/, docs/ recursively. Current operational queue.json, status_report.md and assigned chat/backchannel logs are always eligible; they are not suppressed by the cumulative index. Normal integrity hashes and same-cycle unchanged detection still apply.

Eligible supporting files under run/, Jobs/, Lesson/, docs/ are filtered by a cumulative path-to-SHA-256 index embedded as `_RaptorEvidenceIndex.json` in each working ZIP. The cycle marker is `_RaptorEvidenceCycle.txt`. These metadata entries do not count as evidence entries. The index is carried into the next cycle only after the old working ZIP is confirmed archived. Existing same-cycle retention is intentional. A legacy missing index is seeded from physically captured entries, not guessed history; present inconsistencies are rejected if detected. Old run cutoff behavior is unchanged.

Workspace paths:
- LPFastFix: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`
- HurleyRaptorAISDLC: `Brain/HurleyRaptorAISDLC_Pipeline/runs/sdlc_live_001`
- Working ZIPs: `Dashboard/Agentlogs/LPFastFix_agentlogs.zip`, `Dashboard/Agentlogs/HurleyRaptorAISDLC_agentlogs.zip`

Exact promoted LF script SHA-256 hashes observed on CMH machine:
- RefreshRaptorEvidence.ps1: BDB5FE9B5499F7AB780389B5C6DA9A9F9290B7C7E8F794B18126F66397F38EAB
- Test-RefreshRaptorEvidence.ps1: 2779B84199BDBDCD0ECC5FDB58631B5AF7092E1E13438CE3579755C1E186D727
- Reset script SHA-256 in supplied pre-change archive: D03801445424FC9511201426CDB99ED32C05408AA40DCE5A7F169E8757B8BCE9. No reset implementation change was authorized or made; verify actual local hash before using this baseline.

## Evidence and receipts

1. Original shared-folder omission reproduced; disposable tests passed, Gemini and Claude reviewed PASS WITH LIMITATIONS.
2. Initial production refresh captured 63 shared files per workspace: 30 Jobs, 20 Lesson, 13 docs. 98 LPFastFix / 73 SDLC evidence entries. Both ZIPs had identical shared paths and hashes. This first capture was broader than CMH intended for future cycles; accepted as the forward baseline, not as proof of incremental suppression.
3. Cumulative index candidate passed eight disposable groups and independent Gemini/Claude review (PASS WITH LIMITATIONS, no blockers); promoted pair re-tested, eight groups passed. Included legacy migration, simulated reset, new/changed supporting files, unchanged suppression, invalid index rejection.
4. Live migration: 0 refreshed evidence entries, 98 / 73 retained. Direct comparison of before/after uploaded ZIPs established all existing entries byte-identical; only index added. 88 indexed supporting LPFastFix entries, 63 SDLC entries; each hash matched actual archived bytes. Root operational evidence not indexed.
5. Security wrapper scanned the two working ZIPs: 165 text items, 0 credential candidates, 11 privacy groups (local user paths), 10 image items skipped. This is pattern screening, not certification. It did NOT scan later reset archives/receipts. No further security scanner development authorized in this task.
6. Real reset preview passed; successful actual reset receipt stamp **20261229_131414_547**, both lanes RESET_COMPLETED, zero live logs remaining. Both evidence archive hashes matched respective working ZIPs and appeared in receipts; both log-archive hashes appeared in receipts. The archives are run-folder historical evidence intended for later review/publication, not the independent rollback checkpoint.
7. Independent rollback checkpoints created outside repository and verified by SHA-256. Most recent: `%TEMP%/RaptorRefreshCheckpoint_00b61c9607b64e5683d0acaa99ae8c04` (two pre-refresh working ZIPs). Earlier duplicate: `%TEMP%/RaptorRefreshCheckpoint_fbc1ae447f074777a90dfec8458d8c2d`. Verify existence/hash if needed; do not delete or overwrite. Restore procedure not yet tested.
8. Actual post-reset refresh: LPFastFix 2 entries; SDLC 2 entries. Read-only comparison of each new cumulative index with its checkpoint: **0 differences in both**. Each working ZIP contains only queue.json, status_report.md, _RaptorEvidenceIndex.json, _RaptorEvidenceCycle.txt. Thus real next-cycle unchanged-support suppression and index continuity passed. No real new/changed support-file positive test yet.

There was no reset code change between steps 1–8. App was closed for reset and live refresh; reverify actual state before any new mutation.

## Next task details: reset preflight review, fix, test

Observed deficiency (Discovery 6): ResetRaptorCleanRun.ps1 currently checks the working ZIP's assigned current log content and archive hashes, but does not check whether all currently eligible supporting and operational evidence has been captured before the reset boundary advances. Older run files excluded by cutoff were found absent in inspected prior archives. CMH has explicitly drawn a line: **do not recover or reconstruct old missing evidence. Preserve history and improve forward capture.**

Recommended investigation scope, subject to CMH review:
- Inspect actual current reset source and current refresh source together. Establish reset's preview/apply behavior, no-live-log behavior, lock ownership, staging/verification, receipt, and current cycle cutoff. Don't assume a reset with zero logs establishes a new cycle; inspect it.
- Define a narrow forward preflight consistent with the existing refresh capture policy: current assigned operational evidence must match; for current eligible supporting files, the cumulative index must agree with current source content and the current working ZIP must agree with its index where content is present. An unchanged item may exist only in earlier verified evidence, so do not incorrectly require every supporting file to appear in the current delta ZIP. Index absence/inconsistency needs an explicit safe outcome. Do not silently advance the boundary on stale or missing eligible evidence.
- Decide with CMH how missing working ZIPs and manually repaired/replaced ZIPs should behave. Do not delete/replace a real archive just to simulate it. Existing reset protects history and live logs; preserve those safeguards and RuntimeState.
- Use a versioned candidate and a disposable repro of missing/stale evidence before writing production. Test both lanes, preview/apply as appropriate in isolated directories, complete/unchanged evidence acceptance, stale/missing eligible sources rejection without deleting logs, and no corruption of existing evidence. Preserve any additional discoveries as pins rather than broadening automatically.
- Review the candidate with CMH and independent reviewer(s) using one Markdown package containing exact diffs, full code context, test receipts, scope, and limitations. No ZIP/DLL attachment needed for a PowerShell source review.
- Only after approved promotion and post-promotion regression: use a verified independent local checkpoint and planned real documentation changes (one added supporting file and one modified existing file) to validate real refresh delta and the corrected reset boundary. Check actual hashes/entries, root operational evidence, index continuity, historical archive verification, and no-op behavior as required. Get CMH acceptance.

## Other pending scope; do not interleave

- Refresh review limitations: historical index-only entries cannot be independently rehashed against current ZIP, case-only rename/normalization, hidden/reparse/missing roots, legacy missing-index migration, partial lane publication, extra metadata counts, and three-cycle/deletion tests. Record for later prioritization, not an automatic new task.
- Archive scanner: candidate handling was confused. `Downloads/ScanRaptorArchives_v1.ps1` produced the earlier wrapper output (Mode Working), not the standalone reviewed candidate. Do not assume exact contents or promote it. Inspect/compare versions before future scanner work. Existing SEC-05 tracks archive screening; original ScanRaptorSecurity.ps1 was not intentionally edited.
- Before publication, inspect and screen actual newly created run-folder archives and receipts, including skipped binary content and user-path privacy. Working Agentlogs ZIPs are not intended for staging. SEC-01–08 remain open unless separately resolved.
- Raptor intervention/recovery: 147 deterministic checks passed earlier; live validation/CMH acceptance still pending, including hold placement and same-session failed startup recovery. Preserve unresolved RuntimeState and pending commands. No reset/cleanup of RuntimeState.
- Current Git working tree must be checked; last known modified files were Brain/PinnedDiscoveries.md, RefreshRaptorEvidence.ps1, Test-RefreshRaptorEvidence.ps1, and intentional untracked Downloads/. New reset archives/receipts may be ignored/untracked; never assume tracked or publishable. Earlier code/docs/security/evidence commits were published per prior session, so do not blindly follow outdated divergent-branch warnings.

## Collaboration requirements (CMH explicitly reinforced)

- One scoped task, one controlled step at a time. Say precisely what the step does, what it cannot prove, and what output is expected. Do not give multiple competing instructions or ask CMH to hunt for paths already supplied.
- Versioned downloadable candidate files go in the repository's existing **Downloads/** folder (e.g. ResetRaptorCleanRun_v1.ps1 and appropriately named test candidate); they do not earn a production-root position until passed/reviewed and CMH approves.
- Supply complete runnable scripts, not follow-up hand edits. Guard original and candidate hashes. Keep destructive real tests separate from disposable tests.
- Before testing that modifies persistent state, create and byte-verify a rollback checkpoint independent of publication archives. Record its precise location and recovery boundaries. Do not claim a restore has been tested if it has not.
- Reproduce a real defect, test candidate, review, promote, re-test, supervised live validation, acceptance, closeout, explicit Git staging/commit/push. Never declare completion based solely on a passing harness or review.
- Separate technical success from process success. Today's refresh tests passed but unnecessary assistant scope drift, candidate misplacement, repeated operations, and baseline confusion wasted time; CMH assessed assistant process handling as FAIL and chose Gemini as next lead. Follow the process, not the prior assistant's mistakes.

**Next action: inspect and review reset preflight, agree on the minimal fix, and prepare the first versioned disposable candidate. Do not run another real reset merely to start the investigation.**
