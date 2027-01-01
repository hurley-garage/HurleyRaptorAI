$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$baselineSourceRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
$baselineProjectRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj'
$revisionDirectoryRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_R4'
$revisionDirectory = Join-Path $root $revisionDirectoryRelative
$revisionSourceName = 'HappyGreatGlassBreakout_R4.cs'
$revisionProjectName = 'HappyGreatGlassBreakout_R4.csproj'

$baselineSourcePath = Join-Path $root $baselineSourceRelative
$baselineProjectPath = Join-Path $root $baselineProjectRelative
$revisionSourcePath = Join-Path $revisionDirectory $revisionSourceName
$revisionProjectPath = Join-Path $revisionDirectory $revisionProjectName

$expectedSourceHash = 'F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7'
$expectedProjectHash = '68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB'

if (-not (Test-Path -LiteralPath $baselineSourcePath -PathType Leaf)) {
    throw "Baseline source was not found: $baselineSourceRelative"
}

if (-not (Test-Path -LiteralPath $baselineProjectPath -PathType Leaf)) {
    throw "Baseline project was not found: $baselineProjectRelative"
}

$actualSourceHash = (Get-FileHash -LiteralPath $baselineSourcePath -Algorithm SHA256).Hash
if ($actualSourceHash -ne $expectedSourceHash) {
    throw "Baseline source hash mismatch. Expected $expectedSourceHash but found $actualSourceHash."
}

$actualProjectHash = (Get-FileHash -LiteralPath $baselineProjectPath -Algorithm SHA256).Hash
if ($actualProjectHash -ne $expectedProjectHash) {
    throw "Baseline project hash mismatch. Expected $expectedProjectHash but found $actualProjectHash."
}

if (Test-Path -LiteralPath $revisionDirectory) {
    throw "Refusing to overwrite existing revision directory: $revisionDirectoryRelative"
}

function Replace-Exact {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$Expected,
        [Parameter(Mandatory = $true)][string]$Replacement,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $Expected = $Expected -replace "`r`n?", "`n"
    $Replacement = $Replacement -replace "`r`n?", "`n"

    $count = ([regex]::Matches($Text, [regex]::Escape($Expected))).Count
    if ($count -ne 1) {
        throw "$Name expected exactly one match but found $count."
    }

    return $Text.Replace($Expected, $Replacement)
}

$source = (Get-Content -LiteralPath $baselineSourcePath -Raw) -replace "`r`n?", "`n"
$project = (Get-Content -LiteralPath $baselineProjectPath -Raw) -replace "`r`n?", "`n"

$source = Replace-Exact $source @'
    private readonly HashSet<string> acceptedActionIds = new(StringComparer.Ordinal);
'@ @'
    private readonly HashSet<string> acceptedActionIds = new(StringComparer.Ordinal);
    private readonly Button leaveAquariumButton;
    private readonly Button returnHomeButton;
'@ 'field declarations'

$source = Replace-Exact $source @'
        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));
'@ @'
        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));

        leaveAquariumButton = Button("Leave aquarium", (_, _) => aquarium.LeaveAquarium());
        panel.Children.Add(leaveAquariumButton);

        returnHomeButton = Button("RETURN HOME", (_, _) => aquarium.ReturnHome());
        returnHomeButton.FontWeight = FontWeights.Bold;
        returnHomeButton.Foreground = Brushes.DarkBlue;
        returnHomeButton.Background = new SolidColorBrush(Color.FromRgb(255, 239, 112));
        returnHomeButton.Effect = new System.Windows.Media.Effects.DropShadowEffect
        {
            Color = Colors.Gold,
            BlurRadius = 18,
            ShadowDepth = 0,
            Opacity = .95
        };
        panel.Children.Add(returnHomeButton);
'@ 'navigation controls'

$source = Replace-Exact $source @'
            Child = panel
'@ @'
            Child = new ScrollViewer
            {
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                Content = panel
            }
'@ 'side panel scroll viewer'

$source = Replace-Exact $source @'
        status.Text = "Generate one observation to begin.";
'@ @'
        returnHomeButton.IsEnabled = false;
        status.Text = "Generate one observation to begin. Happy is safely inside the aquarium.";
'@ 'initial status'

$source = Replace-Exact $source @'
        aquarium.ExpressionChanged += (_, message) => status.Text = message;
'@ @'
        aquarium.ExpressionChanged += (_, message) =>
        {
            status.Text = message;
            returnHomeButton.IsEnabled = aquarium.IsOutsideAquarium;
            leaveAquariumButton.IsEnabled = !aquarium.IsOutsideAquarium;
        };
'@ 'navigation state synchronization'

$source = Replace-Exact $source @'
        if (pendingEventId is null)
        {
            status.Text = "No pending event. Generate an observation first.";
            return;
        }
'@ @'
        if (aquarium.IsOutsideAquarium)
        {
            status.Text = "Happy is exploring the open desktop. Return home before using aquarium actions.";
            return;
        }

        if (pendingEventId is null)
        {
            status.Text = "No pending event. Generate an observation first.";
            return;
        }
'@ 'outside action guard'

$source = Replace-Exact $source @'
        if (aquarium.ConnectionPaused)
        {
            status.Text = "Connection is paused. Resume it before generating an event.";
            return;
        }

        var message = BridgeContract.CreateGreetingEvent();
'@ @'
        if (aquarium.ConnectionPaused)
        {
            status.Text = "Connection is paused. Resume it before generating an event.";
            return;
        }

        if (aquarium.IsOutsideAquarium)
        {
            status.Text = "Happy is on the open desktop. Return home before observing the aquarium.";
            return;
        }

        var message = BridgeContract.CreateGreetingEvent();
'@ 'outside observation guard'

$source = Replace-Exact $source @'
    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
'@ @'
    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
    public bool IsOutsideAquarium => outsideAquarium;
'@ 'outside state property'

$source = Replace-Exact $source @'
    private readonly DispatcherTimer timer;
    private double time;
'@ @'
    private readonly DispatcherTimer timer;
    private bool outsideAquarium;
    private double time;
'@ 'outside state field'

$source = Replace-Exact $source @'
    private Point? manualFishPosition;

    private void SetManualFishPosition(Point point)
'@ @'
    private Point? manualFishPosition;

    public void LeaveAquarium()
    {
        outsideAquarium = true;
        swimTarget = null;
        swimLandmark = null;
        manualFishPosition = null;
        speech = "The open desktop is calm and safe. I can return home anytime.";
        mood = "curious";
        expressionTime = 5;
        ExpressionChanged?.Invoke(this, "Happy is on the open desktop. RETURN HOME is available.");
        InvalidateVisual();
    }

    public void ReturnHome()
    {
        outsideAquarium = false;
        swimTarget = null;
        swimLandmark = null;
        manualFishPosition = null;
        speech = "I am home in my aquarium!";
        mood = "happy";
        expressionTime = 5;
        ExpressionChanged?.Invoke(this, "Happy returned home immediately.");
        InvalidateVisual();
    }

    private void SetManualFishPosition(Point point)
'@ 'navigation methods'

$source = Replace-Exact $source @'
                    SetManualFishPosition(next);
'@ @'
                    SetManualFishPosition(
                        outsideAquarium
                            ? ClampToBounds(next, ActualWidth, ActualHeight)
                            : next);
'@ 'conditional movement boundary'

$source = Replace-Exact $source @'
        if (manualFishPosition is not null)
            return manualFishPosition.Value;

        return new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));
'@ @'
        if (manualFishPosition is not null)
            return outsideAquarium
                ? ClampToBounds(manualFishPosition.Value, width, height)
                : manualFishPosition.Value;

        var point = new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));

        return outsideAquarium
            ? ClampToBounds(point, width, height)
            : point;
'@ 'conditional position boundary'

$source = Replace-Exact $source @'
    private static Point LandmarkPosition(double width, double height, string landmark)
'@ @'
    private static Point ClampToBounds(Point point, double width, double height)
    {
        const double horizontalMargin = 130;
        const double verticalMargin = 95;
        var maxX = Math.Max(horizontalMargin, width - horizontalMargin);
        var maxY = Math.Max(verticalMargin, height - verticalMargin);

        return new Point(
            Math.Clamp(point.X, horizontalMargin, maxX),
            Math.Clamp(point.Y, verticalMargin, maxY));
    }

    private static Point LandmarkPosition(double width, double height, string landmark)
'@ 'desktop boundary helper'

$source = Replace-Exact $source @'
        dc.DrawRectangle(water, null, new Rect(0, 0, width, height));

        dc.DrawRectangle(
            new SolidColorBrush(Color.FromRgb(170, 125, 76)),
            null, new Rect(0, height * .88, width, height * .12));

        DrawLandmark(dc, width, height);
        DrawFish(dc, width, height);
'@ @'
        if (outsideAquarium)
        {
            DrawDesktop(dc, width, height);
            DrawDesktopBoundary(dc, width, height);
        }
        else
        {
            dc.DrawRectangle(water, null, new Rect(0, 0, width, height));

            dc.DrawRectangle(
                new SolidColorBrush(Color.FromRgb(170, 125, 76)),
                null, new Rect(0, height * .88, width, height * .12));

            DrawLandmark(dc, width, height);
        }

        DrawFish(dc, width, height);
'@ 'render mode separation'

$source = Replace-Exact $source @'
    private Point FishPosition(double width, double height)
'@ @'
    private static void DrawDesktop(DrawingContext dc, double width, double height)
    {
        dc.DrawRectangle(
            new SolidColorBrush(Color.FromRgb(214, 224, 238)),
            null, new Rect(0, 0, width, height));
        dc.DrawRectangle(
            new SolidColorBrush(Color.FromRgb(113, 139, 173)),
            null, new Rect(0, height * .78, width, height * .22));
        dc.DrawRectangle(
            new SolidColorBrush(Color.FromRgb(244, 248, 255)),
            new Pen(new SolidColorBrush(Color.FromRgb(130, 154, 184)), 2),
            new Rect(width * .12, height * .12, width * .76, height * .50));
        dc.DrawText(
            new FormattedText(
                "OPEN DESKTOP",
                System.Globalization.CultureInfo.InvariantCulture,
                FlowDirection.LeftToRight,
                new Typeface("Segoe UI"),
                18,
                Brushes.DarkSlateBlue,
                1.0),
            new Point(width * .15, height * .16));
    }

    private static void DrawDesktopBoundary(DrawingContext dc, double width, double height)
    {
        var boundary = new Pen(
            new SolidColorBrush(Color.FromArgb(170, 80, 130, 220)), 3);
        dc.DrawRoundedRectangle(
            null,
            boundary,
            new Rect(
                130,
                95,
                Math.Max(0, width - 260),
                Math.Max(0, height - 190)),
            18,
            18);
    }

    private Point FishPosition(double width, double height)
'@ 'desktop rendering helpers'

$project = Replace-Exact $project 'HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs' $revisionSourceName 'project compile item'
$project = Replace-Exact $project 'HappyAquariumBridgeMilestone2_BodyRestoration_v3' 'HappyGreatGlassBreakout_R4' 'project assembly name'

if ($source -notmatch 'public void LeaveAquarium\(\)') {
    throw 'Source verification failed: LeaveAquarium is missing.'
}

if ($source -notmatch 'public void ReturnHome\(\)') {
    throw 'Source verification failed: ReturnHome is missing.'
}

if ($source -notmatch 'DropShadowEffect') {
    throw 'Source verification failed: RETURN HOME glow is missing.'
}

if ($source -notmatch 'DrawDesktopBoundary\(dc, width, height\)') {
    throw 'Source verification failed: desktop boundary is missing from OnRender.'
}

$fishBodyStart = $source.IndexOf('private void DrawFish')
$fishSpeechStart = $source.IndexOf('private void DrawSpeech')
if ($fishBodyStart -lt 0 -or $fishSpeechStart -le $fishBodyStart) {
    throw 'Source verification failed: fish rendering methods could not be located.'
}

$fishBody = $source.Substring($fishBodyStart, $fishSpeechStart - $fishBodyStart)
if ($fishBody -match 'DrawRoundedRectangle') {
    throw 'Source verification failed: desktop boundary remains inside DrawFish.'
}

if ($source -notmatch 'var point = new Point\(') {
    throw 'Source verification failed: sinusoidal point variable is missing.'
}

if ($source -notmatch 'return outsideAquarium\s*\?\s*ClampToBounds\(point, width, height\)') {
    throw 'Source verification failed: open-desktop sinusoidal clamping is missing.'
}

if ($source -match 'manual position preservation') {
    throw 'Source verification failed: no-op manual position replacement remains.'
}

if ($project -notmatch [regex]::Escape("<Compile Include=`"$revisionSourceName`" />")) {
    throw 'Project verification failed: task-specific compile item is missing.'
}

if ($project -notmatch '<AssemblyName>HappyGreatGlassBreakout_R4</AssemblyName>') {
    throw 'Project verification failed: task-specific assembly name is missing.'
}

New-Item -ItemType Directory -Path $revisionDirectory -Force | Out-Null
Set-Content -LiteralPath $revisionSourcePath -Value ($source -replace "`n", "`r`n") -Encoding utf8
Set-Content -LiteralPath $revisionProjectPath -Value ($project -replace "`n", "`r`n") -Encoding utf8

Write-Host "Created revision source: $revisionDirectoryRelative/$revisionSourceName"
Write-Host "Created revision project: $revisionDirectoryRelative/$revisionProjectName"
Write-Host "Original baseline, R1, R2, and R3 evidence preserved."
