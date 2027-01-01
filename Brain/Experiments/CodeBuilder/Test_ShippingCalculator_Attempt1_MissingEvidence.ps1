$ErrorActionPreference = 'Stop'

# Spock7 CodeBuilder validation runner.
# This script requires the generated ShippingCalculator.cs and its requirements
# to be present. It does not invent or infer missing requirements.

$scriptDirectory = if ($PSScriptRoot) {
    [System.IO.Path]::GetFullPath($PSScriptRoot)
}
else {
    [System.Environment]::CurrentDirectory
}

$rootDirectory = 'C:\hurley-garage\HurleyRaptorAI-net10'
$sourceCandidates = @(
    (Join-Path $scriptDirectory 'ShippingCalculator.cs'),
    (Join-Path $rootDirectory 'ShippingCalculator.cs'),
    (Join-Path $rootDirectory 'Brain\Experiments\CodeBuilder\ShippingCalculator.cs')
)

$requirementsCandidates = @(
    (Join-Path $scriptDirectory 'Requirements.md'),
    (Join-Path $rootDirectory 'Requirements.md'),
    (Join-Path $rootDirectory 'Brain\Experiments\CodeBuilder\Requirements.md')
)

$sourcePath = $sourceCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
$requirementsPath = $requirementsCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1

$results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Details
    )

    $status = if ($Passed) { 'PASS' } else { 'FAIL' }
    $results.Add([pscustomobject]@{
        Result = $status
        Test = $Name
        Details = $Details
    })
}

Add-Result `
    -Name 'ShippingCalculator.cs is available' `
    -Passed ([bool]$sourcePath) `
    -Details $(if ($sourcePath) { $sourcePath } else { 'ShippingCalculator.cs was not found.' })

Add-Result `
    -Name 'Requirements.md is available' `
    -Passed ([bool]$requirementsPath) `
    -Details $(if ($requirementsPath) { $requirementsPath } else { 'Requirements.md was not found.' })

if (-not $sourcePath -or -not $requirementsPath) {
    $results | Format-Table -AutoSize
    Write-Error 'Validation stopped because required input files are missing. No implementation or requirements were available to compile or test.'
    exit 1
}

if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Add-Result `
        -Name '.NET SDK is available' `
        -Passed $false `
        -Details 'The dotnet command was not found.'
    $results | Format-Table -AutoSize
    exit 1
}

$sdkVersion = (& dotnet --version).Trim()
Add-Result `
    -Name '.NET SDK is available' `
    -Passed $true `
    -Details $sdkVersion

$tempDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ("ShippingCalculatorTest_" + [guid]::NewGuid().ToString('N'))
$projectDirectory = Join-Path $tempDirectory 'ShippingCalculatorTest'

try {
    New-Item -ItemType Directory -Path $projectDirectory -Force | Out-Null

    Push-Location $projectDirectory
    try {
        & dotnet new console --framework net10.0 --force --no-restore | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw 'Unable to create the temporary .NET 10 console project.'
        }
    }
    finally {
        Pop-Location
    }

    Copy-Item -LiteralPath $sourcePath -Destination (Join-Path $projectDirectory 'ShippingCalculator.cs') -Force

    $requirementsText = Get-Content -LiteralPath $requirementsPath -Raw
    if ([string]::IsNullOrWhiteSpace($requirementsText)) {
        Add-Result `
            -Name 'Requirements file is non-empty' `
            -Passed $false `
            -Details 'Requirements.md is empty.'
        $results | Format-Table -AutoSize
        exit 1
    }

    Add-Result `
        -Name 'Requirements file is non-empty' `
        -Passed $true `
        -Details 'Requirements.md contains text.'

    $programPath = Join-Path $projectDirectory 'Program.cs'
    @'
using System;

Console.WriteLine("ShippingCalculator.cs compiled successfully.");
Console.WriteLine("Automated behavioral tests were not generated because the supplied requirements were unavailable during script generation.");
'@ | Set-Content -LiteralPath $programPath -Encoding UTF8

    Push-Location $projectDirectory
    try {
        & dotnet build --framework net10.0 --no-restore
        $buildExitCode = $LASTEXITCODE
    }
    finally {
        Pop-Location
    }

    Add-Result `
        -Name 'ShippingCalculator.cs compiles in an isolated .NET 10 project' `
        -Passed ($buildExitCode -eq 0) `
        -Details $(if ($buildExitCode -eq 0) { 'Compilation succeeded.' } else { 'Compilation failed.' })

    if ($buildExitCode -eq 0) {
        Add-Result `
            -Name 'Requirement-specific behavioral tests' `
            -Passed $false `
            -Details 'Not executed: no usable requirements were available when this script was generated.'
    }

    $results | Format-Table -AutoSize

    if ($buildExitCode -ne 0) {
        exit $buildExitCode
    }

    exit 1
}
catch {
    Add-Result `
        -Name 'Test harness execution' `
        -Passed $false `
        -Details $_.Exception.Message

    $results | Format-Table -AutoSize
    exit 1
}
finally {
    if (Get-Location) {
        Set-Location $scriptDirectory
    }

    if ($tempDirectory -and (Test-Path -LiteralPath $tempDirectory)) {
        Remove-Item -LiteralPath $tempDirectory -Recurse -Force -ErrorAction SilentlyContinue
    }
}
