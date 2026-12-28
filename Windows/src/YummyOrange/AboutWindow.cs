using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Media.Imaging;

namespace YummyOrange;

/// <summary>Who made what: this port, and the original Mac app it comes from.</summary>
internal sealed class AboutWindow : Window
{
    public AboutWindow()
    {
        Title = "About YummyOrange for Windows";
        SizeToContent = SizeToContent.WidthAndHeight;
        ResizeMode = ResizeMode.NoResize;
        WindowStartupLocation = WindowStartupLocation.CenterScreen;
        Background = Theme.Panel;
        try
        {
            Icon = BitmapFrame.Create(new Uri("pack://application:,,,/Assets/icon-256.png"));
        }
        catch { }
        var stack = new StackPanel { Margin = new Thickness(28), Width = 360 };
        stack.Children.Add(
            new Image
            {
                Source = new BitmapImage(new Uri("pack://application:,,,/Assets/icon-256.png")),
                Width = 72,
                Height = 72,
            }
        );
        stack.Children.Add(
            new TextBlock
            {
                Text = "YummyOrange for Windows",
                FontSize = 20,
                FontWeight = FontWeights.SemiBold,
                Foreground = Theme.Text,
                HorizontalAlignment = HorizontalAlignment.Center,
                Margin = new Thickness(0, 10, 0, 0),
            }
        );
        stack.Children.Add(
            new TextBlock
            {
                Text = $"Version {Updater.Display}",
                Foreground = Theme.SubText,
                HorizontalAlignment = HorizontalAlignment.Center,
                Margin = new Thickness(0, 2, 0, 14),
            }
        );
        stack.Children.Add(
            new TextBlock
            {
                Text = "Windows fork by AndreaZero",
                FontSize = 13,
                FontWeight = FontWeights.SemiBold,
                Foreground = Theme.Pink,
                HorizontalAlignment = HorizontalAlignment.Center,
                Margin = new Thickness(0, 0, 0, 14),
            }
        );
        stack.Children.Add(Para("Drag a file. Tap a key. Drop it on the wheel."));
        stack.Children.Add(
            new TextBlock
            {
                Text = "CREDITS",
                FontSize = 11,
                FontWeight = FontWeights.SemiBold,
                Foreground = Theme.SubText,
                HorizontalAlignment = HorizontalAlignment.Center,
                Margin = new Thickness(0, 6, 0, 8),
            }
        );
        stack.Children.Add(
            Credit(
                "Windows base (untamed-jr)",
                Link("Razmik Gasparyan", "https://github.com/untamed-jr")
            )
        );
        stack.Children.Add(
            Credit(
                "Created the original Mac app and the idea (Epoxlab LLC)",
                Link("Furqan Ali", "https://github.com/furqan4545/yummyorange")
            )
        );
        stack.Children.Add(
            Para(
                "YummyOrange for Windows is an unofficial port of ",
                Link("YummyOrange", "https://github.com/furqan4545/yummyorange"),
                ", the free Mac app whose idea, design and icon it is built on. Thank you, Furqan."
            )
        );
        stack.Children.Add(
            Para(
                "Free and open source under the MIT license. ",
                Link("Source code", $"https://github.com/{Updater.Repo}"),
                " · ",
                Link("Releases", Updater.ReleasesPage)
            )
        );
        stack.Children.Add(
            Para(
                "Based on YummyOrange for PC · MIT"
            )
        );
        Content = stack;
    }

    static StackPanel Credit(string role, Hyperlink who)
    {
        var p = new StackPanel
        {
            Margin = new Thickness(0, 0, 0, 10),
            HorizontalAlignment = HorizontalAlignment.Center,
        };
        var name = new TextBlock
        {
            FontSize = 15,
            FontWeight = FontWeights.SemiBold,
            HorizontalAlignment = HorizontalAlignment.Center,
        };
        name.Inlines.Add(who);
        p.Children.Add(name);
        p.Children.Add(
            new TextBlock
            {
                Text = role,
                Foreground = Theme.SubText,
                HorizontalAlignment = HorizontalAlignment.Center,
            }
        );
        return p;
    }

    static TextBlock Para(params object[] parts)
    {
        var t = new TextBlock
        {
            TextWrapping = TextWrapping.Wrap,
            Foreground = Theme.Text,
            Margin = new Thickness(0, 0, 0, 10),
            TextAlignment = TextAlignment.Center,
        };
        foreach (var p in parts)
            t.Inlines.Add(p as Inline ?? new Run(p.ToString()));
        return t;
    }

    static Hyperlink Link(string text, string url)
    {
        var link = new Hyperlink(new Run(text))
        {
            NavigateUri = new Uri(url),
            Foreground = Theme.Pink,
        };
        link.RequestNavigate += (_, e) =>
        {
            Process.Start(new ProcessStartInfo(e.Uri.AbsoluteUri) { UseShellExecute = true });
            e.Handled = true;
        };
        return link;
    }
}
