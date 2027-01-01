$ErrorActionPreference = 'Stop'

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ShippingCalculatorTest_" + [guid]::NewGuid().ToString('N'))
$projectDirectory = Join-Path $tempRoot 'ShippingCalculatorTests'
$sourcePath = Join-Path $projectDirectory 'ShippingCalculator.cs'
$programPath = Join-Path $projectDirectory 'Program.cs'
$projectFile = Join-Path $projectDirectory 'ShippingCalculatorTests.csproj'

$source = @'
using System;

public static class ShippingCalculator
{
    public static decimal CalculateShipping(decimal subtotal, bool expedited)
    {
        if (subtotal < 0m)
        {
            throw new ArgumentOutOfRangeException(
                nameof(subtotal),
                subtotal,
                "Order subtotal cannot be negative.");
        }

        decimal shippingCost = subtotal < 50m ? 5m : 0m;

        if (expedited)
        {
            shippingCost += 10m;
        }

        return shippingCost;
    }
}
'@

$program = @'
using System;
using System.Collections.Generic;

public static class Program
{
    private static readonly List<string> Failures = new();

    public static int Main()
    {
        TestValue("Zero subtotal, standard shipping", 0m, false, 5m);
        TestValue("Zero subtotal, expedited shipping", 0m, true, 15m);

        TestValue("Just below free-shipping boundary, standard", 49.99m, false, 5m);
        TestValue("Just below free-shipping boundary, expedited", 49.99m, true, 15m);

        TestValue("Free-shipping boundary, standard", 50m, false, 0m);
        TestValue("Free-shipping boundary, expedited", 50m, true, 10m);

        TestValue("Above free-shipping boundary, standard", 50.01m, false, 0m);
        TestValue("Above free-shipping boundary, expedited", 50.01m, true, 10m);

        TestValue("Large subtotal, standard", 1000000.1234m, false, 0m);
        TestValue("Large subtotal, expedited", 1000000.1234m, true, 10m);

        TestThrows("Negative subtotal, standard", -0.01m, false);
        TestThrows("Negative subtotal, expedited", -0.01m, true);
        TestThrows("Larger negative subtotal", -100m, false);

        Console.WriteLine();
        Console.WriteLine("Test summary: " + (Failures.Count == 0 ? "ALL PASS" : "FAILURES DETECTED"));

        if (Failures.Count > 0)
        {
            Console.WriteLine("Failed tests:");
            foreach (string failure in Failures)
            {
                Console.WriteLine(" - " + failure);
            }
        }

        return Failures.Count == 0 ? 0 : 1;
    }

    private static void TestValue(string name, decimal subtotal, bool expedited, decimal expected)
    {
        try
        {
            decimal actual = ShippingCalculator.CalculateShipping(subtotal, expedited);

            if (actual == expected)
            {
                Console.WriteLine("PASS: " + name + " => " + actual.ToString("0.00"));
            }
            else
            {
                string failure = name + " expected " + expected + " but received " + actual;
                Console.WriteLine("FAIL: " + failure);
                Failures.Add(failure);
            }
        }
        catch (Exception exception)
        {
            string failure = name + " unexpectedly threw " + exception.GetType().Name;
            Console.WriteLine("FAIL: " + failure);
            Failures.Add(failure);
        }
    }

    private static void TestThrows(string name, decimal subtotal, bool expedited)
    {
        try
        {
            decimal actual = ShippingCalculator.CalculateShipping(subtotal, expedited);
            string failure = name + " expected ArgumentOutOfRangeException but returned " + actual;
            Console.WriteLine("FAIL: " + failure);
            Failures.Add(failure);
        }
        catch (ArgumentOutOfRangeException)
        {
            Console.WriteLine("PASS: " + name + " rejected invalid subtotal");
        }
        catch (Exception exception)
        {
            string failure = name + " threw unexpected " + exception.GetType().Name;
            Console.WriteLine("FAIL: " + failure);
            Failures.Add(failure);
        }
    }
}
'@

try {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        throw 'The dotnet command was not found. The .NET 10 SDK is required.'
    }

    $sdkVersion = (& dotnet --version).Trim()
    Write-Host "Using .NET SDK: $sdkVersion"

    New-Item -ItemType Directory -Path $projectDirectory -Force | Out-Null

    $projectContent = @'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
'@

    Set-Content -LiteralPath $projectFile -Value $projectContent -Encoding UTF8
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ShippingCalculator.cs') -Destination $sourcePath
    Set-Content -LiteralPath $programPath -Value $program -Encoding UTF8

    Push-Location $projectDirectory
    try {
        Write-Host 'Compiling ShippingCalculator.cs in an isolated .NET 10 project...'
        & dotnet build $projectFile --framework net10.0 --nologo
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed with exit code $LASTEXITCODE."
        }

        Write-Host ''
        Write-Host 'Executing requirement tests...'
        & dotnet run --project $projectFile --framework net10.0 --no-build
        $testExitCode = $LASTEXITCODE
    }
    finally {
        Pop-Location
    }

    if ($testExitCode -ne 0) {
        exit $testExitCode
    }

    Write-Host ''
    Write-Host 'All individual requirement tests passed.'
    exit 0
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
finally {
    if ($tempRoot -and (Test-Path -LiteralPath $tempRoot)) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$implementationPath = Join-Path $scriptRoot 'ShippingCalculator.cs'
$temporaryRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ShippingCalculatorTest_" + [Guid]::NewGuid().ToString("N"))
$projectPath = Join-Path $temporaryRoot 'ShippingCalculatorTest'

$results = [System.Collections.Generic.List[object]]::new()
$projectCreated = $false
$buildSucceeded = $false

function Add-Result {
    param(
        [string]$Name,
        [ValidateSet('PASS', 'FAIL', 'SKIP')]
        [string]$Status,
        [string]$Detail
    )

    $results.Add([pscustomobject]@{
        Result = $Status
        Test = $Name
        Detail = $Detail
    })
}

function Invoke-DotNet {
    param(
        [string[]]$Arguments
    )

    $output = & dotnet @Arguments 2>&1
    $exitCode = $LASTEXITCODE

    [pscustomobject]@{
        ExitCode = $exitCode
        Output = (($output | ForEach-Object { $_.ToString() }) -join [Environment]::NewLine)
    }
}

try {
    if (-not (Test-Path -LiteralPath $implementationPath -PathType Leaf)) {
        Add-Result 'Implementation file exists' 'FAIL' "Missing actual implementation file: $implementationPath"
        throw "Implementation file was not found."
    }

    Add-Result 'Implementation file exists' 'PASS' $implementationPath

    $dotnetVersion = Invoke-DotNet -Arguments @('--version')
    if ($dotnetVersion.ExitCode -ne 0) {
        Add-Result '.NET SDK available' 'FAIL' $dotnetVersion.Output
        throw '.NET SDK is unavailable.'
    }

    $majorVersion = 0
    $versionText = $dotnetVersion.Output.Trim()
    if (-not [int]::TryParse(($versionText -split '\.')[0], [ref]$majorVersion) -or $majorVersion -lt 10) {
        Add-Result '.NET 10 SDK available' 'FAIL' "Detected SDK: $versionText"
        throw '.NET 10 SDK or newer is required.'
    }

    Add-Result '.NET 10 SDK available' 'PASS' "Detected SDK: $versionText"

    New-Item -ItemType Directory -Path $projectPath -Force | Out-Null

    $newProject = Invoke-DotNet -Arguments @(
        'new', 'console',
        '--framework', 'net10.0',
        '--output', $projectPath,
        '--force',
        '--no-restore'
    )

    if ($newProject.ExitCode -ne 0) {
        Add-Result 'Temporary console project creation' 'FAIL' $newProject.Output
        throw 'Temporary project creation failed.'
    }

    $projectCreated = $true
    Add-Result 'Temporary console project creation' 'PASS' $projectPath

    $projectFile = Join-Path $projectPath 'ShippingCalculatorTest.csproj'
    $sourceDestination = Join-Path $projectPath 'ShippingCalculator.cs'
    $testProgramPath = Join-Path $projectPath 'TestProgram.cs'

    Copy-Item -LiteralPath $implementationPath -Destination $sourceDestination -Force

    $projectFileContent = @'
<Project Sdk="Microsoft.NET.Sdk.WindowsDesktop">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWindowsForms>true</UseWindowsForms>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
    <EnableWindowsTargeting>true</EnableWindowsTargeting>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="ShippingCalculator.cs" />
    <Compile Include="TestProgram.cs" />
  </ItemGroup>
</Project>
'@

    Set-Content -LiteralPath $projectFile -Value $projectFileContent -Encoding UTF8

    $testProgramContent = @'
using System;
using System.Globalization;

internal static class TestProgram
{
    private static int Main()
    {
        var failures = 0;

        failures += CheckEqual(
            "Standard shipping below boundary",
            5m,
            ShippingCalculator.CalculateShipping(49.99m, false));

        failures += CheckEqual(
            "Standard shipping at boundary",
            0m,
            ShippingCalculator.CalculateShipping(50m, false));

        failures += CheckEqual(
            "Standard shipping above boundary",
            0m,
            ShippingCalculator.CalculateShipping(50.01m, false));

        failures += CheckEqual(
            "Zero subtotal standard shipping",
            5m,
            ShippingCalculator.CalculateShipping(0m, false));

        failures += CheckEqual(
            "Expedited shipping below boundary",
            15m,
            ShippingCalculator.CalculateShipping(49.99m, true));

        failures += CheckEqual(
            "Expedited shipping at boundary",
            10m,
            ShippingCalculator.CalculateShipping(50m, true));

        failures += CheckThrows<ArgumentOutOfRangeException>(
            "Negative subtotal rejected",
            () => ShippingCalculator.CalculateShipping(-0.01m, false));

        Console.WriteLine($"TEST_FAILURE_COUNT={failures}");
        return failures == 0 ? 0 : 1;
    }

    private static int CheckEqual(string name, decimal expected, decimal actual)
    {
        if (expected == actual)
        {
            Console.WriteLine($"PASS|{name}|Expected {expected.ToString(CultureInfo.InvariantCulture)}; actual {actual.ToString(CultureInfo.InvariantCulture)}.");
            return 0;
        }

        Console.WriteLine($"FAIL|{name}|Expected {expected.ToString(CultureInfo.InvariantCulture)}; actual {actual.ToString(CultureInfo.InvariantCulture)}.");
        return 1;
    }

    private static int CheckThrows<TException>(string name, Action action)
        where TException : Exception
    {
        try
        {
            action();
            Console.WriteLine($"FAIL|{name}|Expected {typeof(TException).Name}, but no exception was thrown.");
            return 1;
        }
        catch (TException exception)
        {
            Console.WriteLine($"PASS|{name}|Caught {exception.GetType().Name}.");
            return 0;
        }
        catch (Exception exception)
        {
            Console.WriteLine($"FAIL|{name}|Expected {typeof(TException).Name}, but caught {exception.GetType().Name}.");
            return 1;
        }
    }
}
'@

    Set-Content -LiteralPath $testProgramPath -Value $testProgramContent -Encoding UTF8

    $build = Invoke-DotNet -Arguments @(
        'build', $projectFile,
        '--configuration', 'Release',
        '--no-restore'
    )

    if ($build.ExitCode -ne 0) {
        Add-Result 'Actual implementation compiles' 'FAIL' $build.Output

        Add-Result 'Zero subtotal standard shipping' 'SKIP' 'Blocked because the actual implementation did not compile.'
        Add-Result 'Standard shipping below boundary' 'SKIP' 'Blocked because the actual implementation did not compile.'
        Add-Result 'Standard shipping at boundary' 'SKIP' 'Blocked because the actual implementation did not compile.'
        Add-Result 'Standard shipping above boundary' 'SKIP' 'Blocked because the actual implementation did not compile.'
        Add-Result 'Expedited shipping below boundary' 'SKIP' 'Blocked because the actual implementation did not compile.'
        Add-Result 'Expedited shipping at boundary' 'SKIP' 'Blocked because the actual implementation did not compile.'
        Add-Result 'Negative subtotal rejected' 'SKIP' 'Blocked because the actual implementation did not compile.'
    }
    else {
        $buildSucceeded = $true
        Add-Result 'Actual implementation compiles' 'PASS' 'The actual saved ShippingCalculator.cs compiled in the isolated project.'

        $run = Invoke-DotNet -Arguments @(
            'run',
            '--project', $projectFile,
            '--configuration', 'Release',
            '--no-build'
        )

        $testLines = $run.Output -split [Environment]::NewLine
        foreach ($line in $testLines) {
            if ($line -match '^(PASS|FAIL)\|([^|]+)\|(.*)$') {
                Add-Result $matches[2] $matches[1] $matches[3]
            }
        }

        if ($run.ExitCode -ne 0) {
            Add-Result 'Calculator test process completed successfully' 'FAIL' $run.Output
        }
        else {
            Add-Result 'Calculator test process completed successfully' 'PASS' 'All calculator test cases completed.'
        }
    }
}
catch {
    if ($results.Count -eq 0 -or $results[$results.Count - 1].Test -ne 'Test script execution') {
        Add-Result 'Test script execution' 'FAIL' $_.Exception.Message
    }
}
finally {
    Write-Host ''
    Write-Host 'ShippingCalculator validation results'
    Write-Host '===================================='

    foreach ($result in $results) {
        Write-Host ("{0} - {1}: {2}" -f $result.Result, $result.Test, $result.Detail)
    }

    if ($projectCreated) {
        Remove-Item -LiteralPath $temporaryRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$failed = @($results | Where-Object { $_.Result -eq 'FAIL' }).Count
if ($failed -gt 0) {
    exit 1
}

exit 0
