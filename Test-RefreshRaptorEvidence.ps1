# Disposable test only. All mutation below is under a new TEMP directory.
$ErrorActionPreference = 'Stop'
$candidate = Join-Path $PSScriptRoot 'RefreshRaptorEvidence.ps1'
if ((Get-FileHash -LiteralPath $candidate).Hash -ne 'B493061470F412534D2337A6C4E253F34278CA9AC1862A0DE018B517A62438DC') {
    throw 'Refresh script does not match the pinned baseline.'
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

Set-Content -LiteralPath (Join-Path $logs 'Unexpected_chat.log') 'Unassigned fixture log'
$rejected = $false
try { & $runner }
catch {
    if ($_.Exception.Message -notmatch 'Unassigned live log') { throw }
    $rejected = $true
}
if (!$rejected) { throw 'Unassigned log was not rejected.' }
foreach ($lane in $lanes) {
    if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $lane.RefreshHash) { throw 'Rejected refresh changed working ZIP.' }
}
Write-Host 'PASS: Unassigned log rejected without modifying existing evidence.' -ForegroundColor Green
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
Write-Host "All disposable checks passed. Evidence retained at: $test"
