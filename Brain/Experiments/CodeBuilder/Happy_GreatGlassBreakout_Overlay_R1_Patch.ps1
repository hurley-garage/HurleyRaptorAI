$ErrorActionPreference = 'Stop'

$root = 'C:/hurley-garage/HurleyRaptorAI-net10'
$baselineSourceRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs'
$baselineProjectRelative = 'Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3/HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj'
$revisionDirectoryRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R1'
$revisionDirectory = Join-Path $root $revisionDirectoryRelative
$revisionSourceName = 'HappyGreatGlassBreakout_Overlay_R1.cs'
$revisionProjectName = 'HappyGreatGlassBreakout_Overlay_R1.csproj'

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
        aquarium.ExpressionChanged += (_, message) => status.Text = message;
    }

    private void GenerateObservation()
'@ @'
        aquarium.ExpressionChanged += (_, message) => status.Text = message;
    }

    private void LeaveForDesktop()
    {
        if (desktopOverlay is not null)
        {
            status.Text = "Happy is already exploring the desktop.";
            return;
        }

        desktopOverlay = new DesktopOverlay();
        desktopOverlay.HomeRequested += (_, _) => ReturnHomeFromDesktop();
        desktopOverlay.Closed += (_, _) =>
        {
            if (desktopOverlay is not null)
            {
                desktopOverlay = null;
                Show();
                Activate();
                leaveAquariumButton.IsEnabled = true;
                status.Text = "Happy returned safely to his aquarium.";
            }
        };

        Hide();
        desktopOverlay.Show();
        leaveAquariumButton.IsEnabled = false;
    }

    private void ReturnHomeFromDesktop()
    {
        if (desktopOverlay is null)
            return;

        var overlay = desktopOverlay;
        desktopOverlay = null;
        overlay.HomeRequested -= (_, _) => ReturnHomeFromDesktop();
        overlay.Close();
        Show();
        Activate();
        leaveAquariumButton.IsEnabled = true;
        status.Text = "Happy returned safely to his aquarium.";
    }

    private void GenerateObservation()
'@ 'desktop transition methods'

$source = Replace-Exact $source @'
    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
'@ @'
    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
    public bool DesktopMode { get; set; }
'@ 'desktop rendering mode'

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
    private bool closing;

    public event EventHandler? HomeRequested;

    public DesktopOverlay()
    {
        Width = 300;
        Height = 230;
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
            IsHitTestVisible = false
        };
        root.Children.Add(fish);

        var returnHome = new Button
        {
            Content = "RETURN HOME",
            Width = 132,
            Height = 34,
            HorizontalAlignment = HorizontalAlignment.Center,
            VerticalAlignment = VerticalAlignment.Bottom,
            Margin = new Thickness(0, 0, 0, 8),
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
        Loaded += (_, _) =>
        {
            SetNextTarget();
            PositionAtSafeDesktopPoint();
        };

        movementTimer = new DispatcherTimer
        {
            Interval = TimeSpan.FromMilliseconds(45)
        };
        movementTimer.Tick += (_, _) => MoveGently();
        movementTimer.Start();

        Closed += (_, _) =>
        {
            movementTimer.Stop();
            if (!closing)
                HomeRequested?.Invoke(this, EventArgs.Empty);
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

        if (distance < 8)
        {
            SetNextTarget();
            return;
        }

        var step = Math.Min(2.2, distance);
        Left += dx / distance * step;
        Top += dy / distance * step;
    }

    protected override void OnClosing(System.ComponentModel.CancelEventArgs e)
    {
        closing = true;
        base.OnClosing(e);
    }
}

public sealed record BridgeEvent(
'@ 'desktop overlay class'

$project = Replace-Exact $project `
    'HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs' `
    $revisionSourceName `
    'project compile item'

$project = Replace-Exact $project `
    'HappyAquariumBridgeMilestone2_BodyRestoration_v3' `
    'HappyGreatGlassBreakout_Overlay_R1' `
    'project assembly name'

if ($source -notmatch 'public sealed class DesktopOverlay') {
    throw 'Source verification failed: DesktopOverlay is missing.'
}

if ($source -notmatch 'AllowsTransparency = true') {
    throw 'Source verification failed: transparent overlay configuration is missing.'
}

if ($source -notmatch 'Topmost = true') {
    throw 'Source verification failed: desktop overlay topmost configuration is missing.'
}

if ($source -notmatch 'SetNextTarget\(\)') {
    throw 'Source verification failed: randomized movement target logic is missing.'
}

if ($source -notmatch 'RETURN HOME') {
    throw 'Source verification failed: overlay Return Home control is missing.'
}

if ($source -notmatch 'Hide\(\);\s*desktopOverlay\.Show\(\)') {
    throw 'Source verification failed: aquarium window is not hidden before overlay display.'
}

if ($source -notmatch 'DesktopMode = true') {
    throw 'Source verification failed: existing fish renderer is not configured for transparent mode.'
}

if ($project -notmatch [regex]::Escape("<Compile Include=`"$revisionSourceName`" />")) {
    throw 'Project verification failed: task-specific compile item is missing.'
}

if ($project -notmatch '<AssemblyName>HappyGreatGlassBreakout_Overlay_R1</AssemblyName>') {
    throw 'Project verification failed: task-specific assembly name is missing.'
}

New-Item -ItemType Directory -Path $revisionDirectory -Force | Out-Null
Set-Content -LiteralPath $revisionSourcePath -Value ($source -replace "`n", "`r`n") -Encoding utf8
Set-Content -LiteralPath $revisionProjectPath -Value ($project -replace "`n", "`r`n") -Encoding utf8

Write-Host "Created revision source: $revisionDirectoryRelative/$revisionSourceName"
Write-Host "Created revision project: $revisionDirectoryRelative/$revisionProjectName"
Write-Host "Original baseline and previous revisions preserved."
