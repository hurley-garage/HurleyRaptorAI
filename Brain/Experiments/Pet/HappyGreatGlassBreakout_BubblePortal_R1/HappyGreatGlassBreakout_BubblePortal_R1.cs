using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Threading;
using Microsoft.Win32;

namespace HappyAquariumBridgeMilestone2;

public sealed class App : Application
{
    [STAThread]
    public static void Main()
    {
        new App().Run(new MainWindow());
    }
}

public sealed class MainWindow : Window
{
    private readonly AquariumView aquarium = new();
    private readonly TextBlock status = new();
    private readonly TextBox eventJson = Editor();
    private readonly TextBox actionJson = Editor();
    private readonly BridgeFileStore files = new();
    private readonly Button portalButton;
    private BubblePortalPreview? portalPreview;
    private DesktopOverlay? desktopOverlay;
    private readonly HashSet<string> acceptedActionIds = new(StringComparer.Ordinal);
    private string? pendingEventId;

    public MainWindow()
    {
        Title = "Happy's Aquarium - Bridge Milestone 2";
        Width = 1120;
        Height = 760;
        MinWidth = 820;
        MinHeight = 600;
        Background = new SolidColorBrush(Color.FromRgb(7, 24, 54));
        WindowStartupLocation = WindowStartupLocation.CenterScreen;

        var root = new Grid();
        root.ColumnDefinitions.Add(new ColumnDefinition());
        root.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(365) });
        Content = root;

        Grid.SetColumn(aquarium, 0);
        root.Children.Add(aquarium);

        var panel = new StackPanel { Margin = new Thickness(14) };
        var side = new Border
        {
            Background = new SolidColorBrush(Color.FromArgb(235, 8, 34, 65)),
            Child = new ScrollViewer
            {
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                Content = panel
            }
        };
        Grid.SetColumn(side, 1);
        root.Children.Add(side);

        panel.Children.Add(Label("HAPPY'S BRIDGE", 21, FontWeights.Bold, Brushes.White));
        panel.Children.Add(Label("Manual aquarium â†” Happy round trip", 14, FontWeights.Normal,
            new SolidColorBrush(Color.FromRgb(190, 225, 246))));

        panel.Children.Add(Button("Generate unexpected observation", (_, _) => GenerateObservation()));

        portalButton = Button("Open bubble portal", (_, _) => OpenBubblePortal());
        panel.Children.Add(portalButton);
        panel.Children.Add(Label("EVENT JSON â€” give this to Happy", 12, FontWeights.Bold, Brushes.LightSkyBlue));
        panel.Children.Add(eventJson);

        var eventButtons = new StackPanel { Orientation = Orientation.Horizontal };
        eventButtons.Children.Add(Button("Copy event", (_, _) => Copy(eventJson.Text)));
        eventButtons.Children.Add(Button("Save event", (_, _) => SaveEvent()));
        panel.Children.Add(eventButtons);

        panel.Children.Add(Label("ACTION JSON â€” paste Happy's answer", 12, FontWeights.Bold, Brushes.LightGreen));
        panel.Children.Add(actionJson);

        var actionButtons = new StackPanel { Orientation = Orientation.Horizontal };
        actionButtons.Children.Add(Button("Paste action", (_, _) => Paste()));
        actionButtons.Children.Add(Button("Load action", (_, _) => LoadAction()));
        actionButtons.Children.Add(Button("Apply action", (_, _) => ApplyAction()));
        panel.Children.Add(actionButtons);

        panel.Children.Add(Button("Pause / resume connection", (_, _) =>
        {
            aquarium.ConnectionPaused = !aquarium.ConnectionPaused;
            status.Text = aquarium.ConnectionPaused
                ? "Connection paused. Local swimming continues."
                : "Connection resumed.";
        }));

        panel.Children.Add(Button("Stop connection", (_, _) =>
        {
            aquarium.ConnectionPaused = true;
            pendingEventId = null;
            eventJson.Clear();
            actionJson.Clear();
            status.Text = "Connection stopped. Happy continues swimming locally.";
        }));

        status.Text = "Generate one observation to begin.";
        status.Foreground = Brushes.White;
        status.TextWrapping = TextWrapping.Wrap;
        status.Margin = new Thickness(0, 10, 0, 0);
        panel.Children.Add(status);

        var hint = Label(
            "Choose the bubble portal to preview the destination before exploring. Swim home remains available. Supported actions: speech, mood, swim, quiet, or continue.",
            12, FontWeights.Normal, new SolidColorBrush(Color.FromRgb(173, 198, 214)));
        hint.TextWrapping = TextWrapping.Wrap;
        panel.Children.Add(hint);

        aquarium.ExpressionChanged += (_, message) => status.Text = message;
        Closed += (_, _) =>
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
        };
    }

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
            preview.Close();

        LeaveForDesktop();
    }

    private void OnPortalHomeRequested(object? sender, EventArgs e)
    {
        if (sender is Window preview)
            preview.Close();

        status.Text = "Happy stayed safely in his aquarium.";
    }

    private void OnPortalPreviewClosed(object? sender, EventArgs e)
    {
        if (sender is not BubblePortalPreview preview)
            return;

        DetachPortalPreviewHandlers(preview);
        if (ReferenceEquals(preview, portalPreview))
            portalPreview = null;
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
        portalButton.IsEnabled = false;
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
        portalButton.IsEnabled = true;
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
        portalButton.IsEnabled = true;
        status.Text = "Happy returned safely to his aquarium.";
    }

    private void GenerateObservation()
    {
        if (aquarium.ConnectionPaused)
        {
            status.Text = "Connection is paused. Resume it before generating an event.";
            return;
        }

        var message = BridgeContract.CreateGreetingEvent();
        pendingEventId = message.Id;
        eventJson.Text = BridgeContract.Serialize(message);
        actionJson.Clear();
        aquarium.ShowObservation();
        status.Text = $"Event {message.Id} is ready. Charlie can deliver it to Happy.";
    }

    private void ApplyAction()
    {
        if (aquarium.ConnectionPaused)
        {
            status.Text = "Connection is paused. Action ignored.";
            return;
        }

        if (pendingEventId is null)
        {
            status.Text = "No pending event. Generate an observation first.";
            return;
        }

        var result = BridgeContract.ValidateAction(
            actionJson.Text, pendingEventId, acceptedActionIds);

        if (!result.Accepted)
        {
            status.Text = result.Message;
            return;
        }

        acceptedActionIds.Add(result.Action!.Id);
        pendingEventId = null;
        aquarium.Perform(result.Action);
        status.Text = $"Accepted action {result.Action.Id}. Happy's response is visible.";
    }

    private void SaveEvent()
    {
        if (string.IsNullOrWhiteSpace(eventJson.Text))
        {
            status.Text = "Generate an event before saving it.";
            return;
        }

        var dialog = new SaveFileDialog
        {
            Filter = "JSON files (*.json)|*.json|All files (*.*)|*.*",
            FileName = "happy-milestone2-event.json"
        };

        if (dialog.ShowDialog() == true)
        {
            try
            {
                files.Save(dialog.FileName, eventJson.Text);
                status.Text = "Event JSON saved for Charlie to deliver manually.";
            }
            catch (Exception ex)
            {
                status.Text = $"Event save failed: {ex.Message}";
            }
        }
    }

    private void LoadAction()
    {
        var dialog = new OpenFileDialog
        {
            Filter = "JSON files (*.json)|*.json|All files (*.*)|*.*"
        };

        if (dialog.ShowDialog() == true)
        {
            try
            {
                actionJson.Text = files.Load(dialog.FileName);
                status.Text = "Action JSON loaded. Review it, then apply it.";
            }
            catch (Exception ex)
            {
                status.Text = $"Action load failed: {ex.Message}";
            }
        }
    }

    private void Copy(string text)
    {
        if (string.IsNullOrWhiteSpace(text))
        {
            status.Text = "There is no event JSON to copy.";
            return;
        }

        Clipboard.SetText(text);
        status.Text = "Event copied. Charlie can manually deliver it to Happy.";
    }

    private void Paste()
    {
        if (Clipboard.ContainsText())
        {
            actionJson.Text = Clipboard.GetText();
            status.Text = "Action pasted. Review it before applying.";
        }
        else
        {
            status.Text = "Clipboard does not contain text.";
        }
    }

    private static TextBlock Label(string text, double size, FontWeight weight, Brush color)
    {
        return new TextBlock
        {
            Text = text,
            FontSize = size,
            FontWeight = weight,
            Foreground = color,
            Margin = new Thickness(0, 0, 0, 8)
        };
    }

    private static Button Button(string text, RoutedEventHandler handler)
    {
        var button = new Button
        {
            Content = text,
            Padding = new Thickness(7, 4, 7, 4),
            Margin = new Thickness(0, 0, 5, 5),
            Background = new SolidColorBrush(Color.FromRgb(220, 235, 245))
        };
        button.Click += handler;
        return button;
    }

    private static TextBox Editor()
    {
        return new TextBox
        {
            Height = 118,
            AcceptsReturn = true,
            TextWrapping = TextWrapping.Wrap,
            VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
            FontFamily = new FontFamily("Consolas"),
            FontSize = 11,
            Background = new SolidColorBrush(Color.FromRgb(235, 245, 249)),
            Foreground = Brushes.Black,
            Margin = new Thickness(0, 0, 0, 5)
        };
    }
}

public sealed class AquariumView : FrameworkElement
{
    private readonly DispatcherTimer timer;
    private double time;
    private double expressionTime;
    private string? speech;
    private string mood = "curious";
    private bool animationEnabled = true;
    private Point? swimTarget;
    private string? swimLandmark;

    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
    public bool DesktopMode { get; set; }
    public int? FacingDirection { get; set; }
    public event EventHandler<string>? ExpressionChanged;

    public AquariumView()
    {
        Focusable = true;
        timer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(33) };
        timer.Tick += (_, _) =>
        {
            if (animationEnabled && !ReducedMotion)
                time += .035;

            if (expressionTime > 0)
                expressionTime -= .035;

            if (swimTarget is not null)
            {
                var current = FishPosition(ActualWidth, ActualHeight);
                var target = swimTarget.Value;
                var dx = target.X - current.X;
                var dy = target.Y - current.Y;
                var distance = Math.Sqrt(dx * dx + dy * dy);

                if (distance < 5)
                {
                    swimTarget = null;
                    speech = $"I reached the {swimLandmark}!";
                    expressionTime = 4;
                    ExpressionChanged?.Invoke(this,
                        $"Happy reached the {swimLandmark}.");
                }
                else
                {
                    var step = Math.Min(4.5, distance);
                    var next = new Point(
                        current.X + dx / distance * step,
                        current.Y + dy / distance * step);
                    SetManualFishPosition(next);
                }
            }

            InvalidateVisual();
        };
        timer.Start();
    }

    private Point? manualFishPosition;

    public void StopAnimation()
    {
        timer.Stop();
    }

    private void SetManualFishPosition(Point point)
    {
        manualFishPosition = point;
    }

    public void ShowObservation()
    {
        expressionTime = 3.5;
        speech = "Look! The treasure chest is glowing!";
        mood = "surprised";
        ExpressionChanged?.Invoke(this,
            "Happy noticed an unexpected glow near the treasure chest.");
        InvalidateVisual();
    }

    public void Perform(BridgeAction action)
    {
        expressionTime = 5;
        var type = action.Type.ToLowerInvariant();

        switch (type)
        {
            case "swim":
                var landmark = action.Data.GetProperty("landmark").GetString()!;
                swimLandmark = landmark;
                swimTarget = LandmarkPosition(ActualWidth, ActualHeight, landmark);
                speech = $"Swimming to the {landmark}!";
                mood = "excited";
                ExpressionChanged?.Invoke(this,
                    $"Happy is swimming toward the {landmark}.");
                break;

            case "mood":
                mood = action.Data.GetProperty("mood").GetString()!;
                speech = $"I feel {mood}.";
                break;

            case "speech":
                speech = action.Data.GetProperty("text").GetString()!;
                mood = "happy";
                break;

            case "quiet":
                speech = null;
                mood = "peaceful";
                expressionTime = 2;
                break;

            case "continue":
                speech = null;
                mood = "curious";
                expressionTime = 2;
                break;
        }

        InvalidateVisual();
    }

    protected override void OnRender(DrawingContext dc)
    {
        base.OnRender(dc);
        var width = ActualWidth;
        var height = ActualHeight;
        if (width <= 0 || height <= 0)
            return;

        var water = new LinearGradientBrush(
            Color.FromRgb(22, 145, 194), Color.FromRgb(5, 48, 106),
            new Point(0, 0), new Point(0, 1));
        if (!DesktopMode)
        {
            dc.DrawRectangle(water, null, new Rect(0, 0, width, height));

            dc.DrawRectangle(
                new SolidColorBrush(Color.FromRgb(170, 125, 76)),
                null, new Rect(0, height * .88, width, height * .12));

            DrawLandmark(dc, width, height);
            DrawBubblePortal(dc, width, height);
        }

        DrawFish(dc, width, height);

        if (expressionTime > 0)
            DrawSpeech(dc, width, height);
    }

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

    private static Point LandmarkPosition(double width, double height, string landmark)
    {
        if (landmark.Equals("treasure chest", StringComparison.OrdinalIgnoreCase) ||
            landmark.Equals("treasureChest", StringComparison.OrdinalIgnoreCase))
            return new Point(width * .76 + 40, height * .73 + 25);

        if (landmark.Equals("plants", StringComparison.OrdinalIgnoreCase))
            return new Point(width * .18, height * .68);

        if (landmark.Equals("castle", StringComparison.OrdinalIgnoreCase))
            return new Point(width * .50, height * .72);

        return new Point(width * .50, height * .72);
    }

    private static void DrawLandmark(DrawingContext dc, double width, double height)
    {
        var x = width * .76;
        var y = height * .73;
        var wood = new SolidColorBrush(Color.FromRgb(143, 82, 39));
        var gold = new SolidColorBrush(Color.FromRgb(255, 201, 75));

        dc.DrawRoundedRectangle(wood, new Pen(gold, 3),
            new Rect(x, y + 8, 82, 37), 7, 7);
        dc.DrawRoundedRectangle(
            new SolidColorBrush(Color.FromRgb(174, 103, 45)),
            new Pen(gold, 3), new Rect(x + 2, y - 4, 78, 21), 16, 16);
        dc.DrawRectangle(gold, null, new Rect(x + 36, y + 18, 10, 13));
    }

    private void DrawBubblePortal(DrawingContext dc, double width, double height)
    {
        var x = Math.Max(31, width * .76 - 44);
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
        dc.DrawLine(currentPen, new Point(x - 15, y + 50),
            new Point(x - 6, y + 61 + shimmer));
        dc.DrawLine(currentPen, new Point(x + 4, y + 50),
            new Point(x + 13, y + 61 - shimmer));

        var caption = new FormattedText(
            "PORTAL", System.Globalization.CultureInfo.InvariantCulture,
            FlowDirection.LeftToRight, new Typeface("Segoe UI"), 9,
            Brushes.White, 1.0);
        dc.DrawText(caption, new Point(x - caption.Width / 2, y - 54));
    }
    private void DrawFish(DrawingContext dc, double width, double height)
    {
        var position = FishPosition(width, height);
        var direction = FacingDirection ??
            (swimTarget is not null &&
             swimTarget.Value.X < position.X ? -1 : 1);
        var calm = ReducedMotion ? 0 : Math.Sin(time * 2.2);
        var tailWiggle = ReducedMotion ? 0 : Math.Sin(time * 10) * 7;

        dc.PushTransform(new TranslateTransform(position.X, position.Y));
        dc.PushTransform(new ScaleTransform(direction, 1));

        var glow = new RadialGradientBrush(
            Color.FromArgb(100, 255, 244, 142),
            Color.FromArgb(0, 255, 220, 80));
        dc.DrawEllipse(glow, null, new Point(-4, 0), 112, 88);

        var tail = new StreamGeometry();
        using (var context = tail.Open())
        {
            context.BeginFigure(new Point(-68, 0), true, true);
            context.LineTo(new Point(-126, -60 + tailWiggle), true, false);
            context.LineTo(new Point(-113, 0), true, false);
            context.LineTo(new Point(-126, 60 + tailWiggle), true, false);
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
        dc.DrawEllipse(fin, null, new Point(-2, -52 + calm * 3), 17, 35);
        dc.DrawEllipse(fin, null, new Point(-5, 52 - calm * 3), 17, 35);

        dc.DrawEllipse(Brushes.White, null, new Point(42, -18), 20, 22);
        dc.DrawEllipse(new SolidColorBrush(Color.FromRgb(34, 49, 75)),
            null, new Point(46, -16), 10, 13);
        dc.DrawEllipse(Brushes.White, null, new Point(49, -21), 4, 5);

        var mouth = new StreamGeometry();
        using (var context = mouth.Open())
        {
            context.BeginFigure(new Point(44, 18), false, false);
            context.BezierTo(new Point(53, 27), new Point(61, 27), new Point(67, 18), true, false);
        }
        dc.DrawGeometry(null,
            new Pen(new SolidColorBrush(Color.FromRgb(121, 48, 48)), 3), mouth);

        var sparkle = new SolidColorBrush(Color.FromRgb(255, 245, 167));
        dc.DrawEllipse(sparkle, null, new Point(-28, -25), 4, 4);
        dc.DrawEllipse(sparkle, null, new Point(-11, -37), 3, 3);

        dc.Pop();
        dc.Pop();
    }

    private void DrawSpeech(DrawingContext dc, double width, double height)
    {
        var text = string.IsNullOrWhiteSpace(speech)
            ? $"Happy feels {mood}."
            : speech;

        var formatted = new FormattedText(
            text, System.Globalization.CultureInfo.InvariantCulture,
            FlowDirection.LeftToRight, new Typeface("Segoe UI"), 14,
            Brushes.Black, 1.0);

        var bubbleWidth = Math.Min(width * .7, formatted.Width + 30);
        var x = (width - bubbleWidth) / 2;
        var y = height * .16;

        dc.DrawRoundedRectangle(Brushes.White,
            new Pen(new SolidColorBrush(Color.FromRgb(80, 125, 155)), 2),
            new Rect(x, y, bubbleWidth, 42), 12, 12);
        dc.DrawText(formatted, new Point(x + 15, y + 12));
    }
}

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

        var root = new Grid { Background = Brushes.Transparent };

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
        const double margin = 12;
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
    [property: JsonPropertyName("version")] string Version,
    [property: JsonPropertyName("id")] string Id,
    [property: JsonPropertyName("source")] string Source,
    [property: JsonPropertyName("target")] string Target,
    [property: JsonPropertyName("type")] string Type,
    [property: JsonPropertyName("time")] string Time,
    [property: JsonPropertyName("data")] JsonElement Data);

public sealed record BridgeAction(
    [property: JsonPropertyName("version")] string Version,
    [property: JsonPropertyName("id")] string Id,
    [property: JsonPropertyName("replyTo")] string ReplyTo,
    [property: JsonPropertyName("source")] string Source,
    [property: JsonPropertyName("target")] string Target,
    [property: JsonPropertyName("type")] string Type,
    [property: JsonPropertyName("time")] string Time,
    [property: JsonPropertyName("data")] JsonElement Data);

public sealed record ValidationResult(bool Accepted, string Message, BridgeAction? Action);

public static class BridgeContract
{
    private static readonly JsonSerializerOptions Options = new()
    {
        WriteIndented = true,
        PropertyNamingPolicy = null
    };

    private static readonly HashSet<string> Types =
        new(StringComparer.OrdinalIgnoreCase)
        {
            "swim", "mood", "speech", "quiet", "continue"
        };

    private static readonly HashSet<string> Landmarks =
        new(StringComparer.OrdinalIgnoreCase)
        {
            "castle", "treasure chest", "treasureChest", "plants", "name sign"
        };

    public static BridgeEvent CreateGreetingEvent()
    {
        using var document = JsonDocument.Parse(
            """{"observation":"The treasure chest is glowing unexpectedly.","landmark":"treasure chest"}""");

        return new BridgeEvent(
            "1.0", Guid.NewGuid().ToString("N"), "happy-aquarium", "happy",
            "observation", DateTimeOffset.UtcNow.ToString("O"),
            document.RootElement.Clone());
    }

    public static string Serialize<T>(T message) =>
        JsonSerializer.Serialize(message, Options);

    public static ValidationResult ValidateAction(
        string json, string pendingEventId, HashSet<string> acceptedIds)
    {
        if (string.IsNullOrWhiteSpace(json))
            return new(false, "No action JSON was supplied.", null);

        BridgeAction? action;
        try
        {
            action = JsonSerializer.Deserialize<BridgeAction>(json, Options);
        }
        catch (JsonException)
        {
            return new(false, "Action rejected: malformed JSON.", null);
        }

        if (action is null)
            return new(false, "Action rejected: empty message.", null);

        var type = action.Type?.ToLowerInvariant();
        if (action.Version != "1.0")
            return new(false, "Action rejected: unsupported version.", null);
        if (string.IsNullOrWhiteSpace(action.Id))
            return new(false, "Action rejected: missing id.", null);
        if (acceptedIds.Contains(action.Id))
            return new(false, "Action rejected: duplicate action id.", null);
        if (action.ReplyTo != pendingEventId)
            return new(false, "Action rejected: replyTo does not match the pending event.", null);
        if (action.Source != "happy" || action.Target != "happy-aquarium")
            return new(false, "Action rejected: source or target is not recognized.", null);
        if (type is null || !Types.Contains(type))
            return new(false, "Action rejected: unsupported action type.", null);

        if (!DateTimeOffset.TryParse(
                action.Time, null,
                System.Globalization.DateTimeStyles.RoundtripKind,
                out var timestamp) ||
            timestamp.Offset != TimeSpan.Zero ||
            timestamp > DateTimeOffset.UtcNow.AddMinutes(5) ||
            timestamp < DateTimeOffset.UtcNow.AddHours(-24))
            return new(false, "Action rejected: timestamp must be recent UTC.", null);

        var normalized = action with { Type = type };
        if (!ValidateData(normalized))
            return new(false, "Action rejected: data is missing or not allowed for this action.", null);

        return new(true, "Action accepted.", normalized);
    }

    private static bool ValidateData(BridgeAction action)
    {
        try
        {
            switch (action.Type)
            {
                case "swim":
                    return action.Data.TryGetProperty("landmark", out var landmark) &&
                        landmark.ValueKind == JsonValueKind.String &&
                        Landmarks.Contains(landmark.GetString()!);

                case "mood":
                    return action.Data.TryGetProperty("mood", out var mood) &&
                        mood.ValueKind == JsonValueKind.String &&
                        !string.IsNullOrWhiteSpace(mood.GetString());

                case "speech":
                    return action.Data.TryGetProperty("text", out var text) &&
                        text.ValueKind == JsonValueKind.String &&
                        !string.IsNullOrWhiteSpace(text.GetString()) &&
                        text.GetString()!.Length <= 160;

                case "quiet":
                case "continue":
                    return action.Data.ValueKind == JsonValueKind.Object &&
                        !action.Data.EnumerateObject().Any();

                default:
                    return false;
            }
        }
        catch (InvalidOperationException)
        {
            return false;
        }
    }
}

public sealed class BridgeFileStore
{
    public void Save(string path, string json) => File.WriteAllText(path, json);
    public string Load(string path) => File.ReadAllText(path);
}

