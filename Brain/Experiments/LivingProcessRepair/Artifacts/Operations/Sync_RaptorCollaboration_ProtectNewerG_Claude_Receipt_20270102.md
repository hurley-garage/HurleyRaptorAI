# Receipt: Sync keeps newer G: files

January 2, 2027, Eastern. Builder: Claude. Validator: Gemini. Coordinator: ChatGPT. Closure: Charlie.

**Status: CANDIDATE READY.** The change is on the C: drive but has not been run there. Do not use Sync until Gemini has reviewed it. No preview or apply was run on the real folders.

## Was it unsafe?

Yes. The local script matched GitHub. Whenever C: and G: differed, `-Apply` copied C: over G:, and its own comment said C: wins "even if its timestamp is older". In the test below, the old script overwrote a newer G: file.

## What it does now

| C: compared with G: | Result |
|---|---|
| Missing on G: | Copied |
| Identical content | Skipped |
| Different, C: newer | Copied |
| Different, G: newer | **G: kept**, reported as `KEPT` |
| Different, same time | **G: kept**, reported as `CONFLICT` |
| G: changes between the check and the copy | **G: kept**, reported as `CONFLICT` |
| C: changes between the check and the copy | Stops before touching that G: file |

Preview reports the first five the same way and copies nothing. Times are compared in UTC. Exclusions, hash checks, Preview as the default, and keeping G:-only files are unchanged. The report has two new counts, `KeptNewerG` and `Conflicts`, and the console shows a warning when either is above zero.

## Files

| | SHA-256 |
|---|---|
| Before | `fca5278688b42fce5cd650a0c1e810dd312130171846407d2d738b22ca83621f` |
| After, read back from C: | `a6b0ef9a2410956b1b59fdcedb1e21755abc1e64efe0d2c2074c066989de534a` |

- File: `C:\hurley-garage\HurleyRaptorAI-net10\Sync-RaptorCollaboration.ps1`, 34 lines added and 5 removed. ASCII and LF line endings kept.
- Backup, read back and matching: `G:\My Drive\RaptorCollaboration\Downloads\Sync_RaptorCollaboration_ProtectNewerG_Backup_20270102\Sync-RaptorCollaboration.ps1.20270102.bak`
- No other repository file was written. Refresh, Reset, Teacher, Pet and Git were not touched.

## Diff

```diff
--- before
+++ after
@@ -1,5 +1,6 @@
-# One-way collaboration mirror. C: is authoritative. No Git, reset or refresh operations.
-# Default: preview. -Apply copies new/changed files. No destination-only deletions.
+# One-way collaboration mirror, C: to G: only. No Git, reset or refresh operations.
+# Default: preview. -Apply copies new files and files that are newer on C:. No destination-only deletions.
+# A different G: file that is newer, or has the same time, is kept and reported.
 [CmdletBinding()]
 param([switch]$Apply)
 $ErrorActionPreference = 'Stop'
@@ -23,7 +24,7 @@
 $report.Add("Source: $source")
 $report.Add("Destination: $mirror")
 $report.Add("Apply: $Apply")
-$counts = @{ New = 0; Changed = 0; Identical = 0; Copied = 0; Directories = 0; Excluded = 0 }
+$counts = @{ New = 0; Changed = 0; Identical = 0; Copied = 0; KeptNewerG = 0; Conflicts = 0; Directories = 0; Excluded = 0 }
 # These exclusions do not certify all remaining content free of secrets.
 $excludeDirectory = @('.git','.vs','bin','obj','RuntimeState','node_modules')
 $excludeRootDirectory = @('Downloads')
@@ -68,10 +69,23 @@
             continue
         }
         $before = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
+        $beforeTime = (Get-Item -LiteralPath $item.FullName -Force).LastWriteTimeUtc
+        $old = $null
         if (Test-Path -LiteralPath $target) {
             if (!(Test-Path -LiteralPath $target -PathType Leaf)) { throw "Destination type conflict: $path" }
             $old = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
             if ($old -eq $before) { $counts.Identical++; continue }
+            $oldTime = (Get-Item -LiteralPath $target -Force).LastWriteTimeUtc
+            if ($oldTime -gt $beforeTime) {
+                $counts.KeptNewerG++
+                $report.Add("KEPT [G: is newer]: $path (G: $($oldTime.ToString('o')), C: $($beforeTime.ToString('o')))")
+                continue
+            }
+            if ($oldTime -eq $beforeTime) {
+                $counts.Conflicts++
+                $report.Add("CONFLICT [same time, different content; G: kept]: $path ($($oldTime.ToString('o')))")
+                continue
+            }
             $counts.Changed++
             $report.Add("CHANGED: $path")
         } else {
@@ -79,7 +93,21 @@
             $report.Add("NEW: $path")
         }
         if ($Apply) {
-            # C: remains authoritative even if its timestamp is older.
+            # Recheck just before copying. This narrows the gap; the replacement is not atomic.
+            if ((Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash -ne $before) {
+                throw "Source changed before copy: $path. Stop and rerun after writers settle."
+            }
+            if ($null -eq $old) { $unchanged = !(Test-Path -LiteralPath $target) }
+            else {
+                $unchanged = (Test-Path -LiteralPath $target -PathType Leaf) -and
+                    (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -eq $old -and
+                    (Get-Item -LiteralPath $target -Force).LastWriteTimeUtc -eq $oldTime
+            }
+            if (!$unchanged) {
+                $counts.Conflicts++
+                $report.Add("CONFLICT [G: changed during sync; not overwritten]: $path")
+                continue
+            }
             Copy-Item -LiteralPath $item.FullName -Destination $target -Force
             $copied = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
             $after = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
@@ -103,11 +131,12 @@
 finally {
     $report.Add('')
     $report.Add("Result: $status")
-    foreach ($key in 'New','Changed','Identical','Copied','Directories','Excluded') {
+    foreach ($key in 'New','Changed','Identical','Copied','KeptNewerG','Conflicts','Directories','Excluded') {
         $line = "$($key): $($counts[$key])"
         $report.Add($line)
         Write-Host $line
     }
+    if ($counts.KeptNewerG + $counts.Conflicts) { Write-Warning 'Some G: files were kept and differ from C:. See KEPT and CONFLICT in the receipt.' }
     $report.Add('Destination-only files retained; no deletion performed.')
     $report.Add('No secret-content screening or whole-tree atomic snapshot performed.')
     $report | Set-Content -LiteralPath $receipt -Encoding UTF8
```

## Tests

Run on throwaway folders with PowerShell 7 on Linux. Only the two root paths were redirected. R1 to R4 also insert one line that changes a file mid-run.

| Check | Old script | New script |
|---|---|---|
| P1 preview changes nothing | PASS | PASS |
| P2 preview reports newer G: and the tie | FAIL | PASS |
| P3 preview reports what would be copied | PASS | PASS |
| A1 missing on G: is copied | PASS | PASS |
| A2 identical is not rewritten | PASS | PASS |
| A3 newer G: is kept and reported | **FAIL** | PASS |
| A4 newer C: is copied | PASS | PASS |
| A5 same time, different content is kept | **FAIL** | PASS |
| A6 G:-only file is kept | PASS | PASS |
| A7 exclusions hold | PASS | PASS |
| A8 C: is never written | PASS | PASS |
| A9 counts, result and warning | FAIL | PASS |
| A10 second run copies nothing, still reports | FAIL | PASS |
| R1 G: edited mid-run is kept | FAIL | PASS |
| R2 G: time changed mid-run is kept | FAIL | PASS |
| R3 G: file that appears mid-run is kept | FAIL | PASS |
| R4 C: edited mid-run stops safely | FAIL | PASS |
| T1 file and folder clash still fails safely | PASS | PASS |
| **Total** | 9 of 18 | **18 of 18** |

## Limits

- Not run on Windows or on the real Google Drive folder. A plain preview is the safe first run, because it copies nothing except writing its own report to Downloads.
- The last check and the copy are two separate steps, so a G: edit in that brief gap could still be lost.
- "Newer" means the file's modified time, not which content is right. A Git checkout or restore gives C: files a new time, so an older version on C: can look newer.
- A kept file stays different, and is reported on every run, until someone settles it. `SYNC_PASS` therefore no longer means G: matches C:. Check `KeptNewerG` and `Conflicts`.

## For Charlie to decide

**Same time, different content:** G: is kept, as the assignment asked. The old `Test-SyncRaptorCollaboration_v1.ps1` in Downloads expects the opposite. It tests the old v1 copy beside it, so it still runs, but it does not describe the new behavior. It was not changed.

## Test script

Save as `Test.ps1` and run `.\Test.ps1 -Script <path to Sync-RaptorCollaboration.ps1>`. It only uses a new folder in TEMP.

```powershell
# Throwaway test. Only the two root paths are redirected, plus one marked hook for changes made mid-run.
param([string]$Script)
$ErrorActionPreference = 'Stop'
$fail = 0
function Check($ok, $name) { if ($ok) { "PASS $name" } else { "FAIL $name"; $script:fail++ } }
$t0 = [datetime]::new(2026, 12, 1, 12, 0, 0, [DateTimeKind]::Utc)
function New-Fixture {
    $script:fix = Join-Path ([IO.Path]::GetTempPath()) ('SyncTest_' + [Guid]::NewGuid().ToString('N'))
    $script:c = Join-Path $fix 'C'; $script:g = Join-Path $fix 'G'
    foreach ($d in "$c/.git", "$c/Dashboard", "$g/Dashboard", "$g/Downloads") { New-Item -ItemType Directory $d -Force | Out-Null }
}
function Put($root, $rel, $text, $minutes) {
    $p = Join-Path $root $rel; New-Item -ItemType Directory (Split-Path $p) -Force | Out-Null
    [IO.File]::WriteAllText($p, $text); [IO.File]::SetLastWriteTimeUtc($p, $t0.AddMinutes($minutes))
}
function Text($root, $rel) { $p = Join-Path $root $rel; if (Test-Path -LiteralPath $p) { [IO.File]::ReadAllText($p) } else { $null } }
function Snap($root) { @(Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object { $_.Name -notlike 'RaptorCollaborationSync_*' } | ForEach-Object { $_.FullName + (Get-FileHash $_.FullName).Hash + $_.LastWriteTimeUtc.Ticks } | Sort-Object) -join "`n" }
function Run([switch]$Apply, $hook) {
    $code = [IO.File]::ReadAllText($Script)
    $code = $code.Replace('C:\hurley-garage\HurleyRaptorAI-net10', $c).Replace('G:\My Drive\RaptorCollaboration', $g)
    if ($hook) { $code = $code.Replace('        if ($Apply) {' + "`n" + '            # ', "        $hook`n" + '        if ($Apply) {' + "`n" + '            # ') }
    $runner = Join-Path $fix 'run.ps1'; [IO.File]::WriteAllText($runner, $code)
    $script:err = $null
    try { $script:console = (& $runner -Apply:$Apply *>&1 | Out-String) } catch { $script:err = "$_" }
    Start-Sleep -Milliseconds 5
    $script:rep = Get-Content (Get-ChildItem "$g/Downloads" -Filter 'RaptorCollaborationSync_*' | Sort-Object LastWriteTimeUtc | Select-Object -Last 1).FullName
}
function Has($like) { [bool]($rep -like $like) }
function Seed {
    New-Fixture
    Put $c 'docs/missing.md' 'c new' 0
    Put $c 'docs/same.md' 'same' 0;      Put $g 'docs/same.md' 'same' 60
    Put $c 'docs/newerG.md' 'c old' 0;   Put $g 'docs/newerG.md' 'g newer' 1
    Put $c 'docs/newerC.md' 'c newer' 1; Put $g 'docs/newerC.md' 'g old' 0
    Put $c 'docs/tie.md' 'c tie' 0;      Put $g 'docs/tie.md' 'g tie' 0
    Put $g 'docs/onlyG.md' 'g only' 0
    Put $c 'Dashboard/appsettings.json' 'secret' 9; Put $c '.env.local' 'x' 9; Put $c 'Dashboard/bin/a.dll' 'x' 9
    Put $c 'Downloads/a.md' 'x' 9; Put $c '.git/x' 'x' 9
}
Seed; $cs = Snap $c; $gs = Snap $g
Run
Check ((Snap $g) -eq $gs -and (Snap $c) -eq $cs) 'P1 preview changes nothing on either side'
Check ((Has 'KEPT*newerG.md*') -and (Has 'CONFLICT*same time*tie.md*') -and (Has 'KeptNewerG: 1') -and (Has 'Conflicts: 1')) 'P2 preview reports newer G: and the tie'
Check ((Has 'NEW: *missing.md') -and (Has 'CHANGED: *newerC.md') -and (Has 'Copied: 0') -and (Has 'Result: PREVIEW_PASS')) 'P3 preview reports what would be copied'
Run -Apply
Check ((Text $g 'docs/missing.md') -eq 'c new') 'A1 missing on G: is copied'
Check ((Has 'Identical: 1') -and (Get-Item "$g/docs/same.md").LastWriteTimeUtc -eq $t0.AddMinutes(60)) 'A2 identical is not rewritten, whatever its time'
Check ((Text $g 'docs/newerG.md') -eq 'g newer' -and (Has 'KEPT*G: is newer*newerG.md*')) 'A3 newer G: is kept and reported'
Check ((Text $g 'docs/newerC.md') -eq 'c newer') 'A4 newer C: is copied'
Check ((Text $g 'docs/tie.md') -eq 'g tie' -and (Has 'CONFLICT*same time*tie.md*')) 'A5 same time, different content is kept and reported'
Check ((Text $g 'docs/onlyG.md') -eq 'g only') 'A6 destination-only file is kept'
Check (!(Test-Path "$g/Dashboard/appsettings.json") -and !(Test-Path "$g/.env.local") -and !(Test-Path "$g/Dashboard/bin") -and !(Test-Path "$g/Downloads/a.md") -and !(Test-Path "$g/.git") -and (Has 'Excluded: 5')) 'A7 exclusions hold'
Check ((Snap $c) -eq $cs) 'A8 C: is never written'
Check ((Has 'New: 1') -and (Has 'Changed: 1') -and (Has 'Copied: 2') -and (Has 'KeptNewerG: 1') -and (Has 'Conflicts: 1') -and (Has 'Result: SYNC_PASS') -and ($console -match 'Some G: files were kept')) 'A9 counts, result and warning'
Run -Apply
Check ((Has 'Copied: 0') -and (Has 'Identical: 3') -and (Has 'KeptNewerG: 1') -and (Has 'Conflicts: 1')) 'A10 second run copies nothing and still reports'
New-Fixture; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
Run -Apply "[IO.File]::WriteAllText(`$target, 'g edited mid-run')"
Check ((Text $g 'r.md') -eq 'g edited mid-run' -and (Has 'CONFLICT*changed during sync*r.md') -and (Has 'Copied: 0')) 'R1 G: edited after inspection is not overwritten'
New-Fixture; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
Run -Apply "[IO.File]::SetLastWriteTimeUtc(`$target, [datetime]::UtcNow)"
Check ((Text $g 'r.md') -eq 'g old' -and (Has 'CONFLICT*changed during sync*r.md')) 'R2 G: time changed after inspection is not overwritten'
New-Fixture; Put $c 'r.md' 'c new' 5
Run -Apply "[IO.File]::WriteAllText(`$target, 'g appeared')"
Check ((Text $g 'r.md') -eq 'g appeared' -and (Has 'CONFLICT*changed during sync*r.md')) 'R3 G: file that appears mid-run is not overwritten'
New-Fixture; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
Run -Apply "[IO.File]::WriteAllText(`$item.FullName, 'c edited mid-run')"
Check ((Text $g 'r.md') -eq 'g old' -and $err -like '*Source changed before copy*' -and (Has 'Result: FAILED')) 'R4 C: edited after inspection stops before G: is touched'
New-Fixture; Put $c 'x/f.md' 'c' 5; Put $g 'x' 'a file' 0
Run -Apply
Check ((Text $g 'x') -eq 'a file' -and $err -like '*type conflict*' -and (Has 'Result: FAILED')) 'T1 file and folder clash still fails safely'
"$fail failed"
```
