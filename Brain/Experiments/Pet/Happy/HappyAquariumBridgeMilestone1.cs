using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;
using Microsoft.Win32;

namespace HappyAquariumBridgeMilestone1;

public sealed class App : Application
{
    [STAThread]
    public static void Main()
    {
        var app = new App();
        app.Run(new MainWindow());
    }
}

public sealed class MainWindow : Window
{
    private readonly AquariumView aquarium;
    private readonly TextBlock status;
    private readonly TextBox eventJson;
    private readonly TextBox actionJson;
    private readonly BridgeFileStore fileStore = new();
    private PendingEvent? pendingEvent;

    public MainWindow()
    {
        Title = "Happy's Aquarium - Bridge Milestone 1";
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

        aquarium = new AquariumView();
        Grid.SetColumn(aquarium, 0);
        root.Children.Add(aquarium);

        var side = new Border
        {
            Background = new SolidColorBrush(Color.FromArgb(235, 8, 34, 65)),
            Padding = new Thickness(14)
        };
        Grid.SetColumn(side, 1);
        root.Children.Add(side);

        var panel = new StackPanel();
        side.Child = panel;

        panel.Children.Add(new TextBlock
        {
            Text = "HAPPY'S BRIDGE",
            Foreground = Brushes.White,
            FontSize = 21,
            FontWeight = FontWeights.Bold
        });
        panel.Children.Add(new TextBlock
        {
            Text = "Manual aquarium ↔ Happy round trip",
            Foreground = new SolidColorBrush(Color.FromRgb(190, 225, 246)),
            Margin = new Thickness(0, 2, 0, 12)
        });

        var generate = MakeButton("Generate unexpected observation", (_, _) => GenerateObservation());
        panel.Children.Add(generate);

        panel.Children.Add(new TextBlock
        {
            Text = "EVENT JSON — give this to Happy",
            Foreground = Brushes.LightSkyBlue,
            FontWeight = FontWeights.Bold,
            Margin = new Thickness(0, 13, 0, 3)
        });
        eventJson = MakeEditor();
        panel.Children.Add(eventJson);

        var eventButtons = new StackPanel { Orientation = Orientation.Horizontal };
        eventButtons.Children.Add(MakeButton("Copy event", (_, _) => CopyText(eventJson.Text)));
        eventButtons.Children.Add(MakeButton("Save event", (_, _) => SaveEvent()));
        panel.Children.Add(eventButtons);

        panel.Children.Add(new TextBlock
        {
            Text = "ACTION JSON — paste Happy's answer",
            Foreground = Brushes.LightGreen,
            FontWeight = FontWeights.Bold,
            Margin = new Thickness(0, 13, 0, 3)
        });
        actionJson = MakeEditor();
        panel.Children.Add(actionJson);

        var actionButtons = new StackPanel { Orientation = Orientation.Horizontal };
        actionButtons.Children.Add(MakeButton("Paste action", (_, _) => PasteText(actionJson)));
        actionButtons.Children.Add(MakeButton("Load action", (_, _) => LoadAction()));
        actionButtons.Children.Add(MakeButton("Apply action", (_, _) => ApplyAction()));
        panel.Children.Add(actionButtons);

        var pause = MakeButton("Pause / resume connection", (_, _) =>
        {
            aquarium.ConnectionPaused = !aquarium.ConnectionPaused;
            status.Text = aquarium.ConnectionPaused
                ? "Connection paused. Local swimming continues."
                : "Connection resumed.";
        });
        pause.Margin = new Thickness(0, 13, 0, 0);
        panel.Children.Add(pause);

        var stop = MakeButton("Stop connection", (_, _) =>
        {
            aquarium.ConnectionPaused = true;
            pendingEvent = null;
            eventJson.Clear();
            actionJson.Clear();
            status.Text = "Connection stopped. Happy continues swimming locally.";
        });
        panel.Children.Add(stop);

        status = new TextBlock
        {
            Text = "Generate one observation to begin.",
            Foreground = Brushes.White,
            TextWrapping = TextWrapping.Wrap,
            Margin = new Thickness(0, 14, 0, 0)
        };
        panel.Children.Add(status);

        var hint = new TextBlock
        {
            Text = "Try an action with type \"speech\", \"mood\", \"swim\", \"quiet\", or \"continue\".",
            Foreground = new SolidColorBrush(Color.FromRgb(173, 198, 214)),
            TextWrapping = TextWrapping.Wrap,
            Margin = new Thickness(0, 12, 0, 0)
        };
        panel.Children.Add(hint);

        aquarium.ExpressionChanged += (_, text) => status.Text = text;

        PreviewKeyDown += (_, e) =>
        {
            if (e.Key == Key.G)
            {
                GenerateObservation();
                e.Handled = true;
            }
            else if (e.Key == Key.Space)
            {
                aquarium.ToggleAnimation();
                e.Handled = true;
            }
        };

        MouseDown += (_, e) =>
        {
            if (e.OriginalSource is not Control)
                aquarium.GreetLocally();
        };
    }

    private void GenerateObservation()
    {
        if (aquarium.ConnectionPaused)
        {
            status.Text = "Connection is paused. Resume it before generating an event.";
            return;
        }

        var message = BridgeContract.CreateGreetingEvent();
        pendingEvent = new PendingEvent(message.Id);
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

        if (pendingEvent is null)
        {
            status.Text = "No pending event. Generate an observation first.";
            return;
        }

        var result = BridgeContract.ValidateAction(actionJson.Text, pendingEvent.Id);
        if (!result.Accepted)
        {
            status.Text = result.Message;
            return;
        }

        pendingEvent = null;
        aquarium.Perform(result.Action!);
        status.Text = $"Accepted action {result.Action!.Id}. Happy's response is visible.";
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
            FileName = "happy-event.json"
        };
        if (dialog.ShowDialog() == true)
        {
            try
            {
                fileStore.Save(dialog.FileName, eventJson.Text);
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
                actionJson.Text = fileStore.Load(dialog.FileName);
                status.Text = "Action JSON loaded. Review it, then apply it.";
            }
            catch (Exception ex)
            {
                status.Text = $"Action load failed: {ex.Message}";
            }
        }
    }

    private void CopyText(string text)
    {
        if (string.IsNullOrWhiteSpace(text))
        {
            status.Text = "There is no event JSON to copy.";
            return;
        }

        Clipboard.SetText(text);
        status.Text = "Event copied. Charlie can manually deliver it to Happy.";
    }

    private void PasteText(TextBox target)
    {
        if (Clipboard.ContainsText())
        {
            target.Text = Clipboard.GetText();
            status.Text = "Action pasted. Review it before applying.";
        }
        else
        {
            status.Text = "Clipboard does not contain text.";
        }
    }

    private static TextBox MakeEditor()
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
            Foreground = Brushes.Black
        };
    }

    private static Button MakeButton(string text, RoutedEventHandler handler)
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

    private sealed record PendingEvent(string Id);
}

public sealed class AquariumView : FrameworkElement
{
    private readonly DispatcherTimer timer;
    private readonly List<Bubble> bubbles = new();
    private double time;
    private double expressionTime;
    private string? speech;
    private string mood = "curious";
    private bool animationEnabled = true;

    public bool ReducedMotion { get; set; }
    public bool ConnectionPaused { get; set; }
    public event EventHandler<string>? ExpressionChanged;

    public AquariumView()
    {
        Focusable = true;

        for (var i = 0; i < 18; i++)
        {
            bubbles.Add(new Bubble
            {
                X = 0.08 + ((i * 0.173) % 0.84),
                Y = 0.24 + ((i * 0.097) % 0.72),
                Radius = 2.5 + (i % 4) * 1.4,
                Speed = 0.012 + (i % 5) * 0.003,
                Phase = i * 0.8
            });
        }

        timer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(33) };
        timer.Tick += (_, _) =>
        {
            if (animationEnabled && !ReducedMotion)
                time += 0.035;

            if (expressionTime > 0)
                expressionTime -= 0.035;

            InvalidateVisual();
        };
        timer.Start();
    }

    public void GreetLocally()
    {
        expressionTime = 3.5;
        speech = "Hello, Charlie!";
        mood = "happy";
        ExpressionChanged?.Invoke(this, "Local greeting only; no bridge event was sent.");
        InvalidateVisual();
    }

    public void ShowObservation()
    {
        expressionTime = 3.5;
        speech = "Look! The treasure chest is glowing!";
        mood = "surprised";
        ExpressionChanged?.Invoke(this, "Happy noticed an unexpected glow near the treasure chest.");
        InvalidateVisual();
    }

    public void Perform(BridgeAction action)
    {
        expressionTime = 5.0;
        var data = action.Data;

        switch (action.Type)
        {
            case "swim":
                var landmark = data.GetProperty("landmark").GetString()!;
                speech = $"Swimming to the {landmark}!";
                mood = "excited";
                break;
            case "mood":
                mood = data.GetProperty("mood").GetString()!;
                speech = $"I feel {mood}.";
                break;
            case "speech":
                speech = data.GetProperty("text").GetString()!;
                mood = "happy";
                break;
            case "quiet":
                speech = null;
                mood = "peaceful";
                expressionTime = 2.0;
                break;
            case "continue":
                speech = null;
                mood = "curious";
                expressionTime = 2.0;
                break;
        }

        ExpressionChanged?.Invoke(this, $"Happy performed \"{action.Type}\".");
        InvalidateVisual();
    }

    public void ToggleAnimation()
    {
        animationEnabled = !animationEnabled;
        ExpressionChanged?.Invoke(this, animationEnabled
            ? "Local animation resumed."
            : "Local animation paused.");
        InvalidateVisual();
    }

    protected override void OnRender(DrawingContext dc)
    {
        base.OnRender(dc);

        var width = ActualWidth;
        var height = ActualHeight;
        if (width <= 0 || height <= 0)
            return;

        DrawWater(dc, width, height);
        DrawBubbles(dc, width, height);
        DrawPlants(dc, width, height);
        DrawLandmark(dc, width, height);
        DrawFish(dc, width, height);

        if (expressionTime > 0)
            DrawBubble(dc, width, height);
    }

    private static void DrawWater(DrawingContext dc, double width, double height)
    {
        var water = new LinearGradientBrush(
            Color.FromRgb(22, 145, 194),
            Color.FromRgb(5, 48, 106),
            new Point(0, 0),
            new Point(0, 1));
        dc.DrawRectangle(water, null, new Rect(0, 0, width, height));

        var floor = new LinearGradientBrush(
            Color.FromRgb(202, 165, 100),
            Color.FromRgb(124, 87, 67),
            new Point(0, 0),
            new Point(0, 1));
        dc.DrawRectangle(floor, null, new Rect(0, height * .88, width, height * .12));

        var colors = new[]
        {
            Color.FromRgb(244, 177, 81), Color.FromRgb(116, 198, 180),
            Color.FromRgb(235, 116, 91), Color.FromRgb(127, 151, 208)
        };

        for (var i = 0; i < 22; i++)
        {
            var x = 12 + (i * 79) % Math.Max(30, (int)width - 20);
            var y = height * .895 + (i % 3) * 10;
            dc.DrawEllipse(new SolidColorBrush(colors[i % colors.Length]),
                null, new Point(x, y), 8 + i % 5, 5 + i % 3);
        }
    }

    private void DrawBubbles(DrawingContext dc, double width, double height)
    {
        foreach (var bubble in bubbles)
        {
            var cycle = (bubble.Y - time * bubble.Speed * 10 + bubble.Phase * .01) % .80;
            if (cycle < 0)
                cycle += .80;

            var y = height * (.90 - cycle);
            var x = width * bubble.X + Math.Sin(time * 2 + bubble.Phase) * 5;
            var pen = new Pen(
                new SolidColorBrush(Color.FromArgb(150, 220, 250, 255)), 1.3);

            dc.DrawEllipse(null, pen, new Point(x, y), bubble.Radius, bubble.Radius);
        }
    }

    private void DrawPlants(DrawingContext dc, double width, double height)
    {
        var sway = ReducedMotion ? 0 : Math.Sin(time * 1.5) * 8;
        var stem = new Pen(new SolidColorBrush(Color.FromRgb(42, 145, 113)), 6);
        var leaf = new SolidColorBrush(Color.FromRgb(63, 187, 126));

        DrawPlant(dc, stem, leaf, width * .10, height, sway);
        DrawPlant(dc, stem, leaf, width * .18, height, -sway * .7);
        DrawPlant(dc, stem, leaf, width * .78, height, sway * .8);
        DrawPlant(dc, stem, leaf, width * .87, height, -sway);
    }

    private static void DrawPlant(
        DrawingContext dc, Pen stem, Brush leaf,
        double x, double height, double sway)
    {
        var basePoint = new Point(x, height * .91);
        var top = new Point(x + sway, height * .61);

        dc.DrawLine(stem, basePoint, top);
        dc.DrawEllipse(leaf, null, new Point(top.X - 10, top.Y + 22), 13, 7);
        dc.DrawEllipse(leaf, null, new Point(top.X + 10, top.Y + 45), 14, 7);
        dc.DrawEllipse(leaf, null, new Point(top.X - 9, top.Y + 66), 12, 6);
    }

    private static void DrawLandmark(DrawingContext dc, double width, double height)
    {
        var x = width * .76;
        var y = height * .73;
        var wood = new SolidColorBrush(Color.FromRgb(143, 82, 39));
        var gold = new SolidColorBrush(Color.FromRgb(255, 201, 75));

        dc.DrawRoundedRectangle(wood, new Pen(gold, 3),
            new Rect(x, y + 8, 82, 37), 7, 7);
        dc.DrawRoundedRectangle(new SolidColorBrush(Color.FromRgb(174, 103, 45)),
            new Pen(gold, 3), new Rect(x + 2, y - 4, 78, 21), 16, 16);
        dc.DrawRectangle(gold, null, new Rect(x + 36, y + 18, 10, 13));

        var text = new FormattedText(
            "TREASURE",
            System.Globalization.CultureInfo.InvariantCulture,
            FlowDirection.LeftToRight,
            new Typeface("Segoe UI"),
            11,
            Brushes.White,
            1.0);
        dc.DrawText(text, new Point(x - 7, y + 55));
    }

    private void DrawFish(DrawingContext dc, double width, double height)
    {
        var x = width * (.50 + Math.Sin(time * .34) * .24);
        var y = height * (.43 + Math.Sin(time * .75) * .055);
        if (expressionTime > 0)
        {
            x = width * .50;
            y = height * .42 + Math.Sin(time * 5) * 8;
        }

        var scale = Math.Max(.72, Math.Min(1.15, width / 850));
        var direction = Math.Cos(time * .34) >= 0 ? 1 : -1;

        dc.PushTransform(new TranslateTransform(x, y));
        dc.PushTransform(new ScaleTransform(direction * scale, scale));

        var tail = new StreamGeometry();
        using (var context = tail.Open())
        {
            context.BeginFigure(new Point(-68, 0), true, true);
            context.LineTo(new Point(-126, -60), true, false);
            context.LineTo(new Point(-113, 0), true, false);
            context.LineTo(new Point(-126, 60), true, false);
        }
        dc.DrawGeometry(new SolidColorBrush(Color.FromRgb(242, 145, 35)),
            new Pen(new SolidColorBrush(Color.FromRgb(203, 104, 25)), 2), tail);

        var body = new RadialGradientBrush(
            Color.FromRgb(255, 207, 74),
            Color.FromRgb(218, 108, 22));
        dc.DrawEllipse(body,
            new Pen(new SolidColorBrush(Color.FromRgb(185, 85, 20)), 2),
            new Point(0, 0), 80, 54);

        dc.DrawEllipse(new SolidColorBrush(Color.FromArgb(190, 255, 234, 150)),
            null, new Point(18, 25), 47, 24);

        var fin = new SolidColorBrush(Color.FromArgb(190, 255, 174, 77));
        dc.DrawEllipse(fin, null, new Point(-2, -52), 17, 35);
        dc.DrawEllipse(fin, null, new Point(-5, 52), 17, 35);

        dc.DrawEllipse(Brushes.White, null, new Point(42, -18), 20, 22);
        dc.DrawEllipse(new SolidColorBrush(Color.FromRgb(34, 49, 75)),
            null, new Point(46, -16), 10, 13);
        dc.DrawEllipse(Brushes.White, null, new Point(49, -21), 4, 5);

        dc.Pop();
        dc.Pop();
    }

    private void DrawBubble(DrawingContext dc, double width, double height)
    {
        var text = string.IsNullOrWhiteSpace(speech) ? $"Happy feels {mood}." : speech;
        var formatted = new FormattedText(
            text,
            System.Globalization.CultureInfo.InvariantCulture,
            FlowDirection.LeftToRight,
            new Typeface("Segoe UI"),
            14,
            Brushes.Black,
            1.0);

        var bubbleWidth = Math.Min(width * .7, formatted.Width + 30);
        var x = (width - bubbleWidth) / 2;
        var y = height * .16;

        dc.DrawRoundedRectangle(Brushes.White,
            new Pen(new SolidColorBrush(Color.FromRgb(80, 125, 155)), 2),
            new Rect(x, y, bubbleWidth, 42), 12, 12);
        dc.DrawText(formatted, new Point(x + 15, y + 12));
    }

    private sealed class Bubble
    {
        public double X { get; init; }
        public double Y { get; init; }
        public double Radius { get; init; }
        public double Speed { get; init; }
        public double Phase { get; init; }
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
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        WriteIndented = true,
        PropertyNamingPolicy = null
    };

    private static readonly HashSet<string> KnownTypes =
        new(StringComparer.OrdinalIgnoreCase)
        {
            "swim", "mood", "speech", "quiet", "continue"
        };

    private static readonly HashSet<string> KnownLandmarks =
        new(StringComparer.OrdinalIgnoreCase)
        {
            "castle", "treasure chest", "treasureChest", "plants", "name sign"
        };

    public static BridgeEvent CreateGreetingEvent()
    {
        using var data = JsonDocument.Parse("""
            {"observation":"The treasure chest is glowing unexpectedly.","landmark":"treasure chest"}
            """);

        return new BridgeEvent(
            "1.0",
            Guid.NewGuid().ToString("N"),
            "happy-aquarium",
            "happy",
            "observation",
            DateTimeOffset.UtcNow.ToString("O"),
            data.RootElement.Clone());
    }

    public static string Serialize<T>(T message)
    {
        return JsonSerializer.Serialize(message, JsonOptions);
    }

    public static ValidationResult ValidateAction(string json, string pendingEventId)
    {
        if (string.IsNullOrWhiteSpace(json))
            return new(false, "No action JSON was supplied.", null);

        BridgeAction? action;
        try
        {
            action = JsonSerializer.Deserialize<BridgeAction>(json, JsonOptions);
        }
        catch (JsonException)
        {
            return new(false, "Action rejected: malformed JSON.", null);
        }

        if (action is null)
            return new(false, "Action rejected: empty message.", null);

        if (action.Version != "1.0")
            return new(false, "Action rejected: unsupported version.", null);

        if (string.IsNullOrWhiteSpace(action.Id))
            return new(false, "Action rejected: missing id.", null);

        if (action.ReplyTo != pendingEventId)
            return new(false, "Action rejected: replyTo does not match the pending event.", null);

        if (action.Source != "happy" || action.Target != "happy-aquarium")
            return new(false, "Action rejected: source or target is not recognized.", null);

        if (!KnownTypes.Contains(action.Type))
            return new(false, "Action rejected: unsupported action type.", null);

        if (!DateTimeOffset.TryParse(action.Time, out var timestamp) ||
            timestamp > DateTimeOffset.UtcNow.AddMinutes(5) ||
            timestamp < DateTimeOffset.UtcNow.AddHours(-24))
            return new(false, "Action rejected: stale or invalid UTC timestamp.", null);

        if (!ValidateData(action))
            return new(false, "Action rejected: data is missing or not allowed for this action.", null);

        return new(true, "Action accepted.", action);
    }

    private static bool ValidateData(BridgeAction action)
    {
        try
        {
            switch (action.Type.ToLowerInvariant())
            {
                case "swim":
                    return action.Data.TryGetProperty("landmark", out var landmark) &&
                        landmark.ValueKind == JsonValueKind.String &&
                        KnownLandmarks.Contains(landmark.GetString()!);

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
    public void Save(string path, string json)
    {
        File.WriteAllText(path, json);
    }

    public string Load(string path)
    {
        return File.ReadAllText(path);
    }
}
