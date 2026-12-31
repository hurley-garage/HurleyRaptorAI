# Disposable test only. All mutation below is under a new TEMP directory.
$ErrorActionPreference = 'Stop'
$candidate = Join-Path $PSScriptRoot 'RefreshRaptorEvidence.ps1'
if ((Get-FileHash -LiteralPath $candidate).Hash -ne '00FC352F1FB81A706FF92321631D887FD7A63C8C15792CB7753FEE6E92C2E0DF') {
    throw 'Refresh script does not match the pinned baseline.'
}
$resetCandidate = Join-Path $PSScriptRoot 'ResetRaptorCleanRun.ps1'
if ((Get-FileHash -LiteralPath $resetCandidate).Hash -ne '895D1C76034CE8BAEDA22EEF0D97ECC3C180125912F67A334C8CE1870DAE3373') {
    throw 'Reset script does not match the pinned baseline.'
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$test = Join-Path $env:TEMP ('RaptorRefreshTest_' + [Guid]::NewGuid().ToString('N'))
$logs = Join-Path $test 'Dashboard/Agentlogs'
$configs = Join-Path $test 'Dashboard/WorkspaceConfigs'
New-Item -ItemType Directory -Path $logs,$configs -Force | Out-Null
Copy-Item -LiteralPath $candidate -Destination $test
$runner = Join-Path $test 'RefreshRaptorEvidence.ps1'
$stamp = '20000101_000000_000'
$lanes = @(
    @{ Name = 'LPFastFix'; Agent = 'TestFast'; Run = 'Brain/LPFastFix_Pipeline/runs/fastfix_live_001' }
    @{ Name = 'HurleyRaptorAISDLC'; Agent = 'TestSDLC'; Run = 'Brain/HurleyRaptorAISDLC_Pipeline/runs/sdlc_live_001' }
)

foreach ($folder in @("Jobs", "Lesson", "docs")) {

    $directory = Join-Path $test $folder

    New-Item -ItemType Directory -Path $directory -Force |
        Out-Null

    $file = Join-Path $directory "SharedFixture.md"

    Set-Content -LiteralPath $file -Value "Shared asset: $folder"

    [IO.File]::SetLastWriteTimeUtc(
        $file, [DateTime]::new(2000, 1, 1)
    )
}

function Check-Package($lane, [string[]]$required, [string[]]$absent) {
    $zip = [IO.Compression.ZipFile]::OpenRead($lane.Target)
    try {
        foreach ($relative in @(
            'Jobs/SharedFixture.md',
            'Lesson/SharedFixture.md',
            'docs/SharedFixture.md',
            'docs/Nested/LaterFixture.md'
        )) {
            $source = Join-Path $test $relative

            if (!(Test-Path -LiteralPath $source)) { continue }

            $entry = $zip.GetEntry($relative)

            if (!$entry) {
                throw "Missing shared asset: $relative"
            }

            $stream = $entry.Open()

            try {
                if ((Get-FileHash -InputStream $stream).Hash -ne
                    (Get-FileHash -LiteralPath $source).Hash) {
                    throw "Stale shared asset: $relative"
                }
            }
            finally {
                $stream.Dispose()
            }
        }

        foreach ($name in $required) {
            if ($null -eq $zip.GetEntry($name)) { throw "Missing $name in $($lane.Name)" }
        }
        foreach ($name in $absent) {
            if ($null -ne $zip.GetEntry($name)) { throw "Unexpected $name in $($lane.Name)" }
        }
        $stream = $zip.GetEntry("$($lane.Agent)_chat.log").Open()
        try {
            if ((Get-FileHash -InputStream $stream).Hash -ne (Get-FileHash -LiteralPath $lane.Log).Hash) {
                throw "Stale log in $($lane.Name)"
            }
        }
        finally { $stream.Dispose() }
    }
    finally { $zip.Dispose() }
    if ((Get-FileHash -LiteralPath $lane.Archive).Hash -ne $lane.ArchiveHash) { throw 'Historical archive changed.' }
}

foreach ($lane in $lanes) {
    $lane.RunPath = Join-Path $test $lane.Run
    New-Item -ItemType Directory -Path $lane.RunPath -Force | Out-Null
    $pipeline = (Get-Item -LiteralPath (Join-Path $lane.RunPath '../..')).FullName
    @{ Name=$lane.Name; AgentNames=@($lane.Agent) } | ConvertTo-Json |
        Set-Content -LiteralPath (Join-Path $configs "$($lane.Name).json")
    Set-Content -LiteralPath (Join-Path $pipeline 'queue.json') '{"items":[]}'
    Set-Content -LiteralPath (Join-Path $pipeline 'status_report.md') 'Disposable report'
    $old = Join-Path $lane.RunPath 'old.md'
    Set-Content -LiteralPath $old 'Prior cycle'
    $lane.Log = Join-Path $logs "$($lane.Agent)_chat.log"
    Set-Content -LiteralPath $lane.Log 'Prior cycle log'
    $lane.Target = Join-Path $logs "$($lane.Name)_agentlogs.zip"
    Compress-Archive -LiteralPath $old,$lane.Log -DestinationPath $lane.Target
    $lane.Archive = Join-Path $lane.RunPath "$($lane.Name)_Evidence_$stamp.zip"
    Copy-Item -LiteralPath $lane.Target -Destination $lane.Archive
    $lane.ArchiveHash = (Get-FileHash -LiteralPath $lane.Archive).Hash
    Set-Content -LiteralPath (Join-Path $lane.RunPath "$($lane.Name)_Reset_$stamp.status.txt") '2000-01-01 00:00:00.000 RESET_COMPLETED'
    Start-Sleep -Milliseconds 100
    Set-Content -LiteralPath $lane.Log 'Current cycle log'
    Set-Content -LiteralPath (Join-Path $lane.RunPath 'new.md') 'Current evidence'
}

& $runner
foreach ($lane in $lanes) {
    Check-Package $lane @('queue.json','status_report.md','run/new.md','Jobs/SharedFixture.md','Lesson/SharedFixture.md','docs/SharedFixture.md',"$($lane.Agent)_chat.log",'_RaptorEvidenceCycle.txt') @('old.md','run/old.md')
}
Write-Host 'PASS: New evidence cycle, workspace logs and current run files.' -ForegroundColor Green

Set-Content -LiteralPath (Join-Path $test 'Jobs/SharedFixture.md') `
    -Value 'Updated shared job'

$nested = Join-Path $test 'docs/Nested'

New-Item -ItemType Directory -Path $nested -Force | Out-Null

Set-Content -LiteralPath (Join-Path $nested 'LaterFixture.md') `
    -Value 'New nested shared document'

foreach ($lane in $lanes) {
    Add-Content -LiteralPath $lane.Log 'New log content'
    Set-Content -LiteralPath (Join-Path $lane.RunPath 'later.md') 'Later evidence'
    Remove-Item -LiteralPath (Join-Path $lane.RunPath 'new.md')
}
& $runner
foreach ($lane in $lanes) {
    Check-Package $lane @('run/new.md','run/later.md') @('old.md','run/old.md')
    $lane.RefreshHash = (Get-FileHash -LiteralPath $lane.Target).Hash
}
Write-Host 'PASS: Incremental update retains captured current-cycle evidence.' -ForegroundColor Green

& $runner
foreach ($lane in $lanes) {
    if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $lane.RefreshHash) { throw 'Unchanged ZIP rewritten.' }
}
Write-Host 'PASS: Unchanged refresh does not rewrite working ZIPs.' -ForegroundColor Green

$unexpected = Join-Path $logs 'Unexpected_chat.log'
Set-Content -LiteralPath $unexpected 'Unassigned fixture log'
$unexpectedHash = (Get-FileHash -LiteralPath $unexpected).Hash
foreach ($verify in @($false, $true)) {
    $text = (& $runner -VerifyOnly:$verify 6>&1 | Out-String)
    if ($text -notmatch 'PENDING ARCHIVAL: 1 unassigned' -or $text -notmatch 'Unexpected_chat\.log') { throw 'Unassigned log was not reported.' }
    if ((Get-FileHash -LiteralPath $unexpected).Hash -ne $unexpectedHash) { throw 'Unassigned log was changed.' }
    foreach ($lane in $lanes) {
        if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $lane.RefreshHash) { throw 'Unassigned log changed a working ZIP.' }
    }
}
Write-Host 'PASS: Unassigned log reported as pending by refresh and VerifyOnly; evidence and log untouched.' -ForegroundColor Green
# Migrate a legacy same-cycle ZIP from its actual captured bytes.
Remove-Item -LiteralPath (Join-Path $logs 'Unexpected_chat.log')
foreach ($lane in $lanes) {
    $zip = [IO.Compression.ZipFile]::Open($lane.Target, [IO.Compression.ZipArchiveMode]::Update)
    try { $zip.GetEntry('_RaptorEvidenceIndex.json').Delete() }
    finally { $zip.Dispose() }
}
& $runner
foreach ($lane in $lanes) {
    $zip = [IO.Compression.ZipFile]::OpenRead($lane.Target)
    try {
        if ($null -eq $zip.GetEntry('_RaptorEvidenceIndex.json') -or
            $null -eq $zip.GetEntry('run/new.md')) { throw 'Legacy captured evidence not migrated.' }
    }
    finally { $zip.Dispose() }
}
Write-Host 'PASS: Legacy working ZIP seeded without dropping captured evidence.' -ForegroundColor Green

# Establish a second synthetic reset without invoking or changing the reset script.
$nextStamp = '20000102_000000_000'
foreach ($lane in $lanes) {
    $nextArchive = Join-Path $lane.RunPath "$($lane.Name)_Evidence_$nextStamp.zip"
    Copy-Item -LiteralPath $lane.Target -Destination $nextArchive
    $lane.NextArchive = $nextArchive
    $lane.NextArchiveHash = (Get-FileHash -LiteralPath $nextArchive).Hash
    Set-Content -LiteralPath (Join-Path $lane.RunPath "$($lane.Name)_Reset_$nextStamp.status.txt") '2000-01-02 00:00:00.000 RESET_COMPLETED'
    Start-Sleep -Milliseconds 100
    Set-Content -LiteralPath $lane.Log 'Second cycle log'
    Set-Content -LiteralPath (Join-Path $lane.RunPath 'second-cycle.md') 'Second cycle evidence'
}
Set-Content -LiteralPath (Join-Path $test 'Jobs/SharedFixture.md') 'Changed across reset'
Set-Content -LiteralPath (Join-Path $test 'Lesson/NewAcrossReset.md') 'New across reset'
& $runner
foreach ($lane in $lanes) {
    $zip = [IO.Compression.ZipFile]::OpenRead($lane.Target)
    try {
        foreach ($name in @('queue.json','status_report.md',"$($lane.Agent)_chat.log",'run/second-cycle.md','Jobs/SharedFixture.md','Lesson/NewAcrossReset.md','_RaptorEvidenceCycle.txt','_RaptorEvidenceIndex.json')) {
            if ($null -eq $zip.GetEntry($name)) { throw "Missing second-cycle entry: $name" }
        }
        foreach ($name in @('run/new.md','run/later.md','Lesson/SharedFixture.md','docs/SharedFixture.md','docs/Nested/LaterFixture.md')) {
            if ($null -ne $zip.GetEntry($name)) { throw "Unchanged supporting evidence repeated: $name" }
        }
        foreach ($name in @('Jobs/SharedFixture.md','Lesson/NewAcrossReset.md')) {
            $stream = $zip.GetEntry($name).Open()
            try {
                if ((Get-FileHash -InputStream $stream).Hash -ne (Get-FileHash -LiteralPath (Join-Path $test $name)).Hash) {
                    throw "Stale second-cycle supporting entry: $name"
                }
            }
            finally { $stream.Dispose() }
        }
        $reader = [IO.StreamReader]::new($zip.GetEntry('_RaptorEvidenceIndex.json').Open())
        try { $index = ConvertFrom-Json -InputObject ($reader.ReadToEnd()) }
        finally { $reader.Dispose() }
        foreach ($name in @('Jobs/SharedFixture.md','Lesson/SharedFixture.md','docs/SharedFixture.md','docs/Nested/LaterFixture.md','Lesson/NewAcrossReset.md')) {
            if ($index.PSObject.Properties[$name].Value -ne (Get-FileHash -LiteralPath (Join-Path $test $name)).Hash) {
                throw "Index continuity mismatch: $name"
            }
        }
        foreach ($name in @('queue.json','status_report.md',"$($lane.Agent)_chat.log")) {
            if ($null -ne $index.PSObject.Properties[$name]) { throw "Operational evidence incorrectly indexed: $name" }
        }
    }
    finally { $zip.Dispose() }
    if ((Get-FileHash -LiteralPath $lane.NextArchive).Hash -ne $lane.NextArchiveHash) { throw 'Second-cycle historical archive changed.' }
    $lane.SecondHash = (Get-FileHash -LiteralPath $lane.Target).Hash
}
Write-Host 'PASS: Reset boundary retains index, captures only new/changed supporting files, and includes operational evidence.' -ForegroundColor Green

& $runner
foreach ($lane in $lanes) {
    if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $lane.SecondHash) { throw 'Unchanged second-cycle ZIP rewritten.' }
}
Write-Host 'PASS: Unchanged second-cycle refresh preserves ZIP bytes.' -ForegroundColor Green

# Verify a same-cycle index mismatch rejects capture without replacing the ZIP.
$lane = $lanes[0]
$zip = [IO.Compression.ZipFile]::Open($lane.Target, [IO.Compression.ZipArchiveMode]::Update)
try {
    $zip.GetEntry('_RaptorEvidenceIndex.json').Delete()
    $writer = [IO.StreamWriter]::new($zip.CreateEntry('_RaptorEvidenceIndex.json').Open())
    try { $writer.Write('{}') }
    finally { $writer.Dispose() }
}
finally { $zip.Dispose() }
$badHash = (Get-FileHash -LiteralPath $lane.Target).Hash
$rejected = $false
try { & $runner }
catch {
    if ($_.Exception.Message -notmatch 'Evidence index disagrees') { throw }
    $rejected = $true
}
if (!$rejected -or (Get-FileHash -LiteralPath $lane.Target).Hash -ne $badHash -or
    (Get-FileHash -LiteralPath $lanes[1].Target).Hash -ne $lanes[1].SecondHash) {
    throw 'Invalid index not safely rejected.'
}
Write-Host 'PASS: Inconsistent index rejected without replacing either working ZIP.' -ForegroundColor Green
# ---------- reset: every case uses its own disposable repository and its own LOCALAPPDATA ----------
$unknownNames = @('ClaudeG15Check_backchannel.log', 'Temp [1]_chat.log', 'Empty_chat.log')
function New-ResetFixture([bool]$Known, [bool]$Unknown) {
    $id = [Guid]::NewGuid().ToString('N').Substring(0, 8)
    $f = @{ Root = (Join-Path $env:TEMP "RRT_$id"); Local = (Join-Path $env:TEMP "RRL_$id") }
    $f.Logs = Join-Path $f.Root 'Dashboard/Agentlogs'
    $f.Archive = Join-Path $f.Local 'RaptorArchive'
    New-Item -ItemType Directory -Path $f.Logs, (Join-Path $f.Root 'Dashboard/WorkspaceConfigs'), $f.Local -Force | Out-Null
    foreach ($folder in @('Jobs', 'Lesson', 'docs')) {
        New-Item -ItemType Directory -Path (Join-Path $f.Root $folder) | Out-Null
        Set-Content -LiteralPath (Join-Path $f.Root "$folder/Shared.md") "Shared $folder"
    }
    Copy-Item -LiteralPath $candidate, $resetCandidate -Destination $f.Root
    $f.Refresh = Join-Path $f.Root 'RefreshRaptorEvidence.ps1'
    $f.Reset = Join-Path $f.Root 'ResetRaptorCleanRun.ps1'
    foreach ($lane in $lanes) {
        $run = Join-Path $f.Root $lane.Run
        New-Item -ItemType Directory -Path $run -Force | Out-Null
        $pipeline = (Get-Item -LiteralPath (Join-Path $run '../..')).FullName
        @{ Name = $lane.Name; AgentNames = @($lane.Agent) } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $f.Root "Dashboard/WorkspaceConfigs/$($lane.Name).json")
        Set-Content -LiteralPath (Join-Path $pipeline 'queue.json') '{"items":[]}'
        Set-Content -LiteralPath (Join-Path $pipeline 'status_report.md') 'Disposable report'
        Set-Content -LiteralPath (Join-Path $run "$($lane.Name)_Reset_$stamp.status.txt") '2000-01-01 00:00:00.000 RESET_COMPLETED'
        if ($Known) { Set-Content -LiteralPath (Join-Path $f.Logs "$($lane.Agent)_chat.log") "Known log of $($lane.Name)" }
    }
    & $f.Refresh 6>&1 | Out-Null
    if ($Unknown) {
        Set-Content -LiteralPath (Join-Path $f.Logs $unknownNames[0]) 'Temporary agent log'
        Set-Content -LiteralPath (Join-Path $f.Logs $unknownNames[1]) 'Name with brackets'
        [IO.File]::WriteAllBytes((Join-Path $f.Logs $unknownNames[2]), [byte[]]@())
    }
    return $f
}
function Get-Snapshot([string[]]$folders) {
    # Every file below the folders: path and content.
    return (@(foreach ($folder in $folders) {
        Get-ChildItem -LiteralPath $folder -Recurse -File -Force | Sort-Object FullName | ForEach-Object { "$($_.FullName) $((Get-FileHash -LiteralPath $_.FullName).Hash)" }
    }) -join "`n")
}
function Invoke-Reset($f, [switch]$Apply) {
    # Returns everything the script said, plus the error if it stopped.
    $keep = $env:LOCALAPPDATA
    $said = @{ Error = '' }
    try {
        $env:LOCALAPPDATA = $f.Local
        $said.Text = (& { if ($Apply) { & $f.Reset -Apply -OfflineAcknowledged } else { & $f.Reset } } 3>&1 6>&1 | Out-String)
    }
    catch { $said.Error = $_.Exception.Message }
    finally { $env:LOCALAPPDATA = $keep }
    return $said
}
function Get-LiveNames($f) { return @(Get-ChildItem -LiteralPath $f.Logs -File | Where-Object { $_.Extension -eq '.log' } | ForEach-Object { $_.Name } | Sort-Object) -join ',' }
function Get-Archives($f) { return @(Get-ChildItem -LiteralPath $f.Local -Recurse -File | Where-Object { $_.Name -like 'UnassignedLogs_*.zip' }) }
function Assert-UnknownArchive($f, $hashes) {
    # Checked here independently of the reset script's own readback.
    $zips = @(Get-Archives $f)
    if ($zips.Count -ne 1 -or $zips[0].Name -like '*.incomplete.zip' -or $zips[0].DirectoryName -ne (Get-Item -LiteralPath $f.Archive).FullName) { throw 'Expected one finished unassigned-log archive.' }
    $zip = [IO.Compression.ZipFile]::OpenRead($zips[0].FullName)
    try {
        if ((@($zip.Entries | ForEach-Object { $_.FullName } | Sort-Object) -join ',') -ne (@($hashes.Keys | Sort-Object) -join ',')) { throw 'Unassigned archive holds other entries.' }
        foreach ($entry in $zip.Entries) {
            $stream = $entry.Open()
            try { if ((Get-FileHash -InputStream $stream).Hash -ne $hashes[$entry.FullName]) { throw "Unassigned archive bytes differ: $($entry.FullName)" } }
            finally { $stream.Dispose() }
        }
    }
    finally { $zip.Dispose() }
}
function Assert-LaneZipsClean($f) {
    foreach ($file in @(Get-ChildItem -LiteralPath $f.Root -Recurse -File -Filter '*.zip')) {
        $zip = [IO.Compression.ZipFile]::OpenRead($file.FullName)
        try { foreach ($entry in $zip.Entries) { if ($unknownNames -contains $entry.Name) { throw "Unassigned log in a workspace archive: $($file.Name)" } } }
        finally { $zip.Dispose() }
    }
}
function Get-LaneReceipts($f) { return @(Get-ChildItem -LiteralPath (Join-Path $f.Root 'Brain') -Recurse -File | Where-Object { $_.Name -like '*_Reset_*.status.txt' -and $_.Name -notlike "*_$stamp.status.txt" }) }
function Get-UnknownHashes($f) {
    $map = @{}
    foreach ($name in $unknownNames) { $map[$name] = (Get-FileHash -LiteralPath (Join-Path $f.Logs $name)).Hash }
    return $map
}

# Known lanes only: unchanged behavior, no separate archive.
$f = New-ResetFixture $true $false
$before = Get-Snapshot @($f.Root, $f.Local)
$r = Invoke-Reset $f
if ($r.Error -or $r.Text -notmatch 'PREVIEW PASS' -or $r.Text -match 'UNASSIGNED' -or (Get-Snapshot @($f.Root, $f.Local)) -ne $before) { throw "Known-only preview: $($r.Error)" }
$r = Invoke-Reset $f -Apply
if ($r.Error -or (Get-LiveNames $f) -or (Test-Path -LiteralPath $f.Archive)) { throw "Known-only reset: $($r.Error)" }
$receipts = @(Get-LaneReceipts $f)
if ($receipts.Count -ne 2 -or @($receipts | Where-Object { (Get-Content -LiteralPath $_.FullName)[-1] -notmatch ' RESET_COMPLETED$' }).Count) { throw 'Known-only reset receipts are wrong.' }
if (@(Get-ChildItem -LiteralPath (Join-Path $f.Root 'Brain') -Recurse -File -Filter '*.zip').Count -ne 4) { throw 'Known-only reset archives are wrong.' }
Write-Host 'PASS: Reset of known lanes only behaves as before.' -ForegroundColor Green

# Mixed set.
$f = New-ResetFixture $true $true
$hashes = Get-UnknownHashes $f
$before = Get-Snapshot @($f.Root, $f.Local)
$r = Invoke-Reset $f
if ($r.Error -or $r.Text -notmatch 'PREVIEW PASS' -or $r.Text -notmatch 'UNASSIGNED: 3 live logs') { throw "Mixed preview: $($r.Error)" }
if ((Get-Snapshot @($f.Root, $f.Local)) -ne $before -or (Test-Path -LiteralPath $f.Archive)) { throw 'Mixed preview wrote something.' }
Write-Host 'PASS: Reset preview lists unassigned logs separately and writes nothing.' -ForegroundColor Green
$r = Invoke-Reset $f -Apply
if ($r.Error -or (Get-LiveNames $f)) { throw "Mixed reset: $($r.Error)" }
Assert-UnknownArchive $f $hashes
Assert-LaneZipsClean $f
if (@(Get-LaneReceipts $f | Where-Object { (Get-Content -LiteralPath $_.FullName)[-1] -notmatch ' RESET_COMPLETED$' -or (Get-Content -LiteralPath $_.FullName -Raw) -match 'ClaudeG15Check' }).Count) { throw 'Mixed reset: workspace receipts are wrong.' }
foreach ($lane in $lanes) { Set-Content -LiteralPath (Join-Path $f.Logs "$($lane.Agent)_chat.log") 'Next cycle' }
& $f.Refresh 6>&1 | Out-Null
Write-Host 'PASS: Mixed reset archives unassigned logs apart from both lanes; the next refresh works.' -ForegroundColor Green

# Unassigned logs only.
$f = New-ResetFixture $false $true
$hashes = Get-UnknownHashes $f
$before = Get-Snapshot @($f.Root)
$r = Invoke-Reset $f
if ($r.Error -or $r.Text -notmatch 'PREVIEW PASS' -or (Get-Snapshot @($f.Root)) -ne $before -or (Test-Path -LiteralPath $f.Archive)) { throw "Unassigned-only preview: $($r.Error)" }
$r = Invoke-Reset $f -Apply
if ($r.Error -or (Get-LiveNames $f) -or @(Get-LaneReceipts $f).Count) { throw "Unassigned-only reset: $($r.Error)" }
Assert-UnknownArchive $f $hashes
& $f.Refresh -VerifyOnly 6>&1 | Out-Null
Write-Host 'PASS: Unassigned-only reset archives them and starts no new workspace cycle.' -ForegroundColor Green

# Ambiguous ownership.
$f = New-ResetFixture $true $true
@{ Name = $lanes[1].Name; AgentNames = @($lanes[1].Agent, $lanes[0].Agent) } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $f.Root "Dashboard/WorkspaceConfigs/$($lanes[1].Name).json")
$before = Get-Snapshot @($f.Root, $f.Local)
foreach ($apply in @($false, $true)) {
    $r = Invoke-Reset $f -Apply:$apply
    if ($r.Error -notmatch 'Ambiguous log ownership') { throw "Ambiguous ownership accepted by reset: $($r.Error)" }
}
$problem = ''
try { & $f.Refresh 6>&1 | Out-Null } catch { $problem = $_.Exception.Message }
if ($problem -notmatch 'Ambiguous log ownership' -or (Get-Snapshot @($f.Root, $f.Local)) -ne $before) { throw 'Ambiguous ownership was not safely rejected.' }
Write-Host 'PASS: Ambiguous ownership still rejected by refresh and reset; nothing changed.' -ForegroundColor Green

# An unassigned log inside a workspace ZIP is still foreign.
$f = New-ResetFixture $true $true
$zip = [IO.Compression.ZipFile]::Open((Join-Path $f.Logs "$($lanes[0].Name)_agentlogs.zip"), [IO.Compression.ZipArchiveMode]::Update)
try { [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $f.Logs $unknownNames[0]), $unknownNames[0]) | Out-Null }
finally { $zip.Dispose() }
$before = Get-Snapshot @($f.Root, $f.Local)
$r = Invoke-Reset $f -Apply
$problem = ''
try { & $f.Refresh 6>&1 | Out-Null } catch { $problem = $_.Exception.Message }
if ($r.Error -notmatch 'cross-workspace' -or $problem -notmatch 'Cross-workspace' -or (Get-Snapshot @($f.Root, $f.Local)) -ne $before) { throw 'Foreign log in a workspace ZIP was accepted.' }
Write-Host 'PASS: Unassigned log inside a workspace ZIP still rejected; nothing changed.' -ForegroundColor Green

# Drift. The fixture's refresh is wrapped so that a log changes, appears or disappears after reset has hashed it.
foreach ($case in @(
    @{ Name = 'content'; Code = "Add-Content -LiteralPath (Join-Path `$PSScriptRoot 'Dashboard/Agentlogs/$($unknownNames[0])') 'late line'"; Error = 'changed log in' }
    @{ Name = 'added';   Code = "Set-Content -LiteralPath (Join-Path `$PSScriptRoot 'Dashboard/Agentlogs/Late_chat.log') 'late log'"; Error = 'Live log set changed' }
    @{ Name = 'removed'; Code = "Remove-Item -LiteralPath (Join-Path `$PSScriptRoot 'Dashboard/Agentlogs/$($unknownNames[0])')"; Error = '.' }
)) {
    $f = New-ResetFixture $true $true
    Move-Item -LiteralPath $f.Refresh -Destination (Join-Path $f.Root 'RealRefresh.ps1')
    Set-Content -LiteralPath $f.Refresh "param([switch]`$VerifyOnly)`n& (Join-Path `$PSScriptRoot 'RealRefresh.ps1') -VerifyOnly:`$VerifyOnly`n$($case.Code)"
    $expected = @("$($lanes[0].Agent)_chat.log", "$($lanes[1].Agent)_chat.log") + $unknownNames
    if ($case.Name -eq 'added') { $expected += 'Late_chat.log' }
    if ($case.Name -eq 'removed') { $expected = @($expected | Where-Object { $_ -ne $unknownNames[0] }) }
    $r = Invoke-Reset $f -Apply
    if (!$r.Error -or $r.Error -notmatch $case.Error) { throw "Drift '$($case.Name)' not detected: $($r.Error)" }
    if ((Get-LiveNames $f) -ne (@($expected | Sort-Object) -join ',')) { throw "Drift '$($case.Name)' cleared a live log." }
}
Write-Host 'PASS: Changed, added or removed log during reset stops it; all remaining logs retained.' -ForegroundColor Green

# Archive location not usable: a file in its place, then a junction.
$f = New-ResetFixture $true $true
Set-Content -LiteralPath $f.Archive 'not a folder'
$before = Get-Snapshot @($f.Root, $f.Local)
$r = Invoke-Reset $f -Apply
if ($r.Error -notmatch 'Not a folder' -or (Get-Snapshot @($f.Root, $f.Local)) -ne $before) { throw "Blocked archive folder: $($r.Error)" }
$f = New-ResetFixture $true $true
$elsewhere = Join-Path $f.Local 'elsewhere'
New-Item -ItemType Directory -Path $elsewhere | Out-Null
$linkType = 'Junction'; if ([IO.Path]::DirectorySeparatorChar -ne '\') { $linkType = 'SymbolicLink' }
New-Item -ItemType $linkType -Path $f.Archive -Target $elsewhere | Out-Null
$before = Get-Snapshot @($f.Root, $elsewhere)
$r = Invoke-Reset $f -Apply
if ($r.Error -notmatch 'Link or junction' -or (Get-Snapshot @($f.Root, $elsewhere)) -ne $before) { throw "Linked archive folder: $($r.Error)" }
Write-Host 'PASS: Unusable or linked archive folder stops the reset before any write.' -ForegroundColor Green

# A log that cannot be deleted (Windows: open elsewhere). The finished lanes must stay valid.
if ([IO.Path]::DirectorySeparatorChar -eq '\') {
    $f = New-ResetFixture $true $true
    $hashes = Get-UnknownHashes $f
    $handle = [IO.File]::Open((Join-Path $f.Logs $unknownNames[0]), [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    try { $r = Invoke-Reset $f -Apply } finally { $handle.Dispose() }
    if (!$r.Error -or (Get-LiveNames $f) -notmatch [regex]::Escape($unknownNames[0])) { throw 'Locked log: expected a stop that keeps the log.' }
    Assert-UnknownArchive $f $hashes
    if (@(Get-LaneReceipts $f | Where-Object { (Get-Content -LiteralPath $_.FullName -Raw) -match ' FAILED:' }).Count) { throw 'Locked log: finished workspace receipts were marked failed.' }
    & $f.Refresh 6>&1 | Out-Null
    Write-Host 'PASS: Undeletable unassigned log is kept and archived; finished lanes stay valid.' -ForegroundColor Green
}
else { Write-Host 'NOT RUN: Undeletable unassigned log (Windows only).' }
Write-Host "All disposable checks passed. Evidence retained at: $test"
