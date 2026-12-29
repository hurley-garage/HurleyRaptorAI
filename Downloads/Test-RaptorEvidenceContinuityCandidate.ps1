# Disposable Raptor evidence continuity candidate. Run from repository root.
# No production files, live logs, ZIPs, Git index, or reset script are changed.
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$refresh = 'RefreshRaptorEvidence.ps1'
$test = 'Test-RefreshRaptorEvidence.ps1'
if ((Get-FileHash -LiteralPath (Join-Path $root $refresh)).Hash -ne '6DBD8105A619E22CCB787812CA4E08B47B7FA3CDA46718B878E6CF31DC0CB953') {
    throw 'Unexpected production refresh baseline; nothing written.'
}
$testBlob = git -c core.autocrlf=true hash-object --path=Test-RefreshRaptorEvidence.ps1 (Join-Path $root $test)
if ($LASTEXITCODE -ne 0 -or $testBlob -ne '0b380032efc2135c26a4d2d94b3b0c9014f3fe6b') {
    throw 'Unexpected test baseline; nothing written.'
}
$work = Join-Path $env:TEMP ('RaptorEvidenceContinuityCandidate_' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
$refreshSource = @'
# Refresh the two local working evidence packages. No live logs or run files are deleted.
# Run after agent activity settles; if a source changes during capture, refresh again.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$logDir = Join-Path $root 'Dashboard/Agentlogs'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$lanes = @(
    @{ Name = 'LPFastFix'; Run = 'Brain/LPFastFix_Pipeline/runs/fastfix_live_001' }
    @{ Name = 'HurleyRaptorAISDLC'; Run = 'Brain/HurleyRaptorAISDLC_Pipeline/runs/sdlc_live_001' }
)
$marker = '_RaptorEvidenceCycle.txt'
$indexName = '_RaptorEvidenceIndex.json'

function Hash-Entry($entry) {
    $stream = $entry.Open()
    try { return (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
    finally { $stream.Dispose() }
}
function Read-EntryText($entry) {
    $reader = [IO.StreamReader]::new($entry.Open())
    try { return $reader.ReadToEnd() }
    finally { $reader.Dispose() }
}
function Add-Source($map, $path, $name) {
    $item = Get-Item -LiteralPath $path
    if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $item.PSIsContainer) {
        throw "Evidence source is not a regular file: $path"
    }
    if ($map.ContainsKey($name)) { throw "Duplicate evidence path: $name" }
    $map[$name] = @{ Path = $item.FullName; Hash = (Get-FileHash -LiteralPath $item.FullName).Hash }
}
function Get-RunFiles($dir) {
    foreach ($item in (Get-ChildItem -LiteralPath $dir -Force)) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Reparse point in run directory; review before capture: $($item.FullName)"
        }
        if ($item.PSIsContainer) { Get-RunFiles $item.FullName }
        else { $item }
    }
}
# Only supporting evidence is subject to cross-cycle suppression.
function Is-Supporting($name) {
    return $name -match '^(run|Jobs|Lesson|docs)/'
}
function Read-EvidenceIndex($path) {
    $index = @{}
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        $records = @($zip.Entries | Where-Object { $_.FullName -eq $indexName })
        if ($records.Count -gt 1) { throw "Duplicate evidence index: $path" }
        if ($records.Count -eq 1) {
            $stored = ConvertFrom-Json -InputObject (Read-EntryText $records[0])
            if ($stored -isnot [PSCustomObject]) { throw "Invalid evidence index: $path" }
            foreach ($property in $stored.PSObject.Properties) {
                if (!(Is-Supporting $property.Name) -or
                    $property.Value -isnot [string] -or
                    $property.Value -notmatch '^[0-9A-Fa-f]{64}$' -or
                    $index.ContainsKey($property.Name)) {
                    throw "Invalid evidence index entry: $($property.Name)"
                }
                $index[$property.Name] = $property.Value
            }
        }
        else {
            # Legacy package: seed only from bytes actually captured.
            Write-Host "No cumulative index in $path; seeding from captured entries."
        }
        $seen = @{}
        foreach ($entry in $zip.Entries) {
            if (!$entry.Name -or !(Is-Supporting $entry.FullName)) { continue }
            if ($seen.ContainsKey($entry.FullName)) { throw "Duplicate supporting evidence: $($entry.FullName)" }
            $seen[$entry.FullName] = $true
            $hash = Hash-Entry $entry
            if ($records.Count -eq 1 -and
                (!$index.ContainsKey($entry.FullName) -or $index[$entry.FullName] -ne $hash)) {
                throw "Evidence index disagrees with captured entry: $($entry.FullName)"
            }
            $index[$entry.FullName] = $hash
        }
    }
    finally { $zip.Dispose() }
    return $index
}
function Get-Sources($lane, $owners) {
    $map = @{}
    foreach ($name in @('queue.json', 'status_report.md')) {
        Add-Source $map (Join-Path $lane.Pipeline $name) $name
    }
    foreach ($log in (Get-ChildItem -LiteralPath $logDir -File -Filter '*.log')) {
        if (!$owners.ContainsKey($log.Name)) { throw "Unassigned live log: $($log.Name)" }
        if ($owners[$log.Name] -eq $lane.Name) { Add-Source $map $log.FullName $log.Name }
    }
    foreach ($file in (Get-RunFiles $lane.RunPath)) {
        # Avoid recursive ZIPs, old reset receipts and non-workspace log files.
        if ($file.Extension -in @('.zip', '.log') -or $file.Name -match '_Reset_.*\.status\.txt$') { continue }
        if ($file.LastWriteTimeUtc -lt $lane.Cutoff) { continue }
        $relative = $file.FullName.Substring($lane.RunPath.Length).TrimStart([char[]]@('\', '/')).Replace('\', '/')
        Add-Source $map $file.FullName "run/$relative"
    }
    # Shared LP assets represent current knowledge, independent of reset date.
    foreach ($folder in @('Jobs', 'Lesson', 'docs')) {
        $sharedRoot = Get-Item -LiteralPath (Join-Path $root $folder)

        if (!$sharedRoot.PSIsContainer -or
            ($sharedRoot.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Invalid shared evidence directory: $folder"
        }

        foreach ($file in (Get-RunFiles $sharedRoot.FullName)) {
            if ($file.Extension -in @('.zip', '.log')) { continue }

            $relative = $file.FullName.Substring($sharedRoot.FullName.Length).
                TrimStart([char[]]@('\', '/')).Replace('\', '/')

            Add-Source $map $file.FullName "$folder/$relative"
        }
    }

    return $map
}
function Get-ArchiveHashes($path, $owners, $laneName) {
    $map = @{}
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        foreach ($entry in $zip.Entries) {
            if (!$entry.Name) { continue } # directory entry
            if ($map.ContainsKey($entry.FullName)) { throw "Duplicate ZIP entry: $($entry.FullName)" }
            if ($entry.Name -match '\.log$' -and
                (!$owners.ContainsKey($entry.Name) -or $owners[$entry.Name] -ne $laneName)) {
                throw "Cross-workspace evidence log: $($entry.FullName)"
            }
            $map[$entry.FullName] = Hash-Entry $entry
        }
    }
    finally { $zip.Dispose() }
    return $map
}
function Assert-Same($expected, $actual, $description) {
    if ($expected.Count -ne $actual.Count) { throw "$description entry count changed." }
    foreach ($name in $expected.Keys) {
        if (!$actual.ContainsKey($name) -or $actual[$name] -ne $expected[$name]) {
            throw "$description mismatch: $name"
        }
    }
}

$mutex = [Threading.Mutex]::new($false, 'Local\HurleyRaptorAI_ResetRaptorCleanRun')
$ownsMutex = $false
try {
    try { $ownsMutex = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] {
        $ownsMutex = $true
        throw 'Previous evidence/reset operation was abandoned; review retained archives before retrying.'
    }
    if (!$ownsMutex) { throw 'Another refresh or reset is running.' }

    $owners = @{}
    foreach ($lane in $lanes) {
        $config = Get-Content -LiteralPath (Join-Path $root "Dashboard/WorkspaceConfigs/$($lane.Name).json") -Raw | ConvertFrom-Json
        if ($config.Name -ne $lane.Name -or !$config.AgentNames) { throw "Invalid workspace: $($lane.Name)" }
        foreach ($agent in $config.AgentNames) {
            foreach ($suffix in @('chat', 'backchannel')) {
                $name = "${agent}_${suffix}.log"
                if ($owners.ContainsKey($name)) { throw "Ambiguous log ownership: $name" }
                $owners[$name] = $lane.Name
            }
        }
        $lane.RunPath = (Get-Item -LiteralPath (Join-Path $root $lane.Run)).FullName
        $lane.Pipeline = (Get-Item -LiteralPath (Join-Path $lane.RunPath '../..')).FullName
        $lane.Target = Join-Path $logDir "$($lane.Name)_agentlogs.zip"
        $receipt = Get-ChildItem -LiteralPath $lane.RunPath -File -Filter "$($lane.Name)_Reset_*.status.txt" |
            Sort-Object Name -Descending | Select-Object -First 1
        if (!$receipt -or !(Select-String -LiteralPath $receipt.FullName -Pattern ' RESET_COMPLETED$' -Quiet) -or
            (Select-String -LiteralPath $receipt.FullName -Pattern ' FAILED:' -Quiet)) {
            throw "No successful latest reset receipt for $($lane.Name). Review the reset history."
        }
        $lane.Cycle = $receipt.Name
        $lane.Cutoff = $receipt.LastWriteTimeUtc
        $stamp = $receipt.Name.Substring(("$($lane.Name)_Reset_").Length).Replace('.status.txt','')
        $lane.PreviousArchive = Join-Path $lane.RunPath "$($lane.Name)_Evidence_$stamp.zip"
    }

    foreach ($lane in $lanes) {
        $source = Get-Sources $lane $owners
        $existing = @{}
        $index = @{}
        $sameCycle = $false
        $targetHash = $null
        if (Test-Path -LiteralPath $lane.Target -PathType Leaf) {
            $targetHash = (Get-FileHash -LiteralPath $lane.Target).Hash
            $zip = [IO.Compression.ZipFile]::OpenRead($lane.Target)
            try {
                $entry = $zip.GetEntry($marker)
                $sameCycle = ($null -ne $entry -and (Read-EntryText $entry) -eq $lane.Cycle)
            }
            finally { $zip.Dispose() }
            if ($sameCycle) {
                $existing = Get-ArchiveHashes $lane.Target $owners $lane.Name
            }
            elseif (!(Test-Path -LiteralPath $lane.PreviousArchive -PathType Leaf) -or
                (Get-FileHash -LiteralPath $lane.PreviousArchive).Hash -ne $targetHash) {
                throw "Prior working ZIP was not confirmed archived: $($lane.Target). Existing package preserved."
            }
            $index = Read-EvidenceIndex $lane.Target
        }

        $changes = @($source.Keys | Where-Object {
            $name = $_
            if ($existing.ContainsKey($name)) {
                $existing[$name] -ne $source[$name].Hash
            }
            elseif (Is-Supporting $name) {
                !$index.ContainsKey($name) -or $index[$name] -ne $source[$name].Hash
            }
            else { $true }
        })
        if ($sameCycle -and $changes.Count -eq 0 -and $existing.ContainsKey($indexName)) {
            Write-Host "$($lane.Name): unchanged ($($existing.Count - 2) evidence entries)."
            continue
        }

        $id = [Guid]::NewGuid().ToString('N')
        $stage = Join-Path $logDir "$($lane.Name)_$id.incomplete.zip"
        $backup = Join-Path $logDir "$($lane.Name)_$id.previous"
        $expected = @{}
        foreach ($name in $existing.Keys) { $expected[$name] = $existing[$name] }
        if ($sameCycle) {
            [IO.File]::Copy($lane.Target, $stage, $false)
            $mode = [IO.Compression.ZipArchiveMode]::Update
        }
        else { $mode = [IO.Compression.ZipArchiveMode]::Create }

        $zip = [IO.Compression.ZipFile]::Open($stage, $mode)
        try {
            foreach ($name in $changes) {
                if ($sameCycle) {
                    $entry = $zip.GetEntry($name)
                    if ($null -ne $entry) { $entry.Delete() }
                }
                [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $zip, $source[$name].Path, $name, [IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
                $expected[$name] = $source[$name].Hash
                if (Is-Supporting $name) { $index[$name] = $source[$name].Hash }
            }
            # Capture the index in the same staged ZIP as its supporting bytes.
            if ($sameCycle) {
                $priorIndex = $zip.GetEntry($indexName)
                if ($null -ne $priorIndex) { $priorIndex.Delete() }
            }
            $indexText = ConvertTo-Json -InputObject $index -Compress
            $indexWriter = [IO.StreamWriter]::new($zip.CreateEntry($indexName).Open())
            try { $indexWriter.Write($indexText) }
            finally { $indexWriter.Dispose() }
            $sha = [Security.Cryptography.SHA256]::Create()
            try { $expected[$indexName] = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($indexText)))).Replace('-', '') }
            finally { $sha.Dispose() }
            if (!$sameCycle) {
                $writer = [IO.StreamWriter]::new($zip.CreateEntry($marker).Open())
                try { $writer.Write($lane.Cycle) }
                finally { $writer.Dispose() }
                $sha = [Security.Cryptography.SHA256]::Create()
                try { $expected[$marker] = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($lane.Cycle)))).Replace('-', '') }
                finally { $sha.Dispose() }
            }
        }
        finally { $zip.Dispose() }

        Assert-Same $expected (Get-ArchiveHashes $stage $owners $lane.Name) 'Staged ZIP'
        $latest = Get-Sources $lane $owners
        $sourceHashes = @{}; $latestHashes = @{}
        foreach ($name in $source.Keys) { $sourceHashes[$name] = $source[$name].Hash }
        foreach ($name in $latest.Keys) { $latestHashes[$name] = $latest[$name].Hash }
        Assert-Same $sourceHashes $latestHashes 'Source evidence changed; refresh when activity settles'

        $stageHash = (Get-FileHash -LiteralPath $stage).Hash
        if ($null -ne $targetHash) {
            if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $targetHash) { throw 'Working ZIP changed during refresh.' }
            [IO.File]::Replace($stage, $lane.Target, $backup)
        }
        else { [IO.File]::Move($stage, $lane.Target) }
        if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $stageHash) {
            throw "Published ZIP verification failed. Recovery copy if present: $backup"
        }
        if (Test-Path -LiteralPath $backup -PathType Leaf) { Remove-Item -LiteralPath $backup }
        Write-Host "$($lane.Name): refreshed $($changes.Count) entries; $($expected.Count - 2) evidence entries total."
        Write-Host "  $($lane.Target)"
    }
    Write-Host 'Evidence refresh complete. Live logs and supporting run files untouched.'
}
finally {
    if ($ownsMutex) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
'@
$testSource = @'
# Disposable test only. All mutation below is under a new TEMP directory.
$ErrorActionPreference = 'Stop'
$candidate = Join-Path $PSScriptRoot 'RefreshRaptorEvidence.ps1'
if ((Get-FileHash -LiteralPath $candidate).Hash -ne 'BDB5FE9B5499F7AB780389B5C6DA9A9F9290B7C7E8F794B18126F66397F38EAB') {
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
'@
[IO.File]::WriteAllText((Join-Path $work $refresh), ($refreshSource.Replace("`r`n","`n") + "`n"), $utf8)
[IO.File]::WriteAllText((Join-Path $work $test), ($testSource.Replace("`r`n","`n") + "`n"), $utf8)
Write-Host "Candidate directory: $work"
Get-FileHash -LiteralPath (Join-Path $work $refresh),(Join-Path $work $test) | Format-List Path, Hash
& (Join-Path $work $test)
Write-Host "Candidate files retained at: $work"
Write-Host 'Production files modified: 0'
