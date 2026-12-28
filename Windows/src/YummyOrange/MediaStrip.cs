using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using YummyOrange.Core;

namespace YummyOrange;

// The text fields stay editable and are also the source of truth for keyboard users.
internal sealed class MediaStrip : FrameworkElement
{
    readonly string mode;
    readonly TextBox main;
    readonly TextBox? end;
    readonly TextBox? parts;
    readonly CancellationTokenSource stop = new();
    readonly Brush ink = Theme.SubText;
    readonly Brush shade = new SolidColorBrush(Color.FromArgb(150, 16, 14, 24));
    double duration;
    BitmapSource? strip;
    double? origin;
    string old = "";

    internal MediaStrip(string mode, string path, IReadOnlyDictionary<string, Control> fields)
    {
        this.mode = mode;
        main = (TextBox)fields[mode switch { "trim" => "start", "bleep" => "ranges", _ => "at" }];
        end = fields.GetValueOrDefault("end") as TextBox;
        parts = fields.GetValueOrDefault("parts") as TextBox;
        Width = 540;
        Height = 96;
        Margin = new Thickness(0, 0, 0, 14);
        foreach (var box in new[] { main, end, parts })
            if (box != null) box.TextChanged += (_, _) => InvalidateVisual();

        Unloaded += (_, _) => stop.Cancel();
        Loaded += async (_, _) =>
        {
            try
            {
                var preview = await Task.Run(() => Preview(path, mode == "bleep", stop.Token), stop.Token);
                if (stop.IsCancellationRequested) return;
                (duration, strip) = preview;
                Cursor = Cursors.Cross;
                InvalidateVisual();
            }
            catch (OperationCanceledException) { }
            catch { Visibility = Visibility.Collapsed; } // A failed preview never blocks precise time entry.
        };
        MouseLeftButtonDown += (_, e) =>
        {
            if (duration <= 0) return;
            double at = Position(e);
            old = main.Text;
            if (mode == "split")
            {
                main.Text = ToggleCut(old, at, duration);
                return;
            }
            origin = end == null ? at :
                Math.Abs(at - Start) < Math.Abs(at - End) ? End : Start;
            CaptureMouse();
            Update(at);
        };
        MouseMove += (_, e) => { if (IsMouseCaptured) Update(Position(e)); };
        MouseLeftButtonUp += (_, e) =>
        {
            if (!IsMouseCaptured) return;
            Update(Position(e));
            ReleaseMouseCapture();
        };
        LostMouseCapture += (_, _) => origin = null;
    }

    double Start => Math.Clamp(TimeText.Parse(main.Text) ?? 0, 0, duration);
    double End => Math.Clamp(TimeText.Parse(end?.Text) ?? duration, 0, duration);
    double Position(MouseEventArgs e) => Math.Clamp((e.GetPosition(this).X - 6) / (Width - 12), 0, 1) * duration;

    internal static string ToggleCut(string marks, double at, double length)
    {
        var times = marks.Split(',', StringSplitOptions.RemoveEmptyEntries)
            .Select(TimeText.Parse).Where(x => x > 0 && x < length).Select(x => x!.Value).ToList();
        var near = times.FindIndex(x => Math.Abs(x - at) <= length / 100);
        if (near >= 0) times.RemoveAt(near);
        else if (at >= .001 && at <= length - .001) times.Add(at);
        return string.Join(", ", times.Order().Select(TimeText.Ff));
    }

    void Update(double at)
    {
        if (origin is not double a) return;
        double l = Math.Min(a, at), r = Math.Max(a, at);
        if (mode == "snapshot") main.Text = TimeText.Ff(Math.Min(at, Math.Max(0, duration - .04)));
        else if (mode == "bleep")
            main.Text = r-l < .001 ? old : (string.IsNullOrWhiteSpace(old) ? "" : old + ", ") + $"{TimeText.Ff(l)}-{TimeText.Ff(r)}";
        else if (end != null && r-l >= .001)
        {
            main.Text = TimeText.Ff(l);
            end.Text = r >= duration ? "" : TimeText.Ff(r);
        }
    }

    internal static async Task<(double Duration, BitmapSource Image)> Preview(string path, bool sound, CancellationToken ct)
    {
        var info = await Ffmpeg.ProbeAsync(path, ct);
        if (info.Duration <= 0 || !double.IsFinite(info.Duration)) throw new InvalidDataException();
        string dir = OutputPaths.TempDir();
        try
        {
            var output = Path.Combine(dir, "timeline.png");
            List<string> args = ["-i", path];
            if (sound || Kinds.Of(path) == MediaKind.Audio)
            {
                args.AddRange(["-filter_complex", "[0:a]aformat=channel_layouts=mono,aresample=8000,showwavespic=s=1056x128:colors=0xf49bc0:scale=sqrt[wave]", "-map", "[wave]"]);
            }
            else
            {
                // Seek to evenly spaced frames on large movies instead of decoding every frame.
                args.Clear();
                for (int i = 0; i < 8; ++i)
                    args.AddRange(["-ss", TimeText.Ff(i * info.Duration / 8), "-threads", "1", "-i", path]);
                var filters = Enumerable.Range(0, 8).Select(i =>
                    $"[{i}:v:0]trim=end_frame=1,setpts=PTS-STARTPTS,scale=132:128:force_original_aspect_ratio=increase,crop=132:128,setsar=1[v{i}];");
                args.AddRange(["-filter_complex", string.Concat(filters) + "[v0][v1][v2][v3][v4][v5][v6][v7]hstack=inputs=8[strip]", "-map", "[strip]"]);
            }
            args.AddRange(["-frames:v", "1", "-update", "1"]);
            await Ffmpeg.RunAsync(args, output, 0, null, ct);
            using var file = File.OpenRead(output);
            var image = BitmapFrame.Create(file, BitmapCreateOptions.IgnoreColorProfile, BitmapCacheOption.OnLoad);
            image.Freeze();
            return (info.Duration, image);
        }
        finally { OutputPaths.TryDeleteDir(dir); }
    }

    protected override void OnRender(DrawingContext dc)
    {
        Rect bounds = new(6, 2, Width - 12, 64);
        dc.DrawRectangle(Brushes.Transparent, null, new Rect(RenderSize));
        dc.PushClip(new RectangleGeometry(bounds, 7, 7));
        dc.DrawRectangle(new SolidColorBrush(Color.FromRgb(47, 42, 54)), null, bounds);
        if (strip == null || duration <= 0) { dc.Pop(); return; }
        dc.DrawImage(strip, bounds);
        double X(double t) => bounds.Left + Math.Clamp(t/duration, 0, 1) * bounds.Width;
        void Block(double l, double r, Brush brush) =>
            dc.DrawRectangle(brush, null, new Rect(new Point(X(l),2), new Point(X(r),66)));
        void Mark(double value)
        {
            dc.DrawLine(new Pen(Theme.Pink, 5), new Point(X(value),2), new Point(X(value),66));
            dc.DrawLine(new Pen(Brushes.White, 1.5), new Point(X(value),25), new Point(X(value),43));
        }
        string label = "";
        switch (mode)
        {
            case "trim":
                Block(0, Start, shade);
                Block(End, duration, shade);
                dc.DrawRectangle(null, new Pen(Theme.Pink, 4), new Rect(new Point(X(Start),2), new Point(X(End),66)));
                Mark(Start); Mark(End);
                label = TimeText.Format(Math.Max(0, End - Start));
                break;
            case "snapshot":
                double at = TimeText.Parse(main.Text) ?? duration/2;
                Mark(at); label = TimeText.Format(at);
                break;
            case "split":
                if (string.IsNullOrWhiteSpace(main.Text) && int.TryParse(parts?.Text, out int n) && n is >= 2 and <= 200)
                    for (int i=1;i<n;i++) Mark(duration*i/n);
                else foreach (string t in main.Text.Split(',')) if (TimeText.Parse(t) is double cut) Mark(cut);
                break;
            case "bleep":
                foreach (string range in main.Text.Split(','))
                    if (range.Split('-') is [var a, var b] && TimeText.Parse(a) is double from && TimeText.Parse(b) is double to)
                    {
                        Block(from, to, new SolidColorBrush(Color.FromArgb(137,226,102,156)));
                        Mark(from); Mark(to);
                    }
                break;
        }
        dc.Pop();
        void Caption(string value, double x, double align)
        {
            var text = new FormattedText(value, CultureInfo.CurrentCulture, FlowDirection.LeftToRight,
                new Typeface("Segoe UI"), 12, ink, VisualTreeHelper.GetDpi(this).PixelsPerDip);
            dc.DrawText(text, new Point(x - text.Width * align, 73));
        }
        Caption("0:00", bounds.Left, 0);
        Caption(TimeText.Format(duration), bounds.Right, 1);
        if (label.Length > 0) Caption(label, Width / 2, .5);
    }
}
