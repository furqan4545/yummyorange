using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Threading.Tasks;
using YummyOrange.Core;

namespace YummyOrange;

internal sealed class WheelWindow : Window
{
    readonly WheelFace face = new();
    readonly Settings settings;
    readonly ExplorerDropTarget target;
    IReadOnlyList<string> items = [];
    bool clickMode, accepted;
    Native.POINT anchor;
    int revision;
    public Wheel Mode { get; private set; }
    public bool IsOpen { get; private set; }
    public bool InClickMode => IsOpen && clickMode;
    public event Action<Command, IReadOnlyList<string>>? Chosen;
    IntPtr Handle => new WindowInteropHelper(this).Handle;

    public bool Contains(Native.POINT at) => IsOpen &&
        ((Vector)face.Relative(face.PointFromScreen(new(at.X, at.Y)))).Length <= face.Layout.Radius;

    public WheelWindow(Settings preferences)
    {
        settings = preferences;
        WindowStyle = WindowStyle.None;
        AllowsTransparency = true;
        Background = Brushes.Transparent;
        ResizeMode = ResizeMode.NoResize;
        ShowInTaskbar = ShowActivated = false;
        Topmost = true;
        Width = Height = 514;
        Title = "YummyOrange";
        Content = face;
        target = new ExplorerDropTarget(Receive, screen => Aim(face.PointFromScreen(screen)), Choose, ()=>face.Select(-1));
        SourceInitialized += (_, _) =>
        {
            Native.MakeToolWindow(Handle,true);
            if (!target.Attach(Handle))
            {
                // A host may already manage OLE for this HWND. Keep WPF's routed events as a fallback.
                AllowDrop = face.AllowDrop = true;
            }
        };
        Closed += (_,_)=> target.Dispose();
        DpiChanged += (_, _) => Dispatcher.BeginInvoke(() => { if (IsOpen) Place(); });
        PreviewDragEnter += Enter;
        PreviewDragOver += (_, e) => Over(e);
        PreviewDragLeave += (_, _) => face.Select(-1);
        PreviewDrop += DropOnWheel;
        MouseMove += (_, e) => { if (clickMode) face.Aim(e.GetPosition(face)); };
        MouseLeftButtonUp += (_, e) =>
        {
            if (!clickMode) return;
            var p = e.GetPosition(face);
            if (((Vector)face.Relative(p)).Length < WheelLayout.Hole) NextMode();
            else Choose(face.Aim(p));
        };
        KeyDown += OnKeyDown;
        Deactivated += (_, _) => { if (InClickMode) Dismiss(); };
        // Layered windows acquire a hit surface only after their first composition pass.
        // Prepare the small OLE probe off-screen so the first gesture doesn't race that pass.
        WindowStartupLocation = WindowStartupLocation.Manual;
        Left = SystemParameters.VirtualScreenLeft - 1200;
        Top = SystemParameters.VirtualScreenTop - 1200;
        face.Present(Wheel.Convert, [], probe: true);
        Show();
        Park();
    }

    void Park()
    {
        Native.MakeToolWindow(Handle, true);
        Native.SetWindowPos(Handle, IntPtr.Zero, Native.GetSystemMetrics(76) - 3200,
            Native.GetSystemMetrics(77) - 3200, 0, 0, Native.SWP_NOSIZE | Native.SWP_NOZORDER | Native.SWP_NOACTIVATE);
    }

    internal static Native.POINT ProbeCenter(Native.POINT requested, Native.POINT current, double scale)
    {
        // A busy dispatcher can receive the hook after the pointer has already left the OLE probe.
        // Keep normal gestures fixed at the key press. Only recenter before the first DragEnter.
        double x = current.X - (double)requested.X, y = current.Y - (double)requested.Y;
        return x*x + y*y > Math.Pow(120 * scale, 2) ? current : requested;
    }

    public void OpenForDrag(Wheel mode, Native.POINT at)
    {
        if (IsOpen) Dismiss();
        clickMode = false;
        anchor = ProbeCenter(at, Native.Cursor(), VisualTreeHelper.GetDpi(face).DpiScaleX);
        Mode = mode;
        items = [];
        face.Present(mode, [], probe: true);
        Reveal();
    }

    public void OpenForClick(IReadOnlyList<string> chosen, Native.POINT at, Wheel mode = Wheel.Convert)
    {
        if (IsOpen) Dismiss();
        clickMode = true;
        items = chosen.ToArray();
        Mode = mode;
        anchor = at;
        face.Present(mode, [], probe: true);
        Reveal();
        Populate();
    }

    void Reveal()
    {
        IsOpen = true;
        Native.MakeToolWindow(Handle, !clickMode);
        Place();
        if (clickMode)
        {
            Activate();
            Native.SetForegroundWindow(Handle);
            Focus();
        }
    }

    void Place()
    {
        var work = Native.WorkAreaAt(anchor);
        double dpi = VisualTreeHelper.GetDpi(face).DpiScaleX;
        // Leave the transparent margin offscreen. Only constrain the visible disc.
        double diameter = face.Layout.Radius * 2;
        face.Zoom = Math.Min(1, Math.Min(work.Right - work.Left, work.Bottom - work.Top) / (diameter * dpi));
        int radius = face.Probing ? 0 : (int)Math.Ceiling(face.Layout.Radius * face.Zoom * dpi);
        int x = Math.Clamp(anchor.X, work.Left + radius, Math.Max(work.Left + radius, work.Right - radius));
        int y = Math.Clamp(anchor.Y, work.Top + radius, Math.Max(work.Top + radius, work.Bottom - radius));
        int half = (int)Math.Round(Width * dpi * .5);
        face.Contact = clickMode ? null : new Point(Width / 2 + (anchor.X - x) / dpi, Height / 2 + (anchor.Y - y) / dpi);
        Native.SetWindowPos(Handle, new IntPtr(-1), x - half, y - half, 0, 0, Native.SWP_NOSIZE | Native.SWP_NOACTIVATE);
        face.InvalidateVisual();
    }

    async void Populate()
    {
        var ticket = ++revision;
        var selection = items;
        var mode = Mode;
        accepted = false;
        if (selection.Count == 0) return;
        // Directory attributes may be remote. Never block the OLE source on a filesystem lookup.
        var commands = await Task.Run(() => Registry.For(mode, selection, macLayout: true));
        if (ticket != revision || !IsOpen) return;
        face.Finish = settings.Finish;
        face.Animate = settings.Animations;
        face.Tick = settings.Tick;
        face.Present(mode, commands);
        Place();
        accepted = true;
    }

    public void SwitchMode(Wheel mode)
    {
        if (Mode == mode || !IsOpen) return;
        Mode = mode;
        face.Select(-1);
        Populate();
    }

    public void Dismiss()
    {
        if (!IsOpen) return;
        IsOpen = false;
        target.Reset();
        if (clickMode) Hide();
        accepted = false;
        revision++;
        face.Stop();
        face.Select(-1);
        items = [];
        Park();
        if (!IsVisible) Show();
        clickMode = false;
        face.Contact = null;
        face.Present(Wheel.Convert, [], probe:true);
    }

    bool Receive(IReadOnlyList<string> found)
    {
        if (!IsOpen || clickMode || found.Count == 0) return false;
        if (!DropData.Same(found,items))
        {
            items = found;
            Populate();
        }
        return true;
    }

    int Aim(Point p)
    {
        if (clickMode || !accepted || !IsOpen) return -1;
        if (face.Contact is Point contact && (p - contact).Length < 6) return face.Select(-1);
        return face.Aim(p);
    }

    void Enter(object sender, DragEventArgs e)
    {
        e.Handled = true;
        e.Effects = DragDropEffects.None;
        if (clickMode || !IsOpen) return;
        var found = DropData.Items(e.Data);
        if (DropData.Effect(e.AllowedEffects, found) == DragDropEffects.None)
        {
            Dismiss();
            return;
        }
        if (Receive(found)) Over(e);
    }

    int Over(DragEventArgs e)
    {
        e.Handled = true;
        e.Effects = DragDropEffects.None;
        int index = Aim(e.GetPosition(face));
        if (index >= 0) e.Effects = DropData.Effect(e.AllowedEffects, items);
        return e.Effects == DragDropEffects.None ? -1 : index;
    }

    void DropOnWheel(object sender, DragEventArgs e)
    {
        e.Handled = true;
        e.Effects = DragDropEffects.None;
        if (clickMode) return;
        // A stale preview, failed read or different payload must never run the old command.
        Choose(DropData.Same(DropData.Items(e.Data), items) ? Over(e) : -1);
    }

    void Choose(int index)
    {
        var picked = accepted && index >= 0 && index < face.Commands.Count ? face.Commands[index] : null;
        var selected = items;
        Dismiss();
        if (picked != null) Dispatcher.BeginInvoke(() => Chosen?.Invoke(picked, selected));
    }

    void NextMode() => SwitchMode(Mode switch { Wheel.Convert => Wheel.Tools, Wheel.Tools => Wheel.Actions, _ => Wheel.Convert });

    void OnKeyDown(object sender, KeyEventArgs e)
    {
        if (!clickMode) return;
        switch (e.Key == Key.System ? e.SystemKey : e.Key)
        {
            case Key.Escape: Dismiss(); break;
            case Key.LeftShift or Key.RightShift: SwitchMode(Wheel.Convert); break;
            case Key.LeftCtrl or Key.RightCtrl: SwitchMode(Wheel.Tools); break;
            case Key.LeftAlt or Key.RightAlt: SwitchMode(Wheel.Actions); break;
            case Key.Tab: NextMode(); break;
            case Key.Enter or Key.Space: Choose(face.Index); break;
            case Key.Right or Key.Left or Key.Up or Key.Down:
                int n = face.Commands.Count;
                if (n > 0) face.Select(face.Index < 0 ? 0 : (face.Index + (e.Key is Key.Right or Key.Down ? 1 : -1) + n) % n);
                break;
            default: return;
        }
        e.Handled = true;
    }
}

/// <summary>Reads what was dropped: files and folders, or a web link dragged out of a browser.</summary>
internal static class DropData
{
    internal static bool Same(IReadOnlyList<string> a,IReadOnlyList<string> b) =>
        a.SequenceEqual(b,a.Any(Kinds.IsLink) ? StringComparer.Ordinal : StringComparer.OrdinalIgnoreCase);

    internal static DragDropEffects Effect(DragDropEffects allowed, IReadOnlyList<string> payload)
    {
        if (payload.Count == 0) return DragDropEffects.None;
        if (allowed.HasFlag(DragDropEffects.Copy)) return DragDropEffects.Copy;
        return payload.All(Kinds.IsLink) ? allowed & DragDropEffects.Link : DragDropEffects.None;
    }

    public static IReadOnlyList<string> Items(IDataObject data)
    {
        try
        {
            if (
                data.GetDataPresent(DataFormats.FileDrop)
                && data.GetData(DataFormats.FileDrop) is string[] files
                && files.Length > 0
            )
            {
                return files.All(f => !string.IsNullOrWhiteSpace(f) && System.IO.Path.IsPathFullyQualified(f)) ? files : [];
            }
            foreach (
                var format in new[]
                {
                    "UniformResourceLocatorW",
                    "UniformResourceLocator",
                    "text/x-moz-url",
                    DataFormats.UnicodeText,
                    DataFormats.Text,
                }
            )
            {
                if (!data.GetDataPresent(format))
                    continue;
                var value = data.GetData(format);
                var text = value switch
                {
                    string s => s,
                    System.IO.MemoryStream ms => format.EndsWith("W") || format == "text/x-moz-url"
                        ? System.Text.Encoding.Unicode.GetString(ms.ToArray())
                        : System.Text.Encoding.Default.GetString(ms.ToArray()),
                    _ => null,
                };
                if (Kinds.LinkFromText(text?.TrimEnd('\0')) is string link)
                    return [link];
            }
        }
        catch { }
        return [];
    }
}
