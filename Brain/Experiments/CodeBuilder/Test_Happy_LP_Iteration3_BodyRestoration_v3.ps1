param(
    [switch]$KeepTemp
)

$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$v3SourceRel = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
$v3ProjRel   = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj'
$r2SourceRel = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.cs'
$r2ProjRel   = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.csproj'

$v3SourcePath = Join-Path $root $v3SourceRel
$v3ProjPath   = Join-Path $root $v3ProjRel
$r2SourcePath = Join-Path $root $r2SourceRel
$r2ProjPath   = Join-Path $root $r2ProjRel

$script:passCount = 0
$script:failCount = 0
$script:infoCount = 0

function Report-Result {
    param(
        [ValidateSet('PASS', 'FAIL', 'INFO')]
        [string]$Status,
        [string]$Name,
        [string]$Detail
    )

    if ($Status -eq 'PASS') {
        $script:passCount++
        Write-Host "[PASS] $Name - $Detail" -ForegroundColor Green
    }
    elseif ($Status -eq 'FAIL') {
        $script:failCount++
        Write-Host "[FAIL] $Name - $Detail" -ForegroundColor Red
    }
    else {
        $script:infoCount++
        Write-Host "[INFO] $Name - $Detail" -ForegroundColor Yellow
    }
}

Write-Host '===================================================================='
Write-Host 'Happy LP Iteration 3 - Body Restoration v3 Validation Script'
Write-Host 'Note: Compiles and tests the ACTUAL saved v3 source file in an'
Write-Host 'isolated temporary .NET 10 WPF project. Does NOT modify repo files.'
Write-Host '===================================================================='
Write-Host ''

# 1. File existence & preservation hashes
$requiredFiles = @(
    @{ Label = 'V3 source'; Path = $v3SourcePath; Rel = $v3SourceRel },
    @{ Label = 'V3 project'; Path = $v3ProjPath; Rel = $v3ProjRel },
    @{ Label = 'R2 baseline source'; Path = $r2SourcePath; Rel = $r2SourceRel },
    @{ Label = 'R2 baseline project'; Path = $r2ProjPath; Rel = $r2ProjRel }
)

$allExist = $true
foreach ($item in $requiredFiles) {
    if (Test-Path -LiteralPath $item.Path -PathType Leaf) {
        $hash = (Get-FileHash -LiteralPath $item.Path -Algorithm SHA256).Hash
        Report-Result -Status 'PASS' -Name "$($item.Label) exists" -Detail "$($item.Rel) (SHA256: $hash)"
    }
    else {
        Report-Result -Status 'FAIL' -Name "$($item.Label) exists" -Detail "Missing: $($item.Rel)"
        $allExist = $false
    }
}

if (-not $allExist) {
    Write-Host ''
    Write-Host 'Aborting: required repository files are missing.' -ForegroundColor Red
    exit 1
}

# 2. Source integrity, UTF-8 preservation, and bounded diff check
$v3Source = [System.IO.File]::ReadAllText($v3SourcePath, [System.Text.Encoding]::UTF8)
$r2Source = [System.IO.File]::ReadAllText($r2SourcePath, [System.Text.Encoding]::UTF8)
$v3ProjText = [System.IO.File]::ReadAllText($v3ProjPath, [System.Text.Encoding]::UTF8)

$arrow = [string][char]0x2194
$emDash = [string][char]0x2014

$expectedUiStrings = @(
    "Manual aquarium $arrow Happy round trip",
    "EVENT JSON $emDash give this to Happy",
    "ACTION JSON $emDash paste Happy's answer"
)

$utf8Ok = $true
foreach ($uiStr in $expectedUiStrings) {
    if ($v3Source.IndexOf($uiStr, [StringComparison]::Ordinal) -lt 0) {
        $utf8Ok = $false
        Report-Result -Status 'FAIL' -Name 'UTF-8 UI string intact' -Detail "Missing expected string: $uiStr"
    }
}
if ($utf8Ok) {
    Report-Result -Status 'PASS' -Name 'UTF-8 UI strings intact' -Detail 'All 3 non-ASCII MainWindow labels (U+2194, U+2014) decoded cleanly as UTF-8.'
}

$v3Norm = $v3Source.Replace("`r`n", "`n").Replace("`r", "`n")
$r2Norm = $r2Source.Replace("`r`n", "`n").Replace("`r", "`n")

$drawFishMarker = '    private void DrawFish(DrawingContext dc, double width, double height)'
$drawSpeechMarker = '    private void DrawSpeech(DrawingContext dc, double width, double height)'

$v3Start = $v3Norm.IndexOf($drawFishMarker, [StringComparison]::Ordinal)
$v3End   = $v3Norm.IndexOf($drawSpeechMarker, [StringComparison]::Ordinal)
$r2Start = $r2Norm.IndexOf($drawFishMarker, [StringComparison]::Ordinal)
$r2End   = $r2Norm.IndexOf($drawSpeechMarker, [StringComparison]::Ordinal)

if ($v3Start -ge 0 -and $v3End -gt $v3Start -and $r2Start -ge 0 -and $r2End -gt $r2Start) {
    $v3Prefix = $v3Norm.Substring(0, $v3Start)
    $r2Prefix = $r2Norm.Substring(0, $r2Start)
    $v3Suffix = $v3Norm.Substring($v3End)
    $r2Suffix = $r2Norm.Substring($r2End)

    if ([string]::Equals($v3Prefix, $r2Prefix, [StringComparison]::Ordinal) -and
        [string]::Equals($v3Suffix, $r2Suffix, [StringComparison]::Ordinal)) {
        Report-Result -Status 'PASS' -Name 'Bounded diff vs R2' -Detail 'Everything outside AquariumView.DrawFish is byte-for-byte identical (newline-normalized) to R2.'
    }
    else {
        Report-Result -Status 'FAIL' -Name 'Bounded diff vs R2' -Detail 'Detected unexpected differences outside AquariumView.DrawFish.'
    }
}
else {
    Report-Result -Status 'FAIL' -Name 'Bounded diff vs R2' -Detail 'Could not locate DrawFish/DrawSpeech markers in R2 or v3 source.'
}

# 3. Validate actual saved v3 .csproj XML
try {
    [xml]$projXml = $v3ProjText
    $pg = $projXml.Project.PropertyGroup
    $compileInc = $projXml.Project.ItemGroup.Compile.Include

    $projOk = (
        $pg.OutputType -eq 'WinExe' -and
        $pg.TargetFramework -eq 'net10.0-windows' -and
        $pg.UseWPF -eq 'true' -and
        $pg.Nullable -eq 'enable' -and
        $pg.ImplicitUsings -eq 'enable' -and
        $pg.AssemblyName -eq 'HappyAquariumBridgeMilestone2_BodyRestoration_v3' -and
        $pg.RootNamespace -eq 'HappyAquariumBridgeMilestone2' -and
        $pg.EnableDefaultCompileItems -eq 'false' -and
        $compileInc -eq 'HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
    )

    if ($projOk) {
        Report-Result -Status 'PASS' -Name 'V3 csproj configuration' -Detail 'Targets net10.0-windows WPF WinExe and explicitly compiles only the saved v3 source.'
    }
    else {
        Report-Result -Status 'FAIL' -Name 'V3 csproj configuration' -Detail "Unexpected property values in $v3ProjRel"
    }
}
catch {
    Report-Result -Status 'FAIL' -Name 'V3 csproj configuration' -Detail "XML parse error: $($_.Exception.Message)"
}

# 4. Check dotnet CLI availability
$dotnetCmd = Get-Command dotnet -ErrorAction SilentlyContinue
if ($null -eq $dotnetCmd) {
    Report-Result -Status 'FAIL' -Name 'dotnet CLI available' -Detail 'dotnet was not found on PATH.'
    exit 1
}
$dotnetVersion = (& dotnet --version 2>&1 | Out-String).Trim()
Report-Result -Status 'PASS' -Name 'dotnet CLI available' -Detail "dotnet version: $dotnetVersion"

# 5. Isolated temporary .NET 10 WPF project compiling ACTUAL saved v3 source
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("HappyV3_Validation_" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempDir | Out-Null
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

try {
    $escapedSourcePath = [System.Security.SecurityElement]::Escape($v3SourcePath)
    $harnessProjPath = Join-Path $tempDir 'HappyV3ValidationHarness.csproj'
    $harnessProgramPath = Join-Path $tempDir 'Program.cs'

    $harnessProjXml = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <StartupObject>HappyV3ValidationHarness.Program</StartupObject>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="$escapedSourcePath" Link="HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs" />
    <Compile Include="Program.cs" />
  </ItemGroup>
</Project>
"@

    $harnessProgramCs = @'
using System;
using System.Collections.Generic;
using System.Reflection;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Threading;
using HappyAquariumBridgeMilestone2;

namespace HappyV3ValidationHarness;

public static class Program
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
        if (condition) Pass(name, passDetail);
        else Fail(name, failDetail);
    }

    private static bool Near(double a, double b, double eps = 0.01) => Math.Abs(a - b) <= eps;

    private static bool ColorEquals(Color c, byte a, byte r, byte g, byte b) =>
        c.A == a && c.R == r && c.G == g && c.B == b;

    private static void StopTimer(AquariumView view)
    {
        var timerField = typeof(AquariumView).GetField("timer", BindingFlags.Instance | BindingFlags.NonPublic);
        if (timerField?.GetValue(view) is DispatcherTimer dt)
            dt.Stop();
    }

    private static void CollectDrawings(DrawingGroup group, List<GeometryDrawing> drawings, List<Transform> transforms)
    {
        if (group.Transform is not null)
            transforms.Add(group.Transform);

        foreach (var child in group.Children)
        {
            if (child is DrawingGroup nested)
                CollectDrawings(nested, drawings, transforms);
            else if (child is GeometryDrawing gd)
                drawings.Add(gd);
        }
    }

    private static (List<GeometryDrawing> Drawings, List<Transform> Transforms) RenderDrawFish(
        AquariumView view, MethodInfo drawFish, double width, double height)
    {
        var group = new DrawingGroup();
        using (var dc = group.Open())
        {
            drawFish.Invoke(view, new object[] { dc, width, height });
        }
        var drawings = new List<GeometryDrawing>();
        var transforms = new List<Transform>();
        CollectDrawings(group, drawings, transforms);
        return (drawings, transforms);
    }

    private static void CollectTextBlocks(DependencyObject node, List<string> texts)
    {
        if (node is TextBlock tb)
            texts.Add(tb.Text);

        foreach (var child in LogicalTreeHelper.GetChildren(node))
        {
            if (child is DependencyObject dep)
                CollectTextBlocks(dep, texts);
        }
    }

    private static string MakeActionJson(
        string version = "1.0",
        string? id = "act-1",
        string replyTo = "evt-1",
        string source = "happy",
        string target = "happy-aquarium",
        string type = "swim",
        string? time = null,
        string? dataJson = null,
        bool omitData = false)
    {
        var ts = time ?? DateTimeOffset.UtcNow.ToString("O");
        var dataPart = omitData ? "" : $",\"data\":{dataJson ?? "{\"landmark\":\"treasure chest\"}"}";
        var idJson = id is null ? "null" : JsonSerializer.Serialize(id);
        return $"{{\"version\":{JsonSerializer.Serialize(version)},\"id\":{idJson},\"replyTo\":{JsonSerializer.Serialize(replyTo)},\"source\":{JsonSerializer.Serialize(source)},\"target\":{JsonSerializer.Serialize(target)},\"type\":{JsonSerializer.Serialize(type)},\"time\":{JsonSerializer.Serialize(ts)}{dataPart}}}";
    }

    [STAThread]
    public static int Main()
    {
        Console.WriteLine("--- Automated BridgeContract & Boundary Tests ---");
        RunContractTests();

        Console.WriteLine();
        Console.WriteLine("--- Automated MainWindow UTF-8 UI Tests ---");
        RunMainWindowTests();

        Console.WriteLine();
        Console.WriteLine("--- Automated AquariumView V2 Visual Primitive Tests ---");
        RunVisualPrimitiveTests();

        Console.WriteLine();
        Console.WriteLine("--- Automated AquariumView Swimming & Regression Tests ---");
        RunMovementAndRegressionTests();

        Console.WriteLine();
        Console.WriteLine($"Harness summary: PASS={_pass}, FAIL={_fail}, INFO={_info}");
        return _fail == 0 ? 0 : 1;
    }

    private static void RunContractTests()
    {
        var evt = BridgeContract.CreateGreetingEvent();
        Check(
            evt.Version == "1.0" &&
            evt.Source == "happy-aquarium" &&
            evt.Target == "happy" &&
            evt.Type == "observation" &&
            !string.IsNullOrWhiteSpace(evt.Id) &&
            DateTimeOffset.TryParse(evt.Time, null, System.Globalization.DateTimeStyles.RoundtripKind, out var evtTs) &&
            evtTs.Offset == TimeSpan.Zero,
            "CreateGreetingEvent contract",
            $"Valid observation event created (id={evt.Id}).",
            "CreateGreetingEvent produced unexpected metadata.");

        var accepted = new HashSet<string>(StringComparer.Ordinal);

        // Empty, whitespace, malformed, null
        Check(!BridgeContract.ValidateAction("", "evt-1", accepted).Accepted,
            "Reject empty JSON", "Empty JSON rejected.", "Empty JSON was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction("   \t\n ", "evt-1", accepted).Accepted,
            "Reject whitespace JSON", "Whitespace JSON rejected.", "Whitespace JSON was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction("{not json", "evt-1", accepted).Accepted,
            "Reject malformed JSON", "Malformed JSON rejected.", "Malformed JSON was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction("null", "evt-1", accepted).Accepted,
            "Reject null JSON", "JSON null rejected.", "JSON null was unexpectedly accepted.");

        // Envelope validation
        Check(!BridgeContract.ValidateAction(MakeActionJson(version: "2.0"), "evt-1", accepted).Accepted,
            "Reject unsupported version", "Version 2.0 rejected.", "Version 2.0 was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: ""), "evt-1", accepted).Accepted,
            "Reject empty id", "Empty id rejected.", "Empty id was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "   "), "evt-1", accepted).Accepted,
            "Reject whitespace id", "Whitespace id rejected.", "Whitespace id was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: null), "evt-1", accepted).Accepted,
            "Reject null id", "Null id rejected.", "Null id was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(replyTo: "wrong"), "evt-1", accepted).Accepted,
            "Reject mismatched replyTo", "Mismatched replyTo rejected.", "Mismatched replyTo was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(source: "other"), "evt-1", accepted).Accepted,
            "Reject invalid source", "Invalid source rejected.", "Invalid source was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(target: "other"), "evt-1", accepted).Accepted,
            "Reject invalid target", "Invalid target rejected.", "Invalid target was unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(type: "dance"), "evt-1", accepted).Accepted,
            "Reject unsupported type", "Unsupported type rejected.", "Unsupported type was unexpectedly accepted.");

        // Rejected id must not block later valid use
        var badReply = BridgeContract.ValidateAction(MakeActionJson(id: "reuse-after-fail", replyTo: "wrong"), "evt-1", accepted);
        var retryGood = BridgeContract.ValidateAction(MakeActionJson(id: "reuse-after-fail", replyTo: "evt-1"), "evt-1", accepted);
        Check(!badReply.Accepted && retryGood.Accepted,
            "Rejected id does not poison set",
            "Id rejected for bad replyTo succeeded when resent validly.",
            "Rejected id blocked subsequent valid submission.");

        // Accepted id rejected across different pendingEventId
        accepted.Add("dup-id");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "dup-id", replyTo: "evt-1"), "evt-1", accepted).Accepted,
            "Reject duplicate id (same event)", "Duplicate accepted id rejected.", "Duplicate id accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "dup-id", replyTo: "evt-2"), "evt-2", accepted).Accepted,
            "Reject duplicate id (different event)", "Duplicate accepted id rejected on new pending event.", "Duplicate id accepted on new pending event.");

        // Case-insensitive type normalization
        var upperSwim = BridgeContract.ValidateAction(MakeActionJson(id: "norm-1", type: "SWIM"), "evt-1", accepted);
        Check(upperSwim.Accepted && upperSwim.Action?.Type == "swim",
            "Type normalization (SWIM -> swim)",
            $"Accepted and normalized to '{upperSwim.Action?.Type}'.",
            $"Expected accepted 'swim', got accepted={upperSwim.Accepted}, type='{upperSwim.Action?.Type}'.");

        // Timestamps
        var utcNow = DateTimeOffset.UtcNow;
        Check(BridgeContract.ValidateAction(MakeActionJson(id: "ts-plus4", time: utcNow.AddMinutes(4).ToString("O")), "evt-1", accepted).Accepted,
            "Timestamp boundary +4 min UTC", "Accepted.", "Unexpectedly rejected.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "ts-plus6", time: utcNow.AddMinutes(6).ToString("O")), "evt-1", accepted).Accepted,
            "Timestamp boundary +6 min UTC", "Rejected.", "Unexpectedly accepted.");
        Check(BridgeContract.ValidateAction(MakeActionJson(id: "ts-minus23h50m", time: utcNow.AddHours(-23).AddMinutes(-50).ToString("O")), "evt-1", accepted).Accepted,
            "Timestamp boundary -23h50m UTC", "Accepted.", "Unexpectedly rejected.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "ts-minus24h5m", time: utcNow.AddHours(-24).AddMinutes(-5).ToString("O")), "evt-1", accepted).Accepted,
            "Timestamp boundary -24h05m UTC", "Rejected.", "Unexpectedly accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "ts-offset", time: utcNow.ToOffset(TimeSpan.FromHours(2)).ToString("O")), "evt-1", accepted).Accepted,
            "Reject non-UTC offset (+02:00)", "Rejected.", "Unexpectedly accepted.");

        var naiveTs = utcNow.ToString("yyyy-MM-ddTHH:mm:ss");
        var naiveRes = BridgeContract.ValidateAction(MakeActionJson(id: "ts-naive", time: naiveTs), "evt-1", accepted);
        Info("Naive timestamp behavior",
            $"Accepted={naiveRes.Accepted} on host offset {TimeZoneInfo.Local.GetUtcOffset(utcNow)} (RoundtripKind treats naive timestamps as local).");

        // Data validation: missing / wrong kind
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "data-missing", omitData: true), "evt-1", accepted).Accepted,
            "Reject missing data", "Missing data rejected.", "Missing data accepted.");
        Check(!BridgeContract.ValidateAction(MakeActionJson(id: "data-array", dataJson: "[]"), "evt-1", accepted).Accepted,
            "Reject array data", "Array data rejected.", "Array data accepted.");

        // Swim landmarks
        string[] landmarks = { "castle", "treasure chest", "treasureChest", "plants", "name sign" };
        for (var i = 0; i < landmarks.Length; i++)
        {
            var lm = landmarks[i];
            var res = BridgeContract.ValidateAction(
                MakeActionJson(id: $"lm-{i}", type: "swim", dataJson: $"{{\"landmark\":{JsonSerializer.Serialize(lm)}}}"),
                "evt-1", accepted);
            Check(res.Accepted, $"Swim landmark '{lm}'", "Accepted.", $"Rejected: {res.Message}");
        }
        Check(!BridgeContract.ValidateAction(
            MakeActionJson(id: "lm-bad", type: "swim", dataJson: "{\"landmark\":\"volcano\"}"), "evt-1", accepted).Accepted,
            "Reject unknown swim landmark", "Rejected.", "Unexpectedly accepted.");

        // Mood
        Check(BridgeContract.ValidateAction(
            MakeActionJson(id: "mood-ok", type: "mood", dataJson: "{\"mood\":\"curious\"}"), "evt-1", accepted).Accepted,
            "Accept valid mood", "Accepted.", "Rejected.");
        Check(!BridgeContract.ValidateAction(
            MakeActionJson(id: "mood-ws", type: "mood", dataJson: "{\"mood\":\"   \"}"), "evt-1", accepted).Accepted,
            "Reject whitespace mood", "Rejected.", "Unexpectedly accepted.");

        // Speech boundaries (160 accept, 161 reject)
        var s160 = new string('a', 160);
        var s161 = new string('a', 161);
        Check(!BridgeContract.ValidateAction(
            MakeActionJson(id: "sp-ws", type: "speech", dataJson: "{\"text\":\"  \"}"), "evt-1", accepted).Accepted,
            "Reject whitespace speech", "Rejected.", "Unexpectedly accepted.");
        Check(BridgeContract.ValidateAction(
            MakeActionJson(id: "sp-160", type: "speech", dataJson: $"{{\"text\":\"{s160}\"}}"), "evt-1", accepted).Accepted,
            "Accept 160-char speech", "Accepted.", "Rejected.");
        Check(!BridgeContract.ValidateAction(
            MakeActionJson(id: "sp-161", type: "speech", dataJson: $"{{\"text\":\"{s161}\"}}"), "evt-1", accepted).Accepted,
            "Reject 161-char speech", "Rejected.", "Unexpectedly accepted.");

        // Quiet / continue
        Check(BridgeContract.ValidateAction(
            MakeActionJson(id: "q-ok", type: "quiet", dataJson: "{}"), "evt-1", accepted).Accepted,
            "Accept empty quiet", "Accepted.", "Rejected.");
        Check(!BridgeContract.ValidateAction(
            MakeActionJson(id: "q-bad", type: "quiet", dataJson: "{\"extra\":1}"), "evt-1", accepted).Accepted,
            "Reject non-empty quiet", "Rejected.", "Unexpectedly accepted.");
        Check(BridgeContract.ValidateAction(
            MakeActionJson(id: "c-ok", type: "continue", dataJson: "{}"), "evt-1", accepted).Accepted,
            "Accept empty continue", "Accepted.", "Rejected.");
        Check(!BridgeContract.ValidateAction(
            MakeActionJson(id: "c-bad", type: "continue", dataJson: "{\"extra\":true}"), "evt-1", accepted).Accepted,
            "Reject non-empty continue", "Rejected.", "Unexpectedly accepted.");

        // Non-ASCII serialization round-trip
        var utfText = "Hello \u2194 Happy \u2014 OK";
        var utfRes = BridgeContract.ValidateAction(
            MakeActionJson(id: "sp-utf8", type: "speech", dataJson: $"{{\"text\":{JsonSerializer.Serialize(utfText)}}}"),
            "evt-1", accepted);
        Check(utfRes.Accepted && utfRes.Action?.Data.GetProperty("text").GetString() == utfText,
            "UTF-8 speech round-trip", "Preserved U+2194 and U+2014 cleanly.", "UTF-8 round-trip mismatch.");
    }

    private static void RunMainWindowTests()
    {
        var window = new MainWindow();
        try
        {
            var texts = new List<string>();
            CollectTextBlocks(window, texts);

            var expected = new[]
            {
                "Manual aquarium \u2194 Happy round trip",
                "EVENT JSON \u2014 give this to Happy",
                "ACTION JSON \u2014 paste Happy's answer"
            };

            foreach (var label in expected)
            {
                Check(texts.Contains(label),
                    $"MainWindow label intact: {label}",
                    "Exact label found in constructed MainWindow logical tree.",
                    "Label missing or corrupted in constructed MainWindow.");
            }
        }
        finally
        {
            var aqField = typeof(MainWindow).GetField("aquarium", BindingFlags.Instance | BindingFlags.NonPublic);
            if (aqField?.GetValue(window) is AquariumView aq)
                StopTimer(aq);
            window.Close();
        }
    }

    private static void RunVisualPrimitiveTests()
    {
        var view = new AquariumView();
        StopTimer(view);

        var flags = BindingFlags.Instance | BindingFlags.NonPublic;
        var drawFish = typeof(AquariumView).GetMethod("DrawFish", flags)!;
        var timeField = typeof(AquariumView).GetField("time", flags)!;
        var swimTargetField = typeof(AquariumView).GetField("swimTarget", flags)!;
        var fishPosMethod = typeof(AquariumView).GetMethod("FishPosition", flags)!;

        // Baseline resting frame: time=0, ReducedMotion=true
        view.ReducedMotion = true;
        timeField.SetValue(view, 0.0);
        var (d0, t0) = RenderDrawFish(view, drawFish, 755, 760);

        Check(d0.Count == 12,
            "DrawFish primitive count",
            $"Emitted expected 12 GeometryDrawing primitives (glow, tail, body, belly, 2 fins, 3 eye layers, mouth, 2 sparkles).",
            $"Expected 12 GeometryDrawing primitives, got {d0.Count}.");

        if (d0.Count == 12)
        {
            // 0: Glow
            var glowBrush = d0[0].Brush as RadialGradientBrush;
            var glowGeo = d0[0].Geometry as EllipseGeometry;
            Check(glowBrush is not null && glowBrush.GradientStops.Count == 2 &&
                  ColorEquals(glowBrush.GradientStops[0].Color, 100, 255, 244, 142) &&
                  ColorEquals(glowBrush.GradientStops[1].Color, 0, 255, 220, 80) &&
                  glowGeo is not null && Near(glowGeo.Center.X, -4) && Near(glowGeo.Center.Y, 0) &&
                  Near(glowGeo.RadiusX, 112) && Near(glowGeo.RadiusY, 88),
                "V2 Glow primitive",
                "Exact V2 radial glow (alpha 100 -> 0, center (-4,0), radii 112x88).",
                "Glow primitive deviated from V2 baseline.");

            // 1: Tail
            var tailBrush = d0[1].Brush as SolidColorBrush;
            var tailPenBrush = d0[1].Pen?.Brush as SolidColorBrush;
            var tailBounds = d0[1].Geometry?.Bounds ?? Rect.Empty;
            Check(tailBrush is not null && ColorEquals(tailBrush.Color, 255, 242, 145, 35) &&
                  tailPenBrush is not null && ColorEquals(tailPenBrush.Color, 255, 203, 104, 25) &&
                  Near(d0[1].Pen!.Thickness, 2) &&
                  Near(tailBounds.Left, -126) && Near(tailBounds.Right, -68) &&
                  Near(tailBounds.Top, -60) && Near(tailBounds.Bottom, 60),
                "V2 Tail primitive & coords",
                $"Exact V2 tail brush/pen and bounds ({tailBounds.Left:F1},{tailBounds.Top:F1} -> {tailBounds.Right:F1},{tailBounds.Bottom:F1}).",
                $"Tail deviated from V2 baseline (bounds={tailBounds}).");

            // 2: Body
            var bodyBrush = d0[2].Brush as RadialGradientBrush;
            var bodyPenBrush = d0[2].Pen?.Brush as SolidColorBrush;
            var bodyGeo = d0[2].Geometry as EllipseGeometry;
            Check(bodyBrush is not null && bodyBrush.GradientStops.Count == 2 &&
                  ColorEquals(bodyBrush.GradientStops[0].Color, 255, 255, 207, 74) &&
                  ColorEquals(bodyBrush.GradientStops[1].Color, 255, 218, 108, 22) &&
                  Near(bodyBrush.Center.X, 0.35) && Near(bodyBrush.Center.Y, 0.32) &&
                  Near(bodyBrush.GradientOrigin.X, 0.30) && Near(bodyBrush.GradientOrigin.Y, 0.25) &&
                  Near(bodyBrush.RadiusX, 0.75) && Near(bodyBrush.RadiusY, 0.75) &&
                  bodyPenBrush is not null && ColorEquals(bodyPenBrush.Color, 255, 185, 85, 20) &&
                  Near(d0[2].Pen!.Thickness, 2) &&
                  bodyGeo is not null && Near(bodyGeo.RadiusX, 80) && Near(bodyGeo.RadiusY, 54),
                "V2 Gradient body primitive",
                "Exact V2 radial gradient body, origin, radii, pen, and 80x54 ellipse.",
                "Body primitive deviated from V2 baseline.");

            // 3: Belly
            var bellyBrush = d0[3].Brush as SolidColorBrush;
            var bellyGeo = d0[3].Geometry as EllipseGeometry;
            Check(bellyBrush is not null && ColorEquals(bellyBrush.Color, 190, 255, 234, 150) &&
                  bellyGeo is not null && Near(bellyGeo.Center.X, 18) && Near(bellyGeo.Center.Y, 25) &&
                  Near(bellyGeo.RadiusX, 47) && Near(bellyGeo.RadiusY, 24),
                "V2 Belly primitive",
                "Exact V2 cream belly (alpha 190, center (18,25), radii 47x24).",
                "Belly primitive deviated from V2 baseline.");

            // 4 & 5: Fins
            var fin1Brush = d0[4].Brush as SolidColorBrush;
            var fin1Geo = d0[4].Geometry as EllipseGeometry;
            var fin2Brush = d0[5].Brush as SolidColorBrush;
            var fin2Geo = d0[5].Geometry as EllipseGeometry;
            Check(fin1Brush is not null && ColorEquals(fin1Brush.Color, 190, 255, 174, 77) &&
                  fin2Brush is not null && ColorEquals(fin2Brush.Color, 190, 255, 174, 77) &&
                  fin1Geo is not null && Near(fin1Geo.Center.X, -2) && Near(fin1Geo.Center.Y, -52) &&
                  Near(fin1Geo.RadiusX, 17) && Near(fin1Geo.RadiusY, 35) &&
                  fin2Geo is not null && Near(fin2Geo.Center.X, -5) && Near(fin2Geo.Center.Y, 52) &&
                  Near(fin2Geo.RadiusX, 17) && Near(fin2Geo.RadiusY, 35),
                "V2 Fins primitives (at rest)",
                "Exact V2 translucent orange-gold fins at (-2,-52) and (-5,52), radii 17x35.",
                "Fin primitives deviated from V2 baseline.");

            // 6,7,8: Eye white, pupil, highlight
            var eyeW = d0[6].Geometry as EllipseGeometry;
            var eyeP = d0[7].Geometry as EllipseGeometry;
            var eyeH = d0[8].Geometry as EllipseGeometry;
            var eyeHBrush = d0[8].Brush as SolidColorBrush;
            Check(eyeW is not null && Near(eyeW.Center.X, 42) && Near(eyeW.Center.Y, -18) &&
                  eyeP is not null && Near(eyeP.Center.X, 46) && Near(eyeP.Center.Y, -16) &&
                  eyeH is not null && Near(eyeH.Center.X, 49) && Near(eyeH.Center.Y, -21) &&
                  Near(eyeH.RadiusX, 4) && Near(eyeH.RadiusY, 5) &&
                  eyeHBrush is not null && ColorEquals(eyeHBrush.Color, 255, 255, 255, 255),
                "V2 Eye & highlight primitives",
                "Exact V2 eye white, pupil, and white highlight at (49,-21).",
                "Eye or highlight primitive deviated from V2 baseline.");

            // 9: Mouth
            var mouthPenBrush = d0[9].Pen?.Brush as SolidColorBrush;
            var mouthBounds = d0[9].Geometry?.Bounds ?? Rect.Empty;
            Check(d0[9].Brush is null &&
                  mouthPenBrush is not null && ColorEquals(mouthPenBrush.Color, 255, 121, 48, 48) &&
                  Near(d0[9].Pen!.Thickness, 3) &&
                  Near(mouthBounds.Left, 44) && Near(mouthBounds.Right, 67) &&
                  Near(mouthBounds.Top, 18) && mouthBounds.Bottom > 24.0 && mouthBounds.Bottom < 25.5,
                "V2 Cheerful mouth primitive",
                $"Exact V2 smile stroke Rgb(121,48,48) width 3 (bounds={mouthBounds.Left:F1},{mouthBounds.Top:F1} -> {mouthBounds.Right:F1},{mouthBounds.Bottom:F2}).",
                $"Mouth primitive missing or deviated (bounds={mouthBounds}).");

            // 10 & 11: Sparkles
            var sp1Brush = d0[10].Brush as SolidColorBrush;
            var sp1Geo = d0[10].Geometry as EllipseGeometry;
            var sp2Brush = d0[11].Brush as SolidColorBrush;
            var sp2Geo = d0[11].Geometry as EllipseGeometry;
            Check(sp1Brush is not null && ColorEquals(sp1Brush.Color, 255, 255, 245, 167) &&
                  sp2Brush is not null && ColorEquals(sp2Brush.Color, 255, 255, 245, 167) &&
                  sp1Geo is not null && Near(sp1Geo.Center.X, -28) && Near(sp1Geo.Center.Y, -25) && Near(sp1Geo.RadiusX, 4) &&
                  sp2Geo is not null && Near(sp2Geo.Center.X, -11) && Near(sp2Geo.Center.Y, -37) && Near(sp2Geo.RadiusX, 3),
                "V2 Scale sparkles primitives",
                "Exact V2 sparkles at (-28,-25) r=4 and (-11,-37) r=3.",
                "Sparkle primitives deviated from V2 baseline.");
        }

        // Animation check: time=0.7 with ReducedMotion=false vs true
        var testTime = 0.7;
        var expectedCalm = Math.Sin(testTime * 2.2);
        var expectedTailWiggle = Math.Sin(testTime * 10) * 7;

        view.ReducedMotion = false;
        timeField.SetValue(view, testTime);
        var (dAnim, _) = RenderDrawFish(view, drawFish, 755, 760);

        view.ReducedMotion = true;
        var (dCalm, _) = RenderDrawFish(view, drawFish, 755, 760);

        if (dAnim.Count == 12 && dCalm.Count == 12)
        {
            var animFinY = ((EllipseGeometry)dAnim[4].Geometry!).Center.Y;
            var animTailTop = dAnim[1].Geometry!.Bounds.Top;
            var calmFinY = ((EllipseGeometry)dCalm[4].Geometry!).Center.Y;
            var calmTailTop = dCalm[1].Geometry!.Bounds.Top;

            Check(Near(animFinY, -52 + expectedCalm * 3, 0.05) &&
                  Near(animTailTop, -60 + expectedTailWiggle, 0.05),
                "V2 Animation frequency & amplitude",
                $"time={testTime}: finY={animFinY:F2} (sin(t*2.2)*3), tailTop={animTailTop:F2} (sin(t*10)*7).",
                $"Unexpected animated values: finY={animFinY:F2}, tailTop={animTailTop:F2}.");

            Check(Near(calmFinY, -52) && Near(calmTailTop, -60),
                "ReducedMotion freezes fins and tail",
                $"ReducedMotion=true kept finY={calmFinY:F2}, tailTop={calmTailTop:F2} at rest.",
                $"ReducedMotion failed to freeze fins/tail: finY={calmFinY:F2}, tailTop={calmTailTop:F2}.");
        }

        // Horizontal flip transform checks
        var pos = (Point)fishPosMethod.Invoke(view, new object[] { 755.0, 760.0 })!;
        swimTargetField.SetValue(view, new Point(pos.X - 100, pos.Y));
        var (_, tLeft) = RenderDrawFish(view, drawFish, 755, 760);
        var leftScale = tLeft.Find(tr => tr is ScaleTransform) as ScaleTransform;

        swimTargetField.SetValue(view, new Point(pos.X + 100, pos.Y));
        var (_, tRight) = RenderDrawFish(view, drawFish, 755, 760);
        var rightScale = tRight.Find(tr => tr is ScaleTransform) as ScaleTransform;

        Check(leftScale is not null && Near(leftScale.ScaleX, -1) &&
              rightScale is not null && Near(rightScale.ScaleX, 1),
            "Horizontal flip direction",
            "ScaleX=-1 when swimming left; ScaleX=1 when swimming right.",
            "Unexpected horizontal ScaleTransform.");

        // Full OnRender smoke test (no exception)
        view.Measure(new Size(755, 760));
        view.Arrange(new Rect(0, 0, 755, 760));
        view.ShowObservation();
        var fullGroup = new DrawingGroup();
        var onRender = typeof(AquariumView).GetMethod("OnRender", flags)!;
        using (var dc = fullGroup.Open())
        {
            onRender.Invoke(view, new object[] { dc });
        }
        Check(fullGroup.Children.Count > 0,
            "Full OnRender smoke test",
            $"AquariumView.OnRender completed cleanly with {fullGroup.Children.Count} top-level drawings.",
            "AquariumView.OnRender produced empty output.");
    }

    private static void RunMovementAndRegressionTests()
    {
        var flags = BindingFlags.Instance | BindingFlags.NonPublic;
        var view = new AquariumView();
        view.Measure(new Size(755, 760));
        view.Arrange(new Rect(0, 0, 755, 760));

        try
        {
            var observedMsgs = new List<string>();
            view.ExpressionChanged += (_, msg) => observedMsgs.Add(msg);

            view.ShowObservation();
            Check(observedMsgs.Contains("Happy noticed an unexpected glow near the treasure chest."),
                "ShowObservation event",
                "Expected observation ExpressionChanged raised.",
                "Observation ExpressionChanged was not raised.");

            var landmarkPos = typeof(AquariumView).GetMethod("LandmarkPosition", BindingFlags.Static | BindingFlags.NonPublic)!;
            var castlePos = (Point)landmarkPos.Invoke(null, new object[] { 755.0, 760.0, "castle" })!;
            var nameSignPos = (Point)landmarkPos.Invoke(null, new object[] { 755.0, 760.0, "name sign" })!;
            var chestPos = (Point)landmarkPos.Invoke(null, new object[] { 755.0, 760.0, "treasure chest" })!;

            Info("Pre-existing R2 defect probe (name sign vs castle)",
                $"castle=({castlePos.X:F1},{castlePos.Y:F1}), name sign=({nameSignPos.X:F1},{nameSignPos.Y:F1}), identical={castlePos == nameSignPos} (DEFERRED, not an Iteration 3 regression).");

            var accepted = new HashSet<string>(StringComparer.Ordinal);
            var swimRes = BridgeContract.ValidateAction(
                MakeActionJson(id: "swim-chest", type: "swim", dataJson: "{\"landmark\":\"treasure chest\"}"),
                "evt-1", accepted);

            var frame = new DispatcherFrame();
            string? arrivedMsg = null;
            view.ExpressionChanged += (_, msg) =>
            {
                if (msg.StartsWith("Happy reached ", StringComparison.Ordinal))
                {
                    arrivedMsg = msg;
                    frame.Continue = false;
                }
            };

            var timeout = new DispatcherTimer { Interval = TimeSpan.FromSeconds(10) };
            timeout.Tick += (_, _) =>
            {
                timeout.Stop();
                frame.Continue = false;
            };

            view.Perform(swimRes.Action!);
            timeout.Start();
            Dispatcher.PushFrame(frame);
            timeout.Stop();

            var manualPosField = typeof(AquariumView).GetField("manualFishPosition", flags)!;
            var finalPos = manualPosField.GetValue(view) as Point?;
            var dist = finalPos.HasValue
                ? Math.Sqrt(Math.Pow(finalPos.Value.X - chestPos.X, 2) + Math.Pow(finalPos.Value.Y - chestPos.Y, 2))
                : double.NaN;

            Check(arrivedMsg == "Happy reached the treasure chest." && finalPos.HasValue && dist < 5.0,
                "Swim progression & arrival",
                $"Arrived cleanly: '{arrivedMsg}', distance to target={dist:F2} px.",
                $"Swim arrival failed or timed out: msg='{arrivedMsg}', dist={dist:F2}.");

            Info("Pre-existing R2 defect probe (manualFishPosition after arrival)",
                $"manualFishPosition is {(finalPos.HasValue ? $"still set to ({finalPos.Value.X:F1},{finalPos.Value.Y:F1})" : "null")} after arrival (DEFERRED, not an Iteration 3 regression).");

            // Confirm ReducedMotion halts timer advancement
            var timeField = typeof(AquariumView).GetField("time", flags)!;
            view.ConnectionPaused = true;
            view.ReducedMotion = true;
            var tBeforeCalm = (double)timeField.GetValue(view)!;

            var calmFrame = new DispatcherFrame();
            var calmWait = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(220) };
            calmWait.Tick += (_, _) => { calmWait.Stop(); calmFrame.Continue = false; };
            calmWait.Start();
            Dispatcher.PushFrame(calmFrame);

            var tAfterCalm = (double)timeField.GetValue(view)!;
            Check(Near(tBeforeCalm, tAfterCalm, 1e-9),
                "ReducedMotion halts animation clock",
                $"time stayed at {tAfterCalm:F4} during 220ms with ReducedMotion=true.",
                $"time advanced from {tBeforeCalm:F4} to {tAfterCalm:F4} despite ReducedMotion=true.");

            // Confirm local animation clock runs while ConnectionPaused=true and ReducedMotion=false
            view.ReducedMotion = false;
            var tBeforePaused = (double)timeField.GetValue(view)!;
            var runFrame = new DispatcherFrame();
            var runWait = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(220) };
            runWait.Tick += (_, _) => { runWait.Stop(); runFrame.Continue = false; };
            runWait.Start();
            Dispatcher.PushFrame(runFrame);

            var tAfterPaused = (double)timeField.GetValue(view)!;
            Check(tAfterPaused > tBeforePaused,
                "Timer advances while ConnectionPaused=true",
                $"time advanced from {tBeforePaused:F4} to {tAfterPaused:F4} with ConnectionPaused=true.",
                $"time did not advance ({tBeforePaused:F4} -> {tAfterPaused:F4}).");
        }
        finally
        {
            StopTimer(view);
        }
    }
}
'@

    [System.IO.File]::WriteAllText($harnessProjPath, $harnessProjXml, $utf8NoBom)
    [System.IO.File]::WriteAllText($harnessProgramPath, $harnessProgramCs, $utf8NoBom)

    Write-Host ''
    Write-Host "Building isolated temporary .NET 10 WPF project: $tempDir"
    $buildOutput = (& dotnet build $harnessProjPath --nologo --no-incremental 2>&1 | Out-String)
    $buildExit = $LASTEXITCODE
    Write-Host $buildOutput

    if ($buildExit -eq 0) {
        Report-Result -Status 'PASS' -Name 'Isolated net10.0-windows build' -Detail 'Actual saved v3 source compiled cleanly in isolated temp WPF project.'

        Write-Host ''
        Write-Host 'Running automated harness...'
        $runOutput = (& dotnet run --project $harnessProjPath --no-build --nologo 2>&1 | Out-String)
        $runExit = $LASTEXITCODE
        Write-Host $runOutput

        if ($runExit -eq 0) {
            Report-Result -Status 'PASS' -Name 'Automated harness execution' -Detail 'All automated contract, UI, visual-primitive, and regression checks passed.'
        }
        else {
            Report-Result -Status 'FAIL' -Name 'Automated harness execution' -Detail "Harness exited with code $runExit. Review individual [FAIL] lines above."
        }
    }
    else {
        Report-Result -Status 'FAIL' -Name 'Isolated net10.0-windows build' -Detail "dotnet build exited with code $buildExit."
    }
}
finally {
    if (-not $KeepTemp -and (Test-Path -LiteralPath $tempDir)) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
    elseif ($KeepTemp) {
        Write-Host "Kept temporary harness folder: $tempDir"
    }
}

Write-Host ''
Write-Host '===================================================================='
Write-Host "PowerShell-level summary: PASS=$($script:passCount), FAIL=$($script:failCount), INFO=$($script:infoCount)"
Write-Host '===================================================================='
Write-Host ''
Write-Host 'MANUAL VISUAL & INTERACTION CHECKLIST (execute separately):'
Write-Host "Launch: dotnet run --project `"$v3ProjPath`""
Write-Host '  [ ] 1. Verify Happy renders with soft radial glow, golden-orange gradient body,'
Write-Host '         pale-gold belly, translucent upper/lower fins, outlined wiggling tail,'
Write-Host '         oversized white eye + dark pupil + white highlight, curved cheerful'
Write-Host '         mouth, and two tiny scale sparkles.'
Write-Host '  [ ] 2. Verify MainWindow labels display <-> and em-dash cleanly (no ?/mojibake).'
Write-Host '  [ ] 3. Click "Generate unexpected observation" -> observe observation text.'
Write-Host '  [ ] 4. Paste/apply valid swim, mood, speech, quiet, and continue JSON actions.'
Write-Host '  [ ] 5. Confirm Happy flips horizontally when swimming left vs right.'
Write-Host '  [ ] 6. Test Copy/Save event and Paste/Load action manual workflow.'
Write-Host '  [ ] 7. Test "Pause / resume connection" and "Stop connection" controls.'
Write-Host '  [ ] 8. Resize window to minimum (820x600) and verify controls remain usable.'
Write-Host '  [ ] 9. Record observed results (including any visual notes on deferred scenery).'
Write-Host ''

if ($script:failCount -gt 0) {
    exit 1
}
exit 0
