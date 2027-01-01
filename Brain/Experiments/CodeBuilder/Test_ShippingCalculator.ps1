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

