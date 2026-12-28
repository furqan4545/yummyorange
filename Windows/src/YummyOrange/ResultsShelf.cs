using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using YummyOrange.Core;

namespace YummyOrange;

/// <summary>Where jobs show while they run and new files appear when they're done, at the top of the screen.
/// Click a file to open it, drag it anywhere (even back onto the wheel), or show it in its folder.
/// Cards fade after a while unless the pointer is on the shelf.</summary>
internal sealed class ResultsShelf : Window
{
    readonly StackPanel cards = new();
    readonly DispatcherTimer sweep = new() { Interval = TimeSpan.FromSeconds(1) };

    readonly Clothesline line;
    readonly Settings settings;
    public ResultsShelf(Settings settings)
    {
        this.settings=settings;
        line=new Clothesline(settings);
        WindowStyle = WindowStyle.None;
        AllowsTransparency = true;
        Background = Brushes.Transparent;
        ResizeMode = ResizeMode.NoResize;
        ShowInTaskbar = false;
        Topmost = true;
        ShowActivated = false;
        Width = 400;
        SizeToContent = SizeToContent.Height;
        Title = "YummyOrange results";
        Content = cards;
        SourceInitialized += (_, _) =>
            Native.MakeToolWindow(new WindowInteropHelper(this).Handle, noActivate: true);
        SizeChanged += (_, _) => Place();
        sweep.Tick += (_, _) => Sweep();
    }

    void Place()
    {
        var hwnd = new WindowInteropHelper(this).Handle;
        if (hwnd == IntPtr.Zero)
            return;
        var work = Native.WorkAreaAt(Native.Cursor());
        Native.PlaceAt(
            hwnd,
            new Native.POINT { X = (work.Left + work.Right) / 2, Y = work.Top + 8 },
            topCenter: true
        );
    }

    void EnsureShown()
    {
        if (!IsVisible)
        {
            Show();
            Place();
        }
        sweep.Start();
    }

    void Sweep()
    {
        if (IsMouseOver)
            return;
        foreach (
            var card in cards
                .Children.OfType<JobCard>()
                .Where(c => c.ExpiresAt is DateTime t && DateTime.Now > t)
                .ToList()
        )
            cards.Children.Remove(card);
        if (cards.Children.Count == 0)
        {
            sweep.Stop();
            Hide();
        }
    }

    public JobCard Start(string title, CancellationTokenSource cancel)
    {
        var card = new JobCard(title, cancel, c => cards.Children.Remove(c));
        cards.Children.Insert(0, card);
        while (cards.Children.Count > 6)
            cards.Children.RemoveAt(cards.Children.Count - 1);
        EnsureShown();
        return card;
    }

    public bool Hang(IReadOnlyList<string> results,JobCard? card,bool pin=false)
    {
        if ((!pin && !settings.Clothesline) || results.Count is 0 or > 8) return false;
        if (card != null) cards.Children.Remove(card);
        if (cards.Children.Count == 0) { sweep.Stop(); Hide(); }
        line.Add(results,pin);
        return true;
    }

    public void Toast(string message)
    {
        var card = new JobCard(message, null, c => cards.Children.Remove(c));
        card.Finish([], [], quick: true);
        cards.Children.Insert(0, card);
        EnsureShown();
    }
}

internal sealed class JobCard : Border
{
    readonly StackPanel body = new();
    readonly TextBlock titleText;
    readonly ProgressBar bar = new()
    {
        Height = 4,
        Minimum = 0,
        Maximum = 1,
        Margin = new Thickness(0, 6, 0, 0),
        Foreground = Theme.Pink,
        BorderThickness = new Thickness(0),
    };
    readonly Button closeButton;
    readonly CancellationTokenSource? cancel;
    public DateTime? ExpiresAt { get; private set; }

    public JobCard(string title, CancellationTokenSource? cancel, Action<JobCard> remove)
    {
        this.cancel = cancel;
        Background = Theme.Panel;
        CornerRadius = new CornerRadius(12);
        Padding = new Thickness(12, 10, 10, 10);
        Margin = new Thickness(8, 4, 8, 4);
        BorderBrush = Theme.PetalEdge;
        BorderThickness = new Thickness(1);
        Effect = new System.Windows.Media.Effects.DropShadowEffect
        {
            BlurRadius = 14,
            ShadowDepth = 2,
            Opacity = 0.2,
        };

        var head = new DockPanel();
        closeButton = new Button
        {
            Content = "✕",
            Width = 22,
            Height = 22,
            Padding = new Thickness(0),
            FontSize = 11,
            Background = Brushes.Transparent,
            BorderThickness = new Thickness(0),
            Foreground = Theme.SubText,
            Cursor = Cursors.Hand,
        };
        closeButton.Click += (_, _) =>
        {
            this.cancel?.Cancel();
            remove(this);
        };
        DockPanel.SetDock(closeButton, Dock.Right);
        head.Children.Add(closeButton);
        titleText = new TextBlock
        {
            Text = title,
            Foreground = Theme.Text,
            FontWeight = FontWeights.SemiBold,
            TextTrimming = TextTrimming.CharacterEllipsis,
            VerticalAlignment = VerticalAlignment.Center,
        };
        head.Children.Add(titleText);
        body.Children.Add(head);
        if (cancel != null)
        {
            bar.IsIndeterminate = true;
            body.Children.Add(bar);
        }
        Child = body;
        MouseEnter += (_, _) =>
        {
            if (ExpiresAt != null)
                ExpiresAt = DateTime.Now.AddSeconds(8);
        };
    }

    public void SetTitle(string text) => titleText.Text = text;

    public void Report(double p)
    {
        if (p <= 0.001)
            return;
        bar.IsIndeterminate = false;
        bar.Value = p;
    }

    public void Finish(
        IReadOnlyList<string> outputs,
        IReadOnlyList<JobError> errors,
        bool quick = false
    )
    {
        body.Children.Remove(bar);

        foreach (var output in outputs.Take(8))
            body.Children.Add(FileRow(output));
        if (outputs.Count > 8)
            body.Children.Add(
                new TextBlock
                {
                    Text = $"and {outputs.Count - 8} more",
                    Foreground = Theme.SubText,
                    Margin = new Thickness(0, 4, 0, 0),
                }
            );
        foreach (var e in errors.Take(4))
            body.Children.Add(
                new TextBlock
                {
                    Text =
                        errors.Count == 1 && outputs.Count == 0
                            ? e.Message
                            : $"{e.Input}: {e.Message}",
                    Foreground = Theme.Error,
                    TextWrapping = TextWrapping.Wrap,
                    Margin = new Thickness(0, 6, 0, 0),
                    MaxWidth = 350,
                }
            );
        ExpiresAt = DateTime.Now.AddSeconds(
            quick ? 2
            : errors.Count > 0 ? 20
            : 12
        );
    }

    public void Fail(string message) => Finish([], [new JobError("", message)]);

    static FrameworkElement FileRow(string path)
    {
        var row = new DockPanel
        {
            Margin = new Thickness(0, 8, 0, 0),
            Cursor = Cursors.Hand,
            Background = Brushes.Transparent,
        };
        var show = new Button
        {
            Content = "Show",
            Padding = new Thickness(8, 2, 8, 2),
            Margin = new Thickness(8, 0, 0, 0),
            VerticalAlignment = VerticalAlignment.Center,
            Background = Brushes.Transparent,
            Foreground = Theme.Pink,
            BorderBrush = Theme.PinkSoft,
        };
        show.Click += (_, e) =>
        {
            ShowInFolder(path);
            e.Handled = true;
        };
        DockPanel.SetDock(show, Dock.Right);
        row.Children.Add(show);
        var thumb = new Image
        {
            Width = 40,
            Height = 40,
            Margin = new Thickness(0, 0, 10, 0),
            Stretch = Stretch.Uniform,

        };
        _ = LoadThumbnail();
        async System.Threading.Tasks.Task LoadThumbnail()
        {
            thumb.Source = await System.Threading.Tasks.Task.Run(() => Thumbnail(path));
        }
        DockPanel.SetDock(thumb, Dock.Left);
        row.Children.Add(thumb);
        var info = new StackPanel { VerticalAlignment = VerticalAlignment.Center };
        info.Children.Add(
            new TextBlock
            {
                Text = Path.GetFileName(path.TrimEnd('\\')),
                Foreground = Theme.Text,
                TextTrimming = TextTrimming.CharacterEllipsis,
            }
        );
        info.Children.Add(
            new TextBlock
            {
                Text = Describe(path),
                Foreground = Theme.SubText,
                FontSize = 11,
            }
        );
        row.Children.Add(info);

        Point? down = null;
        row.PreviewMouseLeftButtonDown += (_, e) => down = e.GetPosition(row);
        row.PreviewMouseMove += (_, e) =>
        {
            if (down is not Point d || e.LeftButton != MouseButtonState.Pressed)
                return;
            var p = e.GetPosition(row);
            if (Math.Abs(p.X - d.X) < 5 && Math.Abs(p.Y - d.Y) < 5)
                return;
            down = null;
            DragDrop.DoDragDrop(
                row,
                new DataObject(DataFormats.FileDrop, new[] { path }),
                DragDropEffects.Copy | DragDropEffects.Link
            );
        };
        row.MouseLeftButtonUp += (_, _) =>
        {
            if (down == null)
                return;
            down = null;
            Open(path);
        };
        return row;
    }

    static string Describe(string path)
    {
        try
        {
            if (Directory.Exists(path))
                return $"Folder · {Directory.GetFileSystemEntries(path).Length} items";
            return MediaTools.FormatSize(new FileInfo(path).Length);
        }
        catch
        {
            return "";
        }
    }

    internal static ImageSource? Thumbnail(string path)
    {
        try
        {
            if (
                Kinds.Of(path) == MediaKind.Image
                && Kinds.Ext(path)
                    is "jpg"
                        or "jpeg"
                        or "png"
                        or "gif"
                        or "bmp"
                        or "tiff"
                        or "tif"
                        or "ico"
                        or "webp"
            )
            {
                var bmp = new BitmapImage();
                bmp.BeginInit();
                bmp.UriSource = new Uri(path);
                bmp.DecodePixelWidth = 80;
                bmp.CacheOption = BitmapCacheOption.OnLoad;
                bmp.CreateOptions = BitmapCreateOptions.IgnoreColorProfile;
                bmp.EndInit();
                bmp.Freeze();
                return bmp;
            }
            if (File.Exists(path) && System.Drawing.Icon.ExtractAssociatedIcon(path) is { } icon)
            {
                using (icon)
                {
                    var src = Imaging.CreateBitmapSourceFromHIcon(
                        icon.Handle,
                        Int32Rect.Empty,
                        BitmapSizeOptions.FromEmptyOptions()
                    );
                    src.Freeze();
                    return src;
                }
            }
        }
        catch { }
        return null;
    }

    public static void Open(string path)
    {
        try
        {
            Process.Start(new ProcessStartInfo(path) { UseShellExecute = true });
        }
        catch { }
    }

    public static void ShowInFolder(string path)
    {
        try
        {
            Process.Start(
                new ProcessStartInfo("explorer.exe", $"/select,\"{path}\"")
                {
                    UseShellExecute = true,
                }
            );
        }
        catch { }
    }
}
