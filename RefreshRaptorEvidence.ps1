# Refresh the two local working evidence packages. No live logs or run files are deleted.
# Run after agent activity settles; if a source changes during capture, refresh again.
param([switch]$VerifyOnly)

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
# A live log of an agent outside both lanes. It is only reported here; reset archives it.
function Get-UnassignedLogs($owners) {
    foreach ($log in (Get-ChildItem -LiteralPath $logDir -File -Filter '*.log' | Where-Object { $_.Extension -eq '.log' })) {
        if ($owners.ContainsKey($log.Name)) { continue }
        if ($log.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Unassigned live log is a link; review it first: $($log.FullName)"
        }
        $log
    }
}
function Get-Sources($lane, $owners) {
    $map = @{}
    foreach ($name in @('queue.json', 'status_report.md')) {
        Add-Source $map (Join-Path $lane.Pipeline $name) $name
    }
    foreach ($log in (Get-ChildItem -LiteralPath $logDir -File -Filter '*.log')) {
        # Unassigned logs never enter a lane's evidence.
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

    $unassigned = @(Get-UnassignedLogs $owners)
    if ($unassigned.Count) {
        Write-Host "PENDING ARCHIVAL: $($unassigned.Count) unassigned live logs. Not in any evidence ZIP, not verified, left untouched."
        $unassigned | ForEach-Object { Write-Host "  $($_.Name)" }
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
            if ($VerifyOnly -and (!$sameCycle -or !$existing.ContainsKey($indexName))) {
                throw "Evidence preflight requires a current-cycle ZIP with an index for $($lane.Name). Run refresh first."
            }
            $index = Read-EvidenceIndex $lane.Target
        }
        elseif ($VerifyOnly) {
            throw "Evidence preflight: working ZIP missing for $($lane.Name). Run refresh first."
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
        if ($VerifyOnly) {
            if ($changes.Count -ne 0) {
                throw "Evidence preflight: missing or stale entries for $($lane.Name): $($changes -join ', '). Run refresh first."
            }
            if ((Get-FileHash -LiteralPath $lane.Target).Hash -ne $targetHash) {
                throw "Working ZIP changed during evidence preflight: $($lane.Target)"
            }
            Write-Host "$($lane.Name): evidence preflight verified; all eligible sources captured or indexed."
            continue
        }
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
    if ($VerifyOnly) { Write-Host 'Evidence preflight complete. No files written or deleted.' }
    else {
        Write-Host 'Evidence refresh complete. Live logs and supporting run files untouched.'
        # Only the real C: repository mirrors Agentlogs; never disposable fixtures or preflight.
        if ($root -eq 'C:\hurley-garage\HurleyRaptorAI-net10') {
            $mirror = 'G:\My Drive\RaptorCollaboration\Dashboard\Agentlogs'
            try {
                if (!(Test-Path -LiteralPath $mirror -PathType Container)) {
                    throw "Collaboration Agentlogs folder not found: $mirror"
                }
                foreach ($file in (Get-ChildItem -LiteralPath $logDir -File)) {
                    if ($owners.ContainsKey($file.Name) -or $file.Name -in @('LPFastFix_agentlogs.zip', 'HurleyRaptorAISDLC_agentlogs.zip')) {
                        Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $mirror $file.Name) -Force
                    }
                }
                Write-Host 'Agentlogs collaboration copy complete. No destination files deleted.'
            }
            catch { Write-Warning "Local refresh succeeded; G: Agentlogs copy failed: $_" }
        }
    }
}
finally {
    if ($ownsMutex) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
