param(
    [string]$RootDir = "C:\hurley-garage\HurleyRaptorAI-net10",
    [string]$SourcePath = "",
    [switch]$KeepTempProject
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($SourcePath)) {
    $SourcePath = Join-Path $RootDir "Brain\Experiments\Pet\HappyAquariumBridgeMilestone2_R2\HappyAquariumBridgeMilestone2.cs"
}

Write-Host "=== Happy's Aquarium Bridge Milestone 2 R2 - Spock7 Validation Script ===" -ForegroundColor Cyan
Write-Host "Timestamp (UTC): $([DateTimeOffset]::UtcNow.ToString('O'))"
Write-Host "Host TimeZone  : $([TimeZoneInfo]::Local.Id) (BaseOffset=$([TimeZoneInfo]::Local.BaseUtcOffset))"
Write-Host "SourcePath     : $SourcePath"

if (-not (Test-Path -LiteralPath $SourcePath)) {
    Write-Host "[FAIL] ENV-01: Actual saved source file was not found at '$SourcePath'." -ForegroundColor Red
    exit 1
}

$resolvedSource = (Resolve-Path -LiteralPath $SourcePath).Path
$sourceHash = (Get-FileHash -LiteralPath $resolvedSource -Algorithm SHA256).Hash
Write-Host "Resolved Source: $resolvedSource"
Write-Host "SHA256         : $sourceHash"

$dotnetCmd = Get-Command dotnet -ErrorAction SilentlyContinue
if ($null -eq $dotnetCmd) {
    Write-Host "[FAIL] ENV-02: 'dotnet' CLI not found on PATH." -ForegroundColor Red
    exit 1
}

Write-Host "dotnet version : $(& dotnet --version)"
Write-Host ""

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("Spock7_M2R2_" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir | Out-Null
Write-Host "Isolated temp project: $tempDir"

$escapedSource = [System.Security.SecurityElement]::Escape($resolvedSource)

$csprojContent = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <StartupObject>HappyAquariumBridgeMilestone2Validator.Program</StartupObject>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$escapedSource" Link="HappyAquariumBridgeMilestone2.cs" />
    <Compile Include="Program.cs" />
  </ItemGroup>
</Project>
"@

$programContent = @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Reflection;
using System.Text.Json;
using System.Windows;
using System.Windows.Threading;
using HappyAquariumBridgeMilestone2;

namespace HappyAquariumBridgeMilestone2Validator;

public static class Program
{
    private static int _passed;
    private static int _failed;
    private static int _info;

    [STAThread]
    public static int Main()
    {
        Console.WriteLine();
        Console.WriteLine("--- SECTION 1: BridgeContract Greeting & Validation Tests ---");

        RunContractTests();

        Console.WriteLine();
        Console.WriteLine("--- SECTION 2: AquariumView WPF STA Runtime Tests ---");

        RunAquariumRuntimeTests();

        Console.WriteLine();
        Console.WriteLine("--- AUTOMATED SUMMARY ---");
        Console.WriteLine($"PASS: {_passed} | FAIL: {_failed} | INFO: {_info}");
        Console.WriteLine("Note: FAIL items may reflect real minor code defects documented in Happy_Bridge_Milestone2_R2_Spock7_Validation.md.");

        return _failed == 0 ? 0 : 1;
    }

    private static void RecordPass(string id, string description, string evidence)
    {
        _passed++;
        Console.WriteLine($"[PASS] {id}: {description} | Evidence: {evidence}");
    }

    private static void RecordFail(string id, string description, string evidence)
    {
        _failed++;
        Console.WriteLine($"[FAIL] {id}: {description} | Evidence: {evidence}");
    }

    private static void RecordInfo(string id, string description, string evidence)
    {
        _info++;
        Console.WriteLine($"[INFO] {id}: {description} | Evidence: {evidence}");
    }

    private static void AssertBool(bool condition, string id, string description, string evidence)
    {
        if (condition) RecordPass(id, description, evidence);
        else RecordFail(id, description, evidence);
    }

    private static string MakeActionJson(
        string? version = "1.0",
        string? id = null,
        string? replyTo = "evt-1",
        string? source = "happy",
        string? target = "happy-aquarium",
        string? type = "speech",
        string? time = null,
        object? data = null,
        bool omitData = false)
    {
        var dict = new Dictionary<string, object?>();
        if (version is not null) dict["version"] = version;
        if (id is not null) dict["id"] = id;
        if (replyTo is not null) dict["replyTo"] = replyTo;
        if (source is not null) dict["source"] = source;
        if (target is not null) dict["target"] = target;
        if (type is not null) dict["type"] = type;
        if (time is not null) dict["time"] = time;
        if (!omitData) dict["data"] = data ?? new Dictionary<string, object?> { ["text"] = "Hello Charlie!" };
        return JsonSerializer.Serialize(dict);
    }

    private static string NowUtc() => DateTimeOffset.UtcNow.ToString("O");

    private static void RunContractTests()
    {
        var ev = BridgeContract.CreateGreetingEvent();
        bool evOk =
            ev.Version == "1.0" &&
            !string.IsNullOrWhiteSpace(ev.Id) &&
            ev.Source == "happy-aquarium" &&
            ev.Target == "happy" &&
            ev.Type == "observation" &&
            DateTimeOffset.TryParse(ev.Time, null, System.Globalization.DateTimeStyles.RoundtripKind, out var evTs) &&
            evTs.Offset == TimeSpan.Zero &&
            ev.Data.TryGetProperty("landmark", out var lm) &&
            lm.GetString() == "treasure chest";
        AssertBool(evOk, "BC-00", "CreateGreetingEvent produces valid UTC observation event",
            $"id={ev.Id}, version={ev.Version}, type={ev.Type}, time={ev.Time}");

        const string pending = "evt-100";
        var accepted = new HashSet<string>(StringComparer.Ordinal);

        void ExpectReject(string tid, string desc, string json, string? pendingOverride = null, HashSet<string>? idsOverride = null)
        {
            var r = BridgeContract.ValidateAction(json, pendingOverride ?? pending, idsOverride ?? accepted);
            AssertBool(!r.Accepted, tid, desc, $"Accepted={r.Accepted}, Message='{r.Message}'");
        }

        void ExpectAccept(string tid, string desc, string json, string? expectedType = null, string? pendingOverride = null, HashSet<string>? idsOverride = null)
        {
            var r = BridgeContract.ValidateAction(json, pendingOverride ?? pending, idsOverride ?? accepted);
            bool ok = r.Accepted && r.Action is not null && (expectedType is null || r.Action.Type == expectedType);
            AssertBool(ok, tid, desc, $"Accepted={r.Accepted}, Type='{r.Action?.Type}', Message='{r.Message}'");
        }

        // 1-4: Empty, whitespace, malformed, null
        ExpectReject("BC-01", "Empty action text rejected", "");
        ExpectReject("BC-02", "Whitespace-only action text rejected", "   \r\n\t  ");
        ExpectReject("BC-03", "Malformed JSON rejected", "{not-valid-json");
        ExpectReject("BC-04", "JSON null rejected", "null");

        // 5-6: Version checks
        ExpectReject("BC-05", "Missing version rejected",
            MakeActionJson(version: null, id: "a5", replyTo: pending, time: NowUtc()));
        ExpectReject("BC-06", "Unsupported version 2.0 rejected",
            MakeActionJson(version: "2.0", id: "a6", replyTo: pending, time: NowUtc()));

        // 7-9: Action ID checks
        ExpectReject("BC-07", "Missing/empty action id rejected",
            MakeActionJson(id: "", replyTo: pending, time: NowUtc()));
        ExpectReject("BC-07b", "Whitespace action id rejected",
            MakeActionJson(id: "   ", replyTo: pending, time: NowUtc()));

        var dupSet = new HashSet<string>(StringComparer.Ordinal);
        string validId = "act-dup-1";
        var firstAccept = BridgeContract.ValidateAction(
            MakeActionJson(id: validId, replyTo: pending, time: NowUtc(), type: "quiet", data: new Dictionary<string, object?>()),
            pending, dupSet);
        if (firstAccept.Accepted && firstAccept.Action is not null)
            dupSet.Add(firstAccept.Action.Id);
        AssertBool(firstAccept.Accepted, "BC-08a", "First valid action accepted and recorded",
            $"Accepted={firstAccept.Accepted}, id={validId}");
        ExpectReject("BC-08b", "Duplicate accepted action id rejected on same event",
            MakeActionJson(id: validId, replyTo: pending, time: NowUtc(), type: "quiet", data: new Dictionary<string, object?>()),
            pending, dupSet);
        ExpectReject("BC-08c", "Duplicate accepted action id rejected across different pendingEventId",
            MakeActionJson(id: validId, replyTo: "evt-999", time: NowUtc(), type: "quiet", data: new Dictionary<string, object?>()),
            "evt-999", dupSet);

        // Rejected ID does not block later valid use
        var rejectSet = new HashSet<string>(StringComparer.Ordinal);
        const string retryId = "act-retry-1";
        var rejectedTry = BridgeContract.ValidateAction(
            MakeActionJson(id: retryId, replyTo: "wrong-evt", time: NowUtc(), type: "quiet", data: new Dictionary<string, object?>()),
            pending, rejectSet);
        bool retryOk = !rejectedTry.Accepted &&
            BridgeContract.ValidateAction(
                MakeActionJson(id: retryId, replyTo: pending, time: NowUtc(), type: "quiet", data: new Dictionary<string, object?>()),
                pending, rejectSet).Accepted;
        AssertBool(retryOk, "BC-08d", "Rejected action id does not pollute acceptedIds",
            $"FirstAccepted={rejectedTry.Accepted}, RetryAccepted={retryOk}");

        // 10-12: replyTo, source, target, type
        ExpectReject("BC-09", "Incorrect replyTo rejected",
            MakeActionJson(id: "a9", replyTo: "evt-wrong", time: NowUtc()));
        ExpectReject("BC-10", "Incorrect source rejected",
            MakeActionJson(id: "a10", replyTo: pending, source: "other-ai", time: NowUtc()));
        ExpectReject("BC-11", "Incorrect target rejected",
            MakeActionJson(id: "a11", replyTo: pending, target: "other-tank", time: NowUtc()));
        ExpectReject("BC-12", "Unsupported action type rejected",
            MakeActionJson(id: "a12", replyTo: pending, type: "dance", time: NowUtc()));

        // 13: Case-insensitive normalization
        ExpectAccept("BC-13a", "Uppercase SWIM normalized to swim",
            MakeActionJson(id: "a13a", replyTo: pending, type: "SWIM", time: NowUtc(),
                data: new Dictionary<string, object?> { ["landmark"] = "treasure chest" }), "swim");
        ExpectAccept("BC-13b", "Mixed-case MoOd normalized to mood",
            MakeActionJson(id: "a13b", replyTo: pending, type: "MoOd", time: NowUtc(),
                data: new Dictionary<string, object?> { ["mood"] = "curious" }), "mood");
        ExpectAccept("BC-13c", "Mixed-case Speech normalized to speech",
            MakeActionJson(id: "a13c", replyTo: pending, type: "Speech", time: NowUtc(),
                data: new Dictionary<string, object?> { ["text"] = "Hi!" }), "speech");
        ExpectAccept("BC-13d", "Uppercase QUIET normalized to quiet",
            MakeActionJson(id: "a13d", replyTo: pending, type: "QUIET", time: NowUtc(),
                data: new Dictionary<string, object?>()), "quiet");
        ExpectAccept("BC-13e", "Title-case Continue normalized to continue",
            MakeActionJson(id: "a13e", replyTo: pending, type: "Continue", time: NowUtc(),
                data: new Dictionary<string, object?>()), "continue");

        // 14-18: Timestamp checks
        ExpectAccept("BC-14", "Timestamp just inside 24h stale boundary accepted",
            MakeActionJson(id: "a14", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.AddHours(-23).AddMinutes(-59).AddSeconds(-50).ToString("O"),
                data: new Dictionary<string, object?>()));
        ExpectReject("BC-15", "Timestamp older than 24h rejected",
            MakeActionJson(id: "a15", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.AddHours(-24).AddMinutes(-1).ToString("O"),
                data: new Dictionary<string, object?>()));
        ExpectAccept("BC-16a", "Timestamp just inside +5m future boundary accepted",
            MakeActionJson(id: "a16a", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.AddMinutes(4).AddSeconds(50).ToString("O"),
                data: new Dictionary<string, object?>()));
        ExpectReject("BC-16b", "Timestamp more than +5m in future rejected",
            MakeActionJson(id: "a16b", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.AddMinutes(5).AddSeconds(10).ToString("O"),
                data: new Dictionary<string, object?>()));
        ExpectAccept("BC-17", "UTC timestamp with explicit +00:00 offset accepted",
            MakeActionJson(id: "a17", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.ToString("yyyy-MM-ddTHH:mm:ss+00:00"),
                data: new Dictionary<string, object?>()));
        ExpectReject("BC-18a", "Non-UTC timestamp (+02:00) rejected",
            MakeActionJson(id: "a18a", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(2)).ToString("O"),
                data: new Dictionary<string, object?>()));
        ExpectReject("BC-18b", "Non-UTC timestamp (-05:00) rejected",
            MakeActionJson(id: "a18b", replyTo: pending, type: "quiet",
                time: DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(-5)).ToString("O"),
                data: new Dictionary<string, object?>()));

        var naiveTs = DateTimeOffset.UtcNow.ToString("yyyy-MM-ddTHH:mm:ss");
        var naiveResult = BridgeContract.ValidateAction(
            MakeActionJson(id: "a18c", replyTo: pending, type: "quiet", time: naiveTs, data: new Dictionary<string, object?>()),
            pending, accepted);
        RecordInfo("BC-18c", "Naive timestamp without Z/offset (host-timezone dependent)",
            $"HostOffset={TimeZoneInfo.Local.BaseUtcOffset}, Input='{naiveTs}', Accepted={naiveResult.Accepted}, Message='{naiveResult.Message}'");

        // 19-20: Swim landmarks
        string[] landmarks = { "castle", "treasure chest", "treasureChest", "plants", "name sign" };
        for (int i = 0; i < landmarks.Length; i++)
        {
            ExpectAccept($"BC-19.{i + 1}", $"swim accepts declared landmark '{landmarks[i]}'",
                MakeActionJson(id: $"a19-{i}", replyTo: pending, type: "swim", time: NowUtc(),
                    data: new Dictionary<string, object?> { ["landmark"] = landmarks[i] }), "swim");
        }
        ExpectReject("BC-20", "swim rejects unsupported landmark",
            MakeActionJson(id: "a20", replyTo: pending, type: "swim", time: NowUtc(),
                data: new Dictionary<string, object?> { ["landmark"] = "volcano" }));

        // 21: mood
        ExpectReject("BC-21a", "mood rejects empty string",
            MakeActionJson(id: "a21a", replyTo: pending, type: "mood", time: NowUtc(),
                data: new Dictionary<string, object?> { ["mood"] = "" }));
        ExpectReject("BC-21b", "mood rejects whitespace-only string",
            MakeActionJson(id: "a21b", replyTo: pending, type: "mood", time: NowUtc(),
                data: new Dictionary<string, object?> { ["mood"] = "   " }));
        ExpectAccept("BC-21c", "mood accepts non-empty string",
            MakeActionJson(id: "a21c", replyTo: pending, type: "mood", time: NowUtc(),
                data: new Dictionary<string, object?> { ["mood"] = "playful" }), "mood");

        // 22-24: speech
        ExpectReject("BC-22a", "speech rejects empty string",
            MakeActionJson(id: "a22a", replyTo: pending, type: "speech", time: NowUtc(),
                data: new Dictionary<string, object?> { ["text"] = "" }));
        ExpectReject("BC-22b", "speech rejects whitespace-only string",
            MakeActionJson(id: "a22b", replyTo: pending, type: "speech", time: NowUtc(),
                data: new Dictionary<string, object?> { ["text"] = "   " }));
        ExpectAccept("BC-23", "speech accepts exactly 160 characters",
            MakeActionJson(id: "a23", replyTo: pending, type: "speech", time: NowUtc(),
                data: new Dictionary<string, object?> { ["text"] = new string('A', 160) }), "speech");
        ExpectReject("BC-24", "speech rejects 161 characters",
            MakeActionJson(id: "a24", replyTo: pending, type: "speech", time: NowUtc(),
                data: new Dictionary<string, object?> { ["text"] = new string('A', 161) }));

        // 25-28: quiet & continue
        ExpectAccept("BC-25", "quiet accepts empty object",
            MakeActionJson(id: "a25", replyTo: pending, type: "quiet", time: NowUtc(),
                data: new Dictionary<string, object?>()), "quiet");
        ExpectReject("BC-26", "quiet rejects extra property",
            MakeActionJson(id: "a26", replyTo: pending, type: "quiet", time: NowUtc(),
                data: new Dictionary<string, object?> { ["extra"] = true }));
        ExpectAccept("BC-27", "continue accepts empty object",
            MakeActionJson(id: "a27", replyTo: pending, type: "continue", time: NowUtc(),
                data: new Dictionary<string, object?>()), "continue");
        ExpectReject("BC-28", "continue rejects extra property",
            MakeActionJson(id: "a28", replyTo: pending, type: "continue", time: NowUtc(),
                data: new Dictionary<string, object?> { ["extra"] = 1 }));

        // Missing data property
        ExpectReject("BC-29", "Missing data property rejected",
            MakeActionJson(id: "a29", replyTo: pending, type: "speech", time: NowUtc(), omitData: true));
    }

    private static T? GetPrivateField<T>(object instance, string name)
    {
        var field = instance.GetType().GetField(name, BindingFlags.Instance | BindingFlags.NonPublic);
        if (field is null) throw new MissingFieldException(instance.GetType().FullName, name);
        return (T?)field.GetValue(instance);
    }

    private static void StopPrivateTimer(AquariumView view)
    {
        var timer = GetPrivateField<DispatcherTimer>(view, "timer");
        timer?.Stop();
    }

    private static void PumpDispatcher(TimeSpan maxWait, Func<bool>? stopWhen = null)
    {
        var frame = new DispatcherFrame();
        var sw = Stopwatch.StartNew();
        var poll = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(20) };
        poll.Tick += (_, _) =>
        {
            if (sw.Elapsed >= maxWait || (stopWhen is not null && stopWhen()))
            {
                poll.Stop();
                frame.Continue = false;
            }
        };
        poll.Start();
        Dispatcher.PushFrame(frame);
    }

    private static AquariumView CreateSizedView(double width = 800, double height = 600)
    {
        var view = new AquariumView();
        view.Measure(new Size(width, height));
        view.Arrange(new Rect(0, 0, width, height));
        view.UpdateLayout();
        return view;
    }

    private static BridgeAction CreateAcceptedAction(string id, string type, object data)
    {
        var json = MakeActionJson(id: id, replyTo: "evt-rt", type: type, time: NowUtc(), data: data);
        var result = BridgeContract.ValidateAction(json, "evt-rt", new HashSet<string>(StringComparer.Ordinal));
        if (!result.Accepted || result.Action is null)
            throw new InvalidOperationException($"Failed to build valid test action: {result.Message}");
        return result.Action;
    }

    private static void RunAquariumRuntimeTests()
    {
        // RT-01: Local animation continues while ConnectionPaused = true
        var pauseView = CreateSizedView();
        pauseView.ConnectionPaused = true;
        double timeStart = GetPrivateField<double>(pauseView, "time");
        PumpDispatcher(TimeSpan.FromMilliseconds(350), () => GetPrivateField<double>(pauseView, "time") > timeStart + 0.05);
        double timeEnd = GetPrivateField<double>(pauseView, "time");
        StopPrivateTimer(pauseView);
        AssertBool(timeEnd > timeStart, "RT-01", "Local animation time advances while ConnectionPaused=true",
            $"timeStart={timeStart:F3}, timeEnd={timeEnd:F3}, ActualSize={pauseView.ActualWidth}x{pauseView.ActualHeight}");

        // RT-02..05: Swim progression & arrival for each landmark
        var targetByLandmark = new Dictionary<string, Point>(StringComparer.OrdinalIgnoreCase);
        var landmarks = new[] { "treasure chest", "treasureChest", "plants", "castle", "name sign" };
        var fishPosMethod = typeof(AquariumView).GetMethod("FishPosition", BindingFlags.Instance | BindingFlags.NonPublic)!;

        for (int i = 0; i < landmarks.Length; i++)
        {
            var lm = landmarks[i];
            var view = CreateSizedView(800, 600);
            var events = new List<string>();
            view.ExpressionChanged += (_, msg) => events.Add(msg);

            var startPos = (Point)fishPosMethod.Invoke(view, new object[] { 800.0, 600.0 })!;
            var action = CreateAcceptedAction($"rt-swim-{i}", "swim", new Dictionary<string, object?> { ["landmark"] = lm });
            view.Perform(action);

            var initialTarget = GetPrivateField<Point?>(view, "swimTarget");
            if (initialTarget is not null)
                targetByLandmark[lm] = initialTarget.Value;

            bool startedMsg = events.Any(e => e.Contains($"swimming toward the {lm}", StringComparison.OrdinalIgnoreCase));

            PumpDispatcher(TimeSpan.FromSeconds(10), () => GetPrivateField<Point?>(view, "swimTarget") is null);

            var finalTarget = GetPrivateField<Point?>(view, "swimTarget");
            var finalPos = GetPrivateField<Point?>(view, "manualFishPosition");
            bool reachedMsg = events.Any(e => e.Contains($"reached the {lm}", StringComparison.OrdinalIgnoreCase));

            double movedDist = finalPos is null ? 0 : Math.Sqrt(Math.Pow(finalPos.Value.X - startPos.X, 2) + Math.Pow(finalPos.Value.Y - startPos.Y, 2));
            double remainDist = (finalPos is not null && initialTarget is not null)
                ? Math.Sqrt(Math.Pow(initialTarget.Value.X - finalPos.Value.X, 2) + Math.Pow(initialTarget.Value.Y - finalPos.Value.Y, 2))
                : double.NaN;

            bool ok = initialTarget is not null && finalTarget is null && finalPos is not null &&
                      movedDist > 10.0 && remainDist < 5.0 && startedMsg && reachedMsg;

            AssertBool(ok, $"RT-02.{i + 1}", $"Swim converges and arrives at '{lm}'",
                $"start=({startPos.X:F1},{startPos.Y:F1}), target={(initialTarget is null ? "null" : $"({initialTarget.Value.X:F1},{initialTarget.Value.Y:F1})")}, " +
                $"final={(finalPos is null ? "null" : $"({finalPos.Value.X:F1},{finalPos.Value.Y:F1})")}, moved={movedDist:F1}px, remain={remainDist:F1}px, startedMsg={startedMsg}, reachedMsg={reachedMsg}");

            // Check post-arrival autonomous swimming lock on first landmark only
            if (i == 0 && finalTarget is null && finalPos is not null)
            {
                view.ConnectionPaused = true;
                var posAtArrival = finalPos.Value;
                PumpDispatcher(TimeSpan.FromMilliseconds(350));
                var posAfterWait = (Point)fishPosMethod.Invoke(view, new object[] { 800.0, 600.0 })!;
                var postManual = GetPrivateField<Point?>(view, "manualFishPosition");
                double drift = Math.Sqrt(Math.Pow(posAfterWait.X - posAtArrival.X, 2) + Math.Pow(posAfterWait.Y - posAtArrival.Y, 2));
                bool resumedAutonomous = postManual is null || drift > 0.5;
                AssertBool(resumedAutonomous, "RT-04", "Fish resumes autonomous local swimming after swim arrival (known R2 minor defect)",
                    $"manualFishPositionNull={postManual is null}, posAtArrival=({posAtArrival.X:F1},{posAtArrival.Y:F1}), posAfter350ms=({posAfterWait.X:F1},{posAfterWait.Y:F1}), drift={drift:F2}px");
            }

            StopPrivateTimer(view);
        }

        // RT-03: Compare castle vs name sign target coordinates
        if (targetByLandmark.TryGetValue("castle", out var castlePt) &&
            targetByLandmark.TryGetValue("name sign", out var nameSignPt))
        {
            double sep = Math.Sqrt(Math.Pow(castlePt.X - nameSignPt.X, 2) + Math.Pow(castlePt.Y - nameSignPt.Y, 2));
            AssertBool(sep > 5.0, "RT-03", "'name sign' has distinct target coordinate from 'castle' (known R2 minor defect)",
                $"castle=({castlePt.X:F1},{castlePt.Y:F1}), nameSign=({nameSignPt.X:F1},{nameSignPt.Y:F1}), separation={sep:F1}px");
        }
        else
        {
            RecordFail("RT-03", "'name sign' vs 'castle' coordinate check", "Missing captured target points.");
        }

        // RT-05: treasureChest alias matches treasure chest coordinate
        if (targetByLandmark.TryGetValue("treasure chest", out var chestPt) &&
            targetByLandmark.TryGetValue("treasureChest", out var chestAliasPt))
        {
            double diff = Math.Sqrt(Math.Pow(chestPt.X - chestAliasPt.X, 2) + Math.Pow(chestPt.Y - chestAliasPt.Y, 2));
            AssertBool(diff < 0.01, "RT-05", "'treasureChest' alias maps to same target as 'treasure chest'",
                $"treasureChest=({chestAliasPt.X:F1},{chestAliasPt.Y:F1}), treasure chest=({chestPt.X:F1},{chestPt.Y:F1}), diff={diff:F2}px");
        }

        // RT-06: mood, speech, quiet, continue actions execute cleanly
        var actView = CreateSizedView(800, 600);
        try
        {
            actView.Perform(CreateAcceptedAction("rt-mood", "mood", new Dictionary<string, object?> { ["mood"] = "excited" }));
            string? m1 = GetPrivateField<string>(actView, "mood");
            string? s1 = GetPrivateField<string>(actView, "speech");
            AssertBool(m1 == "excited" && s1 == "I feel excited.", "RT-06a", "mood action updates mood and speech",
                $"mood='{m1}', speech='{s1}'");

            actView.Perform(CreateAcceptedAction("rt-speech", "speech", new Dictionary<string, object?> { ["text"] = "Hello!" }));
            string? m2 = GetPrivateField<string>(actView, "mood");
            string? s2 = GetPrivateField<string>(actView, "speech");
            AssertBool(m2 == "happy" && s2 == "Hello!", "RT-06b", "speech action updates speech and mood",
                $"mood='{m2}', speech='{s2}'");

            actView.Perform(CreateAcceptedAction("rt-quiet", "quiet", new Dictionary<string, object?>()));
            string? m3 = GetPrivateField<string>(actView, "mood");
            string? s3 = GetPrivateField<string>(actView, "speech");
            AssertBool(m3 == "peaceful" && s3 is null, "RT-06c", "quiet action clears speech and sets peaceful mood",
                $"mood='{m3}', speech={(s3 is null ? "null" : $"'{s3}'")}");

            actView.Perform(CreateAcceptedAction("rt-cont", "continue", new Dictionary<string, object?>()));
            string? m4 = GetPrivateField<string>(actView, "mood");
            string? s4 = GetPrivateField<string>(actView, "speech");
            AssertBool(m4 == "curious" && s4 is null, "RT-06d", "continue action clears speech and sets curious mood",
                $"mood='{m4}', speech={(s4 is null ? "null" : $"'{s4}'")}");
        }
        finally
        {
            StopPrivateTimer(actView);
        }
    }
}
'@

$csprojPath = Join-Path $tempDir "HappyAquariumBridgeMilestone2Validator.csproj"
$programPath = Join-Path $tempDir "Program.cs"

[System.IO.File]::WriteAllText($csprojPath, $csprojContent, [System.Text.Encoding]::UTF8)
[System.IO.File]::WriteAllText($programPath, $programContent, [System.Text.Encoding]::UTF8)

$exitCode = 0

try {
    Write-Host ""
    Write-Host "Building isolated .NET 10 WPF validation project..." -ForegroundColor Cyan
    & dotnet build $csprojPath --nologo
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] BUILD-01: Isolated validation project failed to compile (exit $LASTEXITCODE)." -ForegroundColor Red
        $exitCode = $LASTEXITCODE
    }
    else {
        Write-Host "[PASS] BUILD-01: Actual saved Milestone 2 R2 source compiled inside isolated .NET 10 WPF validator." -ForegroundColor Green
        Write-Host ""
        Write-Host "Running automated validation checks..." -ForegroundColor Cyan
        & dotnet run --project $csprojPath --no-build --nologo
        $exitCode = $LASTEXITCODE
    }
}
finally {
    if ($KeepTempProject) {
        Write-Host ""
        Write-Host "Kept temporary project at: $tempDir" -ForegroundColor Yellow
    }
    elseif (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
        Write-Host ""
        Write-Host "Cleaned up temporary project: $tempDir"
    }
}

Write-Host ""
Write-Host "=== MANUAL VISUAL & INTERACTION CHECKLIST (Human Reviewer) ===" -ForegroundColor Cyan
Write-Host "Launch the actual built R2 app:"
Write-Host "  dotnet run --project `"$(Split-Path -Parent $resolvedSource)\HappyAquariumBridgeMilestone2.csproj`""
Write-Host ""
Write-Host "Verify each item manually:"
Write-Host "  [ ] 1. Window opens cleanly titled 'Happy's Aquarium - Bridge Milestone 2' (aquarium left, bridge panel right)."
Write-Host "  [ ] 2. Happy swims autonomously left-to-right before any bridge event is generated."
Write-Host "  [ ] 3. Click 'Generate unexpected observation' -> Event JSON populates, speech bubble shows glowing chest message."
Write-Host "  [ ] 4. Click 'Copy event' -> paste into Notepad/editor to confirm valid JSON with UTC timestamp ('Z' / '+00:00')."
Write-Host "  [ ] 5. Click 'Save event' -> confirm file saves cleanly as JSON."
Write-Host "  [ ] 6. Prepare a valid 'swim' action JSON targeting 'treasure chest' with matching replyTo and current UTC timestamp."
Write-Host "  [ ] 7. Test 'Paste action' and 'Load action', then click 'Apply action'."
Write-Host "  [ ] 8. Confirm Happy visibly swims toward the treasure chest and turns to face the travel direction."
Write-Host "  [ ] 9. Confirm arrival speech/status reads 'Happy reached the treasure chest.'."
Write-Host "  [ ] 10. Observe whether Happy stays parked at the treasure chest or resumes swimming (documents minor defect RT-04)."
Write-Host "  [ ] 11. Re-apply the same accepted action ID after generating a new event -> confirm rejected as duplicate."
Write-Host "  [ ] 12. Click 'Pause / resume connection' -> confirm Generate/Apply are blocked while paused and resume works."
Write-Host "  [ ] 13. Click 'Stop connection' -> confirm event/action boxes clear and pending event is cleared."
Write-Host "  [ ] 14. Confirm no unrequested changes (no auto-messaging, no voice, no visual redesign, no Raptor core files)."
Write-Host ""
Write-Host "Validation script finished with exit code: $exitCode"
exit $exitCode
