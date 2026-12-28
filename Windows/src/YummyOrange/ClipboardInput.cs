using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using YummyOrange.Core;

namespace YummyOrange;

/// <summary>Turns what's on the clipboard into things the wheel can work on: copied files, a picture (a Win+Shift+S snip,
/// saved as a PNG first), a link, or copied file paths.</summary>
internal static class ClipboardInput
{
    public sealed record Result(IReadOnlyList<string> Items, bool IsPicture);

    /// <summary>Reads the real clipboard (call on the UI thread). Retries briefly when another app has it open.</summary>
    public static Result Read()
    {
        for (var attempt = 0; ; attempt++)
        {
            try
            {
                var data = Clipboard.GetDataObject();
                return data == null ? new Result([], false) : Read(data, DateTime.Now);
            }
            catch (COMException) when (attempt < 5)
            {
                Thread.Sleep(60);
            }
            catch (Exception ex)
            {
                App.Log(ex);
                return new Result([], false);
            }
        }
    }

    public static Result Read(IDataObject data, DateTime now)
    {
        // 1. Files copied in Explorer.
        if (
            data.GetDataPresent(DataFormats.FileDrop)
            && data.GetData(DataFormats.FileDrop) is string[] files
            && files.Length > 0
        )
        {
            var existing = files.Where(f => File.Exists(f) || Directory.Exists(f)).ToList();
            if (existing.Count > 0)
                return new Result(DropData.Items(data), false);
        }
        // 2. A picture. Browsers and the Snipping Tool also offer it as PNG, which keeps transparency; prefer that.
        if (SavePicture(data, now) is string picture)
            return new Result([picture], true);
        // 3. A link (also from a browser's own formats), or copied paths of files that exist.
        var dropped = DropData.Items(data);
        if (dropped.Count > 0)
            return new Result(dropped, false);
        var text = data.GetDataPresent(DataFormats.UnicodeText)
            ? data.GetData(DataFormats.UnicodeText) as string
            : null;
        return new Result(ClipboardText.Items(text), false);
    }

    static string? SavePicture(IDataObject data, DateTime now)
    {
        try
        {
            if (
                data.GetDataPresent("PNG")
                && data.GetData("PNG") is MemoryStream png
                && png.Length > 8
            )
            {
                var path = OutputPaths.NewClipboardFile("png", now);
                File.WriteAllBytes(path, png.ToArray());
                return path;
            }
            if (
                data.GetDataPresent(DataFormats.Bitmap)
                && data.GetData(DataFormats.Bitmap) is BitmapSource bitmap
            )
            {
                // Plain clipboard bitmaps usually carry an empty alpha channel; reading them as opaque avoids a see-through picture.
                BitmapSource opaque =
                    bitmap.Format == PixelFormats.Bgr32
                        ? bitmap
                        : new FormatConvertedBitmap(bitmap, PixelFormats.Bgr32, null, 0);
                var path = OutputPaths.NewClipboardFile("png", now);
                var encoder = new PngBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(opaque));
                using var fs = File.Create(path);
                encoder.Save(fs);
                return path;
            }
        }
        catch (Exception ex)
        {
            App.Log(ex);
        }
        return null;
    }
}
