$ErrorActionPreference = 'Stop'

$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
$expectedRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))

if ($repoRoot -ne $expectedRoot -or
    -not (Test-Path -LiteralPath (Join-Path $repoRoot 'Brain') -PathType Container)) {
    throw "Resolved repository root is invalid: $repoRoot"
}

$sourceRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/HappyGreatGlassBreakout_Overlay_R4.cs'
$projectRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/HappyGreatGlassBreakout_Overlay_R4.csproj'
$revisionDirectoryRelative = 'Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1'
$revisionSourceRelative = "$revisionDirectoryRelative/HappyGreatGlassBreakout_BubblePortal_R1.cs"
$revisionProjectRelative = "$revisionDirectoryRelative/HappyGreatGlassBreakout_BubblePortal_R1.csproj"

$sourcePath = Join-Path $repoRoot $sourceRelative
$projectPath = Join-Path $repoRoot $projectRelative
$revisionDirectory = Join-Path $repoRoot $revisionDirectoryRelative
$revisionSourcePath = Join-Path $repoRoot $revisionSourceRelative
$revisionProjectPath = Join-Path $repoRoot $revisionProjectRelative

$expectedSourceHash = 'D8E62D9C0D30FE0463206D6FA8F9BAA5F8ADDCB5623EA95DD98D449993F9BCBC'
$expectedProjectHash = '72D0DE497039C06FC7B946F54D3E1F60034526C4C2D89EC58E2554A9C19E5223'

if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
    throw "Baseline source was not found: $sourceRelative"
}

if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
    throw "Baseline project was not found: $projectRelative"
}

if ((Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash -ne $expectedSourceHash) {
    throw "Baseline source hash mismatch."
}

if ((Get-FileHash -LiteralPath $projectPath -Algorithm SHA256).Hash -ne $expectedProjectHash) {
    throw "Baseline project hash mismatch."
}

if (Test-Path -LiteralPath $revisionSourcePath) {
    throw "Refusing to overwrite existing revision source: $revisionSourceRelative"
}

if (Test-Path -LiteralPath $revisionProjectPath) {
    throw "Refusing to overwrite existing revision project: $revisionProjectRelative"
}

$utf8 = [System.Text.UTF8Encoding]::new($false)
$source = [System.IO.File]::ReadAllText($sourcePath, $utf8)
$project = [System.IO.File]::ReadAllText($projectPath, $utf8)

function Normalize-Lines([string] $value) {
    return ($value -replace "`r`n|`r|`n", "`n")
}

function Replace-Exact(
    [string] $text,
    [string] $oldText,
    [string] $newText,
    [int] $expectedCount,
    [string] $name
) {
    $text = Normalize-Lines $text
    $oldText = Normalize-Lines $oldText
    $newText = Normalize-Lines $newText

    $count = 0
    $index = 0
    while (($found = $text.IndexOf($oldText, $index, [System.StringComparison]::Ordinal)) -ge 0) {
        $count++
        $index = $found + $oldText.Length
    }

    if ($count -ne $expectedCount) {
        throw "$name expected $expectedCount exact match(es), found $count."
    }

    return $text.Replace($oldText, $newText)
}

$source = Replace-Exact $source `
    '    private readonly Button leaveAquariumButton;' `
    '    private readonly Button portalButton;
    private BubblePortalPreview? portalPreview;' `
    1 'MainWindow field declaration'

$source = Replace-Exact $source `
    '        leaveAquariumButton = Button("Leave aquarium for desktop", (_, _) => LeaveForDesktop());
        panel.Children.Add(leaveAquariumButton);' `
    '        portalButton = Button("Open bubble portal", (_, _) => OpenBubblePortal());
        panel.Children.Add(portalButton);' `
    1 'portal button wiring'

$source = Replace-Exact $source `
    '        var hint = Label(
            "Supported actions: speech, mood, swim, quiet, or continue. Swim now moves Happy to the selected landmark.",' `
    '        var hint = Label(
            "Choose the bubble portal to preview the destination before exploring. Swim home remains available. Supported actions: speech, mood, swim, quiet, or continue.",' `
    1 'portal guidance text'

$source = Replace-Exact $source `
    '        Closed += (_, _) =>
        {
            var overlay = desktopOverlay;
            desktopOverlay = null;

            if (overlay is not null)
            {
                overlay.HomeRequested -= OnDesktopHomeRequested;
                overlay.Closed -= OnDesktopClosed;
                overlay.Close();
            }
        };' `
    '        Closed += (_, _) =>
        {
            var preview = portalPreview;
            portalPreview = null;
            if (preview is not null)
            {
                DetachPortalPreviewHandlers(preview);
                preview.Close();
            }

            var overlay = desktopOverlay;
            desktopOverlay = null;

            if (overlay is not null)
            {
                overlay.HomeRequested -= OnDesktopHomeRequested;
                overlay.Closed -= OnDesktopClosed;
                overlay.Close();
            }
        };' `
    1 'MainWindow close cleanup'

$portalMethods = @'
    private void OpenBubblePortal()
    {
        if (SystemParameters.WorkArea.Width <= 0 ||
            SystemParameters.WorkArea.Height <= 0)
        {
            status.Text = "The bubble portal stays closed: the destination is unavailable.";
            return;
        }

        if (portalPreview is not null)
        {
            portalPreview.Activate();
            return;
        }

        var preview = new BubblePortalPreview(
            "Desktop beyond the aquarium",
            SystemParameters.WorkArea.Width > 0 &&
            SystemParameters.WorkArea.Height > 0);

        portalPreview = preview;
        preview.OpenRequested += OnPortalOpenRequested;
        preview.HomeRequested += OnPortalHomeRequested;
        preview.Closed += OnPortalPreviewClosed;
        preview.Owner = this;
        preview.Show();
        status.Text = "Bubble portal preview opened. Choose explore or swim home.";
    }

    private void DetachPortalPreviewHandlers(BubblePortalPreview preview)
    {
        preview.OpenRequested -= OnPortalOpenRequested;
        preview.HomeRequested -= OnPortalHomeRequested;
        preview.Closed -= OnPortalPreviewClosed;
    }

    private void OnPortalOpenRequested(object? sender, EventArgs e)
    {
        if (sender is Window preview)
        {
            preview.Close();
        }

        LeaveForDesktop();
    }

    private void OnPortalHomeRequested(object? sender, EventArgs e)
    {
        if (sender is Window preview)
        {
            preview.Close();
        }

        status.Text = "Happy stayed safely in his aquarium.";
    }

    private void OnPortalPreviewClosed(object? sender, EventArgs e)
    {
        if (sender is not BubblePortalPreview preview)
        {
            return;
        }

        DetachPortalPreviewHandlers(preview);
        if (ReferenceEquals(preview, portalPreview))
        {
            portalPreview = null;
        }
    }

'@

$source = Replace-Exact $source `
    '    private void LeaveForDesktop()
    {' `
    "$portalMethods    private void LeaveForDesktop()
    {" `
    1 'portal methods insertion'

$source = Replace-Exact $source `
    '        leaveAquariumButton.IsEnabled = false;' `
    '        portalButton.IsEnabled = false;' `
    1 'portal disable state'

$source = Replace-Exact $source `
    '        leaveAquariumButton.IsEnabled = true;' `
    '        portalButton.IsEnabled = true;' `
    2 'portal enable states'

$source = Replace-Exact $source `
    '            DrawLandmark(dc, width, height);' `
    '            DrawLandmark(dc, width, height);
            DrawBubblePortal(dc, width, height);' `
    1 'aquarium portal render call'

$portalDrawing = @'
    private void DrawBubblePortal(DrawingContext dc, double width, double height)
    {
        var x = Math.Min(width - 34, width * .76 + 58);
        var y = height * .73 - 2;
        var shimmer = ReducedMotion ? 0 : Math.Sin(time * 1.7) * 2;

        var coralPen = new Pen(
            new SolidColorBrush(Color.FromRgb(255, 151, 181)), 4);
        dc.DrawEllipse(
            new SolidColorBrush(Color.FromArgb(70, 211, 248, 255)),
            coralPen, new Point(x, y + shimmer), 27, 34);

        var gold = new SolidColorBrush(Color.FromRgb(255, 201, 75));
        dc.DrawEllipse(null, new Pen(gold, 2),
            new Point(x, y + shimmer), 21, 28);

        var pearl = new SolidColorBrush(Color.FromArgb(220, 242, 255, 255));
        dc.DrawEllipse(pearl, null, new Point(x - 18, y - 30 + shimmer), 6, 6);
        dc.DrawEllipse(pearl, null, new Point(x + 21, y - 20 - shimmer), 5, 5);
        dc.DrawEllipse(pearl, null, new Point(x + 27, y + 16 + shimmer), 4, 4);

        var currentPen = new Pen(
            new SolidColorBrush(Color.FromArgb(170, 192, 246, 255)), 2);
        dc.DrawLine(currentPen, new Point(x - 15, y + 43),
            new Point(x - 6, y + 54 + shimmer));
        dc.DrawLine(currentPen, new Point(x + 4, y + 43),
            new Point(x + 13, y + 54 - shimmer));

        var caption = new FormattedText(
            "PORTAL", System.Globalization.CultureInfo.InvariantCulture,
            FlowDirection.LeftToRight, new Typeface("Segoe UI"), 9,
            Brushes.White, 1.0);
        dc.DrawText(caption, new Point(x - caption.Width / 2, y + 34));
    }

'@

$source = Replace-Exact $source `
    '    private void DrawFish(DrawingContext dc, double width, double height)' `
    "$portalDrawing    private void DrawFish(DrawingContext dc, double width, double height)" `
    1 'portal drawing insertion'

$previewClasses = @'
public sealed class BubblePortalPreview : Window
{
    public event EventHandler? OpenRequested;
    public event EventHandler? HomeRequested;

    public BubblePortalPreview(string destination, bool destinationAvailable)
    {
        Title = "Bubble Portal";
        Width = 390;
        Height = 430;
        MinWidth = 350;
        MinHeight = 380;
        WindowStartupLocation = WindowStartupLocation.CenterOwner;
        Background = new SolidColorBrush(Color.FromRgb(8, 45, 72));
        ResizeMode = ResizeMode.NoResize;

        var root = new Grid { Margin = new Thickness(18) };
        root.RowDefinitions.Add(new RowDefinition { Height = new GridLength(145) });
        root.RowDefinitions.Add(new RowDefinition());
        root.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });

        var art = new BubblePortalPreviewArt();
        Grid.SetRow(art, 0);
        root.Children.Add(art);

        var content = new StackPanel { Margin = new Thickness(8, 4, 8, 10) };
        content.Children.Add(new TextBlock
        {
            Text = "A gentle way beyond the aquarium",
            Foreground = Brushes.White,
            FontSize = 19,
            FontWeight = FontWeights.Bold,
            TextWrapping = TextWrapping.Wrap,
            HorizontalAlignment = HorizontalAlignment.Center
        });
        content.Children.Add(new TextBlock
        {
            Text = $"Destination preview: {destination}",
            Foreground = new SolidColorBrush(Color.FromRgb(204, 244, 255)),
            FontSize = 14,
            Margin = new Thickness(0, 12, 0, 5),
            TextWrapping = TextWrapping.Wrap,
            HorizontalAlignment = HorizontalAlignment.Center
        });
        content.Children.Add(new TextBlock
        {
            Text = destinationAvailable
                ? "The destination is available. Nothing will happen until you choose EXPLORE."
                : "The destination is unavailable, so the portal will stay closed.",
            Foreground = destinationAvailable ? Brushes.LightGreen : Brushes.LightCoral,
            TextWrapping = TextWrapping.Wrap,
            TextAlignment = TextAlignment.Center,
            Margin = new Thickness(0, 4, 0, 0)
        });
        Grid.SetRow(content, 1);
        root.Children.Add(content);

        var buttons = new StackPanel
        {
            Orientation = Orientation.Horizontal,
            HorizontalAlignment = HorizontalAlignment.Center
        };
        var explore = new Button
        {
            Content = "EXPLORE",
            Padding = new Thickness(16, 8, 16, 8),
            Margin = new Thickness(4),
            FontWeight = FontWeights.Bold,
            IsEnabled = destinationAvailable,
            Background = new SolidColorBrush(Color.FromRgb(188, 242, 255))
        };
        explore.Click += (_, _) => OpenRequested?.Invoke(this, EventArgs.Empty);

        var home = new Button
        {
            Content = "SWIM HOME",
            Padding = new Thickness(16, 8, 16, 8),
            Margin = new Thickness(4),
            FontWeight = FontWeights.Bold,
            Background = new SolidColorBrush(Color.FromRgb(255, 225, 143))
        };
        home.Click += (_, _) => HomeRequested?.Invoke(this, EventArgs.Empty);

        buttons.Children.Add(explore);
        buttons.Children.Add(home);
        Grid.SetRow(buttons, 2);
        root.Children.Add(buttons);

        Content = root;
    }
}

public sealed class BubblePortalPreviewArt : FrameworkElement
{
    protected override void OnRender(DrawingContext dc)
    {
        base.OnRender(dc);

        var center = new Point(ActualWidth / 2, ActualHeight / 2);
        var ring = new Pen(new SolidColorBrush(Color.FromRgb(255, 167, 205)), 5);
        var glow = new RadialGradientBrush(
            Color.FromArgb(145, 224, 255, 255),
            Color.FromArgb(15, 64, 167, 197));

        dc.DrawEllipse(glow, ring, center, 52, 58);
        dc.DrawEllipse(new SolidColorBrush(Color.FromArgb(220, 245, 255, 255)),
            null, new Point(center.X - 30, center.Y - 57), 9, 9);
        dc.DrawEllipse(new SolidColorBrush(Color.FromArgb(185, 245, 255, 255)),
            null, new Point(center.X + 42, center.Y - 28), 6, 6);
        dc.DrawEllipse(new SolidColorBrush(Color.FromArgb(170, 245, 255, 255)),
            null, new Point(center.X + 48, center.Y + 32), 5, 5);

        var coral = new Pen(new SolidColorBrush(Color.FromRgb(255, 137, 173)), 4);
        var gold = new Pen(new SolidColorBrush(Color.FromRgb(255, 201, 75)), 2);
        dc.DrawLine(coral, new Point(center.X - 70, center.Y + 67),
            new Point(center.X - 45, center.Y + 36));
        dc.DrawLine(coral, new Point(center.X + 70, center.Y + 67),
            new Point(center.X + 45, center.Y + 36));
        dc.DrawEllipse(null, gold, center, 42, 48);
    }
}

'@

$source = Replace-Exact $source `
    'public sealed class DesktopOverlay : Window' `
    "$previewClasses`npublic sealed class DesktopOverlay : Window" `
    1 'preview class insertion'

$project = Replace-Exact $project `
    'HappyGreatGlassBreakout_Overlay_R4' `
    'HappyGreatGlassBreakout_BubblePortal_R1' `
    1 'project assembly name'

$project = Replace-Exact $project `
    'HappyGreatGlassBreakout_Overlay_R4.cs' `
    'HappyGreatGlassBreakout_BubblePortal_R1.cs' `
    1 'project compile include'

$source = Normalize-Lines $source
$project = Normalize-Lines $project

New-Item -ItemType Directory -Path $revisionDirectory -Force | Out-Null
[System.IO.File]::WriteAllText($revisionSourcePath, $source, $utf8)
[System.IO.File]::WriteAllText($revisionProjectPath, $project, $utf8)

Write-Host "Created revision source: $revisionSourceRelative"
Write-Host "Created revision project: $revisionProjectRelative"
Write-Host "Preserved baseline source and project without modification."
