$ErrorActionPreference = 'Stop'

$sourcePath = Join-Path $PSScriptRoot 'Fixed_OrderCalculator.cs'

if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
    throw "Corrected source was not found: $sourcePath"
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("OrderCalculatorTests_" + [guid]::NewGuid().ToString('N'))
$projectPath = Join-Path $tempRoot 'OrderCalculatorTests.csproj'
$programPath = Join-Path $tempRoot 'Program.cs'
$copiedSourcePath = Join-Path $tempRoot 'Fixed_OrderCalculator.cs'

$testNames = @(
    'Null items are rejected',
    'Empty order returns zero',
    'Discount below zero is rejected',
    'Discount above 100 is rejected',
    'Zero discount returns full subtotal',
    'Full discount returns zero',
    'Partial discount uses decimal arithmetic',
    'Multiple items are summed',
    'Quantity greater than one is applied',
    'Zero quantity is rejected',
    'Negative quantity is rejected',
    'Negative unit price is rejected',
    'Null line item is rejected',
    'Result is rounded to two decimal places',
    'Existing midpoint rounding behavior is preserved'
)

$program = @'
using System;
using System.Collections.Generic;

public static class Program
{
    private static int failures;

    public static int Main()
    {
        Run("Null items are rejected", () =>
        {
            AssertThrows<ArgumentNullException>(
                () => OrderCalculator.CalculateTotal(null!, 0));
        });

        Run("Empty order returns zero", () =>
        {
            AssertEqual(0.00m, OrderCalculator.CalculateTotal(
                Array.Empty<LineItem>(), 0));
        });

        Run("Discount below zero is rejected", () =>
        {
            AssertThrows<ArgumentOutOfRangeException>(
                () => OrderCalculator.CalculateTotal(Array.Empty<LineItem>(), -1));
        });

        Run("Discount above 100 is rejected", () =>
        {
            AssertThrows<ArgumentOutOfRangeException>(
                () => OrderCalculator.CalculateTotal(Array.Empty<LineItem>(), 101));
        });

        Run("Zero discount returns full subtotal", () =>
        {
            var items = new[]
            {
                new LineItem(10.25m, 2),
                new LineItem(3.50m, 3)
            };

            AssertEqual(31.00m, OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Full discount returns zero", () =>
        {
            var items = new[] { new LineItem(25.00m, 4) };

            AssertEqual(0.00m, OrderCalculator.CalculateTotal(items, 100));
        });

        Run("Partial discount uses decimal arithmetic", () =>
        {
            var items = new[] { new LineItem(100.00m, 1) };

            AssertEqual(75.00m, OrderCalculator.CalculateTotal(items, 25));
        });

        Run("Multiple items are summed", () =>
        {
            var items = new[]
            {
                new LineItem(2.25m, 2),
                new LineItem(4.10m, 3),
                new LineItem(1.00m, 5)
            };

            AssertEqual(21.80m, OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Quantity greater than one is applied", () =>
        {
            var items = new[] { new LineItem(7.50m, 4) };

            AssertEqual(30.00m, OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Zero quantity is rejected", () =>
        {
            var items = new[] { new LineItem(10.00m, 0) };

            AssertThrows<ArgumentOutOfRangeException>(
                () => OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Negative quantity is rejected", () =>
        {
            var items = new[] { new LineItem(10.00m, -1) };

            AssertThrows<ArgumentOutOfRangeException>(
                () => OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Negative unit price is rejected", () =>
        {
            var items = new[] { new LineItem(-0.01m, 1) };

            AssertThrows<ArgumentOutOfRangeException>(
                () => OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Null line item is rejected", () =>
        {
            var items = new LineItem[] { null! };

            AssertThrows<ArgumentException>(
                () => OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Result is rounded to two decimal places", () =>
        {
            var items = new[] { new LineItem(1.234m, 1) };

            AssertEqual(1.23m, OrderCalculator.CalculateTotal(items, 0));
        });

        Run("Existing midpoint rounding behavior is preserved", () =>
        {
            var toEvenDown = new[] { new LineItem(1.005m, 1) };
            var toEvenUp = new[] { new LineItem(1.015m, 1) };

            AssertEqual(1.00m, OrderCalculator.CalculateTotal(toEvenDown, 0));
            AssertEqual(1.02m, OrderCalculator.CalculateTotal(toEvenUp, 0));
        });

        return failures == 0 ? 0 : 1;
    }

    private static void Run(string name, Action test)
    {
        try
        {
            test();
            Console.WriteLine($"PASS|{name}");
        }
        catch (Exception exception)
        {
            failures++;
            Console.WriteLine($"FAIL|{name}|{exception.GetType().Name}: {exception.Message}");
        }
    }

    private static void AssertEqual(decimal expected, decimal actual)
    {
        if (expected != actual)
        {
            throw new InvalidOperationException(
                $"Expected {expected}, but received {actual}.");
        }
    }

    private static void AssertThrows<TException>(Action action)
        where TException : Exception
    {
        try
        {
            action();
        }
        catch (TException)
        {
            return;
        }
        catch (Exception exception)
        {
            throw new InvalidOperationException(
                $"Expected {typeof(TException).Name}, but received {exception.GetType().Name}.");
        }

        throw new InvalidOperationException(
            $"Expected {typeof(TException).Name}, but no exception was thrown.");
    }
}
'@

try {
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
    Copy-Item -LiteralPath $sourcePath -Destination $copiedSourcePath
    Set-Content -LiteralPath $programPath -Value $program -Encoding UTF8

    $project = @'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
    <LangVersion>latest</LangVersion>
  </PropertyGroup>
</Project>
'@

    Set-Content -LiteralPath $projectPath -Value $project -Encoding UTF8

    $buildOutput = & dotnet build $projectPath --configuration Release --nologo 2>&1
    $buildExitCode = $LASTEXITCODE

    if ($buildExitCode -ne 0) {
        Write-Output 'FAIL|Compilation|dotnet build failed.'
        $buildOutput | ForEach-Object { Write-Output "FAIL|Compilation|$_" }

        foreach ($testName in $testNames) {
            Write-Output "FAIL|$testName|Tests were not executed because compilation failed."
        }

        exit 1
    }

    $testOutput = & dotnet run --project $projectPath --configuration Release --no-build --no-restore 2>&1
    $testExitCode = $LASTEXITCODE

    $testOutput | ForEach-Object {
        $line = $_.ToString()
        if ($line -match '^(PASS|FAIL)\|') {
            Write-Output $line
        }
        else {
            Write-Output "INFO|$line"
        }
    }

    if ($testExitCode -ne 0) {
        exit $testExitCode
    }

    exit 0
}
catch {
    Write-Output "FAIL|Test script|$($_.Exception.GetType().Name): $($_.Exception.Message)"

    foreach ($testName in $testNames) {
        Write-Output "FAIL|$testName|Tests were not executed."
    }

    exit 1
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
