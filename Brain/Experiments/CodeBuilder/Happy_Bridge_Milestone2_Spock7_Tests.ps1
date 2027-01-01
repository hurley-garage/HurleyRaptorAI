$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$sourceDir = Join-Path $root "Brain/Experiments/Pet/Happy"
$sourceFile = Join-Path $sourceDir "HappyAquariumBridgeMilestone2.cs"
$sourceProject = Join-Path $sourceDir "HappyAquariumBridgeMilestone2.csproj"

if (-not (Test-Path $sourceFile)) {
    throw "Actual Milestone 2 source was not found: $sourceFile"
}

if (-not (Test-Path $sourceProject)) {
    throw "Actual Milestone 2 project was not found: $sourceProject"
}

if ($PSVersionTable.Platform -ne "Win32NT") {
    throw "This WPF validation script must be run on Windows."
}

$dotnet = Get-Command dotnet -ErrorAction Stop
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("HappyBridgeMilestone2Validation_" + [Guid]::NewGuid().ToString("N"))
$implementationRoot = Join-Path $tempRoot "implementation"
$testRoot = Join-Path $tempRoot "tests"

New-Item -ItemType Directory -Path $implementationRoot -Force | Out-Null
New-Item -ItemType Directory -Path $testRoot -Force | Out-Null

try {
    Copy-Item -LiteralPath $sourceFile -Destination (Join-Path $implementationRoot "HappyAquariumBridgeMilestone2.cs")
    Copy-Item -LiteralPath $sourceProject -Destination (Join-Path $implementationRoot "HappyAquariumBridgeMilestone2.csproj")

    Push-Location $implementationRoot
    & $dotnet.Source build ".\HappyAquariumBridgeMilestone2.csproj" --configuration Release --nologo
    if ($LASTEXITCODE -ne 0) {
        throw "The actual saved Milestone 2 WPF source failed to compile."
    }
    Pop-Location

    $implementationAssembly = Join-Path $implementationRoot "bin\Release\net10.0-windows\HappyAquariumBridgeMilestone2.dll"
    if (-not (Test-Path $implementationAssembly)) {
        throw "Compiled Milestone 2 assembly was not found: $implementationAssembly"
    }

    $testProject = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <EnableWindowsTargeting>true</EnableWindowsTargeting>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>
  <ItemGroup>
    <Reference Include="HappyAquariumBridgeMilestone2">
      <HintPath>$implementationAssembly</HintPath>
    </Reference>
  </ItemGroup>
</Project>
"@

    Set-Content -LiteralPath (Join-Path $testRoot "HappyBridgeMilestone2Validation.csproj") -Value $testProject -Encoding UTF8

    $testProgram = @'
using System;
using System.Collections.Generic;
using System.Reflection;
using System.Text.Json;
using System.Threading;
using System.Windows;
using System.Windows.Threading;
using HappyAquariumBridgeMilestone2;

internal static class Program
{
    private static int passed;
    private static int failed;

    [STAThread]
    private static int Main()
    {
        RunContractTests();
        RunMovementTest();

        Console.WriteLine();
        Console.WriteLine($"PASS: {passed}");
        Console.WriteLine($"FAIL: {failed}");

        return failed == 0 ? 0 : 1;
    }

    private static void RunContractTests()
    {
        var pendingId = "pending-event";
        var acceptedIds = new HashSet<string>(StringComparer.Ordinal);
        var now = DateTimeOffset.UtcNow;

        Check("empty input rejected",
            !BridgeContract.ValidateAction("", pendingId, acceptedIds).Accepted);

        Check("whitespace input rejected",
            !BridgeContract.ValidateAction("   ", pendingId, acceptedIds).Accepted);

        Check("malformed JSON rejected",
            !BridgeContract.ValidateAction("{", pendingId, acceptedIds).Accepted);

        Check("null JSON rejected",
            !BridgeContract.ValidateAction("null", pendingId, acceptedIds).Accepted);

        Check("unsupported version rejected",
            !BridgeContract.ValidateAction(ActionJson("SWIM", "a-version", pendingId, now, "{\"landmark\":\"castle\"}"),
                pendingId, acceptedIds).Accepted);

        Check("missing ID rejected",
            !BridgeContract.ValidateAction(ActionJson("swim", "", pendingId, now, "{\"landmark\":\"castle\"}"),
                pendingId, acceptedIds).Accepted);

        Check("wrong reply rejected",
            !BridgeContract.ValidateAction(ActionJson("swim", "wrong-reply", "wrong-event", now, "{\"landmark\":\"castle\"}"),
                pendingId, acceptedIds).Accepted);

        Check("wrong source rejected",
            !BridgeContract.ValidateAction(ActionJson("swim", "wrong-source", pendingId, now, "{\"landmark\":\"castle\"}", source: "other"),
                pendingId, acceptedIds).Accepted);

        Check("wrong target rejected",
            !BridgeContract.ValidateAction(ActionJson("swim", "wrong-target", pendingId, now, "{\"landmark\":\"castle\"}", target: "other"),
                pendingId, acceptedIds).Accepted);

        Check("unsupported action type rejected",
            !BridgeContract.ValidateAction(ActionJson("dance", "unsupported", pendingId, now, "{}"),
                pendingId, acceptedIds).Accepted);

        var mixedCase = BridgeContract.ValidateAction(
            ActionJson("SwIm", "mixed-case", pendingId, now, "{\"landmark\":\"castle\"}"),
            pendingId, acceptedIds);

        Check("mixed-case action accepted", mixedCase.Accepted);
        Check("mixed-case action normalized", mixedCase.Action?.Type == "swim");

        Check("UTC timestamp accepted",
            BridgeContract.ValidateAction(ActionJson("quiet", "utc", pendingId, now, "{}"),
                pendingId, acceptedIds).Accepted);

        Check("non-UTC offset rejected",
            !BridgeContract.ValidateAction(
                ActionJson("quiet", "offset", pendingId, now.ToOffset(TimeSpan.FromHours(2)), "{}"),
                pendingId, acceptedIds).Accepted);

        Check("future boundary beyond five minutes rejected",
            !BridgeContract.ValidateAction(
                ActionJson("quiet", "future", pendingId, now.AddMinutes(5).AddSeconds(2), "{}"),
                pendingId, acceptedIds).Accepted);

        Check("stale boundary beyond twenty-four hours rejected",
            !BridgeContract.ValidateAction(
                ActionJson("quiet", "stale", pendingId, now.AddHours(-24).AddSeconds(-2), "{}"),
                pendingId, acceptedIds).Accepted);

        Check("unsupported landmark rejected",
            !BridgeContract.ValidateAction(
                ActionJson("swim", "bad-landmark", pendingId, now, "{\"landmark\":\"moon\"}"),
                pendingId, acceptedIds).Accepted);

        foreach (var landmark in new[] { "castle", "treasure chest", "treasureChest", "plants", "name sign" }) {
            var result = BridgeContract.ValidateAction(
                ActionJson("swim", "landmark-" + landmark.Replace(" ", "-"), pendingId, now,
                    JsonSerializer.Serialize(new { landmark })),
                pendingId, acceptedIds);

            Check($"landmark accepted: {landmark}", result.Accepted);
        }

        Check("empty mood rejected",
            !BridgeContract.ValidateAction(
                ActionJson("mood", "empty-mood", pendingId, now, "{\"mood\":\"\"}"),
                pendingId, acceptedIds).Accepted);

        Check("speech at 160 characters accepted",
            BridgeContract.ValidateAction(
                ActionJson("speech", "speech-160", pendingId, now,
                    JsonSerializer.Serialize(new { text = new string('x', 160) })),
                pendingId, acceptedIds).Accepted);

        Check("speech at 161 characters rejected",
            !BridgeContract.ValidateAction(
                ActionJson("speech", "speech-161", pendingId, now,
                    JsonSerializer.Serialize(new { text = new string('x', 161) })),
                pendingId, acceptedIds).Accepted);

        Check("quiet empty object accepted",
            BridgeContract.ValidateAction(
                ActionJson("quiet", "quiet-valid", pendingId, now, "{}"),
                pendingId, acceptedIds).Accepted);

        Check("quiet extra property rejected",
            !BridgeContract.ValidateAction(
                ActionJson("quiet", "quiet-invalid", pendingId, now, "{\"extra\":true}"),
                pendingId, acceptedIds).Accepted);

        var duplicateId = "duplicate-id";
        var first = BridgeContract.ValidateAction(
            ActionJson("continue", duplicateId, pendingId, now, "{}"),
            pendingId, acceptedIds);

        Check("first duplicate-ID candidate accepted", first.Accepted);
        if (first.Accepted)
            acceptedIds.Add(first.Action!.Id);

        Check("second duplicate accepted ID rejected",
            !BridgeContract.ValidateAction(
                ActionJson("continue", duplicateId, pendingId, now, "{}"),
                pendingId, acceptedIds).Accepted);
    }

    private static void RunMovementTest()
    {
        try
        {
            var view = new AquariumView();
            view.Measure(new Size(800, 600));
            view.Arrange(new Rect(0, 0, 800, 600));
            view.UpdateLayout();

            var actionJson = ActionJson(
                "swim",
                "movement-test",
                "movement-event",
                DateTimeOffset.UtcNow,
                "{\"landmark\":\"treasure chest\"}");

            var result = BridgeContract.ValidateAction(
                actionJson,
                "movement-event",
                new HashSet<string>(StringComparer.Ordinal));

            Check("movement action validates", result.Accepted);
            if (!result.Accepted)
                return;

            var reached = false;
            view.ExpressionChanged += (_, message) =>
            {
                if (message.Contains("reached", StringComparison.OrdinalIgnoreCase))
                    reached = true;
            };

            view.Perform(result.Action!);

            var frame = new DispatcherFrame();
            var timeout = new DispatcherTimer
            {
                Interval = TimeSpan.FromSeconds(8)
            };
            timeout.Tick += (_, _) =>
            {
                timeout.Stop();
                frame.Continue = false;
            };
            timeout.Start();

            var poll = new DispatcherTimer
            {
                Interval = TimeSpan.FromMilliseconds(50)
            };
            poll.Tick += (_, _) =>
            {
                var target = typeof(AquariumView).GetField(
                    "swimTarget",
                    BindingFlags.Instance | BindingFlags.NonPublic);

                var manualPosition = typeof(AquariumView).GetField(
                    "manualFishPosition",
                    BindingFlags.Instance | BindingFlags.NonPublic);

                if (target?.GetValue(view) is null &&
                    manualPosition?.GetValue(view) is not null)
                {
                    reached = true;
                    poll.Stop();
                    timeout.Stop();
                    frame.Continue = false;
                }
            };
            poll.Start();

            Dispatcher.PushFrame(frame);
            Check("fish moved and reached selected landmark", reached);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Movement test error: {ex}");
            failed++;
        }
    }

    private static string ActionJson(
        string type,
        string id,
        string replyTo,
        DateTimeOffset time,
        string data,
        string source = "happy",
        string target = "happy-aquarium")
    {
        return $$"""
        {
          "version":"1.0",
          "id":"{{id}}",
          "replyTo":"{{replyTo}}",
          "source":"{{source}}",
          "target":"{{target}}",
          "type":"{{type}}",
          "time":"{{time:O}}",
          "data":{{data}}
        }
        """;
    }

    private static void Check(string name, bool condition)
    {
        if (condition)
        {
            passed++;
            Console.WriteLine($"PASS - {name}");
        }
        else
        {
            failed++;
            Console.WriteLine($"FAIL - {name}");
        }
    }
}
'@

    Set-Content -LiteralPath (Join-Path $testRoot "Program.cs") -Value $testProgram -Encoding UTF8

    Push-Location $testRoot
    & $dotnet.Source run --project ".\HappyBridgeMilestone2Validation.csproj" --configuration Release --no-restore
    $testExitCode = $LASTEXITCODE
    Pop-Location

    if ($testExitCode -ne 0) {
        throw "One or more Milestone 2 validation tests failed."
    }

    Write-Host "Milestone 2 isolated validation completed successfully." -ForegroundColor Green
}
finally {
    Pop-Location -ErrorAction SilentlyContinue
    if ($env:HAPPY_KEEP_VALIDATION_TEMP -ne "1") {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
