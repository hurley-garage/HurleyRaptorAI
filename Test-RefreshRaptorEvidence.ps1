# Disposable test only. All mutation below is under a new TEMP directory.
$ErrorActionPreference = 'Stop'
$candidate = Join-Path $PSScriptRoot 'RefreshRaptorEvidence.ps1'
if ((Get-FileHash -LiteralPath $candidate).Hash -ne '50031B4EEF6A6E493CC55D3C0810561CA3BF1584C7688B46312D55CF67A1F8E3') {
    throw 'Refresh script does not match the tested candidate.'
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

function Check-Package($lane, [string[]]$required, [string[]]$absent) {
    $zip = [IO.Compression.ZipFile]::OpenRead($lane.Target)
    try {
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
    Check-Package $lane @('queue.json','status_report.md','run/new.md',"$($lane.Agent)_chat.log",'_RaptorEvidenceCycle.txt') @('old.md','run/old.md')
}
Write-Host 'PASS: New evidence cycle, workspace logs and current run files.' -ForegroundColor Green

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
Write-Host "All disposable checks passed. Evidence retained at: $test"
