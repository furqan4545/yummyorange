using System;
using System.Globalization;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using YummyOrange.Core;

namespace YummyOrange.Windows.Tests;

public class TextRecognitionTests
{
    /// <summary>Draws text into a PNG with WPF (on an STA thread, as WPF needs).</summary>
    static string Picture(string text, bool transparent = false, double size = 40)
    {
        var path = Path.Combine(OutputPaths.TempDir(), "words.png");
        var thread = new Thread(() =>
        {
            var typeface = new Typeface(
                new FontFamily("Segoe UI"),
                FontStyles.Normal,
                FontWeights.Normal,
                FontStretches.Normal
            );
            var formatted = new FormattedText(
                text,
                CultureInfo.InvariantCulture,
                FlowDirection.LeftToRight,
                typeface,
                size,
                Brushes.Black,
                1.0
            );
            var width = (int)Math.Ceiling(formatted.Width) + 80;
            var height = (int)Math.Ceiling(formatted.Height) + 60;
            var visual = new DrawingVisual();
            using (var dc = visual.RenderOpen())
            {
                if (!transparent)
                    dc.DrawRectangle(Brushes.White, null, new Rect(0, 0, width, height));
                dc.DrawText(formatted, new Point(40, 30));
            }
            var bitmap = new RenderTargetBitmap(width, height, 96, 96, PixelFormats.Pbgra32);
            bitmap.Render(visual);
            var encoder = new PngBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(bitmap));
            using var fs = File.Create(path);
            encoder.Save(fs);
        });
        thread.SetApartmentState(ApartmentState.STA);
        thread.Start();
        thread.Join();
        return path;
    }

    static string Squash(string s) =>
        string.Concat(s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
            .ToLowerInvariant();

    [Fact]
    public async Task Reads_the_words_in_a_picture()
    {
        var text = await new WindowsPlatform().RecognizeText(
            Picture("Hello from YummyOrange 2026"),
            default
        )!;
        Assert.Contains("helloyummyorange", Squash(text).Replace("from", ""));
        Assert.Contains("2026", text);
    }

    [Fact]
    public async Task Reads_black_text_on_a_transparent_background()
    {
        var text = await new WindowsPlatform().RecognizeText(
            Picture("Transparent sticker", transparent: true),
            default
        )!;
        Assert.Contains("transparentsticker", Squash(text));
    }

    [Fact]
    public async Task Reads_small_screenshot_text()
    {
        var text = await new WindowsPlatform().RecognizeText(
            Picture("Small print counts too", size: 12),
            default
        )!;
        Assert.Contains("smallprint", Squash(text));
    }

    [Fact]
    public async Task A_blank_picture_has_no_text()
    {
        var text = await new WindowsPlatform().RecognizeText(Picture(" "), default)!;
        Assert.Equal("", text.Trim());
    }

    [Fact]
    public async Task Copy_text_reads_a_whole_pdf_through_windows()
    {
        // A two-page PDF of pictures, made with the engine itself, then read back page by page.
        var dir = OutputPaths.TempDir();
        var one = Path.Combine(dir, "1.png");
        var two = Path.Combine(dir, "2.png");
        File.Copy(Picture("First page words"), one);
        File.Copy(Picture("Second page words"), two);
        var pdf = await PdfTools.ImagesToPdfAsync([one, two], null, default);
        var text = await PictureText.ReadAsync([pdf], null, default, new WindowsPlatform());
        var squashed = Squash(text);
        Assert.True(
            squashed.IndexOf("firstpage", StringComparison.Ordinal) is >= 0 and var first
                && squashed.IndexOf("secondpage", StringComparison.Ordinal) > first,
            text
        );
    }
}
