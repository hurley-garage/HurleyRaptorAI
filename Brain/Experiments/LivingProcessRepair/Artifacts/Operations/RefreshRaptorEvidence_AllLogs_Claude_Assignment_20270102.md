# Restore Refresh live log sharing — Claude assignment
2027-01-02 | Charlie authorized restoring historical Refresh behavior | Builder Claude | Coordinator ChatGPT | Independent validator Gemini

Read existing shared handoff: G:\My Drive\RaptorCollaboration\Downloads\Happy_Shared_Handoff.md and current LP global handoff: G:\My Drive\RaptorCollaboration\Downloads\LP_Repair_Global_Progress_Next_Session_Handoff_20270102.md (both verified readable by coordinator). This narrow utility fix is separate from R3; no change to eleven-objective matrix or R3 scope.

Actual source: C:\hurley-garage\HurleyRaptorAI-net10\RefreshRaptorEvidence.ps1. Coordinator independently read GitHub checkpoint 8e888d4c0eccf6b730e6f4691026f43efa170b80, regression commit 37d8c5d13d3ab27d4a9d130d1e55d1f4a11ffbbd and its immediate parent. Exact regression is in the final G: Agentlogs copy loop, where the old predicate was replaced by the owner-map predicate. Restore the original one-line predicate only:
Current:
if ($owners.ContainsKey($file.Name) -or $file.Name -in @('LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip')) {
Desired:
if ($file.Extension -eq '.log' -or $file.Name -in @('LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip')) {

Purpose: overwrite all live agent .log files in G:\My Drive\RaptorCollaboration\Dashboard\Agentlogs, including Happy, TARS7, Spock7, Teacher, PlayerX/O, temporary agents; no destination-only deletion. Workspace ownership/archive classification remains intact. Preserve both ZIP mirrors, existing VerifyOnly behavior, and all newer reset/unassigned archival safeguards. No reset or log deletion; no unrelated files or changes to Teacher.json/Pet.json; do not touch Sync, or run full Sync. No Git commit/push before Charlie's closure approval.

Verify current local file matches expected source predicate exactly once; preserve original bytes/encoding/line endings and back up outside repo. Candidate is the one-line restoration above; ChatGPT reviewed historical before/after behavior independently. Claude may apply that exact scoped restoration to local script and read back; do not run anything destructive. After agents settle, run Refresh and verify all actual source .log names and SHA256 against G: copies; note any changed-during-copy files, stale destination-only files, or warnings rather than claiming pass. Verify only intended script line changed. If local source differs materially, stop. Gemini will validate actual diff and evidence; Charlie decides closure.
Save complete receipt with exact before/after diff, hashes, actual observed test verdict, source/dest log count and any mismatch directly to G:\My Drive\RaptorCollaboration\Downloads\RefreshRaptorEvidence_AllLogs_Claude_Receipt_20270102.md. Check filename before saving, save once, read back. Reply with PASS/FAIL/BLOCKED and exact path only, then stop. No chat dump.
