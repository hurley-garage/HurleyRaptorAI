#Requires -Version 5.1
# Creates Milestone 2 R2 in a new folder. The originals are only read.
#
# Correction applied:
#   FIX-01  CS1503 at HappyAquariumBridgeMilestone2.cs(468,38):
#           Pen requires a Brush, but a Color was supplied.
#
# The project file is copied unchanged, including its explicit Compile item.
#
# Not changed, for Spock7 to assess (seen in the source, not in the findings):
#   - After a swim, manualFishPosition is never cleared, so Happy appears to
#     stay at the landmark instead of resuming local swimming.
#   - "name sign" is accepted but has no position of its own. It uses the
#     same fallback position as "castle".
# The validation script noted in the receipt was not supplied, so it is not
# corrected here.
#
# This script had not been executed when it was delivered.

param(
    [string]$Source,
    [string]$Destination
)

$ErrorActionPreference = 'Stop'

# Defaults: originals beside this script, R2 in a subfolder.
if (-not $Source) { $Source = $PSScriptRoot }
$Source = (Resolve-Path -LiteralPath $Source).ProviderPath
if (-not $Destination) {
    $Destination = Join-Path $Source 'HappyAquariumBridgeMilestone2_R2'
}
$Destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)

$codeName = 'HappyAquariumBridgeMilestone2.cs'
$projectName = 'HappyAquariumBridgeMilestone2.csproj'
$sourceCode = Join-Path $Source $codeName
$sourceProject = Join-Path $Source $projectName

# Check everything before creating anything.
foreach ($file in @($sourceCode, $sourceProject)) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing file: $file" }
}
if (Test-Path -LiteralPath $Destination) { throw "Destination already exists: $Destination" }
if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { throw 'The dotnet command was not found.' }

$projectText = [IO.File]::ReadAllText($sourceProject)
if (-not $projectText.Contains('<EnableDefaultCompileItems>false</EnableDefaultCompileItems>') -or
    -not $projectText.Contains('<Compile Include="HappyAquariumBridgeMilestone2.cs" />')) {
    throw 'The project does not contain the expected explicit compile-file selection.'
}

# Latin-1 maps every byte to one character, so all other bytes are preserved.
$latin1 = [Text.Encoding]::GetEncoding(28591)
$code = $latin1.GetString([IO.File]::ReadAllBytes($sourceCode))
$find = 'new Pen(Color.FromRgb(185, 85, 20), 2)'
$replace = 'new Pen(new SolidColorBrush(Color.FromRgb(185, 85, 20)), 2)'
$count = [regex]::Matches($code, [regex]::Escape($find)).Count
if ($count -ne 1) { throw "FIX-01: expected 1 match, found $count. Nothing was created." }

$codeHash = (Get-FileHash -LiteralPath $sourceCode -Algorithm SHA256).Hash
$projectHash = (Get-FileHash -LiteralPath $sourceProject -Algorithm SHA256).Hash

# Create R2.
New-Item -ItemType Directory -Path $Destination | Out-Null
$newCode = Join-Path $Destination $codeName
$newProject = Join-Path $Destination $projectName
Copy-Item -LiteralPath $sourceProject -Destination $newProject
[IO.File]::WriteAllBytes($newCode, $latin1.GetBytes($code.Replace($find, $replace)))

# Confirm the originals and the copied project are unchanged.
if ((Get-FileHash -LiteralPath $sourceCode -Algorithm SHA256).Hash -ne $codeHash -or
    (Get-FileHash -LiteralPath $sourceProject -Algorithm SHA256).Hash -ne $projectHash) {
    throw 'An original file changed while the script was running.'
}
if ((Get-FileHash -LiteralPath $newProject -Algorithm SHA256).Hash -ne $projectHash) {
    throw 'The copied project file does not match the original.'
}

Write-Host 'FIX-01 applied. Building R2...'
$buildLog = Join-Path $Destination 'R2_build.log'
& dotnet build $newProject | Tee-Object -FilePath $buildLog
$buildExit = $LASTEXITCODE
$buildResult = if ($buildExit -eq 0) { 'BUILD SUCCEEDED' } else { 'BUILD FAILED' }

Write-Host ''
Write-Host '=== MILESTONE 2 R2 EXECUTION RESULT ==='
Write-Host "Result:            $buildResult (exit code $buildExit)"
Write-Host "R2 folder:         $Destination"
Write-Host "Build log:         $buildLog"
Write-Host "Original C# hash:  $codeHash"
Write-Host "R2 C# hash:        $((Get-FileHash -LiteralPath $newCode -Algorithm SHA256).Hash)"
Write-Host "Project hash:      $projectHash (unchanged)"
Write-Host 'Runtime behavior:  NOT TESTED'
Write-Host ''
Write-Host 'Paste this output into the chat to confirm execution.'
Write-Host 'The Spock7 handoff is on hold until then.'

if ($buildExit -ne 0) { exit 1 }
