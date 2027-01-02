$ErrorActionPreference = 'Stop'

$scriptDir = [System.IO.Path]::GetFullPath($PSScriptRoot)
$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $scriptDir '..\..\..'))

$targetDirRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1'
$targetSourceRelative = "$targetDirRelative/HappyGreatGlassBreakout_BubblePortal_R1.cs"
$targetProjectRelative = "$targetDirRelative/HappyGreatGlassBreakout_BubblePortal_R1.csproj"

$baselineDirRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4'
$baselineSourceRelative = "$baselineDirRelative/HappyGreatGlassBreakout_Overlay_R4.cs"
$baselineProjectRelative = "$baselineDirRelative/HappyGreatGlassBreakout_Overlay_R4.csproj"

$patchV1Relative = 'Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1'
$patchV2Relative = 'Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1'
$patchV3Relative = 'Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1'
$patchV4Relative = 'Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1'

$expectedBaselineSourceHash = 'D8E62D9C0D30FE0463206D6FA8F9BAA5F8ADDCB5623EA95DD98D449993F9BCBC'
$expectedBaselineProjectHash = '72D0DE497039C06FC7B946F54D3E1F60034526C4C2D89EC58E2554A9C19E5223'

$targetSourcePath = Join-Path $repoRoot $targetSourceRelative
$targetProjectPath = Join-Path $repoRoot $targetProjectRelative
$baselineSourcePath = Join-Path $repoRoot $baselineSourceRelative
$baselineProjectPath = Join-Path $repoRoot $baselineProjectRelative

$psPass = 0
$psFail = 0
$psInfo = 0

function Record-Result([string] $status, [string] $name, [string] $detail) {
    if ($status -eq 'PASS') {
        $script:psPass++
    } elseif ($status -eq 'FAIL') {
        $script:psFail++
    } else {
        $script:psInfo++
    }
    Write-Host "[$status] $name - $detail"
}

Write-Host '========================================================================'
Write-Host "Happy's Great Glass Breakout - Bubble Portal R1 Validation Script"
Write-Host "Repository Root: $repoRoot"
Write-Host '========================================================================'

$dotnetVersion = (& dotnet --version 2>&1)
if ($LASTEXITCODE -eq 0) {
    Record-Result 'INFO' 'Environment.DotNetVersion' "$dotnetVersion"
} else {
    Record-Result 'FAIL' 'Environment.DotNetVersion' "dotnet CLI unavailable: $dotnetVersion"
}

if (Test-Path -LiteralPath $targetSourcePath -PathType Leaf) {
    $targetSourceHash = (Get-FileHash -LiteralPath $targetSourcePath -Algorithm SHA256).Hash
    Record-Result 'PASS' 'Artifact.TargetSourceExists' "$targetSourceRelative (SHA256=$targetSourceHash)"
} else {
    Record-Result 'FAIL' 'Artifact.TargetSourceExists' "Missing $targetSourceRelative"
}

if (Test-Path -LiteralPath $targetProjectPath -PathType Leaf) {
    $targetProjectHash = (Get-FileHash -LiteralPath $targetProjectPath -Algorithm SHA256).Hash
    Record-Result 'PASS' 'Artifact.TargetProjectExists' "$targetProjectRelative (SHA256=$targetProjectHash)"
} else {
    Record-Result 'FAIL' 'Artifact.TargetProjectExists' "Missing $targetProjectRelative"
}

if (Test-Path -LiteralPath $baselineSourcePath -PathType Leaf) {
    $actualBaselineSourceHash = (Get-FileHash -LiteralPath $baselineSourcePath -Algorithm SHA256).Hash
    if ($actualBaselineSourceHash -eq $expectedBaselineSourceHash) {
        Record-Result 'PASS' 'Baseline.R4SourcePreserved' "SHA256 matched $expectedBaselineSourceHash"
    } else {
        Record-Result 'FAIL' 'Baseline.R4SourcePreserved' "Expected $expectedBaselineSourceHash, found $actualBaselineSourceHash"
    }
} else {
    Record-Result 'FAIL' 'Baseline.R4SourcePreserved' "Missing $baselineSourceRelative"
}

if (Test-Path -LiteralPath $baselineProjectPath -PathType Leaf) {
    $actualBaselineProjectHash = (Get-FileHash -LiteralPath $baselineProjectPath -Algorithm SHA256).Hash
    if ($actualBaselineProjectHash -eq $expectedBaselineProjectHash) {
        Record-Result 'PASS' 'Baseline.R4ProjectPreserved' "SHA256 matched $expectedBaselineProjectHash"
    } else {
        Record-Result 'FAIL' 'Baseline.R4ProjectPreserved' "Expected $expectedBaselineProjectHash, found $actualBaselineProjectHash"
    }
} else {
    Record-Result 'FAIL' 'Baseline.R4ProjectPreserved' "Missing $baselineProjectRelative"
}

foreach ($patchRel in @($patchV1Relative, $patchV2Relative, $patchV3Relative, $patchV4Relative)) {
    $patchFull = Join-Path $repoRoot $patchRel
    if (Test-Path -LiteralPath $patchFull -PathType Leaf) {
        Record-Result 'INFO' 'Artifact.PatchPreserved' "$patchRel"
    } else {
        Record-Result 'INFO' 'Artifact.PatchMissing' "$patchRel not found at expected path"
    }
}

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

if (Test-Path -LiteralPath $targetProjectPath -PathType Leaf) {
    $csprojText = [System.IO.File]::ReadAllText($targetProjectPath, [System.Text.Encoding]::UTF8)
    $expectedTokens = @(
        '<OutputType>WinExe</OutputType>',
        '<TargetFramework>net10.0-windows</TargetFramework>',
        '<UseWPF>true</UseWPF>',
        '<Nullable>enable</Nullable>',
        '<ImplicitUsings>enable</ImplicitUsings>',
        '<AssemblyName>HappyGreatGlassBreakout_BubblePortal_R1</AssemblyName>',
        '<RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>',
        '<EnableDefaultCompileItems>false</EnableDefaultCompileItems>',
        '<Compile Include="HappyGreatGlassBreakout_BubblePortal_R1.cs" />'
    )
    $missingTokens = @()
    foreach ($token in $expectedTokens) {
        if ($csprojText.IndexOf($token, [System.StringComparison]::Ordinal) -lt 0) {
            $missingTokens += $token
        }
    }
    if ($missingTokens.Count -eq 0) {
        Record-Result 'PASS' 'Project.Configuration' 'All required net10.0-windows WPF tags verified.'
    } else {
        Record-Result 'FAIL' 'Project.Configuration' ("Missing tags: " + ($missingTokens -join '; '))
    }
}

if (Test-Path -LiteralPath $targetSourcePath -PathType Leaf) {
    $rawSource = [System.IO.File]::ReadAllText($targetSourcePath, [System.Text.Encoding]::UTF8)
    $mojibakeArrow = [string]([char]0x00E2) + [char]0x2020 + [char]0x201D
    $mojibakeEmDash = [string]([char]0x00E2) + [char]0x20AC + [char]0x201D
    $hasArrow = $rawSource.Contains($mojibakeArrow)
    $hasEmDash = $rawSource.Contains($mojibakeEmDash)
    if ($hasArrow -or $hasEmDash) {
        Record-Result 'FAIL' 'Encoding.UiLabelsDEF01' "Inherited DEF-01 mojibake detected (arrow=$hasArrow, emDash=$hasEmDash) in saved BubblePortal R1 source."
    } else {
        Record-Result 'PASS' 'Encoding.UiLabelsDEF01' 'No DEF-01 mojibake sequences detected.'
    }
}

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("HappyBubblePortalR1Validation_" + [Guid]::NewGuid().ToString('N'))
$harnessExitCode = -1

try {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

    if (-not (Test-Path -LiteralPath $targetSourcePath -PathType Leaf)) {
        throw "Cannot build isolated validation project without target source: $targetSourcePath"
    }

    $escapedSourcePath = [System.Security.SecurityElement]::Escape($targetSourcePath)
    $tempCsproj = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
    <StartupObject>BubblePortalR1TestHarness.Program</StartupObject>
    <AssemblyName>HappyBubblePortalR1TestHarness</AssemblyName>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$escapedSourcePath" Link="HappyGreatGlassBreakout_BubblePortal_R1.cs" />
    <Compile Include="Program.cs" />
  </ItemGroup>
</Project>
"@

    $programCs = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Effects;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using HappyAquariumBridgeMilestone2;

namespace BubblePortalR1TestHarness;

internal static class Program
{
    private static int _pass;
    private static int _fail;
    private static int _info;

    private static void Pass(string name, string detail)
    {
        _pass++;
        Console.WriteLine($"[PASS] {name} - {detail}");
    }

    private static void Fail(string name, string detail)
    {
        _fail++;
        Console.WriteLine($"[FAIL] {name} - {detail}");
    }

    private static void Info(string name, string detail)
    {
        _info++;
        Console.WriteLine($"[INFO] {name} - {detail}");
    }

    private static void Check(bool condition, string name, string passDetail, string failDetail)
    {
        if (condition)
            Pass(name, passDetail);
        else
            Fail(name, failDetail);
    }

    private static T GetField<T>(object target, string fieldName)
    {
        var type = target.GetType();
        while (type is not null)
        {
            var field = type.GetField(fieldName, BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.DeclaredOnly);
            if (field is not null)
                return (T)field.GetValue(target)!;
            type = type.BaseType;
        }
        throw new MissingFieldException(target.GetType().FullName, fieldName);
    }

    private static object? GetNullableField(object target, string fieldName)
    {
        var type = target.GetType();
        while (type is not null)
        {
            var field = type.GetField(fieldName, BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.DeclaredOnly);
            if (field is not null)
                return field.GetValue(target);
            type = type.BaseType;
        }
        throw new MissingFieldException(target.GetType().FullName, fieldName);
    }

    private static void SetField(object target, string fieldName, object? value)
    {
        var type = target.GetType();
        while (type is not null)
        {
            var field = type.GetField(fieldName, BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.DeclaredOnly);
            if (field is not null)
            {
                field.SetValue(target, value);
                return;
            }
            type = type.BaseType;
        }
        throw new MissingFieldException(target.GetType().FullName, fieldName);
    }

    private static object? InvokePrivate(object target, string methodName, params object[] args)
    {
        var method = target.GetType().GetMethod(methodName, BindingFlags.Instance | BindingFlags.NonPublic);
        if (method is null)
            throw new MissingMethodException(target.GetType().FullName, methodName);
        return method.Invoke(target, args);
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

    private static IEnumerable<DependencyObject> Descendants(DependencyObject root)
    {
        var count = VisualTreeHelper.GetChildrenCount(root);
        for (int i = 0; i < count; i++)
        {
            var child = VisualTreeHelper.GetChild(root, i);
            yield return child;
            foreach (var sub in Descendants(child))
                yield return sub;
        }
    }

    private static IEnumerable<object> LogicalDescendants(object root)
    {
        if (root is DependencyObject dep)
        {
            foreach (var child in LogicalTreeHelper.GetChildren(dep))
            {
                yield return child;
                foreach (var sub in LogicalDescendants(child))
                    yield return sub;
            }
        }
    }

    private static int GetEventSubscriberCount(object target, string eventFieldName)
    {
        var field = target.GetType().GetField(eventFieldName, BindingFlags.Instance | BindingFlags.NonPublic);
        if (field is null)
            throw new MissingFieldException(target.GetType().FullName, eventFieldName);
        var del = field.GetValue(target) as Delegate;
        return del?.GetInvocationList().Length ?? 0;
    }

    private static (byte A, byte R, byte G, byte B)[] RenderToBgra(FrameworkElement element, int width, int height, Action<DrawingContext>? directDraw = null)
    {
        element.Width = width;
        element.Height = height;
        element.Measure(new Size(width, height));
        element.Arrange(new Rect(0, 0, width, height));
        element.UpdateLayout();

        var visual = new DrawingVisual();
        using (var dc = visual.RenderOpen())
        {
            if (directDraw is not null)
            {
                directDraw(dc);
            }
            else
            {
                var onRender = element.GetType().GetMethod("OnRender", BindingFlags.Instance | BindingFlags.NonPublic);
                onRender!.Invoke(element, new object[] { dc });
            }
        }

        var bitmap = new RenderTargetBitmap(width, height, 96, 96, PixelFormats.Pbgra32);
        bitmap.Render(visual);
        var pixels = new byte[width * height * 4];
        bitmap.CopyPixels(pixels, width * 4, 0);

        var result = new (byte A, byte R, byte G, byte B)[width * height];
        for (int i = 0; i < result.Length; i++)
        {
            int o = i * 4;
            result[i] = (pixels[o + 3], pixels[o + 2], pixels[o + 1], pixels[o]);
        }
        return result;
    }

    private static (byte A, byte R, byte G, byte B) Sample((byte A, byte R, byte G, byte B)[] buffer, int width, int x, int y)
    {
        return buffer[y * width + x];
    }

    private static string MakeActionJson(string version, string id, string replyTo, string source, string target, string type, string time, string dataJson)
    {
        using var doc = JsonDocument.Parse(dataJson);
        var action = new BridgeAction(version, id, replyTo, source, target, type, time, doc.RootElement.Clone());
        return BridgeContract.Serialize(action);
    }

    [STAThread]
    public static int Main()
    {
        var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };

        try
        {
            RunBridgeTests();
            RunAquariumRegressionTests();
            RunOverlayRegressionTests();
            RunRenderAndPortalGeometryTests();
            RunBubblePortalPreviewTests();
            RunMainWindowPortalAndLifecycleTests();
            RunEncodingCheck();
        }
        catch (Exception ex)
        {
            Fail("Harness.UnhandledException", $"{ex.GetType().Name}: {ex.Message}");
        }
        finally
        {
            app.Shutdown();
        }

        Console.WriteLine();
        Console.WriteLine($"Harness Summary: {_pass} PASS, {_fail} FAIL, {_info} INFO");
        if (_fail == 0)
            return 0;
        return 2;
    }

    private static void RunBridgeTests()
    {
        var evt = BridgeContract.CreateGreetingEvent();
        Check(evt.Version == "1.0", "Bridge.EventVersion", evt.Version, evt.Version);
        Check(!string.IsNullOrWhiteSpace(evt.Id), "Bridge.EventIdNonEmpty", evt.Id, "empty id");
        Check(evt.Source == "happy-aquarium" && evt.Target == "happy", "Bridge.EventRouting", $"{evt.Source}->{evt.Target}", $"{evt.Source}->{evt.Target}");
        Check(evt.Type == "observation", "Bridge.EventType", evt.Type, evt.Type);
        var evtTimeOk = DateTimeOffset.TryParse(evt.Time, null, System.Globalization.DateTimeStyles.RoundtripKind, out var evtTs) && evtTs.Offset == TimeSpan.Zero;
        Check(evtTimeOk, "Bridge.EventUtcTime", evt.Time, evt.Time);

        string nowUtc = DateTimeOffset.UtcNow.ToString("O");
        var accepted = new HashSet<string>(StringComparer.Ordinal);

        var validCases = new (string Name, string Type, string Data)[]
        {
            ("ValidSwimCastle", "swim", """{"landmark":"castle"}"""),
            ("ValidSwimTreasureChest", "swim", """{"landmark":"treasure chest"}"""),
            ("ValidSwimTreasureChestCamel", "swim", """{"landmark":"treasureChest"}"""),
            ("ValidSwimPlants", "swim", """{"landmark":"plants"}"""),
            ("ValidSwimNameSign", "swim", """{"landmark":"name sign"}"""),
            ("ValidSwimCaseInsensitive", "SWIM", """{"landmark":"PLANTS"}"""),
            ("ValidMood", "mood", """{"mood":"curious"}"""),
            ("ValidSpeechLen1", "speech", """{"text":"A"}"""),
            ("ValidSpeechLen160", "speech", JsonSerializer.Serialize(new { text = new string('h', 160) })),
            ("ValidQuiet", "quiet", """{}"""),
            ("ValidContinue", "continue", """{}""")
        };

        for (int i = 0; i < validCases.Length; i++)
        {
            var c = validCases[i];
            var json = MakeActionJson("1.0", $"ok-{i}", evt.Id, "happy", "happy-aquarium", c.Type, nowUtc, c.Data);
            var res = BridgeContract.ValidateAction(json, evt.Id, accepted);
            Check(res.Accepted && res.Action is not null, $"Bridge.{c.Name}", res.Message, res.Message);
        }

        accepted.Add("dup-id");
        var invalidCases = new (string Name, string Json)[]
        {
            ("EmptyString", ""),
            ("Whitespace", "   "),
            ("MalformedJson", "{not valid json"),
            ("NullJson", "null"),
            ("WrongVersion", MakeActionJson("2.0", "e1", evt.Id, "happy", "happy-aquarium", "quiet", nowUtc, "{}")),
            ("BlankId", MakeActionJson("1.0", " ", evt.Id, "happy", "happy-aquarium", "quiet", nowUtc, "{}")),
            ("DuplicateId", MakeActionJson("1.0", "dup-id", evt.Id, "happy", "happy-aquarium", "quiet", nowUtc, "{}")),
            ("WrongReplyTo", MakeActionJson("1.0", "e2", "wrong-event", "happy", "happy-aquarium", "quiet", nowUtc, "{}")),
            ("WrongSource", MakeActionJson("1.0", "e3", evt.Id, "other", "happy-aquarium", "quiet", nowUtc, "{}")),
            ("WrongTarget", MakeActionJson("1.0", "e4", evt.Id, "happy", "other", "quiet", nowUtc, "{}")),
            ("UnsupportedType", MakeActionJson("1.0", "e5", evt.Id, "happy", "happy-aquarium", "jump", nowUtc, "{}")),
            ("FutureTimestamp", MakeActionJson("1.0", "e6", evt.Id, "happy", "happy-aquarium", "quiet", DateTimeOffset.UtcNow.AddMinutes(10).ToString("O"), "{}")),
            ("StaleTimestamp", MakeActionJson("1.0", "e7", evt.Id, "happy", "happy-aquarium", "quiet", DateTimeOffset.UtcNow.AddHours(-25).ToString("O"), "{}")),
            ("NonUtcTimestamp", MakeActionJson("1.0", "e8", evt.Id, "happy", "happy-aquarium", "quiet", "2027-01-01T12:00:00-05:00", "{}")),
            ("InvalidLandmark", MakeActionJson("1.0", "e9", evt.Id, "happy", "happy-aquarium", "swim", nowUtc, """{"landmark":"volcano"}""")),
            ("BlankMood", MakeActionJson("1.0", "e10", evt.Id, "happy", "happy-aquarium", "mood", nowUtc, """{"mood":"  "}""")),
            ("BlankSpeech", MakeActionJson("1.0", "e11", evt.Id, "happy", "happy-aquarium", "speech", nowUtc, """{"text":"  "}""")),
            ("SpeechLen161", MakeActionJson("1.0", "e12", evt.Id, "happy", "happy-aquarium", "speech", nowUtc, JsonSerializer.Serialize(new { text = new string('h', 161) }))),
            ("QuietExtraProp", MakeActionJson("1.0", "e13", evt.Id, "happy", "happy-aquarium", "quiet", nowUtc, """{"x":1}""")),
            ("ContinueExtraProp", MakeActionJson("1.0", "e14", evt.Id, "happy", "happy-aquarium", "continue", nowUtc, """{"x":1}""")),
            ("ArrayData", MakeActionJson("1.0", "e15", evt.Id, "happy", "happy-aquarium", "quiet", nowUtc, "[]"))
        };

        foreach (var c in invalidCases)
        {
            var res = BridgeContract.ValidateAction(c.Json, evt.Id, accepted);
            Check(!res.Accepted, $"Bridge.Reject_{c.Name}", res.Message, $"Unexpectedly accepted: {c.Name}");
        }

        var tempFile = Path.Combine(Path.GetTempPath(), $"happy_portal_r1_store_{Guid.NewGuid():N}.json");
        try
        {
            var store = new BridgeFileStore();
            var sample = BridgeContract.Serialize(evt);
            store.Save(tempFile, sample);
            var loaded = store.Load(tempFile);
            Check(loaded == sample, "Bridge.FileStoreRoundTrip", "Saved and loaded JSON matched identically.", "Round-trip mismatch.");
        }
        finally
        {
            if (File.Exists(tempFile))
                File.Delete(tempFile);
        }
    }

    private static void RunAquariumRegressionTests()
    {
        var view = new AquariumView { Width = 455, Height = 560 };
        view.Measure(new Size(455, 560));
        view.Arrange(new Rect(0, 0, 455, 560));

        string? lastMsg = null;
        view.ExpressionChanged += (_, msg) => lastMsg = msg;

        view.ShowObservation();
        Check(lastMsg is not null && lastMsg.Contains("treasure chest", StringComparison.OrdinalIgnoreCase),
            "Aquarium.ShowObservation", lastMsg ?? "", $"Unexpected message: {lastMsg}");

        using var doc = JsonDocument.Parse("""{"landmark":"plants"}""");
        var swimAction = new BridgeAction("1.0", "sw1", "r1", "happy", "happy-aquarium", "swim", DateTimeOffset.UtcNow.ToString("O"), doc.RootElement.Clone());
        view.Perform(swimAction);

        var timer = GetField<DispatcherTimer>(view, "timer");
        var tickMethod = typeof(DispatcherTimer).GetMethod("FireTick", BindingFlags.Instance | BindingFlags.NonPublic);
        int ticks = 0;
        while (GetNullableField(view, "swimTarget") is not null && ticks < 200)
        {
            tickMethod?.Invoke(timer, null);
            ticks++;
        }
        Check(GetNullableField(view, "swimTarget") is null && (lastMsg?.Contains("reached", StringComparison.OrdinalIgnoreCase) ?? false),
            "Aquarium.SwimArrivalAtMinWidth", $"Arrived in {ticks} ticks: {lastMsg}", $"Did not arrive after {ticks} ticks: {lastMsg}");

        view.StopAnimation();
        Check(!timer.IsEnabled, "Aquarium.StopAnimation", "DispatcherTimer stopped cleanly.", "DispatcherTimer still enabled.");
    }

    private static void RunOverlayRegressionTests()
    {
        var overlay = new DesktopOverlay(reducedMotion: true);
        try
        {
            Check(overlay.Width == 300 && overlay.Height == 280, "Overlay.Size", $"{overlay.Width}x{overlay.Height}", $"{overlay.Width}x{overlay.Height}");
            Check(overlay.WindowStyle == WindowStyle.None, "Overlay.WindowStyleNone", "None", overlay.WindowStyle.ToString());
            Check(overlay.AllowsTransparency, "Overlay.AllowsTransparency", "true", "false");
            Check(Equals(overlay.Background, Brushes.Transparent), "Overlay.TransparentBackground", "Transparent", $"{overlay.Background}");
            Check(!overlay.ShowInTaskbar, "Overlay.ShowInTaskbarFalse", "false", "true");
            Check(overlay.Topmost, "Overlay.Topmost", "true", "false");
            Check(overlay.ResizeMode == ResizeMode.NoResize, "Overlay.NoResize", "NoResize", overlay.ResizeMode.ToString());
            Check(!overlay.ShowActivated, "Overlay.ShowActivatedFalse", "false", "true");

            var fish = GetField<AquariumView>(overlay, "fish");
            Check(fish.DesktopMode, "Overlay.FishDesktopMode", "true", "false");
            Check(!fish.IsHitTestVisible, "Overlay.FishHitTestInvisible", "false", "true");
            Check(fish.ReducedMotion, "Overlay.ReducedMotionPropagated", "true", "false");

            var returnBtn = LogicalDescendants(overlay).OfType<Button>().FirstOrDefault(b => Equals(b.Content, "RETURN HOME"));
            var shadow = returnBtn?.Effect as DropShadowEffect;
            Check(returnBtn is not null && returnBtn.Margin.Bottom == 22 && shadow is not null && shadow.Color == Colors.Gold && shadow.BlurRadius == 18 && shadow.ShadowDepth == 0,
                "Overlay.ReturnHomeButtonAndGlow", "RETURN HOME present with Margin.Bottom=22 and gold DropShadowEffect.", "Button or glow effect mismatch.");

            var moveTimer = GetField<DispatcherTimer>(overlay, "movementTimer");
            Check(!moveTimer.IsEnabled, "Overlay.MovementTimerStoppedBeforeLoaded", "Stopped before Loaded.", "Started prematurely.");

            InvokePrivate(overlay, "PositionAtSafeDesktopPoint");
            var wa = SystemParameters.WorkArea;
            Check(overlay.Left >= wa.Left && overlay.Top >= wa.Top && overlay.Left + overlay.Width <= wa.Right && overlay.Top + overlay.Height <= wa.Bottom,
                "Overlay.InitialPositionInWorkArea", $"({overlay.Left:F1}, {overlay.Top:F1}) in {wa}", $"Out of bounds: ({overlay.Left:F1}, {overlay.Top:F1}) in {wa}");

            int inBounds = 0;
            for (int i = 0; i < 200; i++)
            {
                InvokePrivate(overlay, "SetNextTarget");
                var t = GetField<Point>(overlay, "target");
                if (t.X >= wa.Left + 12 && t.Y >= wa.Top + 12 && t.X <= wa.Right - overlay.Width - 12 && t.Y <= wa.Bottom - overlay.Height - 12)
                    inBounds++;
            }
            Check(inBounds == 200, "Overlay.RandomTargetsWithinWorkArea", $"{inBounds}/200 within 12 px safe margin.", $"{inBounds}/200 within bounds.");

            SetField(overlay, "target", new Point(overlay.Left - 50, overlay.Top));
            InvokePrivate(overlay, "MoveGently");
            Check(fish.FacingDirection == -1, "Overlay.FacingLeft", "-1", $"{fish.FacingDirection}");

            SetField(overlay, "target", new Point(overlay.Left + 50, overlay.Top));
            InvokePrivate(overlay, "MoveGently");
            Check(fish.FacingDirection == 1, "Overlay.FacingRight", "1", $"{fish.FacingDirection}");
        }
        finally
        {
            overlay.Close();
        }
    }

    private static void RunRenderAndPortalGeometryTests()
    {
        var desktopFish = new AquariumView { DesktopMode = true };
        try
        {
            var deskPx = RenderToBgra(desktopFish, 300, 280);
            var corner = Sample(deskPx, 300, 2, 2);
            var bottom = Sample(deskPx, 300, 150, 270);
            var portalAreaOnDesk = Sample(deskPx, 300, 184, 202);
            var fishCenter = Sample(deskPx, 300, 150, 100);
            Check(corner.A == 0 && bottom.A == 0 && portalAreaOnDesk.A == 0,
                "Render.DesktopModeTransparentAndNoPortal",
                $"Alphas: corner={corner.A}, bottom={bottom.A}, portalArea={portalAreaOnDesk.A}",
                $"Non-transparent alpha: corner={corner.A}, bottom={bottom.A}, portalArea={portalAreaOnDesk.A}");
            Check(fishCenter.A == 255, "Render.DesktopModeFishVisible", $"center alpha={fishCenter.A}", $"center alpha={fishCenter.A}");
        }
        finally
        {
            desktopFish.StopAnimation();
        }

        // Verify in-aquarium portal rendering and chest clearance at MinWidth=820 (455x560) and default Width=1120 (755x720)
        foreach (var size in new (string Label, int W, int H)[] { ("MinWidth820", 455, 560), ("Default1120", 755, 720) })
        {
            var aq = new AquariumView { DesktopMode = false, ReducedMotion = true };
            try
            {
                var px = RenderToBgra(aq, size.W, size.H);
                var corner = Sample(px, size.W, 2, 2);
                Check(corner.A == 255, $"Render.AquariumOpaqueWater_{size.Label}", $"alpha={corner.A}", $"alpha={corner.A}");

                // Geometry from code: chest left border at x = width*0.76 - 1.5; portal center x = max(31, width*0.76 - 44), right pearl x+31
                double chestLeft = size.W * 0.76 - 1.5;
                double portalX = Math.Max(31, size.W * 0.76 - 44);
                double portalRightPearl = portalX + 31;
                double gap = chestLeft - portalRightPearl;
                Check(gap >= 10.0, $"Portal.ChestClearanceMath_{size.Label}",
                    $"portalCenter={portalX:F1}, rightPearl={portalRightPearl:F1}, chestLeft={chestLeft:F1}, gap={gap:F1} px",
                    $"Insufficient gap: {gap:F1} px");

                // Pixel check: verify no coral/gold/wood pixels inside the gap column between portal and chest
                int gapX = (int)Math.Round((portalRightPearl + chestLeft) / 2.0);
                int portalY = (int)Math.Round(size.H * 0.73 - 2);
                bool gapIsCleanWater = true;
                for (int y = portalY - 38; y <= portalY + 42; y++)
                {
                    var p = Sample(px, size.W, gapX, y);
                    bool looksCoral = p.R > 220 && p.G < 180;
                    bool looksGold = p.R > 220 && p.G > 175 && p.B < 100;
                    bool looksWood = p.R > 120 && p.R < 190 && p.G < 120 && p.B < 70;
                    if (looksCoral || looksGold || looksWood)
                    {
                        gapIsCleanWater = false;
                        break;
                    }
                }
                Check(gapIsCleanWater, $"Portal.GapPixelsCleanWater_{size.Label}",
                    $"Gap column x={gapX} contains no coral, gold, or wood pixels.",
                    $"Unexpected portal/chest pixel found in gap column x={gapX}.");

                // Pixel check: confirm coral/gold accents appear on the portal ring itself
                bool foundCoral = false;
                bool foundGold = false;
                bool foundPearl = false;
                for (int y = portalY - 40; y <= portalY + 40; y++)
                {
                    for (int x = (int)portalX - 32; x <= (int)portalX + 32; x++)
                    {
                        if (x < 0 || x >= size.W || y < 0 || y >= size.H) continue;
                        var p = Sample(px, size.W, x, y);
                        if (p.R > 235 && p.G > 130 && p.G < 170 && p.B > 160 && p.B < 200) foundCoral = true;
                        if (p.R > 235 && p.G > 185 && p.B < 105) foundGold = true;
                        if (p.R > 210 && p.G > 235 && p.B > 240) foundPearl = true;
                    }
                }
                Check(foundCoral && foundGold && foundPearl, $"Portal.PaletteAccents_{size.Label}",
                    $"coral={foundCoral}, gold={foundGold}, pearl={foundPearl}",
                    $"Missing palette element: coral={foundCoral}, gold={foundGold}, pearl={foundPearl}");

                // Pixel check: verify current lines exist below ellipse (y+50..y+61) and above sand line (height*0.88)
                int currentTop = portalY + 50;
                int currentBottom = portalY + 61;
                int sandTop = (int)Math.Round(size.H * 0.88);
                Check(currentBottom + 2 < sandTop, $"Portal.CurrentsAboveSand_{size.Label}",
                    $"currents [{currentTop}..{currentBottom + 2}] clear above sand line {sandTop}",
                    $"currents [{currentTop}..{currentBottom + 2}] touch/cross sand line {sandTop}");
            }
            finally
            {
                aq.StopAnimation();
            }
        }

        // ReducedMotion shimmer check: compare time=0 vs time=PI/(2*1.7) (max shimmer +2 px)
        var shimmerOff = new AquariumView { DesktopMode = false, ReducedMotion = true };
        var shimmerOn = new AquariumView { DesktopMode = false, ReducedMotion = false };
        try
        {
            SetField(shimmerOff, "time", 0.0);
            var offT0 = RenderToBgra(shimmerOff, 455, 560);
            SetField(shimmerOff, "time", Math.PI / (2.0 * 1.7));
            var offT1 = RenderToBgra(shimmerOff, 455, 560);
            bool offIdentical = offT0.SequenceEqual(offT1);
            Check(offIdentical, "Portal.ReducedMotionFreezesShimmer", "Pixels identical between time=0 and peak shimmer.", "Pixels changed despite ReducedMotion=true.");

            SetField(shimmerOn, "time", 0.0);
            var onT0 = RenderToBgra(shimmerOn, 455, 560);
            SetField(shimmerOn, "time", Math.PI / (2.0 * 1.7));
            var onT1 = RenderToBgra(shimmerOn, 455, 560);
            bool onChanged = !onT0.SequenceEqual(onT1);
            Check(onChanged, "Portal.ActiveShimmerMovesGently", "Pixels changed smoothly at peak shimmer.", "Pixels did not change with ReducedMotion=false.");
        }
        finally
        {
            shimmerOff.StopAnimation();
            shimmerOn.StopAnimation();
        }
    }

    private static void RunBubblePortalPreviewTests()
    {
        var avail = new BubblePortalPreview("Desktop beyond the aquarium", true);
        try
        {
            var texts = LogicalDescendants(avail).OfType<TextBlock>().ToList();
            var buttons = LogicalDescendants(avail).OfType<Button>().ToList();
            var explore = buttons.FirstOrDefault(b => Equals(b.Content, "EXPLORE"));
            var home = buttons.FirstOrDefault(b => Equals(b.Content, "SWIM HOME"));

            Check(avail.Title == "Bubble Portal", "Preview.Title", avail.Title, avail.Title);
            Check(avail.Width == 390 && avail.Height == 430, "Preview.Size", $"{avail.Width}x{avail.Height}", $"{avail.Width}x{avail.Height}");
            Check(texts.Any(t => t.Text.Contains("Destination preview: Desktop beyond the aquarium", StringComparison.Ordinal)),
                "Preview.DestinationText", "Destination preview text present.", "Destination text missing.");
            Check(texts.Any(t => t.Text.Contains("Nothing will happen until you choose EXPLORE", StringComparison.Ordinal)),
                "Preview.AvailableExplanation", "Explicit deliberate-choice text present.", "Explanation missing.");
            Check(explore is not null && explore.IsEnabled, "Preview.ExploreEnabledWhenAvailable", "EXPLORE enabled.", "EXPLORE missing or disabled.");
            Check(home is not null && home.IsEnabled, "Preview.SwimHomeEnabledWhenAvailable", "SWIM HOME enabled.", "SWIM HOME missing or disabled.");

            int openCount = 0;
            int homeCount = 0;
            avail.OpenRequested += (_, _) => openCount++;
            avail.HomeRequested += (_, _) => homeCount++;
            explore!.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            home!.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            Check(openCount == 1 && homeCount == 1, "Preview.ButtonEventsFire", $"open={openCount}, home={homeCount}", $"open={openCount}, home={homeCount}");

            var art = LogicalDescendants(avail).OfType<BubblePortalPreviewArt>().FirstOrDefault();
            Check(art is not null, "Preview.ArtElementPresent", "BubblePortalPreviewArt present.", "BubblePortalPreviewArt missing.");
            if (art is not null)
            {
                var artPx = RenderToBgra(art, 354, 145);
                int nonTransparent = artPx.Count(p => p.A > 0);
                bool hasGold = artPx.Any(p => p.R > 235 && p.G > 185 && p.B < 105 && p.A > 0);
                bool hasCoral = artPx.Any(p => p.R > 235 && p.G > 125 && p.G < 180 && p.B > 155 && p.A > 0);
                bool hasPearl = artPx.Any(p => p.R > 215 && p.G > 235 && p.B > 235 && p.A > 0);
                Check(nonTransparent > 500 && hasGold && hasCoral && hasPearl,
                    "Preview.ArtRenderedPalette",
                    $"nonTransparent={nonTransparent}, coral={hasCoral}, gold={hasGold}, pearl={hasPearl}",
                    $"nonTransparent={nonTransparent}, coral={hasCoral}, gold={hasGold}, pearl={hasPearl}");
            }
        }
        finally
        {
            avail.Close();
        }

        var unavail = new BubblePortalPreview("Unavailable test realm", false);
        try
        {
            var texts = LogicalDescendants(unavail).OfType<TextBlock>().ToList();
            var buttons = LogicalDescendants(unavail).OfType<Button>().ToList();
            var explore = buttons.FirstOrDefault(b => Equals(b.Content, "EXPLORE"));
            var home = buttons.FirstOrDefault(b => Equals(b.Content, "SWIM HOME"));

            Check(explore is not null && !explore.IsEnabled, "Preview.ExploreDisabledWhenUnavailable", "EXPLORE disabled.", "EXPLORE unexpectedly enabled.");
            Check(home is not null && home.IsEnabled, "Preview.SwimHomeEnabledWhenUnavailable", "SWIM HOME remains enabled.", "SWIM HOME missing or disabled.");
            Check(texts.Any(t => t.Text.Contains("unavailable", StringComparison.OrdinalIgnoreCase) && t.Text.Contains("stay closed", StringComparison.OrdinalIgnoreCase)),
                "Preview.UnavailableExplanation", "Clear closed/unavailable message shown.", "Unavailable explanation missing.");
        }
        finally
        {
            unavail.Close();
        }

        // Boundary destination strings
        foreach (var testCase in new (string Name, string Value)[]
        {
            ("Empty", ""),
            ("Whitespace", "   "),
            ("Long200", new string('D', 200))
        })
        {
            var win = new BubblePortalPreview(testCase.Value, true);
            try
            {
                var destText = LogicalDescendants(win).OfType<TextBlock>()
                    .FirstOrDefault(t => t.Text.StartsWith("Destination preview:", StringComparison.Ordinal));
                Check(destText is not null && destText.TextWrapping == TextWrapping.Wrap,
                    $"Preview.BoundaryDestination_{testCase.Name}",
                    $"Rendered safely (len={testCase.Value.Length}).",
                    "Destination TextBlock missing or TextWrapping disabled.");
            }
            finally
            {
                win.Close();
            }
        }
    }

    private static MainWindow CreateOffscreenMainWindow()
    {
        var mw = new MainWindow
        {
            ShowInTaskbar = false,
            WindowStartupLocation = WindowStartupLocation.Manual,
            Left = -10000,
            Top = -10000
        };
        mw.Show();
        return mw;
    }

    private static void RunMainWindowPortalAndLifecycleTests()
    {
        // 1. UI structure, scrollability, button label, and SWIM HOME choice
        var mw1 = CreateOffscreenMainWindow();
        try
        {
            var scroll = LogicalDescendants(mw1).OfType<ScrollViewer>().FirstOrDefault();
            Check(scroll is not null && scroll.VerticalScrollBarVisibility == ScrollBarVisibility.Auto,
                "MainWindow.SidePanelScrollable", "ScrollViewer Auto present.", "ScrollViewer missing or wrong visibility.");

            var portalBtn = GetField<Button>(mw1, "portalButton");
            var status = GetField<TextBlock>(mw1, "status");
            Check(Equals(portalBtn.Content, "Open bubble portal") && portalBtn.IsEnabled,
                "MainWindow.PortalButtonInitialState", $"'{portalBtn.Content}', IsEnabled={portalBtn.IsEnabled}", $"'{portalBtn.Content}', IsEnabled={portalBtn.IsEnabled}");

            // Opening preview must NOT hide MainWindow or launch DesktopOverlay (no automatic travel)
            portalBtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            var preview1 = GetNullableField(mw1, "portalPreview") as BubblePortalPreview;
            var overlayBeforeExplore = GetNullableField(mw1, "desktopOverlay") as DesktopOverlay;
            Check(preview1 is not null && overlayBeforeExplore is null && mw1.IsVisible,
                "MainWindow.PortalNoAutomaticTravel", "Preview opened; MainWindow still visible; no DesktopOverlay launched.", "Unexpected automatic travel or missing preview.");
            Check(status.Text.Contains("preview opened", StringComparison.OrdinalIgnoreCase),
                "MainWindow.PortalOpenedStatus", status.Text, status.Text);

            // Second click activates existing preview rather than creating a duplicate
            portalBtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            var preview2 = GetNullableField(mw1, "portalPreview") as BubblePortalPreview;
            Check(ReferenceEquals(preview1, preview2), "MainWindow.DuplicatePreviewGuarded", "Re-used existing preview instance.", "Created duplicate preview.");

            // Click SWIM HOME
            var homeBtn = LogicalDescendants(preview1!).OfType<Button>().First(b => Equals(b.Content, "SWIM HOME"));
            homeBtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            Check(GetNullableField(mw1, "portalPreview") is null && GetNullableField(mw1, "desktopOverlay") is null && mw1.IsVisible,
                "MainWindow.SwimHomeStaysInAquarium", "Preview cleared; Happy stayed in aquarium.", "Unexpected state after SWIM HOME.");
            Check(status.Text == "Happy stayed safely in his aquarium.", "MainWindow.SwimHomeStatus", status.Text, status.Text);
            Check(GetEventSubscriberCount(preview1!, "OpenRequested") == 0 && GetEventSubscriberCount(preview1!, "HomeRequested") == 0,
                "MainWindow.SwimHomeDetachesHandlers", "OpenRequested=0, HomeRequested=0", "Handlers still attached after SWIM HOME.");

            // Open again and simulate user clicking preview window X button
            portalBtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            var previewX = (BubblePortalPreview)GetNullableField(mw1, "portalPreview")!;
            previewX.Close();
            Check(GetNullableField(mw1, "portalPreview") is null && GetNullableField(mw1, "desktopOverlay") is null && mw1.IsVisible,
                "MainWindow.PreviewExternalCloseSafe", "Preview cleared; no travel occurred.", "Unexpected state after preview close.");
            Check(GetEventSubscriberCount(previewX, "OpenRequested") == 0 && GetEventSubscriberCount(previewX, "HomeRequested") == 0,
                "MainWindow.PreviewExternalCloseDetachesHandlers", "OpenRequested=0, HomeRequested=0", "Handlers still attached after external close.");
            Info("MainWindow.PreviewExternalCloseStatus", $"Status after closing via X: '{status.Text}'");

            // Open again and choose EXPLORE -> live overlay movement -> RETURN HOME
            portalBtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            var previewExplore = (BubblePortalPreview)GetNullableField(mw1, "portalPreview")!;
            var exploreBtn = LogicalDescendants(previewExplore).OfType<Button>().First(b => Equals(b.Content, "EXPLORE"));
            exploreBtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            PumpDispatcher(180);

            var overlay = GetNullableField(mw1, "desktopOverlay") as DesktopOverlay;
            Check(GetNullableField(mw1, "portalPreview") is null && overlay is not null && !mw1.IsVisible && !portalBtn.IsEnabled,
                "MainWindow.ExploreLaunchesOverlay", "Preview closed, overlay active, MainWindow hidden, portalButton disabled.", "Explore transition state mismatch.");
            Check(GetEventSubscriberCount(previewExplore, "OpenRequested") == 0 && GetEventSubscriberCount(previewExplore, "HomeRequested") == 0,
                "MainWindow.ExploreDetachesPreviewHandlers", "OpenRequested=0, HomeRequested=0", "Preview handlers still attached after EXPLORE.");

            double startLeft = overlay!.Left;
            double startTop = overlay.Top;
            PumpDispatcher(220);
            double moved = Math.Sqrt(Math.Pow(overlay.Left - startLeft, 2) + Math.Pow(overlay.Top - startTop, 2));
            Check(moved > 0.5, "Lifecycle.OverlayMovesLive", $"Moved {moved:F2} px from ({startLeft:F1},{startTop:F1}) to ({overlay.Left:F1},{overlay.Top:F1}).", $"Overlay did not move ({moved:F2} px).");

            var overlayMoveTimer = GetField<DispatcherTimer>(overlay, "movementTimer");
            var overlayFishTimer = GetField<DispatcherTimer>(GetField<AquariumView>(overlay, "fish"), "timer");

            // Click RETURN HOME
            var returnHome = LogicalDescendants(overlay).OfType<Button>().First(b => Equals(b.Content, "RETURN HOME"));
            returnHome.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            Check(GetNullableField(mw1, "desktopOverlay") is null && mw1.IsVisible && portalBtn.IsEnabled,
                "Lifecycle.ReturnHomeRestoresAquarium", "Overlay cleared, MainWindow visible, portalButton re-enabled.", "Return home state mismatch.");
            Check(!overlayMoveTimer.IsEnabled && !overlayFishTimer.IsEnabled,
                "Lifecycle.ReturnHomeStopsTimers", "Both movementTimer and fish timer stopped.", "Timer remained active after RETURN HOME.");

            // External overlay close restores MainWindow and stops timers
            InvokePrivate(mw1, "LeaveForDesktop");
            var overlay2 = (DesktopOverlay)GetNullableField(mw1, "desktopOverlay")!;
            var ov2Move = GetField<DispatcherTimer>(overlay2, "movementTimer");
            var ov2Fish = GetField<DispatcherTimer>(GetField<AquariumView>(overlay2, "fish"), "timer");
            overlay2.Close();
            Check(GetNullableField(mw1, "desktopOverlay") is null && mw1.IsVisible && portalBtn.IsEnabled && !ov2Move.IsEnabled && !ov2Fish.IsEnabled,
                "Lifecycle.ExternalOverlayCloseSafe", "Restored MainWindow and stopped both timers.", "External close state mismatch.");
        }
        finally
        {
            mw1.Close();
        }

        // 2. Closing MainWindow while preview is open cleans up preview & detaches handlers
        var mw2 = CreateOffscreenMainWindow();
        GetField<Button>(mw2, "portalButton").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        var openPreview = (BubblePortalPreview)GetNullableField(mw2, "portalPreview")!;
        mw2.Close();
        Check(GetNullableField(mw2, "portalPreview") is null && !openPreview.IsVisible &&
              GetEventSubscriberCount(openPreview, "OpenRequested") == 0 && GetEventSubscriberCount(openPreview, "HomeRequested") == 0,
            "Lifecycle.MainWindowCloseTeardownPreview", "Preview closed, nulled, and handlers detached.", "Preview teardown incomplete.");

        // 3. Closing hidden MainWindow while DesktopOverlay is active closes overlay and stops timers cleanly
        var mw3 = CreateOffscreenMainWindow();
        InvokePrivate(mw3, "LeaveForDesktop");
        var activeOverlay = (DesktopOverlay)GetNullableField(mw3, "desktopOverlay")!;
        var activeMove = GetField<DispatcherTimer>(activeOverlay, "movementTimer");
        var activeFish = GetField<DispatcherTimer>(GetField<AquariumView>(activeOverlay, "fish"), "timer");
        mw3.Close();
        Check(GetNullableField(mw3, "desktopOverlay") is null && !activeMove.IsEnabled && !activeFish.IsEnabled,
            "Lifecycle.HiddenMainWindowCloseTeardownOverlay", "Overlay closed and both timers stopped without exception.", "Overlay teardown incomplete.");
    }

    private static void RunEncodingCheck()
    {
        var mw = new MainWindow();
        try
        {
            var labels = LogicalDescendants(mw).OfType<TextBlock>().Select(t => t.Text).ToList();
            string badArrow = "\u00E2\u2020\u201D";
            string badEmDash = "\u00E2\u20AC\u201D";
            var bad = labels.Where(t => t.Contains(badArrow, StringComparison.Ordinal) || t.Contains(badEmDash, StringComparison.Ordinal)).ToList();
            Check(bad.Count == 0, "MainWindow.UiLabelEncodingDEF01",
                "No mojibake in MainWindow UI labels.",
                $"Inherited DEF-01 mojibake found in {bad.Count} label(s).");
        }
        finally
        {
            mw.Close();
        }
    }
}
'@

    [System.IO.File]::WriteAllText((Join-Path $tempDir 'HappyBubblePortalR1TestHarness.csproj'), $tempCsproj, $utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $tempDir 'Program.cs'), $programCs, $utf8NoBom)

    Write-Host ''
    Write-Host "Building isolated .NET 10 WPF test project: $tempDir"
    & dotnet build (Join-Path $tempDir 'HappyBubblePortalR1TestHarness.csproj') -c Release --nologo
    if ($LASTEXITCODE -eq 0) {
        Record-Result 'PASS' 'Build.IsolatedTempProject' 'dotnet build succeeded on actual saved BubblePortal R1 source.'
    } else {
        Record-Result 'FAIL' 'Build.IsolatedTempProject' "dotnet build failed with exit code $LASTEXITCODE"
        throw "Build failed; skipping harness execution."
    }

    Write-Host ''
    Write-Host 'Running isolated WPF validation harness...'
    & dotnet run --project (Join-Path $tempDir 'HappyBubblePortalR1TestHarness.csproj') -c Release --no-build
    $harnessExitCode = $LASTEXITCODE
    if ($harnessExitCode -eq 0) {
        Record-Result 'PASS' 'Harness.ExitCode' 'Harness returned exit code 0.'
    } else {
        Record-Result 'FAIL' 'Harness.ExitCode' "Harness returned exit code $harnessExitCode (check DEF-01 vs functional checks above)."
    }
}
catch {
    Record-Result 'FAIL' 'Script.ExecutionError' $_.Exception.Message
}
finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host ''
        Write-Host "Cleaned up isolated temp directory: $tempDir"
    }
}

Write-Host ''
Write-Host '========================================================================'
Write-Host "PowerShell-Level Summary: $psPass PASS, $psFail FAIL, $psInfo INFO"
Write-Host '========================================================================'
Write-Host ''
Write-Host 'MANUAL VISUAL AND INTERACTION CHECKS (run app separately with dotnet run):'
Write-Host "  dotnet run --project `"$targetProjectRelative`""
Write-Host ''
Write-Host '  [ ] 1. At default size (1120x760), verify the bubble portal sits cleanly'
Write-Host '         to the LEFT of the treasure chest with visible water gap.'
Write-Host '  [ ] 2. Resize to minimum size (820x600); verify portal, treasure chest,'
Write-Host '         caption "PORTAL" (above border/pearl), gentle currents (below ellipse'
Write-Host '         and above sand), and fish remain cleanly framed without clipping.'
Write-Host '  [ ] 3. Confirm pearlescent bubbles, coral-like ring framing, gold inner'
Write-Host '         treasure-chest accents, and subtle shimmer (gentle, not sudden).'
Write-Host '  [ ] 4. Click "Open bubble portal"; verify preview window opens without'
Write-Host '         automatic travel and MainWindow remains visible.'
Write-Host '  [ ] 5. Click "Open bubble portal" a second time; verify existing preview'
Write-Host '         activates instead of opening a duplicate window.'
Write-Host '  [ ] 6. Inside preview, verify destination text, green availability text,'
Write-Host '         art inside top header, and visible EXPLORE / SWIM HOME buttons.'
Write-Host '  [ ] 7. Click "SWIM HOME"; verify preview closes and status reads'
Write-Host '         "Happy stayed safely in his aquarium."'
Write-Host '  [ ] 8. Re-open preview and close with the window X button; verify Happy'
Write-Host '         stays safely in aquarium without traveling (note status message).'
Write-Host '  [ ] 9. Re-open preview and click "EXPLORE"; verify preview closes,'
Write-Host '         transparent desktop overlay appears with NO tank/sand/chest/portal,'
Write-Host '         Happy glides gently inside safe screen bounds and reverses facing.'
Write-Host '  [ ] 10. Click glowing "RETURN HOME"; verify aquarium restores and'
Write-Host '          "Open bubble portal" button re-enables.'
Write-Host '  [ ] 11. Test closing MainWindow while preview is open, and closing hidden'
Write-Host '          MainWindow (taskbar / Alt+F4) while desktop overlay is active.'
Write-Host '  [ ] 12. Verify inherited DEF-01 labels visually (side-panel subtitle,'
Write-Host '          EVENT JSON header, ACTION JSON header) for expected mojibake.'
Write-Host '  [ ] 13. Bridge regression: generate observation, save/copy event,'
Write-Host '          load/paste/apply swim/mood/speech/quiet/continue actions,'
Write-Host '          pause/resume/stop connection, and verify side-panel scrolling.'
Write-Host ''
Write-Host 'Validation script complete. Human review and execution required.'

if ($psFail -gt 0) {
    exit 1
}
exit 0
