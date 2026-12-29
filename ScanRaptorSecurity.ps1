<#
.SYNOPSIS
    Read-only Raptor repository credential and privacy screening.
.DESCRIPTION
    Working: all tracked and non-ignored untracked files on disk.
    Staged: changed files in the Git index (not their working copies).
    History: unique blobs reachable from local refs, including cached origin/main.
    Reports candidates without displaying matching text or credential values.
    Reads UTF-8, UTF-16/32 with BOM, and recognizes likely BOM-less UTF-16.
    Binary and oversized files are reported as skipped, never called clean.
    No Git writes, network operations, decryption, or file modifications.
.EXAMPLE
    .\ScanRaptorSecurity.ps1 -Mode Staged
#>
[CmdletBinding()]
param(
    [ValidateSet('Working','Staged','History')]
    [string]$Mode = 'Working',
    [ValidateRange(1,1024)]
    [int]$MaxFileMB = 32
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$root = git rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0 -or !$root) { throw 'Not in a Git repository.' }
$gitExe = (Get-Command git -CommandType Application | Select-Object -First 1).Source
$maxBytes = [long]$MaxFileMB * 1MB

$rules = @(
    @{ Category='SECURITY - Provider token'; Pattern='(?i)\b(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9_-]{20,}|AIza[A-Za-z0-9_-]{35}|xox[baprs]-[A-Za-z0-9-]{15,})'; Why='Resembles a provider token.'; Resolution='Verify privately; rotate real exposed credentials.' }
    @{ Category='SECURITY - AWS credential identifier'; Pattern='\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'; Why='Resembles an AWS access key identifier.'; Resolution='Verify and remove unnecessary credential information.' }
    @{ Category='SECURITY - Private key'; Pattern='-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY(?: BLOCK)?-----'; Why='May indicate private key material.'; Resolution='Never publish actual private keys; replace exposed keys.' }
    @{ Category='SECURITY - Credential assignment'; Pattern='(?i)\b(?<field>api[-_]?key|password|passwd|client[-_]?secret|access[-_]?token|refresh[-_]?token|secret[-_]?key)\s*[\x22\x27]?\s*[:=]\s*[\x22\x27](?<value>[^\x22\x27\r\n]{8,})[\x22\x27]'; Why='Credential-related field has a nonempty literal.'; Resolution='Distinguish real credentials from test values; remove real credentials.' }
    @{ Category='SECURITY - Authentication header'; Pattern='(?i)\b(?:Bearer|Basic)\s+[A-Za-z0-9+/_.=-]{20,}'; Why='May contain authentication credentials.'; Resolution='Verify and remove real authentication values.' }
    @{ Category='SECURITY - Connection string'; Pattern='(?i)\b(?:Password|Pwd|AccountKey|SharedAccessSignature)\s*=\s*[^;\s\x22\x27]{4,}'; Why='May contain database or storage credentials; code assignments can match too.'; Resolution='Inspect privately; replace real credentials with placeholders.' }
    @{ Category='SECURITY - URL credentials'; Pattern='(?i)\b[a-z][a-z0-9+.-]*://[^/\s:@]+:[^/\s@]+@'; Why='May contain inline URL credentials.'; Resolution='Remove actual embedded credentials.' }
    @{ Category='PRIVACY - Local user path'; Pattern='(?i)[A-Z]:[\\/]+Users[\\/]+'; Why='May reveal a Windows username or directory structure.'; Resolution='Optional redaction; not an authentication secret.' }
    @{ Category='PRIVACY - Email address'; Pattern='\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b'; Why='May disclose contact information.'; Resolution='Keep intentional public contacts; review private addresses.' }
)
foreach ($rule in $rules) { $rule.Regex = [regex]::new($rule.Pattern) }

function Test-DpapiFormat([string]$value) {
    try {
        $b = [Convert]::FromBase64String($value)
        return ($b.Length -ge 20 -and
            [BitConverter]::ToString($b,0,20) -eq '01-00-00-00-D0-8C-9D-DF-01-15-D1-11-8C-7A-00-C0-4F-C2-97-EB')
    }
    catch { return $false }
}

function Read-GitBlob([string]$oid) {
    if ($oid -notmatch '^(?:[0-9a-f]{40}|[0-9a-f]{64})$') { throw 'Invalid Git object identifier.' }
    $start = New-Object System.Diagnostics.ProcessStartInfo
    $start.FileName = $gitExe
    $start.Arguments = 'cat-file blob ' + $oid
    $start.WorkingDirectory = $root
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $p = New-Object System.Diagnostics.Process
    $p.StartInfo = $start
    $stream = New-Object System.IO.MemoryStream
    try {
        if (!$p.Start()) { throw 'Cannot read Git object.' }
        $err = $p.StandardError.ReadToEndAsync()
        $p.StandardOutput.BaseStream.CopyTo($stream)
        $p.WaitForExit()
        [void]$err.GetAwaiter().GetResult()
        if ($p.ExitCode -ne 0) { throw "Cannot read Git blob $oid." }
        return ,($stream.ToArray())
    }
    finally {
        $stream.Dispose()
        $p.Dispose()
    }
}

function Convert-ScanText([byte[]]$b) {
    $n = $b.Length
    if ($n -eq 0) { return '' }
    # Test UTF-32 first because its little-endian BOM starts with the UTF-16 BOM.
    if ($n -ge 4 -and $b[0] -eq 255 -and $b[1] -eq 254 -and $b[2] -eq 0 -and $b[3] -eq 0) {
        return [Text.Encoding]::UTF32.GetString($b,4,$n-4)
    }
    if ($n -ge 4 -and $b[0] -eq 0 -and $b[1] -eq 0 -and $b[2] -eq 254 -and $b[3] -eq 255) {
        $enc = [Text.UTF32Encoding]::new($true,$true)
        return $enc.GetString($b,4,$n-4)
    }
    if ($n -ge 2 -and $b[0] -eq 255 -and $b[1] -eq 254) {
        return [Text.Encoding]::Unicode.GetString($b,2,$n-2)
    }
    if ($n -ge 2 -and $b[0] -eq 254 -and $b[1] -eq 255) {
        return [Text.Encoding]::BigEndianUnicode.GetString($b,2,$n-2)
    }
    if ($n -ge 3 -and $b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191) {
        return [Text.Encoding]::UTF8.GetString($b,3,$n-3)
    }
    if ([Array]::IndexOf($b,[byte]0) -ge 0) {
        # Heuristic for predominantly ASCII UTF-16 text without a BOM.
        $pairs = [int][Math]::Min([Math]::Floor($n/2),2048)
        $evenZero = 0
        $oddZero = 0
        for ($i=0; $i -lt $pairs; $i++) {
            if ($b[2*$i] -eq 0) { $evenZero++ }
            if ($b[2*$i+1] -eq 0) { $oddZero++ }
        }
        if ($pairs -ge 4 -and $n % 2 -eq 0) {
            if ($oddZero -ge $pairs*0.7 -and $evenZero -le $pairs*0.05) {
                return [Text.Encoding]::Unicode.GetString($b)
            }
            if ($evenZero -ge $pairs*0.7 -and $oddZero -le $pairs*0.05) {
                return [Text.Encoding]::BigEndianUnicode.GetString($b)
            }
        }
        return $null
    }
    # UTF-8, with replacement for undecodable bytes; ASCII rules still operate.
    return [Text.Encoding]::UTF8.GetString($b)
}

$state = @{ Scanned=0; Protected=0; Binary=0; Large=0; Missing=0 }
$findings = [System.Collections.Generic.List[object]]::new()
$skipped = [System.Collections.Generic.List[object]]::new()

function Add-Skip($location,$scope,$reason,$objectId) {
    $state[$reason]++
    $skipped.Add([pscustomobject]@{Scope=$scope;File=$location;Reason=$reason;Blob=$objectId})
}

function Scan-Bytes([byte[]]$bytes,[string]$location,[string]$scope,[string]$oid) {
    if ($bytes.LongLength -gt $maxBytes) { Add-Skip $location $scope 'Large' $oid; return }
    $content = Convert-ScanText $bytes
    if ($null -eq $content) { Add-Skip $location $scope 'Binary' $oid; return }
    $state.Scanned++
    $lines = [regex]::Split($content,'\r\n|\n|\r')
    foreach ($rule in $rules) {
        $lineNumbers = [System.Collections.Generic.List[int]]::new()
        for ($i=0; $i -lt $lines.Length; $i++) {
            $matchesOnLine = $rule.Regex.Matches($lines[$i])
            if ($matchesOnLine.Count -eq 0) { continue }
            $candidate = $false
            foreach ($m in $matchesOnLine) {
                if ($rule.Category -eq 'SECURITY - Credential assignment' -and
                    $m.Groups['field'].Value -match '^(?i:api[-_]?key)$' -and
                    (Test-DpapiFormat $m.Groups['value'].Value)) {
                    $state.Protected++
                }
                else { $candidate = $true }
            }
            if ($candidate) { $lineNumbers.Add($i+1) }
        }
        if ($lineNumbers.Count -gt 0) {
            $findings.Add([pscustomobject]@{
                Scope=$scope; File=$location; Blob=$oid
                Category=$rule.Category; Lines=($lineNumbers -join ', ')
                Why=$rule.Why; Resolution=$rule.Resolution
            })
        }
    }
}

Write-Host "Raptor security screening: $Mode" -ForegroundColor Cyan

if ($Mode -eq 'Working') {
    $files = @(git -C $root -c core.quotePath=false ls-files --cached --others --exclude-standard | Sort-Object -Unique)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot list working files.' }
    foreach ($file in $files) {
        $path = Join-Path $root $file
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { Add-Skip $file 'Working' 'Missing' ''; continue }
        $item = Get-Item -LiteralPath $path
        # Do not follow symlinks or reparse points to files outside the repository.
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { Add-Skip $file 'Working' 'Missing' ''; continue }
        if ($item.Length -gt $maxBytes) { Add-Skip $file 'Working' 'Large' ''; continue }
        Scan-Bytes ([IO.File]::ReadAllBytes($path)) $file 'Working' ''
    }
}
elseif ($Mode -eq 'Staged') {
    $files = @(git -C $root -c core.quotePath=false diff --cached --name-only --diff-filter=ACMR)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot list staged changes.' }
    foreach ($file in $files) {
        $entry = @(git -C $root -c core.quotePath=false ls-files --stage -- $file)
        if ($LASTEXITCODE -ne 0 -or $entry.Count -ne 1) { throw "Cannot identify staged blob: $file" }
        $m = [regex]::Match($entry[0],'^([0-9]+) ([0-9a-f]+) 0\t')
        if (!$m.Success) { throw "Unexpected staged entry: $file" }
        $oid = $m.Groups[2].Value
        if ($m.Groups[1].Value -notin @('100644','100755')) { Add-Skip $file 'Staged' 'Binary' $oid; continue }
        $size = git -C $root cat-file -s $oid
        if ($LASTEXITCODE -ne 0) { throw "Cannot determine staged blob size: $file" }
        if ([long]$size -gt $maxBytes) { Add-Skip $file 'Staged' 'Large' $oid; continue }
        Scan-Bytes (Read-GitBlob $oid) $file 'Staged' $oid
    }
}
else {
    $objects = @(git -C $root -c core.quotePath=false rev-list --objects --all)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot enumerate history.' }
    $public = @(git -C $root -c core.quotePath=false rev-list --objects refs/remotes/origin/main)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot identify cached origin/main. No public scope verified.' }
    $publicIds = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($row in $public) { [void]$publicIds.Add(($row -split ' ',2)[0]) }
    $paths = @{}
    foreach ($row in $objects) {
        $parts = $row -split ' ',2
        $paths[$parts[0]] = if ($parts.Count -gt 1) { $parts[1] } else { '(no path recorded)' }
    }
    $ids = @($paths.Keys)
    $metadata = @($ids | git -C $root cat-file --batch-check)
    if ($LASTEXITCODE -ne 0 -or $metadata.Count -ne $ids.Count) { throw 'Cannot enumerate Git object metadata.' }
    $blobs = @($metadata | Where-Object { $_ -match '^[0-9a-f]+ blob [0-9]+$' })
    $done = 0
    foreach ($row in $blobs) {
        $parts = $row -split ' '
        $oid = $parts[0]
        $size = [long]$parts[2]
        $scope = if ($publicIds.Contains($oid)) { 'Recorded published main' } else { 'Other local history' }
        if ($size -gt $maxBytes) { Add-Skip $paths[$oid] $scope 'Large' $oid }
        else { Scan-Bytes (Read-GitBlob $oid) $paths[$oid] $scope $oid }
        $done++
        if ($done % 100 -eq 0) { Write-Host "Examined $done of $($blobs.Count) historical blobs." }
    }
}

$security = @($findings | Where-Object { $_.Category -like 'SECURITY*' })
$privacy = @($findings | Where-Object { $_.Category -like 'PRIVACY*' })

Write-Host "`n=== SECURITY CANDIDATES ===" -ForegroundColor Cyan
if ($security.Count) { $security | Format-List } else { Write-Host 'None detected in scanned text.' }
Write-Host "`n=== PRIVACY CANDIDATES ===" -ForegroundColor Cyan
if ($privacy.Count) { $privacy | Format-List } else { Write-Host 'None detected in scanned text.' }
Write-Host "`n=== SKIPPED CONTENT ===" -ForegroundColor Cyan
if ($skipped.Count) { $skipped | Format-Table -Wrap } else { Write-Host 'None.' }

Write-Host "`n=== SUMMARY ===" -ForegroundColor Cyan
[pscustomobject]@{
    Mode=$Mode; TextItemsScanned=$state.Scanned
    PossibleSecurityGroups=$security.Count; PrivacyGroups=$privacy.Count
    DpapiHeaderMatches=$state.Protected
    BinarySkipped=$state.Binary; LargeSkipped=$state.Large; MissingOrLinkSkipped=$state.Missing
    MaxFileMB=$MaxFileMB; RepositoryWrites=0; NetworkCalls=0
} | Format-List
Write-Host 'Pattern-based screening only. DPAPI header matches are not cryptographic verification.'
Write-Host 'History uses unique blobs reachable from local refs; recorded published scope uses cached origin/main.'
Write-Host 'History paths are representative, not all historical names. Ignored untracked files and unreachable objects are outside scope.'
