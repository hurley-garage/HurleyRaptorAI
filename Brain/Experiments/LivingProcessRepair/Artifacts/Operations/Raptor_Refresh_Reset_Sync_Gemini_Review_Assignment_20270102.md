# Gemini independent review — all three Raptor operational scripts
2027-01-02 | Charlie explicitly requests review of Refresh, Reset and Sync together | Coordinator ChatGPT | Builder Claude | Independent validator Gemini
Scope: read-only independent review. Do not implement, run live operations, modify repo, or ask Charlie to carry files. One consolidated review, not three separate rounds.

## Inputs verified readable in Downloads by coordinator
- G:\My Drive\RaptorCollaboration\Downloads\Happy_Shared_Handoff.md
- G:\My Drive\RaptorCollaboration\Downloads\LP_Repair_Global_Progress_Next_Session_Handoff_20270102.md
- G:\My Drive\RaptorCollaboration\Downloads\RefreshRaptorEvidence_AllLogs_Claude_Assignment_20270102.md
- G:\My Drive\RaptorCollaboration\Downloads\RefreshRaptorEvidence_AllLogs_Claude_Receipt_20270102.md
- G:\My Drive\RaptorCollaboration\Downloads\Sync_RaptorCollaboration_ProtectNewerG_Claude_Assignment_20270102.md
- G:\My Drive\RaptorCollaboration\Downloads\Sync_RaptorCollaboration_ProtectNewerG_Claude_Receipt_20270102.md

Baseline source: GitHub hurley-garage/HurleyRaptorAI at 8e888d4c0eccf6b730e6f4691026f43efa170b80, root files RefreshRaptorEvidence.ps1, ResetRaptorCleanRun.ps1, Sync-RaptorCollaboration.ps1, Test-RefreshRaptorEvidence.ps1. Coordinator read all four. For Refresh and Sync reconstruct Claude's proposed exact files from baseline + receipt diffs, verify expected post-change hashes where possible (LF ASCII). Reset has no change reported; review actual baseline and interaction; distinguish local verification not done from verified source. Do not assume the G: mirror has candidate files or exact current C: versions; Claude reports local readback. If required data missing, identify exact path and stop. Do not require an unavailable live results file yet (the Windows tests are pending).

## User's operational contract to review
Refresh: Raptor remains open, send chat/backchannel, wait for activity to settle, run Refresh. Incrementally capture eligible changed evidence for two existing working ZIPs; copy ALL live .log files and the two ZIPs from C: to G: Agentlogs, overwrite live snapshots regardless of G: timestamp (C: logs are authoritative), retain destination-only files, no deletion. VerifyOnly must remain read-only. Current fix restores historical, one-line filter; unrelated ownership rules stay intact. Assess stale/changed concurrent logs, reporting and whether the test proves actual changed unassigned log reaches G: while Raptor open. Claude's existing Windows test block requires shutdown; that is NOT the ordinary Refresh workflow. Identify minimal correction to validation and dependent test hash pin (not modified yet).

Reset: after an iteration, close Raptor/all writers, final Refresh, preview, then guarded apply. Preserve working evidence ZIPs by archival copy; create timestamped verified log ZIP(s) and reset receipts in each active existing lane; other live logs get a separate local archive/receipt outside repo. Delete live logs only after archive/live-set verification. Working ZIPs remain until next Refresh rebuilds for new cycle. No agent memories/lessons/configs or unrelated files touched. Assess safety and compatibility with restored Refresh, unassigned-only behavior and preservation/visibility of logs outside two legacy lanes. Note that local unassigned archives are not automatically on G: or GitHub. No new redesign unless material blocker; differentiate deliberate behavior vs defect.

Sync: one-way C:→G:, preview by default, new and newer C: files copied; identical skipped; newer different G: and equal-time different G: skipped and listed in receipt; destination-only files retained. Review complete exact diff, tests (18/18 Linux, old 9/18), Windows compatibility, rechecks/race caveat, exclusion and receipt behavior; no silent overwriting newer G: files in normal settled operation. SYNC_PASS with kept files does not mean identical mirror. Assess actual test evidence not just claim; recommend Windows disposable test and preview of real roots before any live apply. No timing-based proof of content freshness; note limits. Do not run actual sync/reset or destructive tests. Check interaction across scripts, especially intentional distinct overwrite policy of Refresh vs Sync.

## Output and stop
Give independent verdict for each script and combined process: ACCEPT / ACCEPT WITH CHANGES / BLOCKED plus exact required corrections vs nonblocking limitations, tests actually executed vs not, smallest single Windows validation plan. No claim of live completion. Save complete review once, read back, no duplicate:
G:\My Drive\RaptorCollaboration\Downloads\Raptor_Refresh_Reset_Sync_Gemini_Review_20270102.md
Reply only concise verdicts, output path and material blockers, then stop. No full artifacts in chat. No production changes; Charlie retains final closure approval.
