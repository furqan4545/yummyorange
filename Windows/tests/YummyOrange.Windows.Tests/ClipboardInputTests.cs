using System;
using System.Collections.Specialized;
using System.IO;
using System.Threading;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using YummyOrange.Core;

namespace YummyOrange.Windows.Tests;

/// <summary>What the wheel gets from clipboard contents, built in memory (no real clipboard needed).</summary>
public sealed class ClipboardInputTests : IDisposable
{
    readonly string root = OutputPaths.TempDir();
    static readonly DateTime Now = new(2026, 12, 8, 14, 30, 5);

    public ClipboardInputTests() =>
        Environment.SetEnvironmentVariable(
            "YUMMYORANGE_CLIPBOARD",
            Path.Combine(root, "clipboard")
        );

    public void Dispose()
    {
        Environment.SetEnvironmentVariable("YUMMYORANGE_CLIPBOARD", null);
        OutputPaths.TryDeleteDir(root);
    }

    static void Sta(Action body)
    {
        Exception? error = null;
        var t = new Thread(() =>
        {
            try
            {
                body();
            }
            catch (Exception ex)
            {
                error = ex;
            }
        });
        t.SetApartmentState(ApartmentState.STA);
        t.Start();
        t.Join();
        if (error != null)
            throw new Exception(error.Message, error);
    }

    /// <summary>A 40×30 red picture whose alpha channel is all zero, the way many apps put bitmaps on the clipboard.</summary>
    static BitmapSource ZeroAlphaRed()
    {
        var pixels = new byte[40 * 30 * 4];
        for (var i = 0; i < pixels.Length; i += 4)
        {
            pixels[i + 2] = 255;
            pixels[i + 3] = 0;
        }
        var b = BitmapSource.Create(40, 30, 96, 96, PixelFormats.Bgra32, null, pixels, 40 * 4);
        b.Freeze();
        return b;
    }

    [Fact]
    public void A_snip_becomes_an_opaque_png_and_opens_as_a_picture() =>
        Sta(() =>
        {
            var data = new DataObject();
            data.SetData(DataFormats.Bitmap, ZeroAlphaRed());
            var r = ClipboardInput.Read(data, Now);
            Assert.True(r.IsPicture);
            var path = Assert.Single(r.Items);
            Assert.Equal("Clipboard 2026-12-08 at 14.30.05.png", Path.GetFileName(path));
            Assert.True(OutputPaths.IsFromClipboard(path));
            var frame = BitmapDecoder
                .Create(new Uri(path), BitmapCreateOptions.None, BitmapCacheOption.OnLoad)
                .Frames[0];
            Assert.Equal((40, 30), (frame.PixelWidth, frame.PixelHeight));
            var px = new byte[4];
            new FormatConvertedBitmap(frame, PixelFormats.Bgra32, null, 0).CopyPixels(
                new Int32Rect(5, 5, 1, 1),
                px,
                4,
                0
            );
            Assert.Equal(new byte[] { 0, 0, 255, 255 }, px); // red, fully opaque
        });

    [Fact]
    public void A_png_on_the_clipboard_is_kept_as_is() =>
        Sta(() =>
        {
            var bytes = new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3, 4 };
            var data = new DataObject();
            data.SetData("PNG", new MemoryStream(bytes));
            data.SetData(DataFormats.Bitmap, ZeroAlphaRed());
            var r = ClipboardInput.Read(data, Now);
            Assert.Equal(bytes, File.ReadAllBytes(Assert.Single(r.Items)));
        });

    [Fact]
    public void Copied_files_win_over_their_thumbnail() =>
        Sta(() =>
        {
            var a = Path.Combine(root, "a.mp4");
            var b = Path.Combine(root, "b.png");
            File.WriteAllBytes(a, [1]);
            File.WriteAllBytes(b, [1]);
            var data = new DataObject();
            data.SetFileDropList(new StringCollection { a, b });
            data.SetData(DataFormats.Bitmap, ZeroAlphaRed());
            var r = ClipboardInput.Read(data, Now);
            Assert.False(r.IsPicture);
            Assert.Equal([a, b], r.Items);
        });

    [Fact]
    public void A_copied_link_or_path_is_used_and_plain_text_is_not() =>
        Sta(() =>
        {
            var link = new DataObject(DataFormats.UnicodeText, "https://vimeo.com/123");
            Assert.Equal(["https://vimeo.com/123"], ClipboardInput.Read(link, Now).Items);

            var file = Path.Combine(root, "notes.pdf");
            File.WriteAllBytes(file, [1]);
            Assert.Equal(
                [file],
                ClipboardInput
                    .Read(new DataObject(DataFormats.UnicodeText, $"\"{file}\""), Now)
                    .Items
            );

            Assert.Empty(
                ClipboardInput
                    .Read(new DataObject(DataFormats.UnicodeText, "just some words"), Now)
                    .Items
            );
            Assert.Empty(ClipboardInput.Read(new DataObject(), Now).Items);
        });
}
