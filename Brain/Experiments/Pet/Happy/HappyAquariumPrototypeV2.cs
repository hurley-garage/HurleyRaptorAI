using System;
using System.Collections.Generic;
using System.Globalization;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;

namespace HappyAquariumPrototypeV2;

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
    private readonly TextBlock message;

    public MainWindow()
    {
        Title = "Happy's Aquarium";
        Width = 980;
        Height = 680;
        MinWidth = 650;
        MinHeight = 480;
        Background = new SolidColorBrush(Color.FromRgb(7, 24, 54));
        WindowStartupLocation = WindowStartupLocation.CenterScreen;

        var layout = new Grid();
        Content = layout;

        aquarium = new AquariumView();
        layout.Children.Add(aquarium);

        layout.Children.Add(new TextBlock
        {
            Text = "HAPPY'S AQUARIUM",
            Foreground = Brushes.White,
            FontSize = 22,
            FontWeight = FontWeights.Bold,
            Margin = new Thickness(24, 18, 0, 0),
            HorizontalAlignment = HorizontalAlignment.Left,
            VerticalAlignment = VerticalAlignment.Top
        });

        layout.Children.Add(new TextBlock
        {
            Text = "Charlie's curious little goldfish",
            Foreground = new SolidColorBrush(Color.FromRgb(205, 235, 255)),
            FontSize = 13,
            Margin = new Thickness(26, 48, 0, 0),
            HorizontalAlignment = HorizontalAlignment.Left,
            VerticalAlignment = VerticalAlignment.Top
        });

        message = new TextBlock
        {
            Text = "Click the water or press G to greet Happy!",
            Foreground = Brushes.White,
            FontSize = 16,
            TextAlignment = TextAlignment.Center,
            Padding = new Thickness(14, 8, 14, 8),
            Background = new SolidColorBrush(Color.FromArgb(155, 8, 42, 78)),
            HorizontalAlignment = HorizontalAlignment.Center,
            VerticalAlignment = VerticalAlignment.Bottom,
            Margin = new Thickness(0, 0, 0, 24)
        };
        layout.Children.Add(message);

        var calm = new CheckBox
        {
            Content = "Calm motion",
            Foreground = Brushes.White,
            FontSize = 13,
            ToolTip = "Reduce Happy's movement and water animation",
            HorizontalAlignment = HorizontalAlignment.Right,
            VerticalAlignment = VerticalAlignment.Top,
            Margin = new Thickness(0, 20, 22, 0)
        };
        calm.Checked += (_, _) => aquarium.ReducedMotion = true;
        calm.Unchecked += (_, _) => aquarium.ReducedMotion = false;
        layout.Children.Add(calm);

        aquarium.Greeted += (_, _) =>
        {
            message.Text = "Hello, Charlie! I made a wiggly loop just for you!";
        };

        PreviewKeyDown += (_, e) =>
        {
            if (e.Key == Key.G)
            {
                aquarium.Greet();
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
            if (e.OriginalSource is not CheckBox)
                aquarium.Greet();
        };
    }
}

public sealed class AquariumView : FrameworkElement
{
    private readonly DispatcherTimer timer;
    private readonly List<Bubble> bubbles = new();
    private double time;
    private double greetingTime;
    private bool animationEnabled = true;

    public bool ReducedMotion { get; set; }

    public event EventHandler? Greeted;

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

            if (greetingTime > 0)
                greetingTime -= 0.035;

            InvalidateVisual();
        };
        timer.Start();
    }

    public void Greet()
    {
        greetingTime = 3.5;
        Greeted?.Invoke(this, EventArgs.Empty);
        InvalidateVisual();
    }

    public void ToggleAnimation()
    {
        animationEnabled = !animationEnabled;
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
        DrawLightBeams(dc, width, height);
        DrawBubbles(dc, width, height);
        DrawPlants(dc, width, height);
        DrawCastle(dc, width, height);
        DrawTreasureChest(dc, width, height);
        DrawNameSign(dc, width, height);
        DrawFish(dc, width, height);

        if (greetingTime > 0)
            DrawHeart(dc, width, height);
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

    private static void DrawLightBeams(DrawingContext dc, double width, double height)
    {
        var beam = new SolidColorBrush(Color.FromArgb(22, 255, 255, 220));
        var beam2 = new SolidColorBrush(Color.FromArgb(17, 180, 240, 255));

        DrawPolygon(dc, beam,
            new Point(90, 0), new Point(220, 0),
            new Point(320, height * .66), new Point(250, height * .66));

        DrawPolygon(dc, beam2,
            new Point(width * .60, 0), new Point(width * .73, 0),
            new Point(width * .80, height * .58), new Point(width * .69, height * .58));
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
            dc.DrawEllipse(
                new SolidColorBrush(Color.FromArgb(125, 235, 255, 255)),
                null, new Point(x - bubble.Radius * .3, y - bubble.Radius * .3), 1.2, 1.2);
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

    private static void DrawCastle(DrawingContext dc, double width, double height)
    {
        var x = width * .07;
        var y = height * .70;
        var stone = new SolidColorBrush(Color.FromRgb(170, 111, 174));
        var darkStone = new SolidColorBrush(Color.FromRgb(117, 74, 139));

        dc.DrawRoundedRectangle(stone, null, new Rect(x, y, 118, height * .21), 10, 10);
        dc.DrawRectangle(darkStone, null, new Rect(x + 43, y + 42, 31, height * .17));
        dc.DrawRectangle(darkStone, null, new Rect(x - 5, y - 20, 28, 57));
        dc.DrawRectangle(darkStone, null, new Rect(x + 94, y - 20, 28, 57));

        DrawPolygon(dc, stone,
            new Point(x - 9, y - 20), new Point(x + 9, y - 47),
            new Point(x + 27, y - 20));
        DrawPolygon(dc, stone,
            new Point(x + 90, y - 20), new Point(x + 108, y - 47),
            new Point(x + 126, y - 20));

        dc.DrawEllipse(new SolidColorBrush(Color.FromRgb(255, 214, 79)),
            null, new Point(x + 15, y - 45), 4, 4);
    }

    private static void DrawTreasureChest(DrawingContext dc, double width, double height)
    {
        var x = width * .78;
        var y = height * .78;
        var gold = new SolidColorBrush(Color.FromRgb(255, 201, 75));
        var wood = new SolidColorBrush(Color.FromRgb(143, 82, 39));

        dc.DrawRoundedRectangle(wood, new Pen(gold, 3),
            new Rect(x, y + 8, 76, 35), 7, 7);
        dc.DrawRoundedRectangle(new SolidColorBrush(Color.FromRgb(174, 103, 45)),
            new Pen(gold, 3), new Rect(x + 2, y - 4, 72, 20), 16, 16);
        dc.DrawRectangle(gold, null, new Rect(x + 34, y + 17, 9, 13));
    }

    private static void DrawNameSign(DrawingContext dc, double width, double height)
    {
        var x = width * .46;
        var y = height * .86;
        var wood = new SolidColorBrush(Color.FromRgb(117, 76, 49));

        dc.DrawLine(new Pen(wood, 5),
            new Point(x, y + 32), new Point(x, y + 1));
        dc.DrawRoundedRectangle(new SolidColorBrush(Color.FromRgb(247, 219, 128)),
            new Pen(wood, 2), new Rect(x - 38, y - 25, 76, 29), 5, 5);

        var text = new FormattedText(
            "HAPPY",
            CultureInfo.InvariantCulture,
            FlowDirection.LeftToRight,
            new Typeface("Segoe UI"),
            11,
            new SolidColorBrush(Color.FromRgb(95, 49, 61)),
            1.0);
        dc.DrawText(text, new Point(x - 25, y - 19));
    }

    private void DrawFish(DrawingContext dc, double width, double height)
    {
        var calm = ReducedMotion ? 0 : Math.Sin(time * 2.2);
        var x = width * (.50 + Math.Sin(time * .34) * .24);
        var y = height * (.43 + Math.Sin(time * .75) * .055);
        var scale = Math.Max(.72, Math.Min(1.15, width / 850));
        var direction = Math.Cos(time * .34) >= 0 ? 1 : -1;

        if (greetingTime > 0)
        {
            x = width * .50;
            y = height * .42 + Math.Sin(time * 5) * 8;
        }

        dc.PushTransform(new TranslateTransform(x, y));
        dc.PushTransform(new ScaleTransform(direction * scale, scale));

        var tailWiggle = ReducedMotion
            ? 0
            : Math.Sin(time * 10) * 7
              + (greetingTime > 0 ? Math.Sin(time * 20) * 10 : 0);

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
        dc.DrawGeometry(new SolidColorBrush(Color.FromRgb(242, 145, 35)),
            new Pen(new SolidColorBrush(Color.FromRgb(203, 104, 25)), 2), tail);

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

        dc.DrawEllipse(new SolidColorBrush(Color.FromArgb(190, 255, 234, 150)),
            null, new Point(18, 25), 47, 24);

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

    private static void DrawHeart(DrawingContext dc, double width, double height)
    {
        var x = width * .50;
        var y = height * .23;
        var heart = new StreamGeometry();

        using (var context = heart.Open())
        {
            context.BeginFigure(new Point(x, y + 22), true, true);
            context.BezierTo(new Point(x - 48, y - 5),
                new Point(x - 33, y - 28), new Point(x - 12, y - 14), true, false);
            context.BezierTo(new Point(x, y - 4),
                new Point(x, y - 4), new Point(x, y + 4), true, false);
            context.BezierTo(new Point(x, y - 4),
                new Point(x, y - 4), new Point(x + 12, y - 14), true, false);
            context.BezierTo(new Point(x + 33, y - 28),
                new Point(x + 48, y - 5), new Point(x, y + 22), true, false);
        }

        dc.DrawGeometry(
            new SolidColorBrush(Color.FromArgb(70, 255, 220, 102)),
            new Pen(new SolidColorBrush(Color.FromArgb(220, 255, 220, 118)), 3),
            heart);
    }

    private static void DrawPolygon(DrawingContext dc, Brush brush, params Point[] points)
    {
        var geometry = new StreamGeometry();
        using (var context = geometry.Open())
        {
            context.BeginFigure(points[0], true, true);
            for (var i = 1; i < points.Length; i++)
                context.LineTo(points[i], true, false);
        }
        dc.DrawGeometry(brush, null, geometry);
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
