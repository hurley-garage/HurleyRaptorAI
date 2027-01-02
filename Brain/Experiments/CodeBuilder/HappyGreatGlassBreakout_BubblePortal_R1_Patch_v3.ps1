$ErrorActionPreference = 'Stop'

$patchDirectory = [System.IO.Path]::GetFullPath($PSScriptRoot)
$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $patchDirectory '..\..\..'))
$v2Relative = 'Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1'
$v2Path = Join-Path $repoRoot $v2Relative
$expectedV2Hash = (Get-FileHash -LiteralPath $v2Path -Algorithm SHA256).Hash

if (-not (Test-Path -LiteralPath $v2Path -PathType Leaf)) {
    throw "The preserved v2 patch was not found: $v2Relative"
}

$v2 = [System.IO.File]::ReadAllText(
    $v2Path,
    [System.Text.UTF8Encoding]::new($false))

$assemblyOld = @'
$project = Replace-Exact $project `
    'HappyGreatGlassBreakout_Overlay_R4' `
    'HappyGreatGlassBreakout_BubblePortal_R1' `
    1 'project assembly name'

$project = Replace-Exact $project `
    'HappyGreatGlassBreakout_Overlay_R4.cs' `
    'HappyGreatGlassBreakout_BubblePortal_R1.cs' `
    1 'project compile include'
'@

$assemblyNew = @'
$project = Replace-Exact $project `
    '<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>' `
    '<AssemblyName>HappyGreatGlassBreakout_BubblePortal_R1</AssemblyName>' `
    1 'project assembly name'

$project = Replace-Exact $project `
    '<Compile Include="HappyGreatGlassBreakout_Overlay_R4.cs" />' `
    '<Compile Include="HappyGreatGlassBreakout_BubblePortal_R1.cs" />' `
    1 'project compile include'
'@

if ($v2.IndexOf($assemblyOld, [System.StringComparison]::Ordinal) -lt 0) {
    throw "The preserved v2 patch does not contain the expected project replacement block."
}

$v3 = $v2.Replace($assemblyOld, $assemblyNew)

$visualOld = @'
        var x = Math.Min(width - 34, width * .76 + 58);
'@

$visualNew = @'
        var x = Math.Max(31, width * .76 - 44);
'@

if ($v3.IndexOf($visualOld, [System.StringComparison]::Ordinal) -ne 1) {
    throw "The v2 portal position expression was not found exactly once."
}

$v3 = $v3.Replace($visualOld, $visualNew)

$captionOld = @'
        dc.DrawText(caption, new Point(x - caption.Width / 2, y + 34));
'@

$captionNew = @'
        dc.DrawText(caption, new Point(x - caption.Width / 2, y - 48));
'@

if ($v3.IndexOf($captionOld, [System.StringComparison]::Ordinal) -ne 1) {
    throw "The v2 portal caption expression was not found exactly once."
}

$v3 = $v3.Replace($captionOld, $captionNew)

$currentOld = @'
        dc.DrawLine(currentPen, new Point(x - 15, y + 43),
            new Point(x - 6, y + 54 + shimmer));
        dc.DrawLine(currentPen, new Point(x + 4, y + 43),
            new Point(x + 13, y + 54 - shimmer));
'@

$currentNew = @'
        dc.DrawLine(currentPen, new Point(x - 15, y + 50),
            new Point(x - 6, y + 61 + shimmer));
        dc.DrawLine(currentPen, new Point(x + 4, y + 50),
            new Point(x + 13, y + 61 - shimmer));
'@

if ($v3.IndexOf($currentOld, [System.StringComparison]::Ordinal) -ne 1) {
    throw "The v2 portal current-line block was not found exactly once."
}

$v3 = $v3.Replace($currentOld, $currentNew)

$patchDirectoryLiteral = "'" + $patchDirectory.Replace("'", "''") + "'"
$v3 = $v3.Replace('$PSScriptRoot', $patchDirectoryLiteral)

if ($v3.IndexOf('<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>',
        [System.StringComparison]::Ordinal) -ge 0) {
    throw "v3 still contains the unqualified assembly-name replacement."
}

if ($v3.IndexOf('var x = Math.Min(width - 34, width * .76 + 58);',
        [System.StringComparison]::Ordinal) -ge 0) {
    throw "v3 still contains the overlapping portal position."
}

& ([System.Management.Automation.ScriptBlock]::Create($v3))

Write-Host "Executed corrected v3 patch logic derived from preserved v2 hash $expectedV2Hash."
Write-Host "The original v1 and v2 patch files were not modified or executed directly."
