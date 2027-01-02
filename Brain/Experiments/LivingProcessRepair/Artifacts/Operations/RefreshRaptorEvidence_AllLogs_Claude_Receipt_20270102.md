# Receipt: Refresh shares all live logs again

January 2, 2027, Eastern. Builder: Claude. Validator: Gemini. Closure: Charlie.

**Status: BLOCKED on the live run.** The one-line change is applied and verified on the C: drive. Refresh itself has not been run, because Claude cannot type into a terminal on the PC. Charlie runs the block at the end once. Its output is saved to `RefreshRaptorEvidence_AllLogs_Live_Results_20270102.txt` in Downloads, and that file holds the live verdict.

## The change

File: `C:\hurley-garage\HurleyRaptorAI-net10\RefreshRaptorEvidence.ps1`, line 334 only.

```diff
-                    if ($owners.ContainsKey($file.Name) -or $file.Name -in @('LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip')) {
+                    if ($file.Extension -eq '.log' -or $file.Name -in @('LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip')) {
```

| | SHA-256 | Bytes |
|---|---|---|
| Before | `00fc352f1fb81a706ff92321631d887fd7a63c8c15792cb7753fee6e92c2e0df` | 16,848 |
| After | `c7216427a5b7f77f74b907ca45f5131f32d5474221687665efe742edc6c45978` | 16,843 |

Backup, outside the repository and read back: `G:\My Drive\RaptorCollaboration\Downloads\RefreshRaptorEvidence_AllLogs_Backup_20270102\RefreshRaptorEvidence.ps1.20270102.bak`

## Verified

- Before the change, the local script had the same text as GitHub, and the old line appeared exactly once.
- The new line is identical to the one in the parent of regression commit `37d8c5d`.
- The file was read back and matches. Every other byte is unchanged, including encoding (ASCII) and line endings (LF).
- No other file in the repository was written. Teacher, Pet and Sync were not touched, and no Git command was run on the PC.

## Tests in Claude's workspace (PowerShell 7 on Linux, throwaway files)

| Test | Before | After |
|---|---|---|
| The script's own copy loop, 8 agents, 16 logs | 2 of 16 logs copied | 16 of 16 copied |
| Both ZIPs copied, other files skipped, a G:-only log kept | Yes | Yes |
| Existing `Test-RefreshRaptorEvidence.ps1`, including reset and VerifyOnly | Passed, 1 Windows-only check not run | Same result |

For the "after" run, the existing test's pinned hash was changed in the throwaway copy only.

## C: and G: as listed before any live run

- C: has 40 logs (20 agents) and both ZIPs. All of them are on G: with the same size and time.
- **G: is already up to date, by some other copy.** So a clean Refresh right now would not prove the fix. The live check below needs one log from an agent the old rule skipped to be newer on C: first.
- G: also holds four logs that are not on C:: `ClaudeTest_chat.log`, `ClaudeTest_backchannel.log`, `GeminiTest._chat.log` and `GeminiTest._backchannel.log`. They are left alone.

These are file listings. The block below compares SHA-256 hashes.

## For Charlie to decide

`Test-RefreshRaptorEvidence.ps1` line 4 pins the old script's hash, so that test will now stop with "Refresh script does not match the pinned baseline." Its pin needs updating to the "after" hash above. That is outside this assignment, so it was not changed. Reset does not pin the hash and is not affected.

## Live check

1. In Raptor, say hello to TARS7 and wait for the reply. This makes his C: logs newer than the G: copies.
2. Close Raptor.
3. Paste this into PowerShell:

```powershell
cd C:\hurley-garage\HurleyRaptorAI-net10
& {
  "REFRESH ALL-LOGS CHECK: $(Get-Date)"
  $src = 'C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Agentlogs'
  $dst = 'G:\My Drive\RaptorCollaboration\Dashboard\Agentlogs'
  if (Get-Process Dashboard -ErrorAction SilentlyContinue) { "STOPPED: close Raptor first."; return }
  if ((Get-FileHash .\RefreshRaptorEvidence.ps1).Hash -ne 'C7216427A5B7F77F74B907CA45F5131F32D5474221687665EFE742EDC6C45978') { "STOPPED: this is not the reviewed Refresh script."; return }
  function Snap($dir) {
    $map = @{}
    foreach ($f in (Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Extension -in '.log', '.zip' })) { $map[$f.Name] = (Get-FileHash -LiteralPath $f.FullName).Hash }
    $map
  }
  $owned = foreach ($w in 'LPFastFix', 'HurleyRaptorAISDLC') { (Get-Content ".\Dashboard\WorkspaceConfigs\$w.json" -Raw | ConvertFrom-Json).AgentNames }
  $before = Snap $src
  $gBefore = Snap $dst
  $stale = @($before.Keys | Where-Object { $_ -like '*.log' -and $gBefore[$_] -ne $before[$_] -and ($_ -replace '_(chat|backchannel)\.log$', '') -notin $owned } | Sort-Object)
  "OUT OF DATE ON G: BEFORE (agents the old rule skipped): $($stale.Count) $($stale -join ', ')"
  $failed = $false
  try { $out = @(.\RefreshRaptorEvidence.ps1 *>&1) } catch { $out = @("ERROR: $_"); $failed = $true }
  $out | ForEach-Object { "  | $_" }
  if ("$out" -match 'copy failed') { $failed = $true }
  $after = Snap $src
  $gAfter = Snap $dst
  $logs = @($after.Keys | Where-Object { $_ -like '*.log' })
  $moved = @($logs | Where-Object { $before[$_] -ne $after[$_] })
  $zips = 'LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip'
  $bad = @($logs + $zips | Where-Object { !$after[$_] -or $gAfter[$_] -ne $after[$_] })
  $extra = @($gAfter.Keys | Where-Object { !$after.ContainsKey($_) } | Sort-Object)
  $lost = @($gBefore.Keys | Where-Object { !$gAfter.ContainsKey($_) })
  "SOURCE LOGS: $($logs.Count)   MATCHING ON G: $(@($logs | Where-Object { $gAfter[$_] -eq $after[$_] }).Count)"
  "MISMATCHED: $($bad.Count) $($bad -join ', ')"
  "CHANGED DURING COPY: $($moved.Count) $($moved -join ', ')"
  "ONLY ON G: $($extra.Count) $($extra -join ', ')"
  "REMOVED FROM G: $($lost.Count) $($lost -join ', ')"
  if ($failed -or $bad.Count -or $moved.Count -or $lost.Count -or !$logs.Count) { "VERDICT: FAIL" }
  elseif (!$stale.Count) { "VERDICT: INCONCLUSIVE. Everything matches, but nothing was out of date beforehand." }
  else { "VERDICT: PASS" }
} 2>&1 | Tee-Object "G:\My Drive\RaptorCollaboration\Downloads\RefreshRaptorEvidence_AllLogs_Live_Results_20270102.txt"
```

It runs Refresh once and compares every log and both ZIPs by hash. It reports PASS only if everything matches, nothing changed during the copy, nothing was removed from G:, and at least one log the old rule skipped was out of date beforehand. The block was rehearsed with the old rule (FAIL), the new rule (PASS) and nothing out of date (INCONCLUSIVE).

To undo, copy the backup over the script.
