$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$sourceRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.cs'
$projectRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.csproj'
$revisionRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration'
$sourceName = 'HappyAquariumBridgeMilestone2_BodyRestoration.cs'
$projectName = 'HappyAquariumBridgeMilestone2_BodyRestoration.csproj'

$sourcePath = Join-Path $root $sourceRelative
$projectPath = Join-Path $root $projectRelative
$revisionPath = Join-Path $root $revisionRelative
$revisionSourcePath = Join-Path $revisionPath $sourceName
$revisionProjectPath = Join-Path $revisionPath $projectName

if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
    throw "Source file was not found: $sourceRelative"
}

if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
    throw "Project file was not found: $projectRelative"
}

if (Test-Path -LiteralPath $revisionPath) {
    throw "Revision directory already exists; refusing to overwrite: $revisionRelative"
}

$originalSource = Get-Content -LiteralPath $sourcePath -Raw

$oldDrawFish = @'
    private void DrawFish(DrawingContext dc, double width, double height)
    {
        var position = FishPosition(width, height);
        var direction = swimTarget is not null &&
                        swimTarget.Value.X < position.X ? -1 : 1;

        dc.PushTransform(new TranslateTransform(position.X, position.Y));
        dc.PushTransform(new ScaleTransform(direction, 1));

        var body = new SolidColorBrush(Color.FromRgb(242, 145, 35));
        dc.DrawEllipse(body, new Pen(new SolidColorBrush(Color.FromRgb(185, 85, 20)), 2),
            new Point(0, 0), 80, 54);

        var tail = new StreamGeometry();
        using (var context = tail.Open())
        {
            context.BeginFigure(new Point(-65, 0), true, true);
            context.LineTo(new Point(-125, -60), true, false);
            context.LineTo(new Point(-112, 0), true, false);
            context.LineTo(new Point(-125, 60), true, false);
        }
        dc.DrawGeometry(body, null, tail);
        dc.DrawEllipse(Brushes.White, null, new Point(42, -18), 20, 22);
        dc.DrawEllipse(new SolidColorBrush(Color.FromRgb(34, 49, 75)),
            null, new Point(46, -16), 10, 13);

        dc.Pop();
        dc.Pop();
    }
'@

$newDrawFish = @'
    private void DrawFish(DrawingContext dc, double width, double height)
    {
        var position = FishPosition(width, height);
        var direction = swimTarget is not null &&
                        swimTarget.Value.X < position.X ? -1 : 1;
        var finFlutter = ReducedMotion ? 0 : Math.Sin(time * 4.5) * 3;
        var tailWiggle = ReducedMotion ? 0 : Math.Sin(time * 10) * 7;

        dc.PushTransform(new TranslateTransform(position.X, position.Y));
        dc.PushTransform(new ScaleTransform(direction, 1));

        var glow = new RadialGradientBrush(
            Color.FromArgb(82, 255, 244, 142),
            Color.FromArgb(0, 255, 220, 80));
        dc.DrawEllipse(glow, null, new Point(-4, 0), 112, 88);

        var tail = new StreamGeometry();
        using (var context = tail.Open())
        {
            context.BeginFigure(new Point(-65, 0), true, true);
            context.LineTo(new Point(-125, -60 + tailWiggle), true, false);
            context.LineTo(new Point(-112, 0), true, false);
            context.LineTo(new Point(-125, 60 + tailWiggle), true, false);
        }

        var tailBrush = new SolidColorBrush(Color.FromRgb(242, 145, 35));
        var tailPen = new Pen(new SolidColorBrush(Color.FromRgb(203, 104, 25)), 2);
        dc.DrawGeometry(tailBrush, tailPen, tail);

        var body = new RadialGradientBrush(
            Color.FromRgb(255, 207, 74),
            Color.FromRgb(218, 108, 22))
        {
            Center = new Point(.35, .32),
            GradientOrigin = new Point(.30, .25),
            RadiusX = .75,
            RadiusY = .75
        };
        dc.DrawEllipse(body,
            new Pen(new SolidColorBrush(Color.FromRgb(185, 85, 20)), 2),
            new Point(0, 0), 80, 54);

        var belly = new SolidColorBrush(Color.FromArgb(190, 255, 234, 150));
        dc.DrawEllipse(belly, null, new Point(18, 25), 47, 24);

        var fin = new SolidColorBrush(Color.FromArgb(190, 255, 174, 77));
        dc.DrawEllipse(fin, null, new Point(-2, -52 + finFlutter), 17, 35);
        dc.DrawEllipse(fin, null, new Point(-5, 52 - finFlutter), 17, 35);

        dc.DrawEllipse(Brushes.White, null, new Point(42, -18), 20, 22);
        dc.DrawEllipse(new SolidColorBrush(Color.FromRgb(34, 49, 75)),
            null, new Point(46, -16), 10, 13);
        dc.DrawEllipse(Brushes.White, null, new Point(49, -21), 4, 5);

        var sparkle = new SolidColorBrush(Color.FromRgb(255, 245, 167));
        dc.DrawEllipse(sparkle, null, new Point(-28, -25), 4, 4);
        dc.DrawEllipse(sparkle, null, new Point(-11, -37), 3, 3);

        dc.Pop();
        dc.Pop();
    }
'@

if ($originalSource.IndexOf($oldDrawFish, [StringComparison]::Ordinal) -lt 0) {
    throw 'Expected current DrawFish implementation was not found exactly; no files were created.'
}

$restoredSource = $originalSource.Replace($oldDrawFish, $newDrawFish)

New-Item -ItemType Directory -Path $revisionPath | Out-Null
try {
    Set-Content -LiteralPath $revisionSourcePath -Value $restoredSource -Encoding UTF8

    $projectXml = @"
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>WinExe</OutputType>
    <TargetFramework>net10.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <AssemblyName>HappyAquariumBridgeMilestone2_BodyRestoration</AssemblyName>
    <RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
  </PropertyGroup>

  <ItemGroup>
    <Compile Include="$sourceName" />
  </ItemGroup>

</Project>
"@

    Set-Content -LiteralPath $revisionProjectPath -Value $projectXml -Encoding UTF8
}
catch {
    if (Test-Path -LiteralPath $revisionPath) {
        Remove-Item -LiteralPath $revisionPath -Recurse -Force
    }

    throw
}

Write-Host "Created new revision source: $revisionRelative/$sourceName"
Write-Host "Created new revision project: $revisionRelative/$projectName"
Write-Host "Original source and project were preserved."
Write-Host "No build or runtime test was executed by this patch script."
