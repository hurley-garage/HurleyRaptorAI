using System;

public static class ShippingCalculator
{
    public static decimal CalculateShipping(decimal subtotal, bool expedited)
    {
        if (subtotal < 0m)
        {
            throw new ArgumentOutOfRangeException(
                nameof(subtotal),
                subtotal,
                "Order subtotal cannot be negative.");
        }

        decimal shippingCost = subtotal < 50m ? 5m : 0m;

        if (expedited)
        {
            shippingCost += 10m;
        }

        return shippingCost;
    }
}
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

namespace HappyPrototype;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new HappyForm());
    }
}

public sealed class HappyForm : Form
{
    private readonly Timer animationTimer;
    private readonly Label statusLabel;
    private readonly Label moodLabel;
    private readonly HappyCanvas happyCanvas;
    private readonly Random random = new();

    private int animationFrame;
    private bool isGlowing;

    public HappyForm()
    {
        Text = "Happy — Body Prototype";
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(980, 680);
        MinimumSize = new Size(760, 560);
        BackColor = Color.FromArgb(247, 242, 232);
        Font = new Font("Segoe UI", 10F);
        DoubleBuffered = true;

        var header = new Panel
        {
            Dock = DockStyle.Top,
            Height = 84,
            BackColor = Color.FromArgb(38, 48, 66),
            Padding = new Padding(28, 17, 28, 10)
        };

        var title = new Label
        {
            AutoSize = true,
            Text = "HAPPY",
            ForeColor = Color.White,
            Font = new Font("Segoe UI Semibold", 24F, FontStyle.Bold),
            Location = new Point(28, 12)
        };

        var subtitle = new Label
        {
            AutoSize = true,
            Text = "A tiny body with a big personality",
            ForeColor = Color.FromArgb(190, 204, 220),
            Font = new Font("Segoe UI", 10F),
            Location = new Point(31, 50)
        };

        header.Controls.Add(title);
        header.Controls.Add(subtitle);

        var sidePanel = new Panel
        {
            Dock = DockStyle.Right,
            Width = 275,
            BackColor = Color.FromArgb(255, 252, 246),
            Padding = new Padding(20, 28, 20, 20)
        };

        var controlsTitle = new Label
        {
            AutoSize = true,
            Text = "BODY CONTROLS",
            ForeColor = Color.FromArgb(38, 48, 66),
            Font = new Font("Segoe UI Semibold", 11F, FontStyle.Bold),
            Location = new Point(20, 28)
        };

        moodLabel = new Label
        {
            AutoSize = false,
            Size = new Size(230, 43),
            Text = "Happy is feeling curious.",
            ForeColor = Color.FromArgb(81, 91, 105),
            Font = new Font("Segoe UI", 10F),
            Location = new Point(20, 65)
        };

        var waveButton = CreateActionButton("WAVE", 20, 132);
        waveButton.Click += (_, _) =>
        {
            animationFrame = 0;
            moodLabel.Text = "Happy is waving hello!";
            statusLabel.Text = "Wave gesture activated";
            happyCanvas.Gesture = HappyGesture.Wave;
            happyCanvas.Invalidate();
        };

        var glowButton = CreateActionButton("GLOW", 20, 190);
        glowButton.Click += (_, _) =>
        {
            isGlowing = !isGlowing;
            moodLabel.Text = isGlowing
                ? "Happy has switched on the warm glow."
                : "Happy dimmed the glow.";
            statusLabel.Text = isGlowing ? "Glow mode enabled" : "Glow mode disabled";
            happyCanvas.GlowEnabled = isGlowing;
            happyCanvas.Invalidate();
        };

        var surpriseButton = CreateActionButton("SURPRISE ME", 20, 248);
        surpriseButton.Click += (_, _) =>
        {
            var messages = new[]
            {
                "Happy discovered a new idea!",
                "Happy is doing a tiny dance.",
                "Happy says: excellent choice!",
                "Happy is scanning for good vibes."
            };

            moodLabel.Text = messages[random.Next(messages.Length)];
            statusLabel.Text = "Personality routine completed";
            happyCanvas.Gesture = HappyGesture.Surprise;
            animationFrame = 0;
            happyCanvas.Invalidate();
        };

        var resetButton = CreateActionButton("RESET POSE", 20, 306);
        resetButton.BackColor = Color.FromArgb(231, 235, 239);
        resetButton.ForeColor = Color.FromArgb(38, 48, 66);
        resetButton.Click += (_, _) =>
        {
            moodLabel.Text = "Happy is feeling curious.";
            statusLabel.Text = "Happy returned to the default pose";
            happyCanvas.Gesture = HappyGesture.Idle;
            isGlowing = false;
            happyCanvas.GlowEnabled = false;
            animationFrame = 0;
            happyCanvas.Invalidate();
        };

        var note = new Label
        {
            AutoSize = false,
            Size = new Size(230, 110),
            Text = "Prototype note\r\n\r\nThis standalone experience is intentionally separate from the Raptor Dashboard. It is a small playground for Happy's form, motion, and personality.",
            ForeColor = Color.FromArgb(108, 112, 118),
            Font = new Font("Segoe UI", 9F),
            Location = new Point(20, 390)
        };

        sidePanel.Controls.Add(controlsTitle);
        sidePanel.Controls.Add(moodLabel);
        sidePanel.Controls.Add(waveButton);
        sidePanel.Controls.Add(glowButton);
        sidePanel.Controls.Add(surpriseButton);
        sidePanel.Controls.Add(resetButton);
        sidePanel.Controls.Add(note);

        var footer = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 43,
            BackColor = Color.FromArgb(38, 48, 66),
            Padding = new Padding(20, 11, 20, 8)
        };

        statusLabel = new Label
        {
            AutoSize = true,
            Text = "Ready — Happy is waiting for a little interaction.",
            ForeColor = Color.FromArgb(210, 220, 231),
            Font = new Font("Segoe UI", 9F),
            Location = new Point(20, 12)
        };

        footer.Controls.Add(statusLabel);

        happyCanvas = new HappyCanvas
        {
            Dock = DockStyle.Fill,
            BackColor = Color.FromArgb(247, 242, 232),
            Gesture = HappyGesture.Idle
        };

        Controls.Add(happyCanvas);
        Controls.Add(sidePanel);
        Controls.Add(footer);
        Controls.Add(header);

        animationTimer = new Timer { Interval = 70 };
        animationTimer.Tick += (_, _) =>
        {
            animationFrame++;
            if (happyCanvas.Gesture != HappyGesture.Idle && animationFrame > 34)
            {
                happyCanvas.Gesture = HappyGesture.Idle;
                animationFrame = 0;
            }

            happyCanvas.AnimationFrame = animationFrame;
            happyCanvas.Invalidate();
        };
        animationTimer.Start();
    }

    private static Button CreateActionButton(string text, int x, int y)
    {
        return new Button
        {
            Text = text,
            Location = new Point(x, y),
            Size = new Size(230, 42),
            FlatStyle = FlatStyle.Flat,
            FlatAppearance = { BorderSize = 0 },
            BackColor = Color.FromArgb(255, 183, 77),
            ForeColor = Color.FromArgb(38, 48, 66),
            Font = new Font("Segoe UI Semibold", 9F, FontStyle.Bold),
            Cursor = Cursors.Hand
        };
    }
}

internal enum HappyGesture
{
    Idle,
    Wave,
    Surprise
}

internal sealed class HappyCanvas : Panel
{
    public HappyGesture Gesture { get; set; }
    public int AnimationFrame { get; set; }
    public bool GlowEnabled { get; set; }

    public HappyCanvas()
    {
        DoubleBuffered = true;
        ResizeRedraw = true;
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        base.OnPaint(e);

        var graphics = e.Graphics;
        graphics.SmoothingMode = SmoothingMode.AntiAlias;
        graphics.Clear(BackColor);

        var centerX = ClientSize.Width / 2;
        var centerY = Math.Max(240, ClientSize.Height / 2 + 15);
        var bounce = Gesture == HappyGesture.Surprise
            ? (float)Math.Sin(AnimationFrame * 0.55) * 13
            : 0;
        var bodyY = centerY - 100 + bounce;

        using var floorBrush = new SolidBrush(Color.FromArgb(231, 220, 204));
        graphics.FillEllipse(floorBrush, centerX - 155, centerY + 164, 310, 28);

        if (GlowEnabled)
        {
            using var glowBrush = new SolidBrush(Color.FromArgb(55, 255, 193, 77));
            graphics.FillEllipse(glowBrush, centerX - 175, bodyY - 175, 350, 350);
        }

        DrawAntenna(graphics, centerX, bodyY);
        DrawArms(graphics, centerX, bodyY);
        DrawBody(graphics, centerX, bodyY);
        DrawFace(graphics, centerX, bodyY);
        DrawFeet(graphics, centerX, bodyY);
    }

    private void DrawAntenna(Graphics graphics, int centerX, float bodyY)
    {
        using var linePen = new Pen(Color.FromArgb(70, 79, 92), 7)
        {
            StartCap = LineCap.Round,
            EndCap = LineCap.Round
        };

        graphics.DrawLine(linePen, centerX, bodyY - 132, centerX, bodyY - 165);

        var pulse = GlowEnabled || Gesture == HappyGesture.Surprise
            ? (float)Math.Abs(Math.Sin(AnimationFrame * 0.3)) * 5
            : 0;

        using var antennaBrush = new SolidBrush(GlowEnabled
            ? Color.FromArgb(255, 190, 74)
            : Color.FromArgb(111, 215, 184));

        graphics.FillEllipse(antennaBrush, centerX - 12 - pulse / 2, bodyY - 180 - pulse / 2, 24 + pulse, 24 + pulse);
    }

    private void DrawBody(Graphics graphics, int centerX, float bodyY)
    {
        var body = new RectangleF(centerX - 117, bodyY - 126, 234, 238);

        using var shadowBrush = new SolidBrush(Color.FromArgb(35, 38, 47));
        graphics.FillRoundedRectangle(shadowBrush, body.X + 5, body.Y + 8, body.Width, body.Height, 42);

        using var bodyBrush = new SolidBrush(Color.FromArgb(91, 104, 121));
        graphics.FillRoundedRectangle(bodyBrush, body.X, body.Y, body.Width, body.Height, 42);

        using var panelBrush = new SolidBrush(Color.FromArgb(57, 69, 86));
        graphics.FillRoundedRectangle(panelBrush, centerX - 78, bodyY - 63, 156, 121, 27);

        using var chestBrush = new SolidBrush(GlowEnabled
            ? Color.FromArgb(255, 188, 76)
            : Color.FromArgb(111, 215, 184));

        graphics.FillEllipse(chestBrush, centerX - 22, bodyY - 30, 44, 44);

        using var chestHighlight = new SolidBrush(Color.FromArgb(120, 255, 255, 255));
        graphics.FillEllipse(chestHighlight, centerX - 10, bodyY - 19, 12, 12);

        using var detailPen = new Pen(Color.FromArgb(135, 150, 163), 4);
        graphics.DrawLine(detailPen, centerX - 55, bodyY + 42, centerX + 55, bodyY + 42);
        graphics.DrawLine(detailPen, centerX - 40, bodyY + 61, centerX + 40, bodyY + 61);
    }

    private void DrawFace(Graphics graphics, int centerX, float bodyY)
    {
        var head = new RectangleF(centerX - 105, bodyY - 276, 210, 148);

        using var headBrush = new SolidBrush(Color.FromArgb(228, 234, 236));
        graphics.FillRoundedRectangle(headBrush, head.X, head.Y, head.Width, head.Height, 42);

        using var outlinePen = new Pen(Color.FromArgb(70, 79, 92), 5);
        graphics.DrawRoundedRectangle(outlinePen, head.X, head.Y, head.Width, head.Height, 42);

        var eyeY = bodyY - 224;
        var eyeOffset = Gesture == HappyGesture.Surprise ? 3 : 0;

        using var eyeBrush = new SolidBrush(Color.FromArgb(38, 48, 66));
        graphics.FillEllipse(eyeBrush, centerX - 60 - eyeOffset, eyeY - 17 - eyeOffset, 34 + eyeOffset * 2, 34 + eyeOffset * 2);
        graphics.FillEllipse(eyeBrush, centerX + 26 - eyeOffset, eyeY - 17 - eyeOffset, 34 + eyeOffset * 2, 34 + eyeOffset * 2);

        using var eyeShine = new SolidBrush(Color.White);
        graphics.FillEllipse(eyeShine, centerX - 50, eyeY - 8, 9, 9);
        graphics.FillEllipse(eyeShine, centerX + 36, eyeY - 8, 9, 9);

        using var smilePen = new Pen(Color.FromArgb(38, 48, 66), 5)
        {
            StartCap = LineCap.Round,
            EndCap = LineCap.Round
        };

        var smile = Gesture == HappyGesture.Surprise
            ? new RectangleF(centerX - 30, bodyY - 193, 60, 34)
            : new RectangleF(centerX - 32, bodyY - 202, 64, 38);

        graphics.DrawArc(smilePen, smile, 15, 150);
    }

    private void DrawArms(Graphics graphics, int centerX, float bodyY)
    {
        using var armPen = new Pen(Color.FromArgb(70, 79, 92), 18)
        {
            StartCap = LineCap.Round,
            EndCap = LineCap.Round
        };

        var waveAmount = Gesture == HappyGesture.Wave
            ? (float)Math.Sin(AnimationFrame * 0.7) * 25
            : 0;

        graphics.DrawLine(armPen, centerX - 111, bodyY - 54, centerX - 158, bodyY + 10);

        var rightHandX = centerX + 158;
        var rightHandY = bodyY + 10 - waveAmount;
        graphics.DrawLine(armPen, centerX + 111, bodyY - 54, rightHandX, rightHandY);

        using var handBrush = new SolidBrush(Color.FromArgb(111, 215, 184));
        graphics.FillEllipse(handBrush, centerX - 171, bodyY - 2, 27, 27);
        graphics.FillEllipse(handBrush, rightHandX - 13, rightHandY - 13, 27, 27);
    }

    private void DrawFeet(Graphics graphics, int centerX, float bodyY)
    {
        using var footBrush = new SolidBrush(Color.FromArgb(70, 79, 92));
        graphics.FillRoundedRectangle(footBrush, centerX - 91, bodyY + 100, 70, 31, 14);
        graphics.FillRoundedRectangle(footBrush, centerX + 21, bodyY + 100, 70, 31, 14);
    }
}

internal static class GraphicsExtensions
{
    public static void FillRoundedRectangle(this Graphics graphics, Brush brush, float x, float y, float width, float height, float radius)
    {
        using var path = CreateRoundedRectanglePath(x, y, width, height, radius);
        graphics.FillPath(brush, path);
    }

    public static void DrawRoundedRectangle(this Graphics graphics, Pen pen, float x, float y, float width, float height, float radius)
    {
        using var path = CreateRoundedRectanglePath(x, y, width, height, radius);
        graphics.DrawPath(pen, path);
    }

    private static GraphicsPath CreateRoundedRectanglePath(float x, float y, float width, float height, float radius)
    {
        var diameter = radius * 2;
        var path = new GraphicsPath();

        path.AddArc(x, y, diameter, diameter, 180, 90);
        path.AddArc(x + width - diameter, y, diameter, diameter, 270, 90);
        path.AddArc(x + width - diameter, y + height - diameter, diameter, diameter, 0, 90);
        path.AddArc(x, y + height - diameter, diameter, diameter, 90, 90);
        path.CloseFigure();

        return path;
    }
}

/*
Build and run instructions:

1. Create a clean Windows desktop project:
   dotnet new winforms -f net10.0-windows -n HappyPrototype
   cd HappyPrototype

2. Replace the generated Program.cs contents with this file, or copy this file
   over Program.cs. The filename ShippingCalculator.cs is retained for the
   CodeBuilder handoff requirement.

3. Build:
   dotnet build

4. Run:
   dotnet run

This prototype is standalone and has no dependency on the Raptor Dashboard.
*/
