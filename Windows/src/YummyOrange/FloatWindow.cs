using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace YummyOrange;

/// <summary>A picture pinned above everything. Drag to move, scroll to resize, Ctrl+scroll for see-through,
/// double-click or Esc to close.</summary>
internal sealed class FloatWindow : Window
{
    public FloatWindow(string path)
    {
        var bmp = new BitmapImage();
        bmp.BeginInit();
        bmp.UriSource = new Uri(path);
        bmp.CacheOption = BitmapCacheOption.OnLoad;
        bmp.EndInit();
        bmp.Freeze();

        Title = Path.GetFileName(path);
        WindowStyle = WindowStyle.None;
        AllowsTransparency = true;
        Background = Brushes.Transparent;
        Topmost = true;
        ShowInTaskbar = false;
        ResizeMode = ResizeMode.NoResize;
        WindowStartupLocation = WindowStartupLocation.CenterScreen;
        var scale = Math.Min(
            1,
            Math.Min(480 / Math.Max(1, bmp.Width), 480 / Math.Max(1, bmp.Height))
        );
        Width = bmp.Width * scale;
        Height = bmp.Height * scale;
        Content = new Border
        {
            CornerRadius = new CornerRadius(8),
            ClipToBounds = true,
            BorderBrush = Theme.PinkSoft,
            BorderThickness = new Thickness(1),
            Child = new Image { Source = bmp, Stretch = Stretch.Uniform },
        };
        MouseLeftButtonDown += (_, e) =>
        {
            if (e.ClickCount == 2)
                Close();
            else
                try
                {
                    DragMove();
                }
                catch (InvalidOperationException) { }
        };
        MouseWheel += (_, e) =>
        {
            if (Keyboard.Modifiers.HasFlag(ModifierKeys.Control))
            {
                Opacity = Math.Clamp(Opacity + e.Delta / 1200.0, 0.2, 1);
                return;
            }
            var f = e.Delta > 0 ? 1.1 : 1 / 1.1;
            var w = Math.Clamp(Width * f, 60, 4000);
            var ratio = Height / Width;
            Left -= (w - Width) / 2;
            Top -= (w * ratio - Height) / 2;
            Width = w;
            Height = w * ratio;
        };
        KeyDown += (_, e) =>
        {
            if (e.Key == Key.Escape)
                Close();
        };
    }
}
