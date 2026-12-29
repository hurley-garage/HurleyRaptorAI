# HurleyRaptorAI — Current TODO, December 29, 2026
Owner: CMH. This dated TODO supersedes immediate priority in the older docs/Raptor_Updated_TODO.md; older application backlog remains applicable.

## 1. NEXT — reset preflight review and correction

- [ ] Read training process: docs/Raptor_Lightweight_LP_Development_Process.md; read current dated handoff, pins and actual refresh/reset scripts.
- [ ] Establish read-only local repo/app state, script hashes, current working ZIP/cycle/index, latest reset receipt and archived evidence, and checkpoint availability. No real reset now.
- [ ] Inspect current ResetRaptorCleanRun.ps1 preflight: log-only verification vs. full eligible evidence, no-live-log case, missing/manual-repair ZIP case, cycle transition, mutex, staging and failure behavior.
- [ ] Agree on a single minimal reset preflight correction with CMH, consistent with the existing refresh enumeration and cumulative index. Preserve log archive and receipt safeguards. Do not require unchanged historical support to be present in the current delta ZIP.
- [ ] Reproduce stale/missing eligible evidence in a disposable fixture. Create versioned candidate in Downloads/ and test in TEMP; no production files changed.
- [ ] Test rejection without log deletion/archive replacement; verify complete current evidence passes; preserve both lane ownership and historical archive safety.
- [ ] Prepare one Markdown review package (diffs, full scripts, receipts, limitations). Obtain CMH and reviewer approval, then explicitly promote exact tested files, rerun regressions.
- [ ] Only after reset fix is tested/reviewed/promoted: plan controlled live refresh + reset validation with a real added supporting doc and a modified existing supporting doc. Preserve independent verified rollback checkpoints before changing persistent test state.
- [ ] Verify only expected additions/modifications enter supporting delta, operational files always present, no-op unchanged, corrected reset archives/receipt and index continuity. Obtain CMH acceptance.

## 2. Refresh continuity — work completed, acceptance pending

- [x] Reproduced absence of shared Jobs/, Lesson/, docs/ files.
- [x] Added recursive shared collection to both working ZIPs; disposable tests/reviews passed.
- [x] Identified across-reset repeated full capture as a requirement gap before acceptance.
- [x] Added per-workspace cumulative SHA-256 index to the working ZIP; operational root files exempt from cumulative suppression; candidate and promoted regressions: eight pass groups.
- [x] Live legacy migration: 98/73 evidence entries unchanged; only metadata added; 88/63 supporting hashes verified.
- [x] Real reset completed, 16 logs archived/cleared, both receipts RESET_COMPLETED, archive hashes verified.
- [x] Independent local pre-refresh rollback checkpoint created and byte-verified.
- [x] Real next cycle: both ZIPs contain two operational evidence entries plus index/cycle marker; zero index differences per workspace; unchanged supporting files absent.
- [ ] Positive real added/changed supporting file capture and final acceptance; combine with next corrected reset validation as section 1.
- [ ] Record meaningful evidence receipt and process-doc improvements (versioned Downloads candidates, verified independent backup before mutable live tests, precise single-step guidance). Use these genuine changes for the positive supporting-file test rather than disposable artifacts in production.
- [ ] Pin remaining limitations without expanding the current correction (legacy index missing/reseed, historical index-only trust, case-only rename, hidden/reparse roots, partial lane publication, retention/deletion, three-cycle tests). No historical reconstruction.

## 3. After reset/refresh acceptance — publication and recordkeeping

- [ ] Review exact latest real reset archives and receipt pair (stamp 20261229_131414_547). Previous ZIP screening covered only working ZIPs: 0 potential credential groups, 11 privacy groups, 10 images skipped. Actual reset archives/receipts require explicit inspection before publication.
- [ ] Do not stage working Dashboard/Agentlogs ZIPs, local rollback checkpoints, or the entire Downloads/ directory. Inspect Git ignore status/working tree and select only intended files.
- [ ] Identify exact reviewed utility files, approved pins/docs/evidence receipts and any run archives CMH wishes to publish. Check credentials/privacy and skipped content; no blanket add or push. CMH controls Git.
- [ ] Update old TODO/handoff as appropriate after acceptance; current training doc remains authoritative for process but needs current naming/backup safeguard additions.
- [ ] Preserve accepted changes with scoped local commits and explicit push, verify local/remote alignment. No history rewriting or recovering old artifacts.

## 4. Deferred tasks — not authorized as part of next reset correction

- [ ] SEC-05: archive content scanner as a separate reviewed versioned candidate. Downloads/ScanRaptorArchives_v1.ps1 identity uncertain (earlier wrapper output); do not promote. Original ScanRaptorSecurity.ps1 unchanged. Existing SEC-01–08 in Brain/PinnedDiscoveries.md remain open.
- [ ] Verified restore procedure from independent pre-test backup; do not confuse Git-bound historical archives/receipts with rollback checkpoints or claim restore was tested.
- [ ] Raptor intervention and durable command recovery: 147 deterministic tests passed, but supervised live tests and acceptance outstanding. Resume using older detailed TODO/handoff after operational evidence work. Include Hold/Recover location, same-session failed-startup identity/context confirmation, unresolved command accounting, real provider cancellation, automatic intervention threshold, peer/UI/live workflows.
- [ ] Active workspace initialization bug (compare BUG-001), startup parallelism and activation workaround.
- [ ] Deferred workspace/app-wide intervention, other rails, retention and filesystem policies, learning/workflow queue priorities, operational utility usability. Read earlier detailed TODO for checklist.
- [ ] No RuntimeState deletion, no reconstructing historical missing evidence, no unauthorized changes to Jobs/Lesson/queues. Separately prioritize discoveries with CMH.

## Process invariants

One scoped change; versioned candidates in Downloads; deterministic disposable repro and tests; independent review; verified promotion; real acceptance with independent rollback checkpoint; pin fallout; explicit Git operations by CMH. Never bypass steps due to usage limits or prior model errors. Next actionable item is section 1, not section 4.
