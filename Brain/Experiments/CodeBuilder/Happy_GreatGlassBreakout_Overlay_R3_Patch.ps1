$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$baselineSourceRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
$baselineProjectRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj'
$revisionDirectoryRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R3'
$revisionDirectory = Join-Path $root $revisionDirectoryRelative
$revisionSourceName = 'HappyGreatGlassBreakout_Overlay_R3.cs'
$revisionProjectName = 'HappyGreatGlassBreakout_Overlay_R3.csproj'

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

if (Test-Path -LiteralPath $revisionDirectory) {
    throw "Refusing to overwrite existing revision directory: $revisionDirectoryRelative"
}

$actualSourceHash = (Get-FileHash -LiteralPath $baselineSourcePath -Algorithm SHA256).Hash
if ($actualSourceHash -ne $expectedSourceHash) {
    throw "Baseline source hash mismatch. Expected $expectedSourceHash but found $actualSourceHash."
}

$actualProjectHash = (Get-FileHash -LiteralPath $baselineProjectPath -Algorithm SHA256).Hash
if ($actualProjectHash -ne $expectedProjectHash) {
    throw "Baseline project hash mismatch. Expected $expectedProjectHash but found $actualProjectHash."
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
    private readonly BridgeFileStore files = new();
'@ @'
    private readonly BridgeFileStore files = new();
    private readonly Button leaveAquariumButton;
    private DesktopOverlay? desktopOverlay;
'@ 'main window fields'

$source = Replace-Exact $source @'
        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));
'@ @'
        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));

        leaveAquariumButton = Button("Leave aquarium for desktop", (_, _) => LeaveForDesktop());
        panel.Children.Add(leaveAquariumButton);
'@ 'leave aquarium control'

$source = Replace-Exact $source @'
            Child = panel
'@ @'
            Child = new ScrollViewer
            {
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                Content = panel
            }
'@ 'main panel scroll viewer'

$source = Replace-Exact $source @'
        aquarium.ExpressionChanged += (_, message) => status.Text = message;
    }

    private void GenerateObservation()
'@ @'
        aquarium.ExpressionChanged += (_, message) => status.Text = message;
        Closed += (_, _) =>
        {
            var overlay = desktopOverlay;
            desktopOverlay = null;

            if (overlay is not null)
            {
                overlay.HomeRequested -= OnDesktopHomeRequested;
                overlay.Closed -= OnDesktopClosed;
                overlay.Close();
            }
        };
    }

    private void LeaveForDesktop()
    {
        if (desktopOverlay is not null)
        {
            status.Text = "Happy is already exploring the desktop.";
            return;
        }

        desktopOverlay = new DesktopOverlay(aquarium.ReducedMotion);
        desktopOverlay.HomeRequested += OnDesktopHomeRequested;
        desktopOverlay.Closed += OnDesktopClosed;
        desktopOverlay.Show();
        Hide();
        leaveAquariumButton.IsEnabled = false;
    }

    private void OnDesktopHomeRequested(object? sender, EventArgs e)
    {
        ReturnHomeFromDesktop();
    }

    private void OnDesktopClosed(object? sender, EventArgs e)
    {
        if (!ReferenceEquals(sender, desktopOverlay))
            return;

        desktopOverlay = null;
        Show();
        Activate();
        leaveAquariumButton.IsEnabled = true;
        status.Text = "Happy returned safely to his aquarium.";
    }

    private void ReturnHomeFromDesktop()
    {
        if (desktopOverlay is null)
            return;

        var overlay = desktopOverlay;
        desktopOverlay = null;
        overlay.HomeRequested -= OnDesktopHomeRequested;
        overlay.Closed -= OnDesktopClosed;
        overlay.Close();

        Show();
        Activate();
        leaveAquariumButton.IsEnabled = true;
        status.Text = "Happy returned safely to his aquarium.";
    }

    private void GenerateObservation()
'@ 'desktop transition lifecycle'

$source = Replace-Exact $source @'
    private void SetManualFishPosition(Point point)
    {
        manualFishPosition = point;
    }
'@ @'
    public void StopAnimation()
    {
        timer.Stop();
    }

    private void SetManualFishPosition(Point point)
    {
        manualFishPosition = point;
    }
'@ 'aquarium animation stop method'

$source = Replace-Exact $source @'
    private Point FishPosition(double width, double height)
    {
        if (manualFishPosition is not null)
            return manualFishPosition.Value;

        return new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));
    }
'@ @'
    private Point FishPosition(double width, double height)
    {
        if (DesktopMode)
        {
            return new Point(
                width * .50 + Math.Sin(time * .34) * 12,
                100 + Math.Sin(time * .75) * 5);
        }

        if (manualFishPosition is not null)
            return manualFishPosition.Value;

        return new Point(
            width * (.50 + Math.Sin(time * .34) * .24),
            height * (.43 + Math.Sin(time * .75) * .055));
    }
'@ 'desktop fish position'

$source = Replace-Exact $source @'
    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
'@ @'
    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
    public bool DesktopMode { get; set; }
    public int? FacingDirection { get; set; }
'@ 'desktop renderer properties'

$source = Replace-Exact $source @'
        var direction = swimTarget is not null &&
                        swimTarget.Value.X < position.X ? -1 : 1;
'@ @'
        var direction = FacingDirection ??
            (swimTarget is not null &&
             swimTarget.Value.X < position.X ? -1 : 1);
'@ 'fish facing override'

$source = Replace-Exact $source @'
        dc.DrawRectangle(water, null, new Rect(0, 0, width, height));

        dc.DrawRectangle(
            new SolidColorBrush(Color.FromRgb(170, 125, 76)),
            null, new Rect(0, height * .88, width, height * .12));

        DrawLandmark(dc, width, height);
        DrawFish(dc, width, height);
'@ @'
        if (!DesktopMode)
        {
            dc.DrawRectangle(water, null, new Rect(0, 0, width, height));

            dc.DrawRectangle(
                new SolidColorBrush(Color.FromRgb(170, 125, 76)),
                null, new Rect(0, height * .88, width, height * .12));

            DrawLandmark(dc, width, height);
        }

        DrawFish(dc, width, height);
'@ 'transparent desktop rendering'

$source = Replace-Exact $source @'
public sealed record BridgeEvent(
'@ @'
public sealed class DesktopOverlay : Window
{
    private readonly DispatcherTimer movementTimer;
    private readonly AquariumView fish;
    private readonly Random random = new();
    private Point target;

    public event EventHandler? HomeRequested;

    public DesktopOverlay(bool reducedMotion)
    {
        Width = 300;
        Height = 280;
        WindowStyle = WindowStyle.None;
        AllowsTransparency = true;
        Background = Brushes.Transparent;
        ShowInTaskbar = false;
        Topmost = true;
        ResizeMode = ResizeMode.NoResize;
        ShowActivated = false;

        var root = new Grid
        {
            Background = Brushes.Transparent
        };

        fish = new AquariumView
        {
            DesktopMode = true,
            ReducedMotion = reducedMotion,
            IsHitTestVisible = false
        };
        root.Children.Add(fish);

        var returnHome = new Button
        {
            Content = "RETURN HOME",
            Width = 132,
            Height = 36,
            HorizontalAlignment = HorizontalAlignment.Center,
            VerticalAlignment = VerticalAlignment.Bottom,
            Margin = new Thickness(0, 0, 0, 22),
            FontWeight = FontWeights.Bold,
            Foreground = Brushes.DarkBlue,
            Background = new SolidColorBrush(Color.FromRgb(255, 239, 112)),
            Effect = new System.Windows.Media.Effects.DropShadowEffect
            {
                Color = Colors.Gold,
                BlurRadius = 18,
                ShadowDepth = 0,
                Opacity = .95
            }
        };
        returnHome.Click += (_, _) => HomeRequested?.Invoke(this, EventArgs.Empty);
        root.Children.Add(returnHome);

        Content = root;

        movementTimer = new DispatcherTimer
        {
            Interval = TimeSpan.FromMilliseconds(45)
        };
        movementTimer.Tick += (_, _) => MoveGently();

        Loaded += (_, _) =>
        {
            PositionAtSafeDesktopPoint();
            SetNextTarget();
            movementTimer.Start();
        };

        Closed += (_, _) =>
        {
            movementTimer.Stop();
            fish.StopAnimation();
        };
    }

    private void PositionAtSafeDesktopPoint()
    {
        var workArea = SystemParameters.WorkArea;
        Left = workArea.Left + (workArea.Width - Width) / 2;
        Top = workArea.Top + (workArea.Height - Height) / 2;
    }

    private void SetNextTarget()
    {
        var workArea = SystemParameters.WorkArea;
        var margin = 12;
        var maxLeft = Math.Max(workArea.Left + margin, workArea.Right - Width - margin);
        var maxTop = Math.Max(workArea.Top + margin, workArea.Bottom - Height - margin);

        target = new Point(
            workArea.Left + margin + random.NextDouble() *
                Math.Max(1, maxLeft - workArea.Left - margin),
            workArea.Top + margin + random.NextDouble() *
                Math.Max(1, maxTop - workArea.Top - margin));
    }

    private void MoveGently()
    {
        var dx = target.X - Left;
        var dy = target.Y - Top;
        var distance = Math.Sqrt(dx * dx + dy * dy);

        fish.FacingDirection = dx < 0 ? -1 : 1;

        if (distance < 8)
        {
            SetNextTarget();
            return;
        }

        var step = Math.Min(2.2, distance);
        Left += dx / distance * step;
        Top += dy / distance * step;
    }
}

public sealed record BridgeEvent(
'@ 'desktop overlay'

$project = Replace-Exact $project `
    'HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs' `
    $revisionSourceName `
    'project compile item'

$project = Replace-Exact $project `
    'HappyAquariumBridgeMilestone2_BodyRestoration_v3' `
    'HappyGreatGlassBreakout_Overlay_R3' `
    'project assembly name'

if ($source -notmatch 'public sealed class DesktopOverlay') {
    throw 'Source verification failed: DesktopOverlay is missing.'
}

if ($source -notmatch 'AllowsTransparency = true') {
    throw 'Source verification failed: transparent overlay configuration is missing.'
}

if ($source -notmatch 'Topmost = true') {
    throw 'Source verification failed: topmost overlay configuration is missing.'
}

if ($source -notmatch 'DesktopMode = true') {
    throw 'Source verification failed: DesktopMode is not enabled for overlay rendering.'
}

if ($source -notmatch 'if \(!DesktopMode\)') {
    throw 'Source verification failed: opaque aquarium rendering is not disabled in DesktopMode.'
}

if ($source -notmatch 'public void StopAnimation\(\)') {
    throw 'Source verification failed: AquariumView.StopAnimation is missing.'
}

if ($source -notmatch 'fish.StopAnimation\(\)') {
    throw 'Source verification failed: overlay fish animation cleanup is missing.'
}

if ($source -notmatch 'desktopOverlay = null;\s*if \(overlay is not null\)\s*\{\s*overlay\.HomeRequested -= OnDesktopHomeRequested\s*overlay\.Closed -= OnDesktopClosed\s*overlay\.Close\(\)') {
    throw 'Source verification failed: MainWindow close cleanup is unsafe.'
}

if ($source -notmatch 'Width = 300;\s*Height = 280;') {
    throw 'Source verification failed: overlay dimensions are missing.'
}

if ($source -notmatch 'FacingDirection = dx < 0 \? -1 : 1') {
    throw 'Source verification failed: movement-facing direction is missing.'
}

if ($source -notmatch 'movementTimer.Start\(\)') {
    throw 'Source verification failed: movement timer start is missing.'
}

if ($source -notmatch 'desktopOverlay\.Show\(\);\s*Hide\(\);') {
    throw 'Source verification failed: overlay show-before-hide ordering is missing.'
}

if ($source -notmatch 'overlay\.HomeRequested -= OnDesktopHomeRequested') {
    throw 'Source verification failed: named home handler unsubscribe is missing.'
}

if ($source -notmatch 'VerticalScrollBarVisibility = ScrollBarVisibility.Auto') {
    throw 'Source verification failed: side-panel scrolling is missing.'
}

if ($project -notmatch [regex]::Escape("<Compile Include=`"$revisionSourceName`" />")) {
    throw 'Project verification failed: task-specific compile item is missing.'
}

if ($project -notmatch '<AssemblyName>HappyGreatGlassBreakout_Overlay_R3</AssemblyName>') {
    throw 'Project verification failed: task-specific assembly name is missing.'
}

New-Item -ItemType Directory -Path $revisionDirectory -Force | Out-Null
Set-Content -LiteralPath $revisionSourcePath -Value ($source -replace "`n", "`r`n") -Encoding utf8
Set-Content -LiteralPath $revisionProjectPath -Value ($project -replace "`n", "`r`n") -Encoding utf8

Write-Host "Created revision source: $revisionDirectoryRelative/$revisionSourceName"
Write-Host "Created revision project: $revisionDirectoryRelative/$revisionProjectName"
Write-Host "Original baseline, Overlay R1, and Overlay R2 evidence preserved."
