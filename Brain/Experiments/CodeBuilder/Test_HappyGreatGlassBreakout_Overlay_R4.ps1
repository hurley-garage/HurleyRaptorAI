param(
    [switch]$KeepTemp
)

$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$targetDirRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4'
$targetSourceRelative = "$targetDirRelative/HappyGreatGlassBreakout_Overlay_R4.cs"
$targetProjectRelative = "$targetDirRelative/HappyGreatGlassBreakout_Overlay_R4.csproj"
$baselineSourceRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
$baselineProjectRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj'

$expectedBaselineSourceHash = 'F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7'
$expectedBaselineProjectHash = '68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB'

$targetSourcePath = Join-Path $root $targetSourceRelative
$targetProjectPath = Join-Path $root $targetProjectRelative
$baselineSourcePath = Join-Path $root $baselineSourceRelative
$baselineProjectPath = Join-Path $root $baselineProjectRelative

$psPass = 0
$psFail = 0
$psInfo = 0

function Report-Check {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('PASS','FAIL','INFO')][string]$Status,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Detail
    )

    switch ($Status) {
        'PASS' { $script:psPass++ }
        'FAIL' { $script:psFail++ }
        'INFO' { $script:psInfo++ }
    }

    Write-Host "[$Status] $Name - $Detail"
}

Write-Host '=== Happy Great Glass Breakout Overlay R4 Validation ==='
Write-Host "Repository root: $root"

$dotnetVersion = (& dotnet --version) 2>&1
if ($LASTEXITCODE -eq 0) {
    Report-Check 'INFO' 'Environment.DotNetVersion' "$dotnetVersion"
} else {
    Report-Check 'FAIL' 'Environment.DotNetVersion' "dotnet --version failed: $dotnetVersion"
    exit 1
}

if (Test-Path -LiteralPath $targetSourcePath -PathType Leaf) {
    $actualTargetSourceHash = (Get-FileHash -LiteralPath $targetSourcePath -Algorithm SHA256).Hash
    Report-Check 'PASS' 'Artifact.TargetSourceExists' "$targetSourceRelative (SHA256: $actualTargetSourceHash)"
} else {
    Report-Check 'FAIL' 'Artifact.TargetSourceExists' "Missing: $targetSourceRelative"
    exit 1
}

if (Test-Path -LiteralPath $targetProjectPath -PathType Leaf) {
    $actualTargetProjectHash = (Get-FileHash -LiteralPath $targetProjectPath -Algorithm SHA256).Hash
    Report-Check 'PASS' 'Artifact.TargetProjectExists' "$targetProjectRelative (SHA256: $actualTargetProjectHash)"
} else {
    Report-Check 'FAIL' 'Artifact.TargetProjectExists' "Missing: $targetProjectRelative"
    exit 1
}

if (Test-Path -LiteralPath $baselineSourcePath -PathType Leaf) {
    $actualBaseSourceHash = (Get-FileHash -LiteralPath $baselineSourcePath -Algorithm SHA256).Hash
    if ($actualBaseSourceHash -eq $expectedBaselineSourceHash) {
        Report-Check 'PASS' 'Baseline.SourcePreserved' "SHA256 matched Iteration 3 receipt: $actualBaseSourceHash"
    } else {
        Report-Check 'FAIL' 'Baseline.SourcePreserved' "Expected $expectedBaselineSourceHash, found $actualBaseSourceHash"
    }
} else {
    Report-Check 'FAIL' 'Baseline.SourcePreserved' "Missing baseline source: $baselineSourceRelative"
}

if (Test-Path -LiteralPath $baselineProjectPath -PathType Leaf) {
    $actualBaseProjectHash = (Get-FileHash -LiteralPath $baselineProjectPath -Algorithm SHA256).Hash
    if ($actualBaseProjectHash -eq $expectedBaselineProjectHash) {
        Report-Check 'PASS' 'Baseline.ProjectPreserved' "SHA256 matched Iteration 3 receipt: $actualBaseProjectHash"
    } else {
        Report-Check 'FAIL' 'Baseline.ProjectPreserved' "Expected $expectedBaselineProjectHash, found $actualBaseProjectHash"
    }
} else {
    Report-Check 'FAIL' 'Baseline.ProjectPreserved' "Missing baseline project: $baselineProjectRelative"
}

$targetProjectText = [System.IO.File]::ReadAllText($targetProjectPath, [System.Text.Encoding]::UTF8)
if ($targetProjectText -match '<TargetFramework>net10\.0-windows</TargetFramework>' -and
    $targetProjectText -match '<UseWPF>true</UseWPF>' -and
    $targetProjectText -match '<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>' -and
    $targetProjectText -match '<Compile Include="HappyGreatGlassBreakout_Overlay_R4\.cs" />') {
    Report-Check 'PASS' 'Project.Configuration' 'net10.0-windows WPF, task-specific AssemblyName and Compile item confirmed.'
} else {
    Report-Check 'FAIL' 'Project.Configuration' 'Unexpected project configuration in HappyGreatGlassBreakout_Overlay_R4.csproj.'
}

$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$targetSourceText = [System.IO.File]::ReadAllText($targetSourcePath, $utf8Strict)

$expectedArrow = [string][char]0x2194
$expectedEmDash = [string][char]0x2014
$mojibakeArrow = ([string][char]0x00E2) + ([string][char]0x2020) + ([string][char]0x201D)
$mojibakeEmDash = ([string][char]0x00E2) + ([string][char]0x20AC) + ([string][char]0x201D)

if ($targetSourceText.Contains("Manual aquarium $expectedArrow Happy round trip") -and
    $targetSourceText.Contains("EVENT JSON $expectedEmDash give this to Happy") -and
    $targetSourceText.Contains("ACTION JSON $expectedEmDash paste Happy's answer")) {
    Report-Check 'PASS' 'Encoding.UiLabelsDEF01' 'All three Unicode UI labels match baseline.'
} else {
    $foundBadArrow = $targetSourceText.Contains($mojibakeArrow)
    $foundBadDash = $targetSourceText.Contains($mojibakeEmDash)
    Report-Check 'FAIL' 'Encoding.UiLabelsDEF01' "Mojibake detected (arrow=$foundBadArrow, emDash=$foundBadDash) in saved Overlay R4 source."
}

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ('HappyOverlayR4Validation_' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
Write-Host "Isolated temp project directory: $tempDir"

try {
    $escapedSourcePath = [System.Security.SecurityElement]::Escape($targetSourcePath)
    $harnessCsproj = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
    <StartupObject>OverlayR4TestHarness.Program</StartupObject>
    <AssemblyName>HappyOverlayR4TestHarness</AssemblyName>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$escapedSourcePath" />
    <Compile Include="Program.cs" />
  </ItemGroup>
</Project>
"@

    $harnessProgram = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Reflection;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Effects;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using HappyAquariumBridgeMilestone2;

namespace OverlayR4TestHarness;

internal static class Program
{
    private static int pass;
    private static int fail;
    private static int info;

    private static void Pass(string name, string detail)
    {
        pass++;
        Console.WriteLine($"[PASS] {name} - {detail}");
    }

    private static void Fail(string name, string detail)
    {
        fail++;
        Console.WriteLine($"[FAIL] {name} - {detail}");
    }

    private static void Info(string name, string detail)
    {
        info++;
        Console.WriteLine($"[INFO] {name} - {detail}");
    }

    private static void Check(bool condition, string name, string passDetail, string failDetail)
    {
        if (condition) Pass(name, passDetail);
        else Fail(name, failDetail);
    }

    private static void PumpDispatcher(int milliseconds)
    {
        var frame = new DispatcherFrame();
        var timer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(milliseconds) };
        timer.Tick += (_, _) =>
        {
            timer.Stop();
            frame.Continue = false;
        };
        timer.Start();
        Dispatcher.PushFrame(frame);
    }

    private static void PumpUntil(Func<bool> predicate, int timeoutMs)
    {
        var deadline = Environment.TickCount64 + timeoutMs;
        while (!predicate() && Environment.TickCount64 < deadline)
        {
            PumpDispatcher(40);
        }
    }

    private static T? GetField<T>(object target, string name)
    {
        var field = target.GetType().GetField(name, BindingFlags.Instance | BindingFlags.NonPublic);
        if (field is null)
            throw new MissingFieldException(target.GetType().FullName, name);
        return (T?)field.GetValue(target);
    }

    private static void SetField(object target, string name, object? value)
    {
        var field = target.GetType().GetField(name, BindingFlags.Instance | BindingFlags.NonPublic);
        if (field is null)
            throw new MissingFieldException(target.GetType().FullName, name);
        field.SetValue(target, value);
    }

    private static object? Invoke(object target, string name, params object[] args)
    {
        var method = target.GetType().GetMethod(name, BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public);
        if (method is null)
            throw new MissingMethodException(target.GetType().FullName, name);
        return method.Invoke(target, args);
    }

    private static string BuildActionJson(
        string version = "1.0",
        string? id = null,
        string replyTo = "evt-1",
        string source = "happy",
        string target = "happy-aquarium",
        string type = "speech",
        string? time = null,
        string dataJson = """{"text":"Hello!"}""")
    {
        id ??= Guid.NewGuid().ToString("N");
        time ??= DateTimeOffset.UtcNow.ToString("O");
        return $$"""
            {
              "version": {{JsonSerializer.Serialize(version)}},
              "id": {{JsonSerializer.Serialize(id)}},
              "replyTo": {{JsonSerializer.Serialize(replyTo)}},
              "source": {{JsonSerializer.Serialize(source)}},
              "target": {{JsonSerializer.Serialize(target)}},
              "type": {{JsonSerializer.Serialize(type)}},
              "time": {{JsonSerializer.Serialize(time)}},
              "data": {{dataJson}}
            }
            """;
    }

    [STAThread]
    public static int Main()
    {
        var app = Application.Current ?? new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
        _ = app;

        Console.WriteLine("--- Harness Tests (Compiled Actual Saved Overlay R4 Source) ---");

        RunBridgeTests();
        RunAquariumTests();
        RunOverlayPropertyAndBoundsTests();
        RunOverlayRenderTransparencyTests();
        RunMainWindowLifecycleTests();
        RunMainWindowUiEncodingTest();

        Console.WriteLine($"--- Harness Summary: {pass} PASS, {fail} FAIL, {info} INFO ---");
        return fail == 0 ? 0 : 2;
    }

    private static void RunBridgeTests()
    {
        var evt = BridgeContract.CreateGreetingEvent();
        Check(evt.Version == "1.0", "Bridge.EventVersion", "1.0", evt.Version);
        Check(!string.IsNullOrWhiteSpace(evt.Id), "Bridge.EventId", evt.Id, "empty id");
        Check(evt.Source == "happy-aquarium" && evt.Target == "happy", "Bridge.EventRouting", $"{evt.Source}->{evt.Target}", $"{evt.Source}->{evt.Target}");
        Check(evt.Type == "observation", "Bridge.EventType", evt.Type, evt.Type);
        Check(DateTimeOffset.TryParse(evt.Time, null, System.Globalization.DateTimeStyles.RoundtripKind, out var evtTs) && evtTs.Offset == TimeSpan.Zero,
            "Bridge.EventTimestampUtc", evt.Time, evt.Time);

        var accepted = new HashSet<string>(StringComparer.Ordinal);
        var validCases = new[]
        {
            ("swim.castle", "swim", """{"landmark":"castle"}"""),
            ("swim.treasureChest", "swim", """{"landmark":"treasureChest"}"""),
            ("swim.treasure_chest", "SWIM", """{"landmark":"treasure chest"}"""),
            ("swim.plants", "swim", """{"landmark":"plants"}"""),
            ("swim.nameSign", "swim", """{"landmark":"name sign"}"""),
            ("mood.happy", "mood", """{"mood":"happy"}"""),
            ("speech.len1", "speech", """{"text":"A"}"""),
            ("speech.len160", "speech", JsonSerializer.Serialize(new { text = new string('H', 160) })),
            ("quiet.empty", "quiet", "{}"),
            ("continue.empty", "continue", "{}")
        };

        foreach (var (label, type, data) in validCases)
        {
            var r = BridgeContract.ValidateAction(BuildActionJson(type: type, dataJson: data), "evt-1", accepted);
            Check(r.Accepted && r.Action is not null && r.Action.Type == type.ToLowerInvariant(),
                $"Bridge.Valid.{label}", r.Message, r.Message);
        }

        const string dupId = "dup-id-1";
        accepted.Add(dupId);

        var invalidCases = new[]
        {
            ("empty", ""),
            ("whitespace", "   "),
            ("malformedJson", "{bad json"),
            ("nullLiteral", "null"),
            ("wrongVersion", BuildActionJson(version: "2.0")),
            ("blankId", BuildActionJson(id: "  ")),
            ("duplicateId", BuildActionJson(id: dupId)),
            ("wrongReplyTo", BuildActionJson(replyTo: "evt-other")),
            ("wrongSource", BuildActionJson(source: "unknown")),
            ("wrongTarget", BuildActionJson(target: "other")),
            ("unsupportedType", BuildActionJson(type: "dance", dataJson: "{}")),
            ("futureTimestamp", BuildActionJson(time: DateTimeOffset.UtcNow.AddMinutes(10).ToString("O"))),
            ("staleTimestamp", BuildActionJson(time: DateTimeOffset.UtcNow.AddHours(-25).ToString("O"))),
            ("nonUtcTimestamp", BuildActionJson(time: DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(2)).ToString("O"))),
            ("invalidLandmark", BuildActionJson(type: "swim", dataJson: """{"landmark":"volcano"}""")),
            ("blankMood", BuildActionJson(type: "mood", dataJson: """{"mood":"   "}""")),
            ("blankSpeech", BuildActionJson(type: "speech", dataJson: """{"text":"   "}""")),
            ("speechLen161", BuildActionJson(type: "speech", dataJson: JsonSerializer.Serialize(new { text = new string('H', 161) }))),
            ("quietExtraProp", BuildActionJson(type: "quiet", dataJson: """{"extra":1}""")),
            ("continueExtraProp", BuildActionJson(type: "continue", dataJson: """{"extra":true}""")),
            ("dataArray", BuildActionJson(type: "quiet", dataJson: "[]"))
        };

        foreach (var (label, json) in invalidCases)
        {
            var r = BridgeContract.ValidateAction(json, "evt-1", accepted);
            Check(!r.Accepted, $"Bridge.Invalid.{label}", r.Message, $"Unexpectedly accepted {label}");
        }

        var store = new BridgeFileStore();
        var tempFile = Path.Combine(Path.GetTempPath(), $"happy_r4_store_{Guid.NewGuid():N}.json");
        try
        {
            var serialized = BridgeContract.Serialize(evt);
            store.Save(tempFile, serialized);
            var loaded = store.Load(tempFile);
            Check(loaded == serialized, "Bridge.FileStoreRoundTrip", "Saved and loaded JSON identically.", "Loaded JSON differed.");
        }
        finally
        {
            if (File.Exists(tempFile)) File.Delete(tempFile);
        }
    }

    private static void RunAquariumTests()
    {
        var view = new AquariumView();
        view.Measure(new Size(455, 560));
        view.Arrange(new Rect(0, 0, 455, 560));
        view.UpdateLayout();

        var obsMessage = "";
        view.ExpressionChanged += (_, msg) => obsMessage = msg;
        view.ShowObservation();
        Check(obsMessage.Contains("treasure chest", StringComparison.OrdinalIgnoreCase),
            "Aquarium.ShowObservation", obsMessage, $"Unexpected message: {obsMessage}");

        var swimJson = BuildActionJson(type: "swim", dataJson: """{"landmark":"plants"}""");
        var swimResult = BridgeContract.ValidateAction(swimJson, "evt-1", new HashSet<string>(StringComparer.Ordinal));
        var reached = false;
        view.ExpressionChanged += (_, msg) =>
        {
            if (msg.Contains("reached the plants", StringComparison.OrdinalIgnoreCase))
                reached = true;
        };
        view.Perform(swimResult.Action!);
        PumpUntil(() => reached, 5000);
        Check(reached, "Aquarium.SwimArrivalAtMinWidth", "Happy reached plants at 455x560 canvas.", "Did not reach plants within 5s.");

        view.StopAnimation();
        var t = GetField<DispatcherTimer>(view, "timer");
        Check(t is not null && !t.IsEnabled, "Aquarium.StopAnimation", "DispatcherTimer stopped cleanly.", "Timer remained enabled.");
    }

    private static void RunOverlayPropertyAndBoundsTests()
    {
        var overlay = new DesktopOverlay(reducedMotion: false);
        try
        {
            Check(overlay.Width == 300 && overlay.Height == 280, "Overlay.Dimensions", "300x280", $"{overlay.Width}x{overlay.Height}");
            Check(overlay.WindowStyle == WindowStyle.None, "Overlay.WindowStyle", "None", overlay.WindowStyle.ToString());
            Check(overlay.AllowsTransparency, "Overlay.AllowsTransparency", "true", "false");
            Check(overlay.Background == Brushes.Transparent, "Overlay.Background", "Transparent", overlay.Background?.ToString() ?? "null");
            Check(!overlay.ShowInTaskbar, "Overlay.ShowInTaskbar", "false", "true");
            Check(overlay.Topmost, "Overlay.Topmost", "true", "false");
            Check(overlay.ResizeMode == ResizeMode.NoResize, "Overlay.ResizeMode", "NoResize", overlay.ResizeMode.ToString());
            Check(!overlay.ShowActivated, "Overlay.ShowActivated", "false", "true");

            var root = overlay.Content as Grid;
            Check(root is not null && root.Background == Brushes.Transparent, "Overlay.RootGridTransparent", "Transparent Grid", "Missing/opaque Grid");

            var fish = GetField<AquariumView>(overlay, "fish")!;
            Check(fish.DesktopMode, "Overlay.FishDesktopMode", "true", "false");
            Check(!fish.ReducedMotion, "Overlay.FishReducedMotionFalse", "false", "true");
            Check(!fish.IsHitTestVisible, "Overlay.FishNonInteractive", "IsHitTestVisible=false", "IsHitTestVisible=true");

            Button? returnHome = null;
            foreach (var child in root!.Children)
            {
                if (child is Button b && Equals(b.Content, "RETURN HOME"))
                    returnHome = b;
            }
            Check(returnHome is not null, "Overlay.ReturnHomeButton", "RETURN HOME found", "RETURN HOME missing");
            if (returnHome is not null)
            {
                Check(returnHome.Margin.Bottom >= 18, "Overlay.ReturnHomeGlowMargin", $"Bottom margin={returnHome.Margin.Bottom}", $"Bottom margin={returnHome.Margin.Bottom}");
                var eff = returnHome.Effect as DropShadowEffect;
                Check(eff is not null && eff.Color == Colors.Gold && eff.BlurRadius == 18 && eff.ShadowDepth == 0,
                    "Overlay.ReturnHomeGlowEffect",
                    eff is null ? "null" : $"Color={eff.Color}, Blur={eff.BlurRadius}, Depth={eff.ShadowDepth}",
                    "Missing or unexpected DropShadowEffect");
            }

            var workArea = SystemParameters.WorkArea;
            Invoke(overlay, "PositionAtSafeDesktopPoint");
            Check(overlay.Left >= workArea.Left && overlay.Top >= workArea.Top &&
                  overlay.Left + overlay.Width <= workArea.Right + 0.01 &&
                  overlay.Top + overlay.Height <= workArea.Bottom + 0.01,
                "Overlay.InitialPositionInWorkArea",
                $"({overlay.Left:F1}, {overlay.Top:F1}) in {workArea}",
                $"({overlay.Left:F1}, {overlay.Top:F1}) outside {workArea}");

            var minMargin = 12.0;
            var allInBounds = true;
            var maxOverflow = 0.0;
            for (var i = 0; i < 200; i++)
            {
                Invoke(overlay, "SetNextTarget");
                var target = GetField<Point>(overlay, "target");
                var overLeft = Math.Max(0, (workArea.Left + minMargin) - target.X);
                var overTop = Math.Max(0, (workArea.Top + minMargin) - target.Y);
                var overRight = Math.Max(0, (target.X + overlay.Width + minMargin) - workArea.Right);
                var overBottom = Math.Max(0, (target.Y + overlay.Height + minMargin) - workArea.Bottom);
                var worst = Math.Max(Math.Max(overLeft, overTop), Math.Max(overRight, overBottom));
                maxOverflow = Math.Max(maxOverflow, worst);
                if (worst > 0.01) allInBounds = false;
            }
            Check(allInBounds, "Overlay.RandomTargetsWithinWorkArea", $"200/200 targets within safe WorkArea margin (workArea={workArea}).", $"Max overflow={maxOverflow:F2} px.");

            SetField(overlay, "target", new Point(overlay.Left - 100, overlay.Top));
            Invoke(overlay, "MoveGently");
            Check(fish.FacingDirection == -1, "Overlay.FacingLeftWhenMovingLeft", "FacingDirection=-1", $"FacingDirection={fish.FacingDirection}");

            SetField(overlay, "target", new Point(overlay.Left + 100, overlay.Top));
            Invoke(overlay, "MoveGently");
            Check(fish.FacingDirection == 1, "Overlay.FacingRightWhenMovingRight", "FacingDirection=1", $"FacingDirection={fish.FacingDirection}");

            var minX = double.MaxValue;
            var maxX = double.MinValue;
            var minY = double.MaxValue;
            var maxY = double.MinValue;
            for (var t = 0.0; t <= 100.0; t += 0.25)
            {
                SetField(fish, "time", t);
                var p = (Point)Invoke(fish, "FishPosition", 300.0, 280.0)!;
                minX = Math.Min(minX, p.X);
                maxX = Math.Max(maxX, p.X);
                minY = Math.Min(minY, p.Y);
                maxY = Math.Max(maxY, p.Y);
            }
            Check(minX >= 137.9 && maxX <= 162.1 && minY >= 94.9 && maxY <= 105.1,
                "Overlay.DesktopFishPositionBounds",
                $"x=[{minX:F1}..{maxX:F1}], y=[{minY:F1}..{maxY:F1}]",
                $"Out of range: x=[{minX:F1}..{maxX:F1}], y=[{minY:F1}..{maxY:F1}]");
            Check(minX - 126 >= 0 && maxX + 126 <= 300 && minY - 88 >= 0 && maxY + 88 <= 222,
                "Overlay.DesktopSpriteClearance",
                "Tail/glow stay within 300x280 and clear above RETURN HOME (y=222).",
                "Sprite extent clips window or overlaps RETURN HOME.");

            var moveTimer = GetField<DispatcherTimer>(overlay, "movementTimer")!;
            Check(!moveTimer.IsEnabled, "Overlay.MovementTimerStoppedBeforeLoaded", "Not started before Loaded.", "Started prematurely before Loaded.");
        }
        finally
        {
            overlay.Close();
        }

        var reducedOverlay = new DesktopOverlay(reducedMotion: true);
        try
        {
            var rFish = GetField<AquariumView>(reducedOverlay, "fish")!;
            Check(rFish.ReducedMotion, "Overlay.ReducedMotionPropagated", "fish.ReducedMotion=true", "fish.ReducedMotion=false");
        }
        finally
        {
            reducedOverlay.Close();
        }
    }

    private static void RunOverlayRenderTransparencyTests()
    {
        byte SampleAlpha(bool desktopMode, int px, int py)
        {
            var view = new AquariumView { DesktopMode = desktopMode };
            view.Measure(new Size(300, 280));
            view.Arrange(new Rect(0, 0, 300, 280));
            view.UpdateLayout();

            var dv = new DrawingVisual();
            using (var dc = dv.RenderOpen())
            {
                Invoke(view, "OnRender", dc);
            }
            var rtb = new RenderTargetBitmap(300, 280, 96, 96, PixelFormats.Pbgra32);
            rtb.Render(dv);
            var pixels = new byte[300 * 280 * 4];
            rtb.CopyPixels(pixels, 300 * 4, 0);
            view.StopAnimation();
            return pixels[(py * 300 + px) * 4 + 3];
        }

        var desktopCornerAlpha = SampleAlpha(true, 5, 5);
        var desktopBottomAlpha = SampleAlpha(true, 5, 270);
        var desktopChestAreaAlpha = SampleAlpha(true, 250, 215);
        var desktopCenterAlpha = SampleAlpha(true, 150, 100);
        var aquariumCornerAlpha = SampleAlpha(false, 5, 5);

        Check(desktopCornerAlpha == 0 && desktopBottomAlpha == 0 && desktopChestAreaAlpha == 0,
            "Render.DesktopModeTransparentBackground",
            $"Alphas: corner={desktopCornerAlpha}, bottom={desktopBottomAlpha}, chestArea={desktopChestAreaAlpha}",
            $"Opaque background leaked: corner={desktopCornerAlpha}, bottom={desktopBottomAlpha}, chestArea={desktopChestAreaAlpha}");
        Check(desktopCenterAlpha > 0,
            "Render.DesktopModeFishVisible",
            $"Center fish pixel alpha={desktopCenterAlpha}",
            "Center fish pixel alpha was 0.");
        Check(aquariumCornerAlpha == 255,
            "Render.AquariumModeOpaqueWater",
            $"Aquarium corner alpha={aquariumCornerAlpha}",
            $"Unexpected aquarium corner alpha={aquariumCornerAlpha}");
    }

    private static void RunMainWindowLifecycleTests()
    {
        var main = new MainWindow();
        try
        {
            main.Show();
            PumpDispatcher(100);

            var root = (Grid)main.Content;
            var side = (Border)root.Children[1];
            Check(side.Child is ScrollViewer sv && sv.VerticalScrollBarVisibility == ScrollBarVisibility.Auto,
                "MainWindow.SidePanelScrollable", "ScrollViewer Auto confirmed.", "Side panel missing ScrollViewer.");

            var leaveBtn = GetField<Button>(main, "leaveAquariumButton")!;
            Check(leaveBtn.IsEnabled, "MainWindow.LeaveButtonInitiallyEnabled", "Enabled=true", "Enabled=false");

            Invoke(main, "LeaveForDesktop");
            var overlay1 = GetField<DesktopOverlay>(main, "desktopOverlay")!;
            Check(overlay1 is not null && overlay1.IsVisible, "Lifecycle.LeaveShowsOverlay", "Overlay visible.", "Overlay not visible.");
            Check(!main.IsVisible, "Lifecycle.LeaveHidesAquarium", "MainWindow hidden.", "MainWindow remained visible.");
            Check(!leaveBtn.IsEnabled, "Lifecycle.LeaveDisablesButton", "Button disabled.", "Button stayed enabled.");

            var startPos = new Point(overlay1!.Left, overlay1.Top);
            PumpDispatcher(350);
            var endPos = new Point(overlay1.Left, overlay1.Top);
            var moved = Math.Sqrt(Math.Pow(endPos.X - startPos.X, 2) + Math.Pow(endPos.Y - startPos.Y, 2));
            Check(moved > 0.5, "Lifecycle.OverlayMovesLive", $"Moved {moved:F2} px from ({startPos.X:F1},{startPos.Y:F1}) to ({endPos.X:F1},{endPos.Y:F1}).", $"Did not move ({moved:F2} px).");

            var overlay1Fish = GetField<AquariumView>(overlay1, "fish")!;
            var overlay1FishTimer = GetField<DispatcherTimer>(overlay1Fish, "timer")!;
            var overlay1MoveTimer = GetField<DispatcherTimer>(overlay1, "movementTimer")!;

            Invoke(main, "LeaveForDesktop");
            var sameOverlay = GetField<DesktopOverlay>(main, "desktopOverlay");
            Check(ReferenceEquals(overlay1, sameOverlay), "Lifecycle.DoubleLeaveGuarded", "Existing overlay retained.", "Created duplicate overlay.");

            Invoke(main, "ReturnHomeFromDesktop");
            PumpDispatcher(60);
            Check(GetField<DesktopOverlay>(main, "desktopOverlay") is null, "Lifecycle.ReturnClearsOverlayRef", "desktopOverlay=null", "desktopOverlay remained set.");
            Check(main.IsVisible, "Lifecycle.ReturnRestoresAquarium", "MainWindow visible.", "MainWindow stayed hidden.");
            Check(leaveBtn.IsEnabled, "Lifecycle.ReturnReenablesButton", "Button enabled.", "Button stayed disabled.");
            Check(!overlay1MoveTimer.IsEnabled && !overlay1FishTimer.IsEnabled,
                "Lifecycle.ReturnStopsBothTimers", "movementTimer and fish timer stopped.",
                $"Timers still active (move={overlay1MoveTimer.IsEnabled}, fish={overlay1FishTimer.IsEnabled}).");

            Invoke(main, "LeaveForDesktop");
            var overlay2 = GetField<DesktopOverlay>(main, "desktopOverlay")!;
            var overlay2Fish = GetField<AquariumView>(overlay2, "fish")!;
            var overlay2FishTimer = GetField<DispatcherTimer>(overlay2Fish, "timer")!;
            var overlay2MoveTimer = GetField<DispatcherTimer>(overlay2, "movementTimer")!;
            overlay2.Close();
            PumpDispatcher(60);
            Check(GetField<DesktopOverlay>(main, "desktopOverlay") is null && main.IsVisible && leaveBtn.IsEnabled,
                "Lifecycle.ExternalOverlayCloseRestoresAquarium", "MainWindow restored cleanly.", "Failed to restore after overlay close.");
            Check(!overlay2MoveTimer.IsEnabled && !overlay2FishTimer.IsEnabled,
                "Lifecycle.ExternalCloseStopsBothTimers", "Both timers stopped.", "Timer leak after external overlay close.");
        }
        finally
        {
            if (main.IsVisible || main.IsLoaded) main.Close();
        }

        var main2 = new MainWindow();
        try
        {
            main2.Show();
            PumpDispatcher(80);
            Invoke(main2, "LeaveForDesktop");
            var overlay3 = GetField<DesktopOverlay>(main2, "desktopOverlay")!;
            var overlay3Fish = GetField<AquariumView>(overlay3, "fish")!;
            var overlay3FishTimer = GetField<DispatcherTimer>(overlay3Fish, "timer")!;
            var overlay3MoveTimer = GetField<DispatcherTimer>(overlay3, "movementTimer")!;

            Exception? closeEx = null;
            try
            {
                main2.Close();
                PumpDispatcher(60);
            }
            catch (Exception ex)
            {
                closeEx = ex;
            }
            Check(closeEx is null, "Lifecycle.CloseHiddenMainWindowSafe", "No exception when closing hidden MainWindow.", closeEx?.ToString() ?? "exception");
            Check(GetField<DesktopOverlay>(main2, "desktopOverlay") is null && !overlay3.IsVisible,
                "Lifecycle.CloseHiddenMainWindowClosesOverlay", "Active overlay closed cleanly.", "Overlay remained open.");
            Check(!overlay3MoveTimer.IsEnabled && !overlay3FishTimer.IsEnabled,
                "Lifecycle.CloseHiddenMainWindowStopsTimers", "Both overlay timers stopped.", "Timer stayed enabled.");
        }
        finally
        {
            try { main2.Close(); } catch { }
        }
    }

    private static void RunMainWindowUiEncodingTest()
    {
        var main = new MainWindow();
        try
        {
            var root = (Grid)main.Content;
            var side = (Border)root.Children[1];
            var sv = (ScrollViewer)side.Child;
            var panel = (StackPanel)sv.Content;

            var texts = new List<string>();
            foreach (var child in panel.Children)
            {
                if (child is TextBlock tb) texts.Add(tb.Text);
            }

            var hasSubtitle = texts.Contains("Manual aquarium \u2194 Happy round trip");
            var hasEventHdr = texts.Contains("EVENT JSON \u2014 give this to Happy");
            var hasActionHdr = texts.Contains("ACTION JSON \u2014 paste Happy's answer");
            Check(hasSubtitle && hasEventHdr && hasActionHdr,
                "MainWindow.UiLabelEncodingDEF01",
                "All three Unicode labels render accurately.",
                $"Mojibake present in UI labels: {string.Join(" | ", texts.FindAll(s => s.Contains("aquarium") || s.Contains("EVENT JSON") || s.Contains("ACTION JSON")))}");
        }
        finally
        {
            main.Close();
        }
    }
}
'@

    $harnessCsprojPath = Join-Path $tempDir 'HappyOverlayR4TestHarness.csproj'
    $harnessProgramPath = Join-Path $tempDir 'Program.cs'
    [System.IO.File]::WriteAllText($harnessCsprojPath, $harnessCsproj, [System.Text.Encoding]::UTF8)
    [System.IO.File]::WriteAllText($harnessProgramPath, $harnessProgram, [System.Text.Encoding]::UTF8)

    Write-Host 'Building isolated .NET 10 WPF test harness against actual saved Overlay R4 source...'
    $buildOutput = (& dotnet build $harnessCsprojPath --nologo 2>&1 | Out-String)
    Write-Host $buildOutput
    if ($LASTEXITCODE -eq 0) {
        Report-Check 'PASS' 'Build.IsolatedTempProject' 'Compiled actual saved HappyGreatGlassBreakout_Overlay_R4.cs with 0 errors.'
    } else {
        Report-Check 'FAIL' 'Build.IsolatedTempProject' "dotnet build failed with exit code $LASTEXITCODE."
        exit 1
    }

    Write-Host 'Running isolated test harness...'
    $runOutput = (& dotnet run --project $harnessCsprojPath --no-build 2>&1 | Out-String)
    Write-Host $runOutput
    if ($LASTEXITCODE -eq 0) {
        Report-Check 'PASS' 'Harness.ExitCode' 'Harness returned exit code 0.'
    } else {
        Report-Check 'FAIL' 'Harness.ExitCode' "Harness returned exit code $LASTEXITCODE (see individual FAIL lines above)."
    }
}
finally {
    if (-not $KeepTemp -and (Test-Path -LiteralPath $tempDir)) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Cleaned up isolated temp directory: $tempDir"
    }
}

Write-Host ''
Write-Host "=== PowerShell-Level Summary: $psPass PASS, $psFail FAIL, $psInfo INFO ==="
Write-Host ''
Write-Host '=== MANUAL VISUAL AND INTERACTION CHECKS (REQUIRED) ==='
Write-Host 'Run the actual application from the repository root:'
Write-Host "  dotnet run --project $targetProjectRelative"
Write-Host '1. [ ] Confirm Happy appears in the aquarium with restored fins, body shading, belly, eye highlight, smile, water, sand, and chest.'
Write-Host '2. [ ] Confirm whether the three UI labels show mojibake (DEF-01) instead of <-> and em-dash.'
Write-Host '3. [ ] Resize window to minimum size (820x600) and confirm the side panel scrolls cleanly with no clipped controls.'
Write-Host '4. [ ] Click "Leave aquarium for desktop": confirm the aquarium window hides and Happy appears over the actual Windows desktop.'
Write-Host '5. [ ] Confirm the overlay background is fully transparent (no blue tank, sand bar, chest, border, or black box).'
Write-Host '6. [ ] Watch Happy glide gently across the desktop, staying inside the Windows work area (not behind the taskbar or offscreen).'
Write-Host '7. [ ] Confirm Happy faces left when moving left and right when moving right, with tail and glow unclipped.'
Write-Host '8. [ ] Confirm the glowing gold "RETURN HOME" button is clear, unclipped, and separated below Happy.'
Write-Host '9. [ ] Click "RETURN HOME": confirm the overlay closes immediately and the aquarium window restores with "Leave aquarium for desktop" re-enabled.'
Write-Host '10. [ ] Repeat Leave -> close the hidden aquarium window via taskbar/Alt+F4: confirm clean exit with no crash or lingering overlay.'
Write-Host '11. [ ] Optional: note whether moving Happy remains calm and nonintrusive during everyday desktop work.'
Write-Host 'Deferred (not failed): RT-03, RT-04, naive timestamp portability, remaining aquarium scenery, full release acceptance.'
