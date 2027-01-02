# Validates Refresh, Reset and Sync on Windows PowerShell 5.1.
# -Mode Live: Raptor OPEN and settled. Runs the real Refresh once, then -VerifyOnly.
# -Mode Offline: Raptor and all other writers CLOSED. Disposable suites, then a real Refresh only if needed,
#   Reset preview and Sync preview. This script never passes -Apply to the real Reset or the real Sync.
param([Parameter(Mandatory = $true)][ValidateSet('Live', 'Offline')][string]$Mode)
$ErrorActionPreference = 'Stop'
$repo = 'C:\hurley-garage\HurleyRaptorAI-net10'
$mirrorRoot = 'G:\My Drive\RaptorCollaboration'
$pins = [ordered]@{
    'RefreshRaptorEvidence.ps1'      = 'C7216427A5B7F77F74B907CA45F5131F32D5474221687665EFE742EDC6C45978'
    'ResetRaptorCleanRun.ps1'        = '895D1C76034CE8BAEDA22EEF0D97ECC3C180125912F67A334C8CE1870DAE3373'
    'Sync-RaptorCollaboration.ps1'   = 'CF4D202E6D734B5E66D7871FF608CCA58CD8AA15F11C4ACE687EC6F48A0654F5'
    'Test-RefreshRaptorEvidence.ps1' = '0265B8E34FAF8B385C8A253495789C28A8FEBBE5E4CDA3ECAD04669FDC89B490'
}
$suiteGroups = 17
$zips = @('LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip')
$cLogs = Join-Path $repo 'Dashboard\Agentlogs'
$gLogs = Join-Path $mirrorRoot 'Dashboard\Agentlogs'
$refresh = Join-Path $repo 'RefreshRaptorEvidence.ps1'

# ---------- preconditions: one line on screen, nothing written ----------
if ($PSVersionTable.PSVersion.Major -ne 5) { Write-Host 'STOPPED: run this with powershell.exe (Windows PowerShell 5.1).'; exit 2 }
function Test-Dashboard { return [bool](Get-Process -Name Dashboard -ErrorAction SilentlyContinue) }
if ($Mode -eq 'Live' -and !(Test-Dashboard)) { Write-Host 'STOPPED: open Raptor, message an agent outside both workspaces, wait for the reply, then rerun.'; exit 2 }
if ($Mode -eq 'Offline' -and (Test-Dashboard)) { Write-Host 'STOPPED: close Raptor and all other writers, then rerun.'; exit 2 }

# ---------- transcript: never overwrites earlier evidence ----------
$out = Join-Path $mirrorRoot "Downloads\Raptor_Refresh_Reset_Sync_Windows_${Mode}_20270102.txt"
if (Test-Path -LiteralPath $out) { $out = $out.Replace('.txt', "_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt") }
$writer = New-Object IO.StreamWriter ([IO.File]::Open($out, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::Read))
$writer.AutoFlush = $true
function Say($text) { Write-Host $text; $writer.WriteLine("$text") }

$script:said = @()
$script:problem = ''
function Invoke-Logged([scriptblock]$Body) {
    # Every output stream goes to the transcript. A stop is kept in $script:problem.
    $script:said = @(); $script:problem = ''
    try {
        & $Body *>&1 | ForEach-Object {
            $line = if ($_ -is [Management.Automation.WarningRecord]) { "WARNING: $_" } else { "$_" }
            $script:said += $line
            Say "  | $line"
        }
    }
    catch { $script:problem = $_.Exception.Message; Say "  | ERROR: $($script:problem)" }
}
function Get-Map($dir) {
    # Every file in the folder: hash and time. A file that cannot be read is marked, never guessed.
    $map = @{}
    foreach ($f in (Get-ChildItem -LiteralPath $dir -File -Force)) {
        try { $hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash } catch { $hash = 'UNREADABLE' }
        $map[$f.Name] = @{ Hash = $hash; Time = $f.LastWriteTimeUtc.Ticks }
    }
    return $map
}
function Get-Diff($a, $b, [switch]$Time) {
    # Names added, removed or changed. -Time also counts a changed timestamp. Unreadable never counts as equal.
    return @(@($a.Keys) + @($b.Keys) | Sort-Object -Unique | Where-Object {
        !$a.ContainsKey($_) -or !$b.ContainsKey($_) -or $a[$_].Hash -ne $b[$_].Hash -or
        $a[$_].Hash -eq 'UNREADABLE' -or ($Time -and $a[$_].Time -ne $b[$_].Time)
    })
}
function Get-Listing([string[]]$dirs) {
    return (@(foreach ($d in $dirs) {
        if (Test-Path -LiteralPath $d) {
            Get-ChildItem -LiteralPath $d -Recurse -File -Force | ForEach-Object { "$($_.FullName)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }
        }
    }) | Sort-Object) -join "`n"
}
function Get-Mismatch($c, $g) {
    # C: logs and both ZIPs that are missing on either side or differ.
    $names = @($c.Keys | Where-Object { $_ -like '*.log' }) + $zips
    return @($names | Sort-Object -Unique | Where-Object {
        !$c.ContainsKey($_) -or !$g.ContainsKey($_) -or $c[$_].Hash -eq 'UNREADABLE' -or $c[$_].Hash -ne $g[$_].Hash
    })
}
function Get-Names($list) { return "$(@($list).Count) $(@($list) -join ', ')".Trim() }
function Short($map, $name) { if ($map.ContainsKey($name)) { return $map[$name].Hash.Substring(0, 10) } return '-' }

function Invoke-Live {
    $owned = @(foreach ($w in 'LPFastFix', 'HurleyRaptorAISDLC') {
        foreach ($a in (Get-Content -LiteralPath (Join-Path $repo "Dashboard\WorkspaceConfigs\$w.json") -Raw | ConvertFrom-Json).AgentNames) { "${a}_chat.log"; "${a}_backchannel.log" }
    })
    Say '--- Settled check (10 seconds) ---'
    $first = Get-Map $cLogs
    Start-Sleep -Seconds 10
    $c0 = Get-Map $cLogs
    $g0 = Get-Map $gLogs
    $moving = @(Get-Diff $first $c0)
    Say "C: files moving or unreadable: $(Get-Names $moving)"
    if ($moving.Count) { return 'INCONCLUSIVE: Raptor is still writing. Refresh was not run.' }
    $stale = @($c0.Keys | Where-Object { $_ -like '*.log' -and $_ -notin $owned -and (!$g0.ContainsKey($_) -or $g0[$_].Hash -ne $c0[$_].Hash) } | Sort-Object)
    Say "Unassigned logs out of date on G: before: $(Get-Names $stale)"
    if (!$stale.Count) { return 'INCONCLUSIVE: no unassigned log was out of date on G:. Refresh was not run. Message an unassigned agent, wait, rerun.' }

    Say '--- Real Refresh ---'
    Invoke-Logged { & $refresh }
    $refreshError = $script:problem
    $copyFailed = [bool]($script:said -match 'copy failed')
    $copied = [bool]($script:said -match 'Agentlogs collaboration copy complete')
    $c1 = Get-Map $cLogs
    $g1 = Get-Map $gLogs
    Say 'File | C: before | G: before | C: after | G: after (first 10 characters of SHA-256)'
    foreach ($n in (@($c0.Keys) + @($g0.Keys) + @($c1.Keys) + @($g1.Keys) | Sort-Object -Unique)) { Say "  $n | $(Short $c0 $n) | $(Short $g0 $n) | $(Short $c1 $n) | $(Short $g1 $n)" }
    $moved = @(Get-Diff $c0 $c1 | Where-Object { $_ -like '*.log' })
    $bad = @(Get-Mismatch $c1 $g1)
    $lost = @($g0.Keys | Where-Object { !$g1.ContainsKey($_) })
    $gOnly = @($g1.Keys | Where-Object { !$c1.ContainsKey($_) } | Sort-Object)
    Say "C: logs: $(@($c1.Keys | Where-Object { $_ -like '*.log' }).Count)"
    Say "Mismatched after: $(Get-Names $bad)"
    Say "C: logs changed during Refresh: $(Get-Names $moved)"
    Say "Removed from G:: $(Get-Names $lost)"
    Say "Only on G:, kept: $(Get-Names $gOnly)"
    if ($lost.Count) { return 'FAIL: files disappeared from G:.' }
    if ($moved.Count -or $refreshError -match 'Source evidence changed') { return 'INCONCLUSIVE: logs changed during Refresh. Wait and rerun.' }
    if ($refreshError -or $copyFailed -or !$copied -or $bad.Count) { return 'FAIL: Refresh did not bring every C: log and both ZIPs to G:.' }

    Say '--- VerifyOnly writes nothing ---'
    Invoke-Logged { & $refresh -VerifyOnly }
    $verifyError = $script:problem
    $claim = [bool]($script:said -match 'No files written or deleted') -and !($script:said -match 'collaboration copy')
    $c2 = Get-Map $cLogs
    $g2 = Get-Map $gLogs
    $cDiff = @(Get-Diff $c1 $c2 -Time)
    $gDiff = @(Get-Diff $g1 $g2 -Time)
    Say "C: names, hashes or times changed: $(Get-Names $cDiff)"
    Say "G: names, hashes or times changed: $(Get-Names $gDiff)"
    $cLogsMoved = @($cDiff | Where-Object { $_ -like '*.log' })
    if (@($cDiff | Where-Object { $_ -notlike '*.log' }).Count -or @(Get-Diff $g1 $g2).Count) { return 'FAIL: files changed during VerifyOnly.' }
    if ($cLogsMoved.Count -or $gDiff.Count) { return 'INCONCLUSIVE: logs or G: times moved during VerifyOnly. Wait and rerun.' }
    if ($verifyError -or !$claim) { return 'FAIL: VerifyOnly did not finish cleanly.' }
    if (!(Test-Dashboard)) { return 'INCONCLUSIVE: Raptor closed during the check.' }
    return 'PASS'
}

# ---------- disposable Sync suite: 18 cases plus 3 guard cases, all under a new TEMP folder ----------
function Invoke-SyncSuite {
    $script:syncFail = 0
    $script:syncRan = 0
    $source = [IO.File]::ReadAllText((Join-Path $repo 'Sync-RaptorCollaboration.ps1'))
    $t0 = New-Object DateTime 2026, 12, 1, 12, 0, 0, ([DateTimeKind]::Utc)
    function Check($ok, $name) { $script:syncRan++; if ($ok) { Say "  PASS $name" } else { $script:syncFail++; Say "  FAIL $name"; Say "    error=[$($script:err)] receipt=[$($script:rep -join ' / ')]" } }
    function New-Fixture {
        $script:fix = Join-Path $env:TEMP ('RaptorSyncTest_' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
        $script:c = Join-Path $script:fix 'C'; $script:g = Join-Path $script:fix 'G'
        foreach ($d in "$c/.git", "$c/Dashboard", "$g/Dashboard", "$g/Downloads") { New-Item -ItemType Directory $d -Force | Out-Null }
    }
    function Put($root, $rel, $text, $minutes) {
        $p = Join-Path $root $rel
        New-Item -ItemType Directory (Split-Path $p) -Force | Out-Null
        [IO.File]::WriteAllText($p, $text); [IO.File]::SetLastWriteTimeUtc($p, $t0.AddMinutes($minutes))
    }
    function Text($root, $rel) { $p = Join-Path $root $rel; if (Test-Path -LiteralPath $p -PathType Leaf) { return [IO.File]::ReadAllText($p) } }
    function Snap($root, [switch]$All) {
        return @(Get-ChildItem -LiteralPath $root -Recurse -Force | Where-Object { $All -or $_.Name -notlike 'RaptorCollaborationSync_*' } | ForEach-Object {
            if ($_.PSIsContainer) { $_.FullName } else { "$($_.FullName)|$((Get-FileHash -LiteralPath $_.FullName).Hash)|$($_.LastWriteTimeUtc.Ticks)" }
        } | Sort-Object) -join "`n"
    }
    function Receipts { return @(Get-ChildItem -LiteralPath "$g/Downloads" -File -Filter 'RaptorCollaborationSync_*' | ForEach-Object { $_.FullName }) }
    function Edit-Once([string]$code, [string]$pattern, [string]$new, [switch]$Before) {
        # Each change to the throwaway copy must match exactly once.
        $hits = [regex]::Matches($code, $pattern)
        if ($hits.Count -ne 1) { throw "Test harness: expected one match, found $($hits.Count): $pattern" }
        if ($Before) { return $code.Insert($hits[0].Index, $new) }
        return $code.Remove($hits[0].Index, $hits[0].Length).Insert($hits[0].Index, $new)
    }
    function Run([switch]$Apply, [string]$Hook, [switch]$RaptorOpen) {
        # Simulated process list. Shadows Get-Process for the throwaway copy only; no process is started or stopped.
        $script:asked = New-Object Collections.ArrayList
        function Get-Process { [CmdletBinding()] param([string]$Name) [void]$asked.Add($Name); if ($RaptorOpen -and $Name -eq 'Dashboard') { 'simulated Dashboard' } }
        $code = Edit-Once $source ([regex]::Escape($repo)) $c
        $code = Edit-Once $code ([regex]::Escape($mirrorRoot)) $g
        if ($Hook) { $code = Edit-Once $code '(?m)^        if \(\$Apply\) \{\r?\n            # Recheck just before copying' "        $Hook`n" -Before }
        $copy = Join-Path $script:fix 'run.ps1'
        [IO.File]::WriteAllText($copy, $code)
        $seen = Receipts
        $script:err = ''; $script:console = ''; $script:rep = @()
        try { $script:console = (& $copy -Apply:$Apply *>&1 | Out-String) } catch { $script:err = $_.Exception.Message }
        $new = @(Receipts | Where-Object { $_ -notin $seen })
        if ($new.Count -eq 1) { $script:rep = @(Get-Content -LiteralPath $new[0]) }
        $script:newReceipts = $new.Count
        Start-Sleep -Milliseconds 20
    }
    function Has($like) { return [bool](@($script:rep) -like $like) }

    New-Fixture
    Put $c 'docs/missing.md' 'c new' 0
    Put $c 'docs/same.md' 'same' 0;      Put $g 'docs/same.md' 'same' 60
    Put $c 'docs/newerG.md' 'c old' 0;   Put $g 'docs/newerG.md' 'g newer' 1
    Put $c 'docs/newerC.md' 'c newer' 1; Put $g 'docs/newerC.md' 'g old' 0
    Put $c 'docs/tie.md' 'c tie' 0;      Put $g 'docs/tie.md' 'g tie' 0
    Put $g 'docs/onlyG.md' 'g only' 0
    Put $c 'Dashboard/appsettings.json' 'secret' 9; Put $c '.env.local' 'x' 9; Put $c 'Dashboard/bin/a.dll' 'x' 9
    Put $c 'Downloads/a.md' 'x' 9; Put $c '.git/x' 'x' 9
    $cs = Snap $c; $gs = Snap $g
    Run
    Check ((Snap $g) -eq $gs -and (Snap $c) -eq $cs) 'P1 preview changes nothing on either side'
    Check ((Has 'KEPT*newerG.md*') -and (Has 'CONFLICT*same time*tie.md*') -and (Has 'KeptNewerG: 1') -and (Has 'Conflicts: 1')) 'P2 preview reports newer G: and the tie'
    Check ((Has 'NEW: *missing.md') -and (Has 'CHANGED: *newerC.md') -and (Has 'Copied: 0') -and (Has 'Result: PREVIEW_PASS')) 'P3 preview reports what would be copied'
    Run -Apply
    Check ((Text $g 'docs/missing.md') -eq 'c new') 'A1 missing on G: is copied'
    Check ((Has 'Identical: 1') -and (Get-Item "$g/docs/same.md").LastWriteTimeUtc -eq $t0.AddMinutes(60)) 'A2 identical is not rewritten'
    Check ((Text $g 'docs/newerG.md') -eq 'g newer' -and (Has 'KEPT*G: is newer*newerG.md*')) 'A3 newer G: is kept and reported'
    Check ((Text $g 'docs/newerC.md') -eq 'c newer') 'A4 newer C: is copied'
    Check ((Text $g 'docs/tie.md') -eq 'g tie' -and (Has 'CONFLICT*same time*tie.md*')) 'A5 same time, different content is kept'
    Check ((Text $g 'docs/onlyG.md') -eq 'g only') 'A6 G:-only file is kept'
    Check (!(Test-Path "$g/Dashboard/appsettings.json") -and !(Test-Path "$g/.env.local") -and !(Test-Path "$g/Dashboard/bin") -and !(Test-Path "$g/Downloads/a.md") -and !(Test-Path "$g/.git") -and (Has 'Excluded: 5')) 'A7 exclusions hold'
    Check ((Snap $c) -eq $cs) 'A8 C: is never written'
    Check ((Has 'New: 1') -and (Has 'Changed: 1') -and (Has 'Copied: 2') -and (Has 'KeptNewerG: 1') -and (Has 'Conflicts: 1') -and (Has 'Result: SYNC_PASS') -and $script:console -match 'Some G: files were kept') 'A9 counts, result and warning'
    Run -Apply
    Check ((Has 'Copied: 0') -and (Has 'Identical: 3') -and (Has 'KeptNewerG: 1') -and (Has 'Conflicts: 1')) 'A10 second run copies nothing and still reports'

    New-Fixture; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
    Run -Apply -Hook "[IO.File]::WriteAllText(`$target, 'g edited mid-run')"
    Check ((Text $g 'r.md') -eq 'g edited mid-run' -and (Has 'CONFLICT*changed during sync*r.md') -and (Has 'Copied: 0')) 'R1 G: edited mid-run is kept'
    New-Fixture; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
    Run -Apply -Hook '[IO.File]::SetLastWriteTimeUtc($target, [datetime]::UtcNow)'
    Check ((Text $g 'r.md') -eq 'g old' -and (Has 'CONFLICT*changed during sync*r.md')) 'R2 G: time changed mid-run is kept'
    New-Fixture; Put $c 'r.md' 'c new' 5
    Run -Apply -Hook "[IO.File]::WriteAllText(`$target, 'g appeared')"
    Check ((Text $g 'r.md') -eq 'g appeared' -and (Has 'CONFLICT*changed during sync*r.md')) 'R3 G: file that appears mid-run is kept'
    New-Fixture; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
    Run -Apply -Hook "[IO.File]::WriteAllText(`$item.FullName, 'c edited mid-run')"
    Check ((Text $g 'r.md') -eq 'g old' -and $script:err -like '*Source changed before copy*' -and (Has 'Result: FAILED')) 'R4 C: edited mid-run stops before G: is touched'
    New-Fixture; Put $c 'x/f.md' 'c' 5; Put $g 'x' 'a file' 0
    Run -Apply
    Check ((Text $g 'x') -eq 'a file' -and $script:err -like '*type conflict*' -and (Has 'Result: FAILED')) 'T1 file and folder clash fails safely'

    New-Fixture; Put $c 'newfolder/n.md' 'c new' 5; Put $c 'r.md' 'c newer' 5; Put $g 'r.md' 'g old' 0
    $cs = Snap $c -All; $gs = Snap $g -All
    Run -Apply -RaptorOpen
    Check ($script:err -like 'Close Raptor*Nothing copied.' -and $script:asked -contains 'Dashboard' -and $script:newReceipts -eq 0 -and (Snap $g -All) -eq $gs -and (Snap $c -All) -eq $cs) 'G1 Apply refuses while Raptor is open: no copy, folder or receipt'
    $gs = Snap $g
    Run -RaptorOpen
    Check (!$script:err -and $script:newReceipts -eq 1 -and (Has 'Result: PREVIEW_PASS') -and (Has 'Copied: 0') -and (Snap $g) -eq $gs -and (Snap $c -All) -eq $cs) 'G2 Preview works while Raptor is open: only its receipt is written'
    Run -Apply
    Check (!$script:err -and (Has 'Result: SYNC_PASS') -and (Has 'Copied: 2') -and (Text $g 'newfolder/n.md') -eq 'c new') 'G3 Apply works once Raptor is closed'
}

function Invoke-Offline {
    Say '--- Settled check (10 seconds) ---'
    $first = Get-Map $cLogs
    Start-Sleep -Seconds 10
    $moving = @(Get-Diff $first (Get-Map $cLogs))
    Say "C: files moving or unreadable: $(Get-Names $moving)"
    if ($moving.Count) { return 'INCONCLUSIVE: something is still writing logs. Nothing else was run.' }

    Say '--- Disposable Refresh and Reset suite ---'
    Invoke-Logged { & (Join-Path $repo 'Test-RefreshRaptorEvidence.ps1') }
    $passed = @($script:said -like 'PASS: *').Count
    $skipped = @($script:said -like 'NOT RUN: *').Count
    $suiteOk = !$script:problem -and $passed -eq $suiteGroups -and !$skipped -and [bool]($script:said -match 'All disposable checks passed')
    Say "Refresh and Reset suite: $passed of $suiteGroups passed, $skipped not run. OK: $suiteOk"

    Say '--- Disposable Sync suite (18 cases and 3 guard cases) ---'
    $harness = ''
    try { Invoke-SyncSuite } catch { $harness = $_.Exception.Message; Say "  ERROR: $harness" }
    $syncOk = !$harness -and $script:syncRan -eq 21 -and $script:syncFail -eq 0
    Say "Sync suite: $($script:syncRan) of 21 run, $($script:syncFail) failed. OK: $syncOk"
    if (!$suiteOk -or !$syncOk) { return 'FAIL: a disposable suite failed. Real Refresh and both previews were not run.' }
    if (Test-Dashboard) { return 'INCONCLUSIVE: Raptor was opened. Real Refresh and both previews were not run.' }

    Say '--- Final evidence: Refresh only if needed ---'
    Invoke-Logged { & $refresh -VerifyOnly }
    $g0 = Get-Map $gLogs
    $behind = @(Get-Mismatch (Get-Map $cLogs) $g0)
    Say "C: logs or ZIPs not matching G:: $(Get-Names $behind)"
    if ($script:problem -or $behind.Count) {
        Invoke-Logged { & $refresh }
        if ($script:problem -or $script:said -match 'copy failed') { return 'FAIL: the final Refresh failed. Previews were not run.' }
        $g1 = Get-Map $gLogs
        $behind = @(Get-Mismatch (Get-Map $cLogs) $g1)
        Say "Not matching after Refresh: $(Get-Names $behind)"
        if (@($g0.Keys | Where-Object { !$g1.ContainsKey($_) }).Count) { return 'FAIL: files disappeared from G:.' }
        if ($behind.Count) { return 'FAIL: G: still differs after the final Refresh.' }
    }
    else { Say 'Already current. Refresh was not run.' }

    Say '--- Reset preview (never Apply) ---'
    $watch = @($cLogs, (Join-Path $repo 'Brain\LPFastFix_Pipeline'), (Join-Path $repo 'Brain\HurleyRaptorAISDLC_Pipeline'), (Join-Path $env:LOCALAPPDATA 'RaptorArchive'))
    $before = Get-Listing $watch
    Invoke-Logged { & (Join-Path $repo 'ResetRaptorCleanRun.ps1') }
    $resetOk = !$script:problem -and [bool]($script:said -match 'PREVIEW PASS|No live logs to archive')
    $same = (Get-Listing $watch) -eq $before
    Say "Reset preview OK: $resetOk. Logs, run folders and archive folder unchanged: $same"

    Say '--- Sync preview on the real folders (never Apply) ---'
    Invoke-Logged { & (Join-Path $repo 'Sync-RaptorCollaboration.ps1') }
    $receipt = "$(@($script:said -like 'Receipt: *')[0])" -replace '^Receipt: ', ''
    $previewOk = !$script:problem -and $script:said -contains 'PREVIEW_PASS' -and $script:said -contains 'Copied: 0' -and $receipt -and (Test-Path -LiteralPath $receipt)
    Say "Sync preview OK: $previewOk"
    Say "Sync preview receipt: $receipt"
    $review = @()
    if ($previewOk) { $review = @(Get-Content -LiteralPath $receipt | Where-Object { $_ -like 'KEPT *' -or $_ -like 'CONFLICT *' }) }
    Say "Kept or conflicting paths to review before any Sync Apply: $($review.Count)"
    $review | ForEach-Object { Say "  $_" }
    if (Test-Dashboard) { return 'INCONCLUSIVE: Raptor was opened during the run.' }
    if (!$resetOk -or !$same -or !$previewOk) { return 'FAIL: a preview did not finish cleanly.' }
    return 'PASS'
}

$verdict = 'FAIL: the runner stopped early.'
try {
    Say "RAPTOR VALIDATION: $Mode | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') | PowerShell $($PSVersionTable.PSVersion)"
    Say "Runner SHA-256: $((Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash)"
    $wrong = 0
    foreach ($name in $pins.Keys) {
        $hash = (Get-FileHash -LiteralPath (Join-Path $repo $name) -Algorithm SHA256).Hash
        if ($hash -ne $pins[$name]) { $wrong++ }
        Say "  $name $hash match=$($hash -eq $pins[$name])"
    }
    if ($wrong) { $verdict = 'FAIL: a script is not the reviewed version. Nothing was run.' }
    elseif ($Mode -eq 'Live') { $verdict = Invoke-Live }
    else { $verdict = Invoke-Offline }
}
catch { $verdict = "FAIL: $($_.Exception.Message)"; Say "ERROR at line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)" }
finally {
    Say "$($Mode.ToUpper()) VERDICT: $verdict"
    $writer.Dispose()
}
Write-Host "Saved: $out"
if ($verdict -eq 'PASS') { exit 0 } elseif ($verdict -like 'INCONCLUSIVE*') { exit 2 } else { exit 1 }
