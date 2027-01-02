# One-way collaboration mirror, C: to G: only. No Git, reset or refresh operations.
# Default: preview. -Apply copies new files and files that are newer on C:. No destination-only deletions.
# A different G: file that is newer, or has the same time, is kept and reported.
[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
# Apply needs Raptor and every other writer closed for the whole run. This check alone does not lock them out.
if ($Apply -and (Get-Process -Name Dashboard -ErrorAction SilentlyContinue)) {
    throw 'Close Raptor and all other writers before applying the sync. Nothing copied.'
}
$source = 'C:\hurley-garage\HurleyRaptorAI-net10'
$mirror = 'G:\My Drive\RaptorCollaboration'
$downloads = Join-Path $mirror 'Downloads'
if (!(Test-Path -LiteralPath $source -PathType Container) -or
    !(Test-Path -LiteralPath $mirror -PathType Container) -or
    !(Test-Path -LiteralPath $downloads -PathType Container)) {
    throw 'Expected source, mirror or Downloads directory is missing. No copy attempted.'
}
if (!(Test-Path -LiteralPath (Join-Path $source '.git')) -or
    !(Test-Path -LiteralPath (Join-Path $source 'Dashboard') -PathType Container) -or
    !(Test-Path -LiteralPath (Join-Path $mirror 'Dashboard') -PathType Container)) {
    throw 'Repository or seeded mirror identity check failed. No copy attempted.'
}

$receipt = Join-Path $downloads ("RaptorCollaborationSync_v1_{0}_{1}.md" -f $(if ($Apply) {'Apply'} else {'Preview'}), (Get-Date -Format 'yyyyMMdd_HHmmss_fff'))
$report = New-Object 'System.Collections.Generic.List[string]'
$report.Add("# Raptor collaboration mirror sync v1")
$report.Add("Source: $source")
$report.Add("Destination: $mirror")
$report.Add("Apply: $Apply")
$counts = @{ New = 0; Changed = 0; Identical = 0; Copied = 0; KeptNewerG = 0; Conflicts = 0; Directories = 0; Excluded = 0 }
# These exclusions do not certify all remaining content free of secrets.
$excludeDirectory = @('.git','.vs','bin','obj','RuntimeState','node_modules')
$excludeRootDirectory = @('Downloads')
$excludeFile = @('appsettings.json','secrets.json','credentials.json','token.json','.env')
$excludePattern = @('.env.*','*.pfx','*.p12','*.pem','*.key','*.user','*.suo','id_rsa','id_ed25519')
function Add-Exclusion([string]$Relative, [string]$Reason) {
    $counts.Excluded++
    $report.Add("SKIP [$Reason]: $Relative")
}
function Test-ExcludedFile([string]$Name) {
    if ($Name -in $excludeFile) { return $true }
    foreach ($pattern in $excludePattern) {
        if ($Name -like $pattern) { return $true }
    }
    return $false
}
function Sync-Directory([string]$Current, [string]$Relative = '') {
    foreach ($item in Get-ChildItem -LiteralPath $Current -Force) {
        $path = if ($Relative) { Join-Path $Relative $item.Name } else { $item.Name }
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            Add-Exclusion $path 'source link/reparse point'
            continue
        }
        $target = Join-Path $mirror $path
        if ($item.PSIsContainer) {
            if (($item.Name -in $excludeDirectory) -or (!$Relative -and ($item.Name -in $excludeRootDirectory))) {
                Add-Exclusion $path 'excluded directory'
                continue
            }
            if (Test-Path -LiteralPath $target) {
                if (!(Test-Path -LiteralPath $target -PathType Container)) { throw "Destination type conflict: $path" }
            } else {
                $counts.Directories++
                $report.Add("NEW DIRECTORY: $path")
                if ($Apply) { New-Item -ItemType Directory -Path $target | Out-Null }
            }
            Sync-Directory $item.FullName $path
            continue
        }
        if (Test-ExcludedFile $item.Name) {
            Add-Exclusion $path 'credential/local settings filename'
            continue
        }
        $before = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
        $beforeTime = (Get-Item -LiteralPath $item.FullName -Force).LastWriteTimeUtc
        $old = $null
        if (Test-Path -LiteralPath $target) {
            if (!(Test-Path -LiteralPath $target -PathType Leaf)) { throw "Destination type conflict: $path" }
            $old = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
            if ($old -eq $before) { $counts.Identical++; continue }
            $oldTime = (Get-Item -LiteralPath $target -Force).LastWriteTimeUtc
            if ($oldTime -gt $beforeTime) {
                $counts.KeptNewerG++
                $report.Add("KEPT [G: is newer]: $path (G: $($oldTime.ToString('o')), C: $($beforeTime.ToString('o')))")
                continue
            }
            if ($oldTime -eq $beforeTime) {
                $counts.Conflicts++
                $report.Add("CONFLICT [same time, different content; G: kept]: $path ($($oldTime.ToString('o')))")
                continue
            }
            $counts.Changed++
            $report.Add("CHANGED: $path")
        } else {
            $counts.New++
            $report.Add("NEW: $path")
        }
        if ($Apply) {
            # Recheck just before copying. This narrows the gap; the replacement is not atomic.
            if ((Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash -ne $before) {
                throw "Source changed before copy: $path. Stop and rerun after writers settle."
            }
            if ($null -eq $old) { $unchanged = !(Test-Path -LiteralPath $target) }
            else {
                $unchanged = (Test-Path -LiteralPath $target -PathType Leaf) -and
                    (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -eq $old -and
                    (Get-Item -LiteralPath $target -Force).LastWriteTimeUtc -eq $oldTime
            }
            if (!$unchanged) {
                $counts.Conflicts++
                $report.Add("CONFLICT [G: changed during sync; not overwritten]: $path")
                continue
            }
            Copy-Item -LiteralPath $item.FullName -Destination $target -Force
            $copied = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
            $after = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
            if ($before -ne $after -or $copied -ne $after) {
                throw "Source changed or copy verification failed: $path. Stop and rerun after writers settle."
            }
            $counts.Copied++
        }
    }
}

$status = 'FAILED'
try {
    Sync-Directory $source
    $status = if ($Apply) { 'SYNC_PASS' } else { 'PREVIEW_PASS' }
}
catch {
    $report.Add("ERROR: $($_.Exception.Message)")
    throw
}
finally {
    $report.Add('')
    $report.Add("Result: $status")
    foreach ($key in 'New','Changed','Identical','Copied','KeptNewerG','Conflicts','Directories','Excluded') {
        $line = "$($key): $($counts[$key])"
        $report.Add($line)
        Write-Host $line
    }
    if ($counts.KeptNewerG + $counts.Conflicts) { Write-Warning 'Some G: files were kept and differ from C:. See KEPT and CONFLICT in the receipt.' }
    $report.Add('Destination-only files retained; no deletion performed.')
    $report.Add('No secret-content screening or whole-tree atomic snapshot performed.')
    $report | Set-Content -LiteralPath $receipt -Encoding UTF8
    Write-Host $status
    Write-Host "Receipt: $receipt"
}
