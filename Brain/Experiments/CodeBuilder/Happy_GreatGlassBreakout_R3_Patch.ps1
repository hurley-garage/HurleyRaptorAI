$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$templateRelative = 'Brain/Experiments/CodeBuilder/Happy_GreatGlassBreakout_R2_Patch.ps1'
$templatePath = Join-Path $root $templateRelative
$revisionDirectoryRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_R3'
$revisionDirectory = Join-Path $root $revisionDirectoryRelative

if (-not (Test-Path -LiteralPath $templatePath -PathType Leaf)) {
    throw "R2 patch template was not found: $templateRelative"
}

if (Test-Path -LiteralPath $revisionDirectory) {
    throw "Refusing to overwrite existing revision directory: $revisionDirectoryRelative"
}

function Replace-Exact {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$Expected,
        [Parameter(Mandatory = $true)][string]$Replacement,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $Expected = $Expected -replace "`r`n?", "`n"
    $Replacement = $Replacement -replace "`r`n?", "`n"

    $count = ([regex]::Matches($Text, [regex]::Escape($Expected))).Count
    if ($count -ne 1) {
        throw "$Name expected exactly one match but found $count."
    }

    return $Text.Replace($Expected, $Replacement)
}

function Replace-AllRequired {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$Expected,
        [Parameter(Mandatory = $true)][string]$Replacement,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $count = ([regex]::Matches($Text, [regex]::Escape($Expected))).Count
    if ($count -lt 1) {
        throw "$Name expected at least one match but found none."
    }

    return $Text.Replace($Expected, $Replacement)
}

$corrected = (Get-Content -LiteralPath $templatePath -Raw) -replace "`r`n?", "`n"

$corrected = Replace-Exact $corrected @'
function Replace-Exact {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$Expected,
        [Parameter(Mandatory = $true)][string]$Replacement,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $count = ([regex]::Matches($Text, [regex]::Escape($Expected))).Count
'@ @'
function Replace-Exact {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$Expected,
        [Parameter(Mandatory = $true)][string]$Replacement,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $Expected = $Expected -replace "`r`n?", "`n"
    $Replacement = $Replacement -replace "`r`n?", "`n"

    $count = ([regex]::Matches($Text, [regex]::Escape($Expected))).Count
'@ 'Replace-Exact newline normalization'

$oldFishPositionPatch = @'
$source = Replace-Exact $source @'
        if (manualFishPosition is not null)
            return outsideAquarium
                ? ClampToBounds(manualFishPosition.Value, width, height)
                : manualFishPosition.Value;

        return new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));
'@ @'
        if (manualFishPosition is not null)
            return outsideAquarium
                ? ClampToBounds(manualFishPosition.Value, width, height)
                : manualFishPosition.Value;

        return new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));
'@ 'conditional position boundary'
'@

$newFishPositionPatch = @'
$source = Replace-Exact $source @'
        if (manualFishPosition is not null)
            return outsideAquarium
                ? ClampToBounds(manualFishPosition.Value, width, height)
                : manualFishPosition.Value;

        var point = new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));

        return outsideAquarium
            ? ClampToBounds(point, width, height)
            : point;
'@ @'
        if (manualFishPosition is not null)
            return outsideAquarium
                ? ClampToBounds(manualFishPosition.Value, width, height)
                : manualFishPosition.Value;

        var point = new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));

        return outsideAquarium
            ? ClampToBounds(point, width, height)
            : point;
'@ 'conditional position boundary'
'@

$corrected = Replace-Exact $corrected $oldFishPositionPatch $newFishPositionPatch 'open-desktop sinusoidal boundary'

$noOpBlock = @'
$source = Replace-Exact $source @'
    private void SetManualFishPosition(Point point)
    {
        manualFishPosition = point;
    }
'@ @'
    private void SetManualFishPosition(Point point)
    {
        manualFishPosition = point;
    }
'@ 'manual position preservation'

'@

$noOpCount = ([regex]::Matches($corrected, [regex]::Escape($noOpBlock))).Count
if ($noOpCount -ne 1) {
    throw "manual position preservation no-op block expected exactly once but found $noOpCount."
}

$corrected = $corrected.Replace($noOpBlock, '')

$corrected = Replace-AllRequired `
    $corrected `
    'HappyGreatGlassBreakout_R2' `
    'HappyGreatGlassBreakout_R3' `
    'R2 revision identifier'

$corrected = Replace-AllRequired `
    $corrected `
    'Happy_GreatGlassBreakout_R2.cs' `
    'Happy_GreatGlassBreakout_R3.cs' `
    'R2 source filename'

$corrected = Replace-AllRequired `
    $corrected `
    'Happy_GreatGlassBreakout_R2.csproj' `
    'Happy_GreatGlassBreakout_R3.csproj' `
    'R2 project filename'

if ($corrected -match 'HappyGreatGlassBreakout_R2') {
    throw 'R3 verification failed: R2 revision identifier remains.'
}

if ($corrected -notmatch '\$Expected = \$Expected -replace') {
    throw 'R3 verification failed: Replace-Exact expected-text normalization is missing.'
}

if ($corrected -notmatch 'var point = new Point\(') {
    throw 'R3 verification failed: sinusoidal point variable is missing.'
}

if ($corrected -notmatch 'return outsideAquarium\s*\?\s*ClampToBounds\(point, width, height\)') {
    throw 'R3 verification failed: open-desktop sinusoidal clamping is missing.'
}

if ($corrected -match 'manual position preservation') {
    throw 'R3 verification failed: no-op manual position replacement remains.'
}

if (([regex]::Matches($corrected, [regex]::Escape('Replace-Exact $source'))).Count -lt 10) {
    throw 'R3 verification failed: expected bounded source replacements are missing.'
}

$scriptBlock = [scriptblock]::Create($corrected)
& $scriptBlock

if (-not (Test-Path -LiteralPath $revisionDirectory -PathType Container)) {
    throw "R3 patch did not create the expected revision directory: $revisionDirectoryRelative"
}

$createdSource = Join-Path $revisionDirectory 'HappyGreatGlassBreakout_R3.cs'
$createdProject = Join-Path $revisionDirectory 'HappyGreatGlassBreakout_R3.csproj'

if (-not (Test-Path -LiteralPath $createdSource -PathType Leaf)) {
    throw 'R3 patch did not create the task-specific source file.'
}

if (-not (Test-Path -LiteralPath $createdProject -PathType Leaf)) {
    throw 'R3 patch did not create the task-specific project file.'
}

Write-Host "Created revision source: $revisionDirectoryRelative/HappyGreatGlassBreakout_R3.cs"
Write-Host "Created revision project: $revisionDirectoryRelative/HappyGreatGlassBreakout_R3.csproj"
Write-Host "Original baseline, R1, and R2 evidence preserved."
