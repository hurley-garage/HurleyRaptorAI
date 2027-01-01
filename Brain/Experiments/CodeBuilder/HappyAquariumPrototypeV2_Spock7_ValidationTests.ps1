param(
    [string]$SourcePath = "",
    [string]$ProjectPath = ""
)

$ErrorActionPreference = "Stop"

$scriptDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$repositoryRoot = (Resolve-Path (Join-Path $scriptDirectory "..\..\..")).Path

if ([string]::IsNullOrWhiteSpace($SourcePath)) {
    $SourcePath = Join-Path $repositoryRoot "Brain\Experiments\CodeBuilder\HappyAquariumPrototypeV2.cs"
}

if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
    $ProjectPath = Join-Path $repositoryRoot "Brain\Experiments\CodeBuilder\HappyAquariumPrototypeV2.csproj"
}

$SourcePath = (Resolve-Path $SourcePath).Path
$ProjectPath = (Resolve-Path $ProjectPath).Path

if (-not (Test-Path -LiteralPath $SourcePath -PathType Leaf)) {
    throw "Implementation source was not found: $SourcePath"
}

if (-not (Test-Path -LiteralPath $ProjectPath -PathType Leaf)) {
    throw "V2 project was not found: $ProjectPath"
}

$sourceText = Get-Content -LiteralPath $SourcePath -Raw
$projectText = Get-Content -LiteralPath $ProjectPath -Raw

$results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param(
        [string]$Name,
        [ValidateSet("PASS", "FAIL")]
        [string]$Status,
        [string]$Evidence
    )

    $results.Add([pscustomobject]@{
        Status = $Status
        Name = $Name
        Evidence = $Evidence
    })
}

function Assert-Contains {
    param(
        [string]$Name,
        [string]$Text,
        [string]$Expected,
        [string]$Evidence
    )

    if ($Text.Contains($Expected, [System.StringComparison]::Ordinal)) {
        Add-Result -Name $Name -Status PASS -Evidence $Evidence
    }
    else {
        Add-Result -Name $Name -Status FAIL -Evidence "$Evidence Missing: $Expected"
    }
}

Assert-Contains `
    -Name "V2 project targets .NET 10 Windows" `
    -Text $projectText `
    -Expected "net10.0-windows" `
    -Evidence "The actual saved project contains the net10.0-windows target."

Assert-Contains `
    -Name "V2 project enables WPF" `
    -Text $projectText `
    -Expected "<UseWPF>true</UseWPF>" `
    -Evidence "The actual saved project enables WPF."

Assert-Contains `
    -Name "V2 project compiles the supplied source" `
    -Text $projectText `
    -Expected "HappyAquariumPrototypeV2.cs" `
    -Evidence "The actual saved project explicitly includes HappyAquariumPrototypeV2.cs."

Assert-Contains `
    -Name "Runnable Windows application entry point" `
    -Text $sourceText `
    -Expected "app.Run(new MainWindow());" `
    -Evidence "The actual source starts the WPF application with MainWindow."

Assert-Contains `
    -Name "Recognizable goldfish rendering" `
    -Text $sourceText `
    -Expected "private void DrawFish" `
    -Evidence "The actual source contains the fish renderer."

Assert-Contains `
    -Name "Aquarium home rendering" `
    -Text $sourceText `
    -Expected "DrawWater(dc, width, height);" `
    -Evidence "The actual source renders the aquarium water."

Assert-Contains `
    -Name "Greeting interaction" `
    -Text $sourceText `
    -Expected "aquarium.Greet();" `
    -Evidence "The actual source invokes Greet from user interaction handlers."

Assert-Contains `
    -Name "Greeting acknowledgement text" `
    -Text $sourceText `
    -Expected "Hello, Charlie!" `
    -Evidence "The actual source contains Charlie greeting feedback."

Assert-Contains `
    -Name "Reduced-motion control" `
    -Text $sourceText `
    -Expected "ReducedMotion" `
    -Evidence "The actual source exposes and uses reduced-motion state."

Assert-Contains `
    -Name "Boundary minimum width" `
    -Text $sourceText `
    -Expected "MinWidth = 650" `
    -Evidence "The actual source declares the approved lower width boundary."

Assert-Contains `
    -Name "Boundary minimum height" `
    -Text $sourceText `
    -Expected "MinHeight = 480" `
    -Evidence "The actual source declares the approved lower height boundary."

$hasTextInput = $sourceText -match "TextBox|PasswordBox|RichTextBox|TextChanged|Parse\(|TryParse\("
if (-not $hasTextInput) {
    Add-Result `
        -Name "Invalid-input surface is absent" `
        -Status PASS `
        -Evidence "The actual source contains no text-entry control or numeric parsing surface requiring invalid text-input handling."
}
else {
    Add-Result `
        -Name "Invalid-input surface is absent" `
        -Status FAIL `
        -Evidence "The actual source appears to contain a text-entry or parsing surface; invalid-input behavior requires additional validation."
}

$temporaryRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("HappyAquariumPrototypeV2-Spock7-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temporaryRoot -Force | Out-Null

try {
    $isolatedProjectPath = Join-Path $temporaryRoot "HappyAquariumPrototypeV2.Isolated.csproj"
    $escapedSourcePath = [System.Security.SecurityElement]::Escape($SourcePath)

    $isolatedProject = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>WinExe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <EnableWindowsTargeting>true</EnableWindowsTargeting>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$escapedSourcePath" Link="HappyAquariumPrototypeV2.cs" />
  </ItemGroup>
</Project>
"@

    Set-Content -LiteralPath $isolatedProjectPath -Value $isolatedProject -Encoding UTF8

    $buildOutput = & dotnet build $isolatedProjectPath --configuration Release --nologo 2>&1
    $buildExitCode = $LASTEXITCODE

    if ($buildExitCode -eq 0) {
        Add-Result `
            -Name "Isolated .NET 10 compilation of actual saved source" `
            -Status PASS `
            -Evidence "dotnet build completed successfully for the isolated project compiling $SourcePath."
    }
    else {
        Add-Result `
            -Name "Isolated .NET 10 compilation of actual saved source" `
            -Status FAIL `
            -Evidence "dotnet build returned exit code $buildExitCode. Build output follows:`n$($buildOutput -join [Environment]::NewLine)"
    }
}
finally {
    if (Test-Path -LiteralPath $temporaryRoot) {
        Remove-Item -LiteralPath $temporaryRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "Spock7 validation results"
Write-Host "========================="
foreach ($result in $results) {
    Write-Host ("[{0}] {1} - {2}" -f $result.Status, $result.Name, $result.Evidence)
}

Write-Host ""
Write-Host "Manual visual and interaction checks required after the build:"
Write-Host "[ ] Launch the built Windows application."
Write-Host "[ ] Confirm Happy is visibly a recognizable golden-orange baby goldfish."
Write-Host "[ ] Confirm the aquarium contains water, bubbles, plants, castle, treasure chest, pebbles, and HAPPY sign."
Write-Host "[ ] Click the aquarium water and confirm the Charlie greeting text and greeting animation."
Write-Host "[ ] Focus the window, press G, and confirm the same greeting response."
Write-Host "[ ] Enable Calm motion and confirm fish, tail, plants, and water animation become reduced or stationary."
Write-Host "[ ] Disable Calm motion and confirm normal animation resumes."
Write-Host "[ ] Resize to exactly 650 x 480 or the nearest permitted client/window size and check for clipping or unusable overlap."
Write-Host "[ ] Repeatedly click, press G, press Space, toggle Calm motion, and resize without entering text; confirm no crash or unusable state."
Write-Host "[ ] Click the Calm motion label and checkbox area separately; confirm the control works without an unintended greeting."

$failedResults = @($results | Where-Object { $_.Status -eq "FAIL" })
if ($failedResults.Count -gt 0) {
    exit 1
}

exit 0
