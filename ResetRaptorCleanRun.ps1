param([switch]$Apply, [switch]$OfflineAcknowledged)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$logDir = Join-Path $root 'Dashboard/Agentlogs'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$lanes = @(
    @{ Name = 'LPFastFix'; Run = 'Brain/LPFastFix_Pipeline/runs/fastfix_live_001' }
    @{ Name = 'HurleyRaptorAISDLC'; Run = 'Brain/HurleyRaptorAISDLC_Pipeline/runs/sdlc_live_001' }
)

function Get-EntryHash($entry) {
    $stream = $entry.Open()
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        return ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace('-', '')
    }
    finally {
        $sha.Dispose()
        $stream.Dispose()
    }
}

function Check-LogEntries($archivePath, $expected, $ownerMap, $laneName, [switch]$Exact) {
    $zip = [IO.Compression.ZipFile]::OpenRead($archivePath)
    try {
        if ($Exact -and $zip.Entries.Count -ne $expected.Count) {
            throw "Unexpected archive entry count: $archivePath"
        }
        foreach ($entry in $zip.Entries) {
            if ($entry.Name -match '\.log$') {
                if (!$ownerMap.ContainsKey($entry.Name) -or $ownerMap[$entry.Name] -ne $laneName) {
                    throw "Unexpected or cross-workspace log in ${archivePath}: $($entry.FullName)"
                }
            }
        }
        foreach ($log in $expected) {
            $matches = @($zip.Entries | Where-Object { $_.Name -eq $log.Name })
            if ($matches.Count -ne 1 -or (Get-EntryHash $matches[0]) -ne $log.Hash) {
                throw "Missing, duplicate or stale log in ${archivePath}: $($log.Name)"
            }
        }
    }
    finally { $zip.Dispose() }
}

function Assert-PlainPath($path) {
    # No link or junction in the path itself or in any folder above it.
    $folder = [IO.DirectoryInfo]::new([IO.Path]::GetFullPath($path))
    while ($null -ne $folder) {
        if ($folder.Exists -and $null -ne $folder.Parent -and
            ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Link or junction in path: $($folder.FullName). Nothing cleared."
        }
        $folder = $folder.Parent
    }
}

function Check-UnassignedArchive($archivePath, $expected) {
    # The archive must hold exactly the expected names, once each, with the expected bytes.
    $zip = [IO.Compression.ZipFile]::OpenRead($archivePath)
    try {
        if ($zip.Entries.Count -ne $expected.Count) { throw "Unexpected archive entry count: $archivePath" }
        foreach ($log in $expected) {
            $found = @($zip.Entries | Where-Object { $_.FullName -ceq $log.Name })
            if ($found.Count -ne 1 -or (Get-EntryHash $found[0]) -ne $log.Hash) {
                throw "Missing, duplicate or changed log in ${archivePath}: $($log.Name)"
            }
        }
    }
    finally { $zip.Dispose() }
}

function Write-Receipt($lane, $message) {
    Add-Content -LiteralPath $lane.Receipt -Encoding UTF8 -Value (
        (Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') + ' ' + $message
    )
}

$mutex = $null
$ownsMutex = $false
$active = @()
# Live logs of agents outside both lanes. They get their own archive and never enter a lane.
$unassigned = @{ Name = 'Unassigned'; Logs = @(); ReceiptCreated = $false; Completed = $false }

try {
    if ($Apply) {
        if (!$OfflineAcknowledged) {
            throw 'Apply requires -OfflineAcknowledged: close Raptor and all other log writers for the entire reset.'
        }
        if (Get-Process -Name Dashboard -ErrorAction SilentlyContinue) {
            throw 'Close Raptor before applying the reset.'
        }
        $mutex = [Threading.Mutex]::new($false, 'Local\HurleyRaptorAI_ResetRaptorCleanRun')
        try {
            $ownsMutex = $mutex.WaitOne(0)
        }
        catch [Threading.AbandonedMutexException] {
            $ownsMutex = $true
            throw 'Previous reset guard was abandoned. Review existing archives and receipts before retrying.'
        }
        if (!$ownsMutex) { throw 'Another reset is running. Nothing changed.' }
    }

    $owners = @{}
    foreach ($lane in $lanes) {
        $configPath = Join-Path $root "Dashboard/WorkspaceConfigs/$($lane.Name).json"
        $config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
        if ($config.Name -ne $lane.Name -or !$config.AgentNames) {
            throw "Invalid workspace configuration: $configPath"
        }
        $lane.RunPath = Join-Path $root $lane.Run
        $lane.Evidence = Join-Path $logDir "$($lane.Name)_agentlogs.zip"
        $lane.Logs = @()
        if (!(Test-Path -LiteralPath $lane.RunPath -PathType Container)) {
            throw "Run directory missing: $($lane.RunPath)"
        }
        foreach ($agent in $config.AgentNames) {
            foreach ($suffix in @('chat', 'backchannel')) {
                $name = "${agent}_${suffix}.log"
                if ($owners.ContainsKey($name)) {
                    throw "Ambiguous log ownership: $name"
                }
                $owners[$name] = $lane.Name
            }
        }
    }

    $logs = @(Get-ChildItem -LiteralPath $logDir -File -Filter '*.log' | Where-Object { $_.Extension -eq '.log' })
    if ($logs.Count -eq 0) {
        Write-Host 'No live logs to archive. Nothing changed.'
        return
    }
    foreach ($log in $logs) {
        if (!$owners.ContainsKey($log.Name)) {
            if ($log.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Unassigned log is a link: $($log.FullName). Nothing cleared."
            }
            $unassigned.Logs += @{
                Name = $log.Name
                Path = $log.FullName
                Hash = (Get-FileHash -LiteralPath $log.FullName -Algorithm SHA256).Hash
            }
            continue
        }
        $lane = $lanes | Where-Object { $_.Name -eq $owners[$log.Name] }
        $lane.Logs += @{
            Name = $log.Name
            Path = $log.FullName
            Hash = (Get-FileHash -LiteralPath $log.FullName -Algorithm SHA256).Hash
        }
    }

    if ($unassigned.Logs.Count -gt 0) {
        if (!$env:LOCALAPPDATA -or ![IO.Path]::IsPathRooted($env:LOCALAPPDATA)) {
            throw 'LOCALAPPDATA is not available for the unassigned-log archive. Nothing cleared.'
        }
        $archiveRoot = [IO.Path]::GetFullPath((Join-Path $env:LOCALAPPDATA 'RaptorArchive'))
        $separator = [string][IO.Path]::DirectorySeparatorChar
        if (($archiveRoot + $separator).StartsWith([IO.Path]::GetFullPath($root).TrimEnd('\', '/') + $separator, [StringComparison]::OrdinalIgnoreCase)) {
            throw "The unassigned-log archive must be outside the repository: $archiveRoot. Nothing cleared."
        }
        Assert-PlainPath $logDir
        Assert-PlainPath $archiveRoot
        if (Test-Path -LiteralPath $archiveRoot -PathType Leaf) { throw "Not a folder: $archiveRoot. Nothing cleared." }
        $base = Join-Path $archiveRoot "UnassignedLogs_${stamp}_$([Guid]::NewGuid().ToString('N').Substring(0, 8))"
        $unassigned.Archive = "$base.zip"
        $unassigned.Stage = "$base.incomplete.zip"
        $unassigned.Receipt = "$base.status.txt"
        foreach ($destination in @($unassigned.Archive, $unassigned.Stage, $unassigned.Receipt)) {
            if (Test-Path -LiteralPath $destination) { throw "Archive already exists: $destination" }
        }
        Write-Host "`nUNASSIGNED: $($unassigned.Logs.Count) live logs outside both workspaces"
        $unassigned.Logs | ForEach-Object { Write-Host "  $($_.Name)" }
        Write-Host "  Separate archive on apply: $($unassigned.Archive)"
    }

    $active = @($lanes | Where-Object { $_.Logs.Count -gt 0 })
    foreach ($lane in $active) {
        $lane.LogArchive = Join-Path $lane.RunPath "$($lane.Name)_Logs_$stamp.zip"
        $lane.EvidenceArchive = Join-Path $lane.RunPath "$($lane.Name)_Evidence_$stamp.zip"
        $lane.LogStage = Join-Path $lane.RunPath "$($lane.Name)_Logs_$stamp.incomplete.zip"
        $lane.EvidenceStage = Join-Path $lane.RunPath "$($lane.Name)_Evidence_$stamp.incomplete.zip"
        $lane.Receipt = Join-Path $lane.RunPath "$($lane.Name)_Reset_$stamp.status.txt"
        $lane.ReceiptCreated = $false
        Write-Host "`n$($lane.Name): $($lane.Logs.Count) live logs"
        $lane.Logs | ForEach-Object { Write-Host "  $($_.Name)" }
        Write-Host "  Logs: $($lane.LogArchive)"
        Write-Host "  Evidence: $($lane.EvidenceArchive)"
        if (!(Test-Path -LiteralPath $lane.Evidence -PathType Leaf)) {
            throw "Working evidence ZIP missing: $($lane.Evidence). Nothing cleared."
        }
        Write-Host "  Receipt: $($lane.Receipt)"
        foreach ($destination in @($lane.LogArchive, $lane.EvidenceArchive, $lane.LogStage, $lane.EvidenceStage, $lane.Receipt)) {
            if (Test-Path -LiteralPath $destination) {
                throw "Archive already exists: $destination"
            }
        }
        Check-LogEntries $lane.Evidence $lane.Logs $owners $lane.Name
        $lane.EvidenceHash = (Get-FileHash -LiteralPath $lane.Evidence -Algorithm SHA256).Hash
        Write-Host '  Working evidence ZIP: verified current logs.'
    }

    # Reuse refresh's exact source selection, cycle and index validation without writes.
    # Apply already holds the shared mutex; the synchronous nested call is reentrant.
    $refreshPath = Join-Path $root 'RefreshRaptorEvidence.ps1'
    $refreshCommand = Get-Command -Name $refreshPath -CommandType ExternalScript
    if (!$refreshCommand.Parameters -or !$refreshCommand.Parameters.ContainsKey('VerifyOnly')) {
        throw 'Compatible refresh script with -VerifyOnly required. Nothing cleared.'
    }
    & $refreshPath -VerifyOnly
    foreach ($lane in $active) {
        if ((Get-FileHash -LiteralPath $lane.Evidence -Algorithm SHA256).Hash -ne $lane.EvidenceHash) {
            throw "Working evidence ZIP changed during preflight: $($lane.Evidence)"
        }
    }

    if (!$Apply) {
        Write-Host "`nPREVIEW PASS. No files written or deleted."
        Write-Host 'Close Raptor and all log writers, then run with -Apply -OfflineAcknowledged.'
        return
    }

    # Unassigned logs first: if their archive fails, no workspace receipt or archive exists yet.
    if ($unassigned.Logs.Count -gt 0) {
        New-Item -ItemType Directory -Path $archiveRoot -Force | Out-Null
        Assert-PlainPath $archiveRoot
        New-Item -ItemType File -Path $unassigned.Receipt | Out-Null
        $unassigned.ReceiptCreated = $true
        Write-Receipt $unassigned "START: unassigned live logs; offline acknowledged; reset $stamp"
        foreach ($log in $unassigned.Logs) { Write-Receipt $unassigned "SOURCE: $($log.Path) SHA256=$($log.Hash)" }
        $zip = [IO.Compression.ZipFile]::Open($unassigned.Stage, [IO.Compression.ZipArchiveMode]::Create)
        try {
            foreach ($log in $unassigned.Logs) {
                [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $zip, $log.Path, $log.Name, [IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        }
        finally { $zip.Dispose() }
        Check-UnassignedArchive $unassigned.Stage $unassigned.Logs
        $unassigned.ArchiveHash = (Get-FileHash -LiteralPath $unassigned.Stage -Algorithm SHA256).Hash
        [IO.File]::Move($unassigned.Stage, $unassigned.Archive)
        Check-UnassignedArchive $unassigned.Archive $unassigned.Logs
        Write-Receipt $unassigned "ARCHIVE_VERIFIED: $($unassigned.Archive) SHA256=$($unassigned.ArchiveHash)"
        Write-Host 'Verified the separate archive of unassigned logs.'
    }

    # All active workspaces must pass preflight before any archive is written.
    foreach ($lane in $active) {
        New-Item -ItemType File -Path $lane.Receipt | Out-Null
        $lane.ReceiptCreated = $true
        Write-Receipt $lane "START: $($lane.Name); offline acknowledged; reset $stamp"
        foreach ($log in $lane.Logs) {
            Write-Receipt $lane "SOURCE: $($log.Path) SHA256=$($log.Hash)"
        }
        Write-Receipt $lane "EVIDENCE: $($lane.Evidence) SHA256=$($lane.EvidenceHash)"
        Write-Receipt $lane "STAGING: $($lane.LogStage); $($lane.EvidenceStage)"
    }

    # Publish final names only after both staged files in every lane pass verification.
    foreach ($lane in $active) {
        Compress-Archive -LiteralPath @($lane.Logs | ForEach-Object { $_.Path }) -DestinationPath $lane.LogStage
        Check-LogEntries $lane.LogStage $lane.Logs $owners $lane.Name -Exact
        $lane.LogArchiveHash = (Get-FileHash -LiteralPath $lane.LogStage -Algorithm SHA256).Hash

        [IO.File]::Copy($lane.Evidence, $lane.EvidenceStage, $false)
        if ((Get-FileHash -LiteralPath $lane.EvidenceStage -Algorithm SHA256).Hash -ne $lane.EvidenceHash) {
            throw "Evidence archive verification failed: $($lane.EvidenceStage)"
        }
        Check-LogEntries $lane.EvidenceStage $lane.Logs $owners $lane.Name
        Write-Receipt $lane "STAGED_VERIFIED: $($lane.LogStage) SHA256=$($lane.LogArchiveHash)"
        Write-Receipt $lane "STAGED_VERIFIED: $($lane.EvidenceStage) SHA256=$($lane.EvidenceHash)"
    }

    foreach ($lane in $active) {
        [IO.File]::Move($lane.LogStage, $lane.LogArchive)
        [IO.File]::Move($lane.EvidenceStage, $lane.EvidenceArchive)
        Write-Receipt $lane "PUBLISHED: $($lane.LogArchive); $($lane.EvidenceArchive)"
    }

    # Revalidate the actual final archive bytes and the original working ZIPs.
    foreach ($lane in $active) {
        if ((Get-FileHash -LiteralPath $lane.LogArchive -Algorithm SHA256).Hash -ne $lane.LogArchiveHash -or
            (Get-FileHash -LiteralPath $lane.EvidenceArchive -Algorithm SHA256).Hash -ne $lane.EvidenceHash -or
            (Get-FileHash -LiteralPath $lane.Evidence -Algorithm SHA256).Hash -ne $lane.EvidenceHash) {
            throw "Final archive or working evidence changed: $($lane.Name)"
        }
        Write-Receipt $lane "FINAL_VERIFIED: $($lane.LogArchive) SHA256=$($lane.LogArchiveHash)"
        Write-Receipt $lane "FINAL_VERIFIED: $($lane.EvidenceArchive) SHA256=$($lane.EvidenceHash)"
        Write-Host "Verified both archives for $($lane.Name)."
    }

    # Check the entire live set again before deleting anything.
    if (Get-Process -Name Dashboard -ErrorAction SilentlyContinue) {
        throw 'Raptor is running. Archives preserved; live logs not cleared.'
    }
    $current = @(Get-ChildItem -LiteralPath $logDir -File -Filter '*.log' | Where-Object { $_.Extension -eq '.log' })
    if ($current.Count -ne $logs.Count) {
        throw 'Live log set changed during archive. Nothing cleared.'
    }
    foreach ($lane in $active) {
        foreach ($log in $lane.Logs) {
            if (!(Test-Path -LiteralPath $log.Path -PathType Leaf) -or
                (Get-FileHash -LiteralPath $log.Path -Algorithm SHA256).Hash -ne $log.Hash) {
                throw "Live log changed: $($log.Path). Nothing cleared."
            }
        }
    }
    if ($unassigned.Logs.Count -gt 0) {
        foreach ($log in $unassigned.Logs) {
            if (!(Test-Path -LiteralPath $log.Path -PathType Leaf) -or
                (Get-FileHash -LiteralPath $log.Path -Algorithm SHA256).Hash -ne $log.Hash) {
                throw "Live log changed: $($log.Path). Nothing cleared."
            }
        }
        if ((Get-FileHash -LiteralPath $unassigned.Archive -Algorithm SHA256).Hash -ne $unassigned.ArchiveHash) {
            throw "Unassigned-log archive changed: $($unassigned.Archive). Nothing cleared."
        }
    }

    foreach ($lane in $active) {
        Write-Receipt $lane 'ALL_LANES_VERIFIED: live-log set and hashes verified; cleanup authorized'
    }
    foreach ($lane in $active) {
        foreach ($log in $lane.Logs) {
            # Narrow the check/delete window. The offline contract still applies.
            if ((Get-FileHash -LiteralPath $log.Path -Algorithm SHA256).Hash -ne $log.Hash) {
                throw "Live log changed during cleanup: $($log.Path)"
            }
            Write-Receipt $lane "DELETE_BEGIN: $($log.Path)"
            Remove-Item -LiteralPath $log.Path -ErrorAction Stop
            Write-Receipt $lane "DELETED: $($log.Path)"
        }
        Write-Receipt $lane 'LANE_COMPLETED'
        Write-Host "Archived and cleared $($lane.Logs.Count) $($lane.Name) logs."
    }
    foreach ($lane in $active) {
        Write-Receipt $lane 'RESET_COMPLETED'
        $lane.Completed = $true
    }

    # Last, so that a failure here leaves completed workspace resets valid.
    if ($unassigned.Logs.Count -gt 0) {
        foreach ($log in $unassigned.Logs) {
            if ((Get-FileHash -LiteralPath $log.Path -Algorithm SHA256).Hash -ne $log.Hash) {
                throw "Live log changed during cleanup: $($log.Path)"
            }
            Write-Receipt $unassigned "DELETE_BEGIN: $($log.Path)"
            Remove-Item -LiteralPath $log.Path -ErrorAction Stop
            Write-Receipt $unassigned "DELETED: $($log.Path)"
        }
        Write-Receipt $unassigned 'UNASSIGNED_COMPLETED'
        $unassigned.Completed = $true
        Write-Host "Archived and cleared $($unassigned.Logs.Count) unassigned logs: $($unassigned.Archive)"
    }
    Write-Host 'Reset complete. Working ZIPs, existing run files and historical archives preserved.'
}
catch {
    $failure = $_
    foreach ($lane in (@($active) + @($unassigned))) {
        if ($lane.ReceiptCreated -and !$lane.Completed) {
            try {
                Write-Receipt $lane "FAILED: $($failure.Exception.Message)"
                foreach ($log in $lane.Logs) {
                    $present = Test-Path -LiteralPath $log.Path -PathType Leaf
                    Write-Receipt $lane "LIVE_PATH_PRESENT=$present : $($log.Path)"
                    if ($present) { Write-Host "Remaining: $($log.Path)" }
                }
            }
            catch {
                Write-Warning "Could not complete receipt: $($lane.Receipt). Inspect live files and archives manually."
            }
            Write-Host "Recovery receipt: $($lane.Receipt)"
        }
    }
    Write-Warning 'Reset stopped. Keep Raptor closed. Preserve archives and remaining logs; review the failure before retrying.'
    throw $failure
}
finally {
    if ($ownsMutex) { $mutex.ReleaseMutex() }
    if ($null -ne $mutex) { $mutex.Dispose() }
}
