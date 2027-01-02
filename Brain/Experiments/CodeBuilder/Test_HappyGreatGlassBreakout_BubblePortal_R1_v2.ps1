$ErrorActionPreference = 'Stop'

$scriptDir = [System.IO.Path]::GetFullPath($PSScriptRoot)
$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $scriptDir '..\..\..'))

$targetDirRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1'
$targetSourceRelative = "$targetDirRelative/HappyGreatGlassBreakout_BubblePortal_R1.cs"
$targetProjectRelative = "$targetDirRelative/HappyGreatGlassBreakout_BubblePortal_R1.csproj"
$originalTestRelative = 'Brain/Experiments/CodeBuilder/Test_HappyGreatGlassBreakout_BubblePortal_R1.ps1'

$expectedR1SourceHash = '7C57635E485ABDBAA704E53B59E229F3346802EEA43689A70D3F441EE8FBA51F'
$expectedR1ProjectHash = '2B46D27B93A7B3AE832A05D302939920F39F16101CC046FCA952A60DA6D130BB'

$targetSourcePath = Join-Path $repoRoot $targetSourceRelative
$targetProjectPath = Join-Path $repoRoot $targetProjectRelative
$originalTestPath = Join-Path $repoRoot $originalTestRelative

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
Write-Host "Bubble Portal R1 - Reduced-Motion Validation Script (v2, scoped)"
Write-Host "Repository Root: $repoRoot"
Write-Host '========================================================================'

Record-Result 'INFO' 'Scope.Notice' 'Reduced-motion checks only. Full regression and DEF-01 checks remain in preserved v1 script.'

$dotnetVersion = (& dotnet --version 2>&1)
if ($LASTEXITCODE -eq 0) {
    Record-Result 'INFO' 'Environment.DotNetVersion' "$dotnetVersion"
} else {
    Record-Result 'FAIL' 'Environment.DotNetVersion' "dotnet CLI unavailable: $dotnetVersion"
}

if (Test-Path -LiteralPath $originalTestPath -PathType Leaf) {
    $origHash = (Get-FileHash -LiteralPath $originalTestPath -Algorithm SHA256).Hash
    Record-Result 'PASS' 'Artifact.OriginalTestScriptPreserved' "$originalTestRelative (SHA256=$origHash)"
} else {
    Record-Result 'FAIL' 'Artifact.OriginalTestScriptPreserved' "Missing $originalTestRelative"
}

if (Test-Path -LiteralPath $targetSourcePath -PathType Leaf) {
    $actualSourceHash = (Get-FileHash -LiteralPath $targetSourcePath -Algorithm SHA256).Hash
    if ($actualSourceHash -eq $expectedR1SourceHash) {
        Record-Result 'PASS' 'Artifact.R1SourceMatch' "SHA256 matched $expectedR1SourceHash"
    } else {
        Record-Result 'FAIL' 'Artifact.R1SourceMatch' "Expected $expectedR1SourceHash, found $actualSourceHash"
    }
} else {
    Record-Result 'FAIL' 'Artifact.R1SourceMatch' "Missing $targetSourceRelative"
}

if (Test-Path -LiteralPath $targetProjectPath -PathType Leaf) {
    $actualProjectHash = (Get-FileHash -LiteralPath $targetProjectPath -Algorithm SHA256).Hash
    if ($actualProjectHash -eq $expectedR1ProjectHash) {
        Record-Result 'PASS' 'Artifact.R1ProjectMatch' "SHA256 matched $expectedR1ProjectHash"
    } else {
        Record-Result 'FAIL' 'Artifact.R1ProjectMatch' "Expected $expectedR1ProjectHash, found $actualProjectHash"
    }
} else {
    Record-Result 'FAIL' 'Artifact.R1ProjectMatch' "Missing $targetProjectRelative"
}

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("HappyBubblePortalR1ReducedMotionV2_" + [Guid]::NewGuid().ToString('N'))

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
    <StartupObject>BubblePortalR1ReducedMotionV2.Program</StartupObject>
    <AssemblyName>HappyBubblePortalR1ReducedMotionV2</AssemblyName>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$escapedSourcePath" Link="HappyGreatGlassBreakout_BubblePortal_R1.cs" />
    <Compile Include="Program.cs" />
  </ItemGroup>
</Project>
"@

    $programCs = @'
using System;
using System.Reflection;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using HappyAquariumBridgeMilestone2;

namespace BubblePortalR1ReducedMotionV2;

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

    private static MethodInfo GetPrivateMethod(object target, string methodName)
    {
        var method = target.GetType().GetMethod(methodName, BindingFlags.Instance | BindingFlags.NonPublic);
        if (method is null)
            throw new MissingMethodException(target.GetType().FullName, methodName);
        return method;
    }

    private static byte[] RenderDirectPortal(AquariumView view, int width, int height)
    {
        var drawPortal = GetPrivateMethod(view, "DrawBubblePortal");
        var visual = new DrawingVisual();
        using (var dc = visual.RenderOpen())
        {
            drawPortal.Invoke(view, new object[] { dc, (double)width, (double)height });
        }

        var bitmap = new RenderTargetBitmap(width, height, 96, 96, PixelFormats.Pbgra32);
        bitmap.Render(visual);
        var pixels = new byte[width * height * 4];
        bitmap.CopyPixels(pixels, width * 4, 0);
        return pixels;
    }

    private static byte[] RenderOnRenderCropped(AquariumView view, int width, int height, int cropX0, int cropY0, int cropX1, int cropY1)
    {
        view.Width = width;
        view.Height = height;
        view.Measure(new Size(width, height));
        view.Arrange(new Rect(0, 0, width, height));
        view.UpdateLayout();

        var onRender = GetPrivateMethod(view, "OnRender");
        var visual = new DrawingVisual();
        using (var dc = visual.RenderOpen())
        {
            onRender.Invoke(view, new object[] { dc });
        }

        var bitmap = new RenderTargetBitmap(width, height, 96, 96, PixelFormats.Pbgra32);
        bitmap.Render(visual);
        var full = new byte[width * height * 4];
        bitmap.CopyPixels(full, width * 4, 0);

        int x0 = Math.Clamp(cropX0, 0, width - 1);
        int y0 = Math.Clamp(cropY0, 0, height - 1);
        int x1 = Math.Clamp(cropX1, x0, width - 1);
        int y1 = Math.Clamp(cropY1, y0, height - 1);

        int cropW = x1 - x0 + 1;
        int cropH = y1 - y0 + 1;
        var cropped = new byte[cropW * cropH * 4];
        for (int row = 0; row < cropH; row++)
        {
            int srcOffset = ((y0 + row) * width + x0) * 4;
            int dstOffset = row * cropW * 4;
            Buffer.BlockCopy(full, srcOffset, cropped, dstOffset, cropW * 4);
        }
        return cropped;
    }

    private static int CountDifferingPixels(byte[] a, byte[] b)
    {
        int diff = 0;
        for (int i = 0; i < a.Length; i += 4)
        {
            if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2] || a[i + 3] != b[i + 3])
                diff++;
        }
        return diff;
    }

    [STAThread]
    public static int Main()
    {
        var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };

        try
        {
            double peakPlus = Math.PI / (2.0 * 1.7);
            double peakMinus = 3.0 * Math.PI / (2.0 * 1.7);

            foreach (var size in new (string Label, int W, int H)[]
            {
                ("MinWidth820", 455, 560),
                ("Default1120", 755, 720)
            })
            {
                // 1. Direct DrawBubblePortal isolated render (zero fish glow contamination)
                var directReduced = new AquariumView { DesktopMode = false, ReducedMotion = true };
                var directActive = new AquariumView { DesktopMode = false, ReducedMotion = false };
                try
                {
                    SetField(directReduced, "time", 0.0);
                    var r0 = RenderDirectPortal(directReduced, size.W, size.H);
                    SetField(directReduced, "time", peakPlus);
                    var rPlus = RenderDirectPortal(directReduced, size.W, size.H);
                    SetField(directReduced, "time", peakMinus);
                    var rMinus = RenderDirectPortal(directReduced, size.W, size.H);

                    int diffPlus = CountDifferingPixels(r0, rPlus);
                    int diffMinus = CountDifferingPixels(r0, rMinus);
                    Check(diffPlus == 0 && diffMinus == 0,
                        $"Portal.DirectDrawReducedMotionFrozen_{size.Label}",
                        $"Direct DrawBubblePortal pixels identical (diffPlus={diffPlus}, diffMinus={diffMinus}).",
                        $"Direct DrawBubblePortal pixels changed with ReducedMotion=true (diffPlus={diffPlus}, diffMinus={diffMinus}).");

                    SetField(directActive, "time", 0.0);
                    var a0 = RenderDirectPortal(directActive, size.W, size.H);
                    SetField(directActive, "time", peakPlus);
                    var aPlus = RenderDirectPortal(directActive, size.W, size.H);
                    int activeDiff = CountDifferingPixels(a0, aPlus);
                    Check(activeDiff > 0,
                        $"Portal.DirectDrawActiveShimmerMoves_{size.Label}",
                        $"Direct DrawBubblePortal moved gently when ReducedMotion=false (diffPixels={activeDiff}).",
                        "Direct DrawBubblePortal did not change when ReducedMotion=false.");
                }
                finally
                {
                    directReduced.StopAnimation();
                    directActive.StopAnimation();
                }

                // 2. Full OnRender cropped strictly to portal body/currents below fish glow
                //    At 455x560, fish glow bottom reaches ~348.5; portalY-40 = 366.8 (>=18 px separation)
                int portalX = (int)Math.Round(Math.Max(31, size.W * 0.76 - 44));
                int portalY = (int)Math.Round(size.H * 0.73 - 2);
                int cropX0 = portalX - 34;
                int cropX1 = portalX + 34;
                int cropY0 = portalY - 40;
                int cropY1 = portalY + 66;

                var cropReduced = new AquariumView { DesktopMode = false, ReducedMotion = true };
                var cropActive = new AquariumView { DesktopMode = false, ReducedMotion = false };
                try
                {
                    SetField(cropReduced, "time", 0.0);
                    var c0 = RenderOnRenderCropped(cropReduced, size.W, size.H, cropX0, cropY0, cropX1, cropY1);
                    SetField(cropReduced, "time", peakPlus);
                    var cPlus = RenderOnRenderCropped(cropReduced, size.W, size.H, cropX0, cropY0, cropX1, cropY1);
                    int cropDiffReduced = CountDifferingPixels(c0, cPlus);
                    Check(cropDiffReduced == 0,
                        $"Portal.CroppedOnRenderReducedMotionFrozen_{size.Label}",
                        $"Cropped portal region [{cropX0}..{cropX1},{cropY0}..{cropY1}] unchanged (diffPixels={cropDiffReduced}).",
                        $"Cropped portal region changed despite ReducedMotion=true (diffPixels={cropDiffReduced}).");

                    SetField(cropActive, "time", 0.0);
                    var ca0 = RenderOnRenderCropped(cropActive, size.W, size.H, cropX0, cropY0, cropX1, cropY1);
                    SetField(cropActive, "time", peakPlus);
                    var caPlus = RenderOnRenderCropped(cropActive, size.W, size.H, cropX0, cropY0, cropX1, cropY1);
                    int cropDiffActive = CountDifferingPixels(ca0, caPlus);
                    Check(cropDiffActive > 0,
                        $"Portal.CroppedOnRenderActiveShimmerMoves_{size.Label}",
                        $"Cropped portal region changed when ReducedMotion=false (diffPixels={cropDiffActive}).",
                        "Cropped portal region did not change when ReducedMotion=false.");
                }
                finally
                {
                    cropReduced.StopAnimation();
                    cropActive.StopAnimation();
                }
            }

            // 3. Live DispatcherTimer tick check: time must not advance when ReducedMotion=true
            var tickReduced = new AquariumView { ReducedMotion = true };
            var tickActive = new AquariumView { ReducedMotion = false };
            try
            {
                SetField(tickReduced, "time", 0.0);
                var timerR = GetField<DispatcherTimer>(tickReduced, "timer");
                var fireTick = typeof(DispatcherTimer).GetMethod("FireTick", BindingFlags.Instance | BindingFlags.NonPublic);
                if (fireTick is null)
                    throw new MissingMethodException(typeof(DispatcherTimer).FullName, "FireTick");

                for (int i = 0; i < 20; i++)
                    fireTick.Invoke(timerR, null);

                double tReducedAfter = GetField<double>(tickReduced, "time");
                Check(Math.Abs(tReducedAfter) < 1e-12,
                    "Aquarium.TimerTickFreezesTimeWhenReducedMotion",
                    $"time remained {tReducedAfter:F6} after 20 ticks.",
                    $"time advanced to {tReducedAfter:F6} despite ReducedMotion=true.");

                SetField(tickActive, "time", 0.0);
                var timerA = GetField<DispatcherTimer>(tickActive, "timer");
                for (int i = 0; i < 20; i++)
                    fireTick.Invoke(timerA, null);

                double tActiveAfter = GetField<double>(tickActive, "time");
                double expectedActive = 20 * 0.035;
                Check(Math.Abs(tActiveAfter - expectedActive) < 1e-9,
                    "Aquarium.TimerTickAdvancesTimeWhenActive",
                    $"time advanced to {tActiveAfter:F6} (expected {expectedActive:F6}) after 20 ticks.",
                    $"Unexpected time value {tActiveAfter:F6} (expected {expectedActive:F6}).");
            }
            finally
            {
                tickReduced.StopAnimation();
                tickActive.StopAnimation();
            }

            // 4. DesktopOverlay propagates ReducedMotion to fish AquariumView and freezes its animation time
            var overlay = new DesktopOverlay(reducedMotion: true);
            try
            {
                var fish = GetField<AquariumView>(overlay, "fish");
                SetField(fish, "time", 0.0);
                var fishTimer = GetField<DispatcherTimer>(fish, "timer");
                var fireTick = typeof(DispatcherTimer).GetMethod("FireTick", BindingFlags.Instance | BindingFlags.NonPublic)!;
                for (int i = 0; i < 20; i++)
                    fireTick.Invoke(fishTimer, null);

                double fishTime = GetField<double>(fish, "time");
                Check(fish.ReducedMotion && Math.Abs(fishTime) < 1e-12,
                    "Overlay.ReducedMotionFreezesFishTime",
                    $"fish.ReducedMotion={fish.ReducedMotion}, time={fishTime:F6} after 20 ticks.",
                    $"fish.ReducedMotion={fish.ReducedMotion}, time={fishTime:F6}.");
                Info("Overlay.GlidePolicyDeferred", "Window-level movementTimer glide under ReducedMotion remains deferred per Receipt.");
            }
            finally
            {
                overlay.Close();
            }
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
        Console.WriteLine($"Reduced-Motion Harness Summary: {_pass} PASS, {_fail} FAIL, {_info} INFO");
        return _fail == 0 ? 0 : 2;
    }
}
'@

    [System.IO.File]::WriteAllText((Join-Path $tempDir 'HappyBubblePortalR1ReducedMotionV2.csproj'), $tempCsproj, $utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $tempDir 'Program.cs'), $programCs, $utf8NoBom)

    Write-Host ''
    Write-Host "Building isolated .NET 10 WPF reduced-motion harness: $tempDir"
    & dotnet build (Join-Path $tempDir 'HappyBubblePortalR1ReducedMotionV2.csproj') -c Release --nologo
    if ($LASTEXITCODE -eq 0) {
        Record-Result 'PASS' 'Build.IsolatedTempProject' 'dotnet build succeeded on actual saved BubblePortal R1 source.'
    } else {
        Record-Result 'FAIL' 'Build.IsolatedTempProject' "dotnet build failed with exit code $LASTEXITCODE"
        throw "Build failed; skipping harness execution."
    }

    Write-Host ''
    Write-Host 'Running isolated reduced-motion validation harness...'
    & dotnet run --project (Join-Path $tempDir 'HappyBubblePortalR1ReducedMotionV2.csproj') -c Release --no-build
    $harnessExitCode = $LASTEXITCODE
    if ($harnessExitCode -eq 0) {
        Record-Result 'PASS' 'Harness.ExitCode' 'Harness returned exit code 0.'
    } else {
        Record-Result 'FAIL' 'Harness.ExitCode' "Harness returned exit code $harnessExitCode."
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
Write-Host 'Validation script complete. Human review and execution required.'

if ($psFail -gt 0) {
    exit 1
}
exit 0
