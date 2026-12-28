using System.Windows.Media;
using Microsoft.Win32;

namespace YummyOrange;

/// <summary>Colours taken from the YummyOrange icon, in light and dark.</summary>
internal static class Theme
{
    public static bool IsDark
    {
        get
        {
            try
            {
                using var key = Registry.CurrentUser.OpenSubKey(
                    @"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
                );
                return key?.GetValue("AppsUseLightTheme") is int v && v == 0;
            }
            catch
            {
                return false;
            }
        }
    }

    static SolidColorBrush B(byte r, byte g, byte b, byte a = 255)
    {
        var brush = new SolidColorBrush(Color.FromArgb(a, r, g, b));
        brush.Freeze();
        return brush;
    }

    public static readonly SolidColorBrush Pink = B(0xE2, 0x66, 0x9C);
    public static readonly SolidColorBrush PinkSoft = B(0xF4, 0x9B, 0xC0);
    public static readonly SolidColorBrush Peach = B(0xFE, 0xED, 0xE5);
    public static readonly SolidColorBrush White = B(255, 255, 255);

    public static Brush Petal => IsDark ? B(0x2C, 0x2A, 0x2E, 0xF2) : B(0xFF, 0xFF, 0xFF, 0xF2);
    public static Brush PetalText => IsDark ? B(0xF3, 0xEE, 0xF1) : B(0x3A, 0x22, 0x30);
    public static Brush PetalEdge => IsDark ? B(0x55, 0x45, 0x50) : B(0xF1, 0xC9, 0xDA);
    public static Brush Panel => IsDark ? B(0x24, 0x22, 0x26, 0xF7) : B(0xFF, 0xFF, 0xFF, 0xF7);
    public static Brush Text => IsDark ? B(0xF3, 0xEE, 0xF1) : B(0x26, 0x1A, 0x22);
    public static Brush SubText => IsDark ? B(0xB9, 0xAE, 0xB5) : B(0x7A, 0x66, 0x72);
    public static Brush Error => IsDark ? B(0xFF, 0x8A, 0x8A) : B(0xC0, 0x29, 0x3B);

    public static LinearGradientBrush CenterFill()
    {
        var g = new LinearGradientBrush(
            Color.FromRgb(0xEE, 0x7D, 0xAE),
            Color.FromRgb(0xF6, 0xB2, 0x8E),
            90
        );
        g.Freeze();
        return g;
    }
}
