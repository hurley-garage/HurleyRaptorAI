$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$rootDir = "C:/hurley-garage/HurleyRaptorAI-net10"
$sourceRelativePath = "Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone1.cs"
$sourcePath = Join-Path $rootDir $sourceRelativePath
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("HappyBridgeMilestone1_" + [guid]::NewGuid().ToString("N"))
$appProject = Join-Path $tempRoot "HappyBridgeImplementation.csproj"
$testProject = Join-Path $tempRoot "HappyBridgeValidationTests.csproj"
$testSource = Join-Path $tempRoot "ValidationTests.cs"

if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
    throw "Actual implementation source was not found: $sourcePath"
}

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

$sourcePathXml = [System.Security.SecurityElement]::Escape($sourcePath)

@"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Library</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <EnableWindowsTargeting>true</EnableWindowsTargeting>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <AssemblyName>HappyBridgeImplementation</AssemblyName>
    <RootNamespace>HappyAquariumBridgeMilestone1</RootNamespace>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$sourcePathXml" Link="HappyAquariumBridgeMilestone1.cs" />
  </ItemGroup>
</Project>
"@ | Set-Content -LiteralPath $appProject -Encoding utf8

@"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <EnableWindowsTargeting>true</EnableWindowsTargeting>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <AssemblyName>HappyBridgeValidationTests</AssemblyName>
    <RootNamespace>HappyBridgeValidationTests</RootNamespace>
  </PropertyGroup>
  <ItemGroup>
    <ProjectReference Include="HappyBridgeImplementation.csproj" />
  </ItemGroup>
</Project>
"@ | Set-Content -LiteralPath $testProject -Encoding utf8

@'
using System;
using System.Collections.Generic;
using System.Text;
using System.Text.Json;
using HappyAquariumBridgeMilestone1;

internal static class ValidationTests
{
    private static int passed;
    private static int failed;

    private static void Check(string name, bool condition, string evidence)
    {
        if (condition)
        {
            passed++;
            Console.WriteLine($"PASS: {name} — {evidence}");
        }
        else
        {
            failed++;
            Console.WriteLine($"FAIL: {name} — {evidence}");
        }
    }

    private static string ActionJson(
        string id,
        string replyTo,
        string type,
        string dataJson,
        string? time = null,
        string version = "1.0",
        string source = "happy",
        string target = "happy-aquarium")
    {
        time ??= DateTimeOffset.UtcNow.ToString("O");

        return $$"""
        {
          "version": "{{version}}",
          "id": "{{id}}",
          "replyTo": "{{replyTo}}",
          "source": "{{source}}",
          "target": "{{target}}",
          "type": "{{type}}",
          "time": "{{time}}",
          "data": {{dataJson}}
        }
        """;
    }

    private static bool Accepted(string json, string eventId) =>
        BridgeContract.ValidateAction(json, eventId).Accepted;

    private static void Main()
    {
        const string eventId = "event-001";

        var generated = BridgeContract.CreateGreetingEvent();
        var eventJson = BridgeContract.Serialize(generated);

        using var eventDocument = JsonDocument.Parse(eventJson);
        var eventRoot = eventDocument.RootElement;

        Check(
            "Generated event has required contract fields",
            eventRoot.TryGetProperty("version", out _) &&
            eventRoot.TryGetProperty("id", out _) &&
            eventRoot.TryGetProperty("source", out _) &&
            eventRoot.TryGetProperty("target", out _) &&
            eventRoot.TryGetProperty("type", out _) &&
            eventRoot.TryGetProperty("time", out _) &&
            eventRoot.TryGetProperty("data", out _),
            "Serialized event contains version, id, source, target, type, time, and data.");

        Check(
            "Generated event uses version 1.0",
            generated.Version == "1.0",
            $"Version was '{generated.Version}'.");

        Check(
            "Generated event has a non-empty ID",
            !string.IsNullOrWhiteSpace(generated.Id),
            $"Generated ID was '{generated.Id}'.");

        Check(
            "Generated event uses UTC time",
            DateTimeOffset.TryParse(generated.Time, out var eventTime) &&
            eventTime.Offset == TimeSpan.Zero,
            $"Generated time was '{generated.Time}'.");

        Check(
            "Generated event contains an unexpected observation",
            generated.Data.GetProperty("observation").GetString() ==
                "The treasure chest is glowing unexpectedly.",
            "Observation identifies the unexpected treasure-chest glow.");

        Check(
            "Speech action is accepted",
            Accepted(ActionJson(
                "action-speech",
                eventId,
                "speech",
                """{"text":"The glowing chest is surprising!"}"""),
                eventId),
            "Valid speech action was accepted.");

        Check(
            "Mood action is accepted",
            Accepted(ActionJson(
                "action-mood",
                eventId,
                "mood",
                """{"mood":"excited"}"""),
                eventId),
            "Valid mood action was accepted.");

        Check(
            "Known landmark swim action is accepted",
            Accepted(ActionJson(
                "action-swim",
                eventId,
                "swim",
                """{"landmark":"treasure chest"}"""),
                eventId),
            "Known landmark was accepted.");

        Check(
            "Quiet action is accepted",
            Accepted(ActionJson(
                "action-quiet",
                eventId,
                "quiet",
                "{}"),
                eventId),
            "Quiet action with empty object data was accepted.");

        Check(
            "Continue action is accepted",
            Accepted(ActionJson(
                "action-continue",
                eventId,
                "continue",
                "{}"),
                eventId),
            "Continue action with empty object data was accepted.");

        Check(
            "Malformed JSON is rejected",
            !Accepted("{not valid json", eventId),
            "Malformed JSON was rejected.");

        Check(
            "Empty JSON is rejected",
            !Accepted("", eventId),
            "Empty input was rejected.");

        Check(
            "Unsupported version is rejected",
            !Accepted(ActionJson(
                "action-version",
                eventId,
                "speech",
                """{"text":"Version test"}""",
                version: "2.0"),
                eventId),
            "Version 2.0 was rejected.");

        Check(
            "Missing action ID is rejected",
            !Accepted(ActionJson(
                "",
                eventId,
                "speech",
                """{"text":"Missing ID"}"""),
                eventId),
            "Empty action ID was rejected.");

        Check(
            "Unmatched replyTo is rejected",
            !Accepted(ActionJson(
                "action-unmatched",
                "different-event",
                "speech",
                """{"text":"Wrong event"}"""),
                eventId),
            "Action correlated to another event was rejected.");

        Check(
            "Unexpected source is rejected",
            !Accepted(ActionJson(
                "action-source",
                eventId,
                "speech",
                """{"text":"Wrong source"}""",
                source: "other-agent"),
                eventId),
            "Unexpected source was rejected.");

        Check(
            "Unexpected target is rejected",
            !Accepted(ActionJson(
                "action-target",
                eventId,
                "speech",
                """{"text":"Wrong target"}""",
                target: "other-aquarium"),
                eventId),
            "Unexpected target was rejected.");

        Check(
            "Unsupported action type is rejected",
            !Accepted(ActionJson(
                "action-type",
                eventId,
                "dance",
                "{}"),
                eventId),
            "Unsupported action type was rejected.");

        Check(
            "Unknown landmark is rejected",
            !Accepted(ActionJson(
                "action-landmark",
                eventId,
                "swim",
                """{"landmark":"unknown landmark"}"""),
                eventId),
            "Unknown landmark was rejected.");

        Check(
            "Empty speech is rejected",
            !Accepted(ActionJson(
                "action-empty-speech",
                eventId,
                "speech",
                """{"text":""}"""),
                eventId),
            "Empty speech text was rejected.");

        var speech160 = new string('x', 160);
        var speech161 = new string('x', 161);

        Check(
            "Speech length boundary of 160 characters is accepted",
            Accepted(ActionJson(
                "action-speech-160",
                eventId,
                "speech",
                JsonSerializer.Serialize(new { text = speech160 })),
                eventId),
            "Exactly 160 characters were accepted.");

        Check(
            "Speech length boundary of 161 characters is rejected",
            !Accepted(ActionJson(
                "action-speech-161",
                eventId,
                "speech",
                JsonSerializer.Serialize(new { text = speech161 })),
                eventId),
            "Exactly 161 characters were rejected.");

        var staleTime = DateTimeOffset.UtcNow.AddHours(-25).ToString("O");

        Check(
            "Stale timestamp is rejected",
            !Accepted(ActionJson(
                "action-stale",
                eventId,
                "speech",
                """{"text":"Stale"}""",
                staleTime),
                eventId),
            $"Timestamp older than 24 hours was rejected: {staleTime}");

        var futureTime = DateTimeOffset.UtcNow.AddMinutes(6).ToString("O");

        Check(
            "Future timestamp beyond five minutes is rejected",
            !Accepted(ActionJson(
                "action-future",
                eventId,
                "speech",
                """{"text":"Future"}""",
                futureTime),
                eventId),
            $"Timestamp more than five minutes in the future was rejected: {futureTime}");

        var nonUtcTime = DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(2)).ToString("O");
        var nonUtcAccepted = Accepted(ActionJson(
            "action-non-utc",
            eventId,
            "speech",
            """{"text":"Non UTC offset"}""",
            nonUtcTime),
            eventId);

        Check(
            "Non-UTC timestamp is rejected",
            !nonUtcAccepted,
            $"Expected rejection of non-UTC timestamp; implementation returned Accepted={nonUtcAccepted} for {nonUtcTime}.");

        var upperCaseAction = Accepted(ActionJson(
            "action-uppercase",
            eventId,
            "SPEECH",
            """{"text":"Uppercase action"}"""),
            eventId);

        Check(
            "Case-variant action is rejected or normalized safely",
            !upperCaseAction,
            $"Expected case-variant action not to be accepted without normalization; implementation returned Accepted={upperCaseAction}.");

        var duplicateFirst = Accepted(ActionJson(
            "reused-action-id",
            eventId,
            "speech",
            """{"text":"First use"}"""),
            eventId);

        var duplicateSecond = Accepted(ActionJson(
            "reused-action-id",
            "later-event",
            "speech",
            """{"text":"Second use"}"""),
            "later-event");

        Check(
            "Action IDs are unique across accepted messages",
            duplicateFirst && !duplicateSecond,
            $"First use Accepted={duplicateFirst}; second use with same ID Accepted={duplicateSecond}.");

        var invalidData = Accepted(ActionJson(
            "action-invalid-data",
            eventId,
            "quiet",
            """{"unexpected":true}"""),
            eventId);

        Check(
            "Unexpected data for quiet action is rejected",
            !invalidData,
            $"Quiet action with extra data returned Accepted={invalidData}.");

        Console.WriteLine();
        Console.WriteLine($"Executed validation checks: {passed + failed}");
        Console.WriteLine($"Passed: {passed}");
        Console.WriteLine($"Failed: {failed}");

        if (failed > 0)
            Environment.ExitCode = 1;
    }
}
'@ | Set-Content -LiteralPath $testSource -Encoding utf8

$testSourceXml = [System.Security.SecurityElement]::Escape($testSource)
$testProjectText = Get-Content -LiteralPath $testProject -Raw
$testProjectText = $testProjectText -replace '</PropertyGroup>', "</PropertyGroup>`n  <ItemGroup>`n    <Compile Include=""$testSourceXml"" Link=""ValidationTests.cs"" />`n  </ItemGroup>", 1
$testProjectText | Set-Content -LiteralPath $testProject -Encoding utf8

try {
    Write-Host "Building the isolated .NET 10 WPF project with the actual saved source..."
    dotnet build $appProject --nologo

    Write-Host "Building the isolated validation project..."
    dotnet build $testProject --nologo

    Write-Host "Running validation checks..."
    dotnet run --project $testProject --no-build --nologo
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}

Stop. Human review and execution are required.
