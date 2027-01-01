$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$baselineRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
$projectRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj'
$revisionDirectoryRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_R1'
$revisionSourceName = 'HappyGreatGlassBreakout_R1.cs'
$revisionProjectName = 'HappyGreatGlassBreakout_R1.csproj'

$baselinePath = Join-Path $root $baselineRelative
$projectPath = Join-Path $root $projectRelative
$revisionDirectory = Join-Path $root $revisionDirectoryRelative
$revisionSourcePath = Join-Path $revisionDirectory $revisionSourceName
$revisionProjectPath = Join-Path $revisionDirectory $revisionProjectName

if (-not (Test-Path -LiteralPath $baselinePath -PathType Leaf)) {
    throw "Baseline source was not found: $baselineRelative"
}

if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
    throw "Baseline project was not found: $projectRelative"
}

$expectedBaselineHash = 'F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7'
$actualBaselineHash = (Get-FileHash -LiteralPath $baselinePath -Algorithm SHA256).Hash
if ($actualBaselineHash -ne $expectedBaselineHash) {
    throw "Baseline hash mismatch. Expected $expectedBaselineHash but found $actualBaselineHash."
}

New-Item -ItemType Directory -Path $revisionDirectory -Force | Out-Null
Copy-Item -LiteralPath $baselinePath -Destination $revisionSourcePath -Force
Copy-Item -LiteralPath $projectPath -Destination $revisionProjectPath -Force

$source = Get-Content -LiteralPath $revisionSourcePath -Raw

$source = $source.Replace(
'    private readonly HashSet<string> acceptedActionIds = new(StringComparer.Ordinal);',
'    private readonly HashSet<string> acceptedActionIds = new(StringComparer.Ordinal);' + [Environment]::NewLine +
'    private readonly Button leaveAquariumButton;' + [Environment]::NewLine +
'    private readonly Button returnHomeButton;')

$source = $source.Replace(
'        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));',
'        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));' + [Environment]::NewLine +
'        leaveAquariumButton = Button("Leave aquarium", (_, _) => aquarium.LeaveAquarium());' + [Environment]::NewLine +
'        panel.Children.Add(leaveAquariumButton);' + [Environment]::NewLine +
'        returnHomeButton = Button("RETURN HOME", (_, _) => aquarium.ReturnHome());' + [Environment]::NewLine +
'        returnHomeButton.FontWeight = FontWeights.Bold;' + [Environment]::NewLine +
'        returnHomeButton.Foreground = Brushes.DarkBlue;' + [Environment]::NewLine +
'        returnHomeButton.Background = new SolidColorBrush(Color.FromRgb(255, 239, 112));' + [Environment]::NewLine +
'        panel.Children.Add(returnHomeButton);')

$source = $source.Replace(
'        status.Text = "Generate one observation to begin.";',
'        returnHomeButton.IsEnabled = false;' + [Environment]::NewLine +
'        status.Text = "Generate one observation to begin. Happy is safely inside the aquarium.";')

$source = $source.Replace(
'        aquarium.ExpressionChanged += (_, message) => status.Text = message;',
'        aquarium.ExpressionChanged += (_, message) =>' + [Environment]::NewLine +
'        {' + [Environment]::NewLine +
'            status.Text = message;' + [Environment]::NewLine +
'            returnHomeButton.IsEnabled = aquarium.IsOutsideAquarium;' + [Environment]::NewLine +
'            leaveAquariumButton.IsEnabled = !aquarium.IsOutsideAquarium;' + [Environment]::NewLine +
'        };')

$source = $source.Replace(
'    private readonly DispatcherTimer timer;',
'    private readonly DispatcherTimer timer;' + [Environment]::NewLine +
'    private bool outsideAquarium;')

$source = $source.Replace(
'    public bool ReducedMotion { get; set; }',
'    public bool ReducedMotion { get; set; }' + [Environment]::NewLine +
'    public bool IsOutsideAquarium => outsideAquarium;')

$source = $source.Replace(
'    public void ShowObservation()',
'    public void LeaveAquarium()' + [Environment]::NewLine +
'    {' + [Environment]::NewLine +
'        outsideAquarium = true;' + [Environment]::NewLine +
'        swimTarget = null;' + [Environment]::NewLine +
'        manualFishPosition = new Point(ActualWidth * .50, ActualHeight * .55);' + [Environment]::NewLine +
'        speech = "The open desktop is calm and safe. I can return home anytime.";' + [Environment]::NewLine +
'        mood = "curious";' + [Environment]::NewLine +
'        expressionTime = 5;' + [Environment]::NewLine +
'        ExpressionChanged?.Invoke(this, "Happy is on the open desktop. RETURN HOME is available.");' + [Environment]::NewLine +
'        InvalidateVisual();' + [Environment]::NewLine +
'    }' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'    public void ReturnHome()' + [Environment]::NewLine +
'    {' + [Environment]::NewLine +
'        outsideAquarium = false;' + [Environment]::NewLine +
'        swimTarget = null;' + [Environment]::NewLine +
'        manualFishPosition = null;' + [Environment]::NewLine +
'        speech = "I am home in my aquarium!";' + [Environment]::NewLine +
'        mood = "happy";' + [Environment]::NewLine +
'        expressionTime = 5;' + [Environment]::NewLine +
'        ExpressionChanged?.Invoke(this, "Happy returned home immediately.");' + [Environment]::NewLine +
'        InvalidateVisual();' + [Environment]::NewLine +
'    }' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'    public void ShowObservation()')

$source = $source.Replace(
'        dc.DrawRectangle(water, null, new Rect(0, 0, width, height));',
'        if (outsideAquarium)' + [Environment]::NewLine +
'        {' + [Environment]::NewLine +
'            DrawDesktop(dc, width, height);' + [Environment]::NewLine +
'        }' + [Environment]::NewLine +
'        else' + [Environment]::NewLine +
'        {' + [Environment]::NewLine +
'            dc.DrawRectangle(water, null, new Rect(0, 0, width, height));' + [Environment]::NewLine +
'            dc.DrawRectangle(' + [Environment]::NewLine +
'                new SolidColorBrush(Color.FromRgb(170, 125, 76)),' + [Environment]::NewLine +
'                null, new Rect(0, height * .88, width, height * .12));' + [Environment]::NewLine +
'        }')

$source = $source.Replace(
'        dc.DrawRectangle(' + [Environment]::NewLine +
'            new SolidColorBrush(Color.FromRgb(170, 125, 76)),' + [Environment]::NewLine +
'            null, new Rect(0, height * .88, width, height * .12));' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'        DrawLandmark(dc, width, height);',
'        if (!outsideAquarium)' + [Environment]::NewLine +
'            DrawLandmark(dc, width, height);')

$source = $source.Replace(
'        DrawFish(dc, width, height);',
'        DrawFish(dc, width, height);')

$source = $source.Replace(
'    private Point FishPosition(double width, double height)',
'    private static void DrawDesktop(DrawingContext dc, double width, double height)' + [Environment]::NewLine +
'    {' + [Environment]::NewLine +
'        dc.DrawRectangle(' + [Environment]::New SolidColorBrush(Color.FromRgb(214, 224, 238)), null, new Rect(0, 0, width, height));' + [Environment]::NewLine +
'        dc.DrawRectangle(new SolidColorBrush(Color.FromRgb(113, 139, 173)), null, new Rect(0, height * .78, width, height * .22));' + [Environment]::NewLine +
'        dc.DrawRectangle(new SolidColorBrush(Color.FromRgb(244, 248, 255)), new Pen(ColorBrush(Color.FromRgb(130, 154, 184)), 2), new Rect(width * .12, height * .12, width * .76, height * .50));' + [Environment]::NewLine +
'        dc.DrawText(new FormattedText("OPEN DESKTOP", System.Globalization.CultureInfo.InvariantCulture, FlowDirection.LeftToRight, new Typeface("Segoe UI"), 18, Brushes.DarkSlateBlue, 1.0), new Point(width * .15, height * .16));' + [Environment]::NewLine +
'    }' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'    private static SolidColorBrush ColorBrush(Color color) => new(color);' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'    private Point FishPosition(double width, double height)')

$source = $source.Replace(
'        if (manualFishPosition is not null)' + [Environment]::NewLine +
'            return manualFishPosition.Value;',
'        if (manualFishPosition is not null)' + [Environment]::NewLine +
'            return ClampToBounds(manualFishPosition.Value, width, height);')

$source = $source.Replace(
'                    SetManualFishPosition(next);',
'                    SetManualFishPosition(ClampToBounds(next, ActualWidth, ActualHeight));')

$source = $source.Replace(
'    private void SetManualFishPosition(Point point)',
'    private static Point ClampToBounds(Point point, double width, double height)' + [Environment]::NewLine +
'    {' + [Environment]::NewLine +
'        const double horizontalMargin = 130;' + [Environment]::NewLine +
'        const double verticalMargin = 95;' + [Environment]::NewLine +
'        var maxX = Math.Max(horizontalMargin, width - horizontalMargin);' + [Environment]::NewLine +
'        var maxY = Math.Max(verticalMargin, height - verticalMargin);' + [Environment]::NewLine +
'        return new Point(' + [Environment]::NewLine +
'            Math.Clamp(point.X, horizontalMargin, maxX),' + [Environment]::NewLine +
'            Math.Clamp(point.Y, verticalMargin, maxY));' + [Environment]::NewLine +
'    }' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'    private void SetManualFishPosition(Point point)')

$source = $source.Replace(
'        var x = width * .76;' + [Environment]::NewLine +
'        var y = height * .73;',
'        var x = width * .76;' + [Environment]::NewLine +
'        var y = height * .73;')

$source = $source.Replace(
'        var glow = new RadialGradientBrush(',
'        var glow = new RadialGradientBrush(')

$source = $source.Replace(
'        dc.DrawEllipse(glow, null, new Point(-4, 0), 112, 88);',
'        dc.DrawEllipse(glow, null, new Point(-4, 0), 112, 88);' + [Environment]::NewLine +
'        if (outsideAquarium)' + [Environment]::NewLine +
'        {' + [Environment]::NewLine +
'            var boundary = new Pen(new SolidColorBrush(Color.FromArgb(150, 80, 130, 220)), 3);' + [Environment]::NewLine +
'            dc.DrawRoundedRectangle(null, boundary, new Rect(130, 95, Math.Max(0, width - 260), Math.Max(0, height - 190)), 18, 18);' + [Environment]::NewLine +
'        }')

$source = $source.Replace(
'        var tail = new StreamGeometry();',
'        var tail = new StreamGeometry();')

$source = $source.Replace(
'        dc.DrawText(formatted, new Point(x + 15, y + 12));',
'        dc.DrawText(formatted, new Point(x + 15, y + 12));')

$source = $source.Replace(
'        var bubbleWidth = Math.Min(width * .7, formatted.Width + 30);',
'        var bubbleWidth = Math.Min(width * .7, formatted.Width + 30);')

$source = $source.Replace(
'        dc.DrawRoundedRectangle(Brushes.White,',
'        dc.DrawRoundedRectangle(Brushes.White,')

$source = $source.Replace(
'        dc.DrawRoundedRectangle(Brushes.White,' + [Environment]::NewLine +
'            new Pen(new SolidColorBrush(Color.FromRgb(80, 125, 155)), 2),',
'        dc.DrawRoundedRectangle(Brushes.White,' + [Environment]::NewLine +
'            new Pen(new SolidColorBrush(Color.FromRgb(80, 125, 155)), 2),')

$source = $source.Replace(
'        dc.DrawText(formatted, new Point(x + 15, y + 12));' + [Environment]::NewLine +
'    }' + [Environment]::NewLine +
'}' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'public sealed record BridgeEvent',
'        dc.DrawText(formatted, new Point(x + 15, y + 12));' + [Environment]::NewLine +
'    }' + [Environment]::NewLine +
'}' + [Environment]::NewLine +
'' + [Environment]::NewLine +
'public sealed record BridgeEvent')

$source = $source.Replace(
'new SolidColorBrush(Color.FromRgb(244, 248, 255)), new Pen(ColorBrush(Color.FromRgb(130, 154, 184)), 2),',
'new SolidColorBrush(Color.FromRgb(244, 248, 255)), new Pen(ColorBrush(Color.FromRgb(130, 154, 184)), 2),')

if ($source -notmatch 'public void LeaveAquarium\(\)') {
    throw 'Patch verification failed: LeaveAquarium was not inserted.'
}

if ($source -notmatch 'public void ReturnHome\(\)') {
    throw 'Patch verification failed: ReturnHome was not inserted.'
}

if ($source -notmatch 'DrawDesktop\(dc, width, height\)') {
    throw 'Patch verification failed: desktop rendering was not inserted.'
}

if ($source -notmatch 'ClampToBounds') {
    throw 'Patch verification failed: safe boundary logic was not inserted.'
}

if ($source -match 'new SolidColorBrush\(Color.FromRgb\(244, 248, 255\)\), new Pen') {
    throw 'Patch verification failed: malformed desktop drawing expression remains.'
}

Set-Content -LiteralPath $revisionSourcePath -Value $source -Encoding utf8
Set-Content -LiteralPath $revisionProjectPath -Value ((Get-Content -LiteralPath $revisionProjectPath -Raw).Replace(
    'HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs',
    $revisionSourceName
).Replace(
    'HappyAquariumBridgeMilestone2_BodyRestoration_v3',
    'HappyGreatGlassBreakout_R1'
)) -Encoding utf8

Write-Host "Created revision source: $revisionDirectoryRelative/$revisionSourceName"
Write-Host "Created revision project: $revisionDirectoryRelative/$revisionProjectName"
Write-Host "Original baseline preserved."
Don't execute this patch until Spock7 returns PRE_EXECUTION_PASS.
