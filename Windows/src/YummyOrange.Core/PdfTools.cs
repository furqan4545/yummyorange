using PdfSharp.Drawing;
using PdfSharp.Pdf;
using PdfSharp.Pdf.IO;

namespace YummyOrange.Core;

/// <summary>PDF tools: pictures to PDF, merge, split, pick pages, rotate, compress, and pages to pictures (Windows renders those).</summary>
public static class PdfTools
{
    static PdfDocument Open(string path, PdfDocumentOpenMode mode)
    {
        try
        {
            return PdfReader.Open(path, mode);
        }
        catch (PdfReaderException ex)
            when (ex.Message.Contains("password", StringComparison.OrdinalIgnoreCase))
        {
            throw new UserFacingException($"{Path.GetFileName(path)} is locked with a password.");
        }
        catch (Exception ex)
            when (ex
                    is PdfReaderException
                        or InvalidOperationException
                        or NotImplementedException
                        or IndexOutOfRangeException
            )
        {
            throw new UserFacingException(
                $"{Path.GetFileName(path)} couldn't be read as a PDF ({ex.Message})."
            );
        }
    }

    static void Save(PdfDocument doc, string output)
    {
        using var pending = new PendingFile(output);
        doc.Save(pending.Path);
        pending.Commit();
    }

    /// <summary>One page per picture, in the order given. Big pictures are scaled to fit an A4-sized page.</summary>
    public static async Task<string> ImagesToPdfAsync(
        IReadOnlyList<string> images,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (images.Count == 0)
            throw new UserFacingException("No pictures to put in a PDF.");
        var output = OutputPaths.Next(images[0], "pdf");
        var tmp = OutputPaths.TempDir();
        try
        {
            using var doc = new PdfDocument();
            for (var i = 0; i < images.Count; i++)
            {
                ct.ThrowIfCancellationRequested();
                using var img = await LoadAsync(images[i], tmp, ct).ConfigureAwait(false);
                double w = img.PointWidth,
                    h = img.PointHeight;
                if (w <= 0 || h <= 0)
                {
                    w = img.PixelWidth * 0.75;
                    h = img.PixelHeight * 0.75;
                }
                var fit = Math.Min(1.0, 842.0 / Math.Max(w, h));
                w *= fit;
                h *= fit;
                var page = doc.AddPage();
                page.Width = XUnit.FromPoint(w);
                page.Height = XUnit.FromPoint(h);
                using (var gfx = XGraphics.FromPdfPage(page))
                    gfx.DrawImage(img, 0, 0, w, h);
                progress?.Report((i + 1.0) / images.Count * 0.95);
            }
            Save(doc, output);
            progress?.Report(1);
            return output;
        }
        finally
        {
            OutputPaths.TryDeleteDir(tmp);
        }
    }

    /// <summary>JPEGs and PNGs go in as they are when PDFsharp takes them; anything else (or a JPEG it refuses, such as
    /// CMYK or 4:4:4) is re-encoded first.</summary>
    static async Task<XImage> LoadAsync(string image, string tmp, CancellationToken ct)
    {
        var ext = Kinds.Canonical(Kinds.Ext(image));
        if (ext is "jpg" or "png")
        {
            try
            {
                return XImage.FromFile(image);
            }
            catch (Exception ex)
                when (ex is InvalidOperationException or NotSupportedException or ArgumentException)
            { }
        }
        var path = Path.Combine(tmp,Guid.NewGuid().ToString("N")+".png");
        try
        {
            using var picture = Pictures.Read(image);
            picture.Write(path);
        }
        catch (ImageMagick.MagickException) { path = await EmbeddableAsync(image, tmp, ct).ConfigureAwait(false); }
        try
        {
            return XImage.FromFile(path);
        }
        catch (Exception ex)
            when (ex is InvalidOperationException or NotSupportedException or ArgumentException)
        {
            throw new UserFacingException($"{Path.GetFileName(image)} couldn't be put in a PDF.");
        }
    }

    static async Task<string> EmbeddableAsync(string image, string tmp, CancellationToken ct)
    {
        using var readable = await Converter.OpenImageAsync(image, ct).ConfigureAwait(false);
        var target =
            readable.Info.HasAlpha && Kinds.Canonical(Kinds.Ext(image)) != "jpg" ? "png" : "jpg";
        var output = Path.Combine(tmp, Guid.NewGuid().ToString("N") + "." + target);
        var args = await Converter
            .ImageArgsAsync(target, readable.Info, plainJpeg: true)
            .ConfigureAwait(false);
        await Ffmpeg
            .RunAsync(["-i", readable.Path, .. args], output, 0, null, ct)
            .ConfigureAwait(false);
        return output;
    }

    public static string Merge(IReadOnlyList<string> pdfs)
    {
        if (pdfs.Count < 2)
            throw new UserFacingException("Drop two or more PDFs to merge them.");
        var output = OutputPaths.Next(pdfs[0], "pdf", "merged");
        using var outDoc = new PdfDocument();
        foreach (var path in pdfs)
        {
            using var src = Open(path, PdfDocumentOpenMode.Import);
            foreach (var page in src.Pages)
                outDoc.AddPage(page);
        }
        Save(outDoc, output);
        return output;
    }

    /// <summary>Each page as its own PDF, in a folder named after the file.</summary>
    public static IReadOnlyList<string> Split(string pdf)
    {
        using var src = Open(pdf, PdfDocumentOpenMode.Import);
        if (src.PageCount < 2)
            throw new UserFacingException($"{Path.GetFileName(pdf)} has only one page.");
        var parent = Path.GetDirectoryName(OutputPaths.Next(pdf, "pdf"))!;
        var folder = OutputPaths.Unique(
            parent,
            Path.GetFileNameWithoutExtension(pdf) + " pages",
            ""
        );
        Directory.CreateDirectory(folder);
        var stem = Path.GetFileNameWithoutExtension(pdf);
        var digits = Math.Max(3, src.PageCount.ToString().Length);
        for (var i = 0; i < src.PageCount; i++)
        {
            using var one = new PdfDocument();
            one.AddPage(src.Pages[i]);
            Save(
                one,
                Path.Combine(
                    folder,
                    $"{OutputPaths.Sanitize(stem)} page {(i + 1).ToString().PadLeft(digits, '0')}.pdf"
                )
            );
        }
        return [folder];
    }

    /// <summary>Reads "1-3, 5, 8-" into page numbers (1-based) within <paramref name="count"/>.</summary>
    public static List<int> ParsePages(string text, int count)
    {
        var pages = new List<int>();
        foreach (var raw in text.Split([',', ';', ' '], StringSplitOptions.RemoveEmptyEntries))
        {
            var part = raw.Trim().Replace('–', '-');
            int a,
                b;
            if (part.Contains('-'))
            {
                var ends = part.Split('-', 2);
                a =
                    ends[0].Length == 0 ? 1
                    : int.TryParse(ends[0], out var x) ? x
                    : throw Bad();
                b =
                    ends[1].Length == 0 ? count
                    : int.TryParse(ends[1], out var y) ? y
                    : throw Bad();
            }
            else
                a = b = int.TryParse(part, out var z) ? z : throw Bad();
            if (a < 1 || b < 1 || a > count || b > count)
                throw new UserFacingException($"This PDF has pages 1 to {count}.");
            if (a <= b)
                for (var p = a; p <= b; p++)
                    pages.Add(p);
            else
                for (var p = a; p >= b; p--)
                    pages.Add(p);
        }
        if (pages.Count == 0)
            throw Bad();
        return pages;

        static UserFacingException Bad() => new("Write pages like 1-3, 5, 8-.");
    }

    public static int PageCount(string pdf)
    {
        using var doc = Open(pdf, PdfDocumentOpenMode.Import);
        return doc.PageCount;
    }

    public static string ExtractPages(string pdf, string pages)
    {
        using var src = Open(pdf, PdfDocumentOpenMode.Import);
        var list = ParsePages(pages, src.PageCount);
        var output = OutputPaths.Next(pdf, "pdf", pages.Length > 42 ? "organized" : "pages " + pages.Replace(" ", ""));
        using var outDoc = new PdfDocument();
        foreach (var p in list)
            outDoc.AddPage(src.Pages[p - 1]);
        Save(outDoc, output);
        return output;
    }

    public static string Rotate(string pdf, int degrees = 90)
    {
        using var doc = Open(pdf, PdfDocumentOpenMode.Modify);
        foreach (var page in doc.Pages)
            page.Rotate = ((page.Rotate + degrees) % 360 + 360) % 360;
        var output = OutputPaths.Next(pdf, "pdf", "rotated");
        Save(doc, output);
        return output;
    }

    /// <summary>Rewrites the PDF with every stream compressed. Helps most with PDFs written by simple tools.</summary>
    public static Task<string> CompressAsync(string pdf, CancellationToken ct)
    {
        ct.ThrowIfCancellationRequested();
        using var doc = Open(pdf, PdfDocumentOpenMode.Modify);
        doc.Options.CompressContentStreams = true;
        doc.Options.NoCompression = false;
        doc.Options.FlateEncodeMode = PdfFlateEncodeMode.BestCompression;
        doc.Options.UseFlateDecoderForJpegImages = PdfUseFlateDecoderForJpegImages.Automatic;
        var output = OutputPaths.Next(pdf, "pdf", "compressed");
        Save(doc, output);
        if (new FileInfo(output).Length >= new FileInfo(pdf).Length * 0.98)
        {
            Ffmpeg.TryDelete(output);
            throw new UserFacingException(
                $"{Path.GetFileName(pdf)} is already about as small as it gets."
            );
        }
        return Task.FromResult(output);
    }

    /// <summary>Every page as a picture, in a folder named after the file (one page: just the picture).</summary>
    public static async Task<IReadOnlyList<string>> ToImagesAsync(
        string pdf,
        string format,
        IProgress<double>? progress,
        CancellationToken ct, string? original = null
    )
    {
        var tmp = OutputPaths.TempDir();
        try
        {
            var render =
                Platform.Current.RenderPdf(pdf, format, 2.0, tmp, progress, ct)
                ?? throw new UserFacingException(
                    "Turning PDF pages into pictures needs the Windows app."
                );
            var pages = await render.ConfigureAwait(false);
            if (pages.Count == 0)
                throw new UserFacingException($"{Path.GetFileName(pdf)} has no pages.");
            pdf = original ?? pdf;
            if (pages.Count == 1)
            {
                var single = OutputPaths.Next(pdf, format);
                File.Move(pages[0], single);
                return [single];
            }
            var parent = Path.GetDirectoryName(OutputPaths.Next(pdf, format))!;
            var folder = OutputPaths.Unique(
                parent,
                Path.GetFileNameWithoutExtension(pdf) + " " + format.ToUpperInvariant(),
                ""
            );
            Directory.CreateDirectory(folder);
            var digits = pages.Count.ToString().Length;
            var stem = OutputPaths.Sanitize(Path.GetFileNameWithoutExtension(pdf));
            for (var i = 0; i < pages.Count; i++)
                File.Move(
                    pages[i],
                    Path.Combine(
                        folder,
                        $"{stem} - page {(i + 1).ToString().PadLeft(digits, '0')}.{format}"
                    )
                );
            return [folder];
        }
        finally
        {
            OutputPaths.TryDeleteDir(tmp);
        }
    }
}
