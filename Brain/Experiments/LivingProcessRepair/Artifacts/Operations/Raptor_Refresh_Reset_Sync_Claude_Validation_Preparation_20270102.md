# Receipt: Windows validation is ready to run (R2)

January 2, 2027, Eastern. Builder: Claude. Validator: Gemini. Coordinator: ChatGPT. Closure: Charlie.

**Status: READY.** Both approved edits are on the C: drive and the runner is in Downloads. Nothing has been run on Windows yet. Charlie runs two commands, and Gemini reviews the two diffs below plus the Windows results.

## Commands

**1. Live, with Raptor open.** Send one normal message to an agent outside both workspaces, such as TARS7. Wait for the reply, then run:

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "G:\My Drive\RaptorCollaboration\Downloads\Raptor_Refresh_Reset_Sync_Windows_Validation_20270102.ps1" -Mode Live
```

**2. Offline, with Raptor and every other writer closed:**

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "G:\My Drive\RaptorCollaboration\Downloads\Raptor_Refresh_Reset_Sync_Windows_Validation_20270102.ps1" -Mode Offline
```

`-ExecutionPolicy Bypass` applies to that one process only. It is there so a script stored on G: is not refused.

Each run saves its own transcript in `G:\My Drive\RaptorCollaboration\Downloads`. Nothing needs pasting.

- `Raptor_Refresh_Reset_Sync_Windows_Live_20270102.txt`
- `Raptor_Refresh_Reset_Sync_Windows_Offline_20270102.txt`

A rerun adds the date and time to the name and never overwrites. If Raptor is in the wrong state, the runner prints one STOPPED line and writes nothing.

## Files

All four scripts are in `C:\hurley-garage\HurleyRaptorAI-net10`. All four matched the expected hashes before any edit, and were read back afterward.

| File | SHA-256 now | Changed |
|---|---|---|
| `RefreshRaptorEvidence.ps1` | `C7216427A5B7F77F74B907CA45F5131F32D5474221687665EFE742EDC6C45978` | No |
| `ResetRaptorCleanRun.ps1` | `895D1C76034CE8BAEDA22EEF0D97ECC3C180125912F67A334C8CE1870DAE3373` | No |
| `Sync-RaptorCollaboration.ps1` | `CF4D202E6D734B5E66D7871FF608CCA58CD8AA15F11C4ACE687EC6F48A0654F5` (was `A6B0EF9A...`) | 4 lines added |
| `Test-RefreshRaptorEvidence.ps1` | `0265B8E34FAF8B385C8A253495789C28A8FEBBE5E4CDA3ECAD04669FDC89B490` (was `B8B39FE1...`) | 1 line |
| Runner | `1AA254E1D5BAEDDB07748431B6EE2910CC3CBEFB83E2618BE06115600E46C03F` | New |

Backups, read back and matching the originals: `G:\My Drive\RaptorCollaboration\Downloads\Raptor_Refresh_Reset_Sync_R2_Backup_20270102\`. ASCII and LF line endings are kept in both edited files. Git was not touched.

## Pin diff, `Test-RefreshRaptorEvidence.ps1` line 4

```diff
-if ((Get-FileHash -LiteralPath $candidate).Hash -ne '00FC352F1FB81A706FF92321631D887FD7A63C8C15792CB7753FEE6E92C2E0DF') {
+if ((Get-FileHash -LiteralPath $candidate).Hash -ne 'C7216427A5B7F77F74B907CA45F5131F32D5474221687665EFE742EDC6C45978') {
```

The Reset pin is unchanged.

## Sync guard diff, after line 6

```diff
 $ErrorActionPreference = 'Stop'
+# Apply needs Raptor and every other writer closed for the whole run. This check alone does not lock them out.
+if ($Apply -and (Get-Process -Name Dashboard -ErrorAction SilentlyContinue)) {
+    throw 'Close Raptor and all other writers before applying the sync. Nothing copied.'
+}
 $source = 'C:\hurley-garage\HurleyRaptorAI-net10'
```

It is the same process check Reset uses, and it runs before any folder, copy or receipt is created. A refused Apply therefore leaves no receipt. Preview is unaffected. The timestamp and conflict rules are unchanged.

## What the runner does

**Live**
- Checks the four hashes, then checks for 10 seconds that logs are settled.
- Requires at least one unassigned log to be out of date on G:.
- Runs the real Refresh once and compares every C: log and both ZIPs by hash. Nothing may disappear from G:.
- Runs `-VerifyOnly` and compares names, hashes and times in both Agentlogs folders.
- Any log movement gives INCONCLUSIVE, never PASS.

**Offline**
- Runs the pinned Refresh and Reset suite. All 17 groups must pass, and a skipped group counts as a failure.
- Runs the 18 Sync cases and 3 guard cases on throwaway folders with a simulated process list.
- If both suites pass, it runs the real Refresh only if something is out of date, then the Reset preview and the Sync preview on the real folders.
- Records the Sync preview receipt path and lists every KEPT and CONFLICT line.

The runner never uses `-Apply` on the real Reset or the real Sync. PASS for Offline means the preview ran cleanly. It does not mean the listed KEPT and CONFLICT files are settled.

## Source check Gemini could not make

`RefreshRaptorEvidence.ps1` lines 323 to 341, at the hash above:

- The copy to G: sits in the `else` of `if ($VerifyOnly)`, so `-VerifyOnly` never reaches it.
- It runs only from the real repository folder, overwrites whatever is on G:, and deletes nothing.
- A copy error becomes the warning `Local refresh succeeded; G: Agentlogs copy failed`, not a stop. The runner treats that warning as a failure.

## Rehearsed

PowerShell 7.4.6 on Linux, on throwaway folders. For the rehearsal, the folder paths, script pins, version check and wait time were changed in the copies, and the process list was simulated.

| Case | Result |
|---|---|
| Live, everything correct | PASS |
| Live, nothing out of date; a log still being written; a log changing during Refresh | INCONCLUSIVE |
| Live, old Refresh rule; VerifyOnly writing to G:; a G: file removed; a wrong script hash | FAIL |
| Offline, everything correct, with one newer G: file | PASS, file listed for review |
| Offline, guard removed; guard checking the wrong process; guard blocking Preview; newer-G: rule disabled; old test pin | FAIL |
| Live with Raptor closed, Offline with Raptor open | STOPPED, nothing written |

Refresh and Reset suite: 16 of 17 groups passed, and the locked-log group only runs on Windows. Sync suite: 21 of 21.

All cases were run with the final runner.

## Not tested

- Anything on Windows PowerShell 5.1, the real folders, or the real Google Drive.
- Whether Raptor keeps a log locked while open. If it does, Live reports INCONCLUSIVE.

## Limits

- The process check is not a lock. Raptor or another writer could still start during an Apply.
- A rewrite of a G: file with the same bytes and time would not show in the VerifyOnly comparison. The source check above covers that.
- The suites leave their throwaway folders in TEMP (`RaptorRefreshTest_*`, `RRT_*`, `RRL_*`, `RaptorSyncTest_*`).
