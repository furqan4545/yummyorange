using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Media;
using YummyOrange.Core;

namespace YummyOrange;

internal enum WheelFinish { System, Light, Dark, Metal }

// One visual and a stable OLE target, even when the pointer crosses label and petal boundaries.
internal sealed class WheelFace : FrameworkElement
{
    internal WheelLayout Layout { get; private set; } = new(0);
    internal IReadOnlyList<Command> Commands { get; private set; } = [];
    internal int Index { get; private set; } = -1;
    internal bool Probing { get; private set; }
    internal WheelFinish Finish { get; set; }
    internal TickStyle Tick { get; set; }
    internal bool Animate { get; set; } = true;
    internal double Zoom { get; set; } = 1;
    internal Point? Contact { get; set; }
    readonly Stopwatch clock = new();
    readonly Dictionary<(string, double, bool), FormattedText> texts = [];
    static readonly Typeface type = new(new FontFamily("Segoe UI Variable, Segoe UI"), FontStyles.Normal, FontWeights.SemiBold, FontStretches.Normal);
    static readonly Typeface symbols = new("Segoe Fluent Icons, Segoe MDL2 Assets");
    static readonly Brush surface = Solid(1, 0, 0, 0);
    Wheel mode;
    bool dark;

    static SolidColorBrush Solid(byte a, byte r, byte g, byte b)
    {
        var brush = new SolidColorBrush(Color.FromArgb(a, r, g, b));
        brush.Freeze();
        return brush;
    }

    static Brush Fade(string top, string middle, string bottom)
    {
        var g = new LinearGradientBrush { StartPoint = new Point(.42, 0), EndPoint = new Point(.58, 1) };
        g.GradientStops.Add(new((Color)ColorConverter.ConvertFromString(top), 0));
        g.GradientStops.Add(new((Color)ColorConverter.ConvertFromString(middle), .52));
        g.GradientStops.Add(new((Color)ColorConverter.ConvertFromString(bottom), 1));
        g.Freeze();
        return g;
    }

    static readonly Brush Glass = Fade("#FAFFFFFF", "#F5F6F5F8", "#FBE6E6EB");
    static readonly Brush ShadowGlass = Fade("#F85B5A62", "#F2424149", "#F834333A");
    static readonly Brush Metal = Fade("#FFFDFDFF", "#FFC8C9CD", "#FFF4F4F7");
    static readonly Brush Rose = Fade("#FFEE92B9", "#FFE2669C", "#FFD1548C");
    static readonly Brush Ink = Solid(255, 54, 51, 60);
    static readonly Brush Dim = Solid(230, 32, 31, 39);
    static readonly Brush Frost = Solid(234, 239, 239, 244);
    static readonly Brush Rim = Solid(195, 255, 255, 255);
    static readonly Brush Edge = Solid(65, 75, 66, 83);

    internal void Present(Wheel next, IReadOnlyList<Command> commands, bool probe = false)
    {
        Stop();
        mode = next;
        Commands = commands;
        Layout = new(commands.Count);
        Index = -1;
        Probing = probe;
        dark = !probe && (Finish == WheelFinish.Dark || (Finish == WheelFinish.System &&
            Microsoft.Win32.Registry.GetValue(@"HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme", 1) is 0));
        texts.Clear();
        if (!probe && Animate && SystemParameters.ClientAreaAnimation)
        {
            clock.Restart();
            CompositionTarget.Rendering += Frame;
        }
        InvalidateVisual();
    }

    internal void Stop()
    {
        CompositionTarget.Rendering -= Frame;
        clock.Reset();
    }

    void Frame(object? sender, EventArgs e)
    {
        if (WheelLayout.Spring(clock.Elapsed.TotalSeconds) >= 1) Stop();
        InvalidateVisual();
    }

    internal Point Relative(Point point) => new((point.X - ActualWidth / 2) / Zoom, (point.Y - ActualHeight / 2) / Zoom);
    internal int Aim(Point point) => Select(Layout.Index(Relative(point), Index));
    internal int Select(int next)
    {
        if (Index != next)
        {
            if (next >= 0) Feedback.Tick(Tick);
            Index = next;
            InvalidateVisual();
        }
        return next;
    }

    protected override void OnRender(DrawingContext dc)
    {
        base.OnRender(dc);
        // Alpha zero on a layered HWND lets the drag fall through to Explorer.
        if (Contact is Point hit) dc.DrawEllipse(surface, null, hit, 30, 30);
        dc.PushTransform(new TranslateTransform(ActualWidth / 2, ActualHeight / 2));
        dc.PushTransform(new ScaleTransform(Zoom, Zoom));
        dc.DrawEllipse(surface, null, default, Probing ? 150 : Layout.Radius, Probing ? 150 : Layout.Radius);
        if (!Probing)
        {
            double elapsed = clock.IsRunning ? clock.Elapsed.TotalSeconds : 1;
            double s = Math.Max(.001, WheelLayout.Spring(elapsed));
            dc.PushOpacity(Math.Min(1, elapsed / .04));
            DrawGlass(dc, s);
            dc.Pop();
        }
        dc.Pop();
        dc.Pop();
    }

    void DrawGlass(DrawingContext dc, double t)
    {
        double outer = 50.4 + (Layout.Radius - 50.4) * t;
        double inner = WheelLayout.Hole * t;
        Brush ink = dark ? Brushes.WhiteSmoke : Ink;
        Brush fill = dark ? ShadowGlass : Finish == WheelFinish.Metal ? Metal : Glass;
        var body = new CombinedGeometry(GeometryCombineMode.Exclude,
            new EllipseGeometry(default(Point), outer, outer), new EllipseGeometry(default(Point), inner, inner));
        var shadow = new RadialGradientBrush { Center = new(.5, .5), GradientOrigin = new(.5, .5), RadiusX = .5, RadiusY = .5 };
        double r = outer + 24;
        shadow.GradientStops.Add(new(Color.FromArgb(0,20,12,26), 0));
        shadow.GradientStops.Add(new(Color.FromArgb(0,20,12,26), inner / r * .8));
        shadow.GradientStops.Add(new(Color.FromArgb(78, 20, 12, 26), (outer - 6) / r));
        shadow.GradientStops.Add(new(Color.FromArgb(0,20,12,26), 1));
        dc.DrawEllipse(shadow, null, new Point(0, 6), r, r);
        dc.DrawGeometry(dark ? Dim : Frost, new Pen(dark ? Edge : Rim, 1.3), body);
        double labels = WheelLayout.Smooth((t - .45) / .45);
        var edge = new Pen(dark ? Brushes.Black : Edge, .95);
        var highlight = new Pen(dark ? Solid(65,255,255,255) : Rim, 1.4);
        for (int i = 0; i < Commands.Count; i++)
        {
            bool active = i == Index;
            var petal = Layout.Petals[i];
            var shape = t == 1 ? Layout.Paths[i] : petal.Path(t);
            dc.PushOpacity(WheelLayout.Smooth(t / .3));
            dc.PushTransform(new TranslateTransform(0, 1.25));
            dc.DrawGeometry(Edge, null, shape);
            dc.Pop();
            dc.PushTransform(new TranslateTransform(0, -.8));
            dc.DrawGeometry(null, highlight, shape);
            dc.Pop();
            dc.DrawGeometry(active ? Rose : fill, edge, shape);
            dc.Pop();
            if (labels <= 0) continue;
            dc.PushOpacity(labels);
            var point = petal.Anchor;
            point = new Point(point.X * t, point.Y * t);
            var cmd = Commands[i];
            Label(dc, point, cmd.PlainTitle.ToUpperInvariant(), active ? Brushes.White : ink,
                mode == Wheel.Convert ? null : Symbol(cmd.Id), false);
            dc.Pop();
        }
        string title = Index >= 0 ? Commands[Index].PlainTitle : Commands.Count == 0 ? "Nothing here" : mode.ToString();
        dc.PushOpacity(labels);
        dc.DrawRoundedRectangle(Edge, null, new Rect(-35, -16.5, 70, 36), 18, 18);
        dc.DrawRoundedRectangle(dark ? ShadowGlass : Glass, new Pen(dark ? Edge : Rim, 1.3), new Rect(-35, -18, 70, 36), 18, 18);
        Label(dc, default, title.ToUpperInvariant(), ink, null, true);
        dc.Pop();
    }

    FormattedText Text(string value, double size, Brush color, bool icon = false)
    {
        var key = (value, size, icon);
        if (!texts.TryGetValue(key, out var ft))
        {
            ft = new FormattedText(value, CultureInfo.InvariantCulture, FlowDirection.LeftToRight,
                icon ? symbols : type, size, color, VisualTreeHelper.GetDpi(this).PixelsPerDip);
            texts.Add(key, ft);
        }
        ft.SetForegroundBrush(color);
        return ft;
    }

    void Label(DrawingContext dc, Point p, string name, Brush color, string? icon, bool center)
    {
        double size = center ? 9.1 : icon == null ? 10.5 : 8.5;
        double width = center ? 58 : icon == null ? 60 : 54;
        string[] lines = [name];
        if (Text(name, size, color).Width > width && name.Contains(' '))
        {
            int split = Enumerable.Range(1, name.Length - 1).Where(i => name[i] == ' ')
                .MinBy(i => Math.Abs(i - name.Length / 2));
            lines = [name[..split], name[(split + 1)..]];
        }
        double widest = lines.Max(line => Text(line, size, color).Width);
        if (widest > width) size *= width / widest;
        double advance = size * 1.24;
        double y = p.Y - (advance * lines.Length + (icon == null ? 0 : 16)) / 2;
        if (icon != null)
        {
            var glyph = Text(icon, 13, color, true);
            dc.DrawText(glyph, new(p.X - glyph.Width / 2, y + (13 - glyph.Height) / 2));
            y += 16;
        }
        foreach (var line in lines)
        {
            var ft = Text(line, size, color);
            dc.DrawText(ft, new(p.X - ft.Width / 2, y + (advance - ft.Height) / 2));
            y += advance;
        }
    }

    static string Symbol(string id) => id switch
    {
        "copy" or "copy-image" => "\uE8C8", "copy-path" => "\uE71B", "reveal" => "\uE838",
        "terminal" => "\uE756", "share-files" or "share" => "\uE72D", "copy-to" or "move" => "\uE8DE",
        "zip" or "extract" => "\uE8B7", "float" => "\uE8A7", "save" => "\uE74E",
        "compress" => "\uE73F", "compress-to" => "\uE944", "resize" => "\uE740",
        "rotate" => "\uE7AD", "crop" => "\uE7A8", "trim" => "\uE78A", "adjust" => "\uE9E9",
        "mute" or "bleep" => "\uE74F", "snapshot" => "\uE722", "speed" => "\uEC4A",
        "strip" => "\uE894", "pages" or "organize" => "\uE8FD", "split" => "\uE8C6",
        "extract-text" or "copy-text" => "\uE8D2", "annotate" or "editpdf" => "\uE70F",
        "redact" => "\uE890", "password" => "\uE72E", "unlock" => "\uE785",
        "normalize" => "\uE767", "merge" => "\uE710", "qr" => "\uED14", "frame" => "\uE91B",
        "collage" => "\uE80A", "background" => "\uE790", "makepdf" => "\uEA90",
        "half" => "\uE71F", "audio" => "\uE8D6", "visualize" => "\uE9D9", _ => "\uE8A5"
    };
}
