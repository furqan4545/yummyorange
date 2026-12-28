namespace YummyOrange.Core;

/// <summary>Copy Text: reads the words in pictures and PDF pages (scans, screenshots, photos of documents) offline,
/// through the platform's text recognition.</summary>
public static class PictureText
{
    /// <summary>The text of every item in order; PDFs page by page. Throws when there's no text at all.</summary>
    public static async Task<string> ReadAsync(
        IReadOnlyList<string> items,
        IProgress<double>? progress,
        CancellationToken ct,
        IPlatform? platform = null
    )
    {
        platform ??= Platform.Current;
        var parts = new List<string>();
        for (var i = 0; i < items.Count; i++)
        {
            ct.ThrowIfCancellationRequested();
            var index = i;
            var sub = new JobRunner.Relay(p =>
                progress?.Report((index + Math.Clamp(p, 0, 1)) / items.Count)
            );
            var text =
                Kinds.Of(items[i]) == MediaKind.Pdf
                    ? await ReadPdfAsync(platform, items[i], sub, ct).ConfigureAwait(false)
                    : await ReadImageAsync(platform, items[i], ct).ConfigureAwait(false);
            sub.Report(1);
            if (!string.IsNullOrWhiteSpace(text))
                parts.Add(text.Trim());
        }
        if (parts.Count == 0)
            throw new UserFacingException(
                items.Count == 1 ? "No text found in this file." : "No text found in these files."
            );
        return Join(parts);
    }

    /// <summary>Paragraphs from separate pictures or pages, a blank line apart.</summary>
    public static string Join(IEnumerable<string> parts) =>
        string.Join(
            Environment.NewLine + Environment.NewLine,
            parts.Select(p => p.Trim()).Where(p => p.Length > 0)
        );

    static Task<string> Recognize(IPlatform platform, string image, CancellationToken ct) =>
        platform.RecognizeText(image, ct)
        ?? throw new UserFacingException("Copy Text needs the Windows app.");

    static async Task<string> ReadImageAsync(IPlatform platform, string image, CancellationToken ct)
    {
        try
        {
            return await Recognize(platform, image, ct).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is not (UserFacingException or OperationCanceledException))
        {
            // A format Windows can't decode (AVIF without its extension, an odd TIFF): let ffmpeg make a PNG and try that.
            var tmp = OutputPaths.TempDir();
            try
            {
                var png = Path.Combine(tmp, "page.png");
                await Ffmpeg
                    .RunAsync(["-i", image, "-frames:v", "1"], png, 0, null, ct)
                    .ConfigureAwait(false);
                return await Recognize(platform, png, ct).ConfigureAwait(false);
            }
            finally
            {
                TryDelete(tmp);
            }
        }
    }

    static async Task<string> ReadPdfAsync(
        IPlatform platform,
        string pdf,
        IProgress<double> progress,
        CancellationToken ct
    )
    {
        var tmp = OutputPaths.TempDir();
        try
        {
            var render =
                platform.RenderPdf(
                    pdf,
                    "png",
                    2.0,
                    tmp,
                    new JobRunner.Relay(p => progress.Report(p / 2)),
                    ct
                ) ?? throw new UserFacingException("Copy Text needs the Windows app.");
            var pages = await render.ConfigureAwait(false);
            var texts = new List<string>();
            for (var i = 0; i < pages.Count; i++)
            {
                texts.Add(await Recognize(platform, pages[i], ct).ConfigureAwait(false));
                progress.Report(0.5 + (i + 1.0) / pages.Count / 2);
            }
            return Join(texts);
        }
        finally
        {
            TryDelete(tmp);
        }
    }

    static void TryDelete(string dir)
    {
        try
        {
            Directory.Delete(dir, true);
        }
        catch { }
    }
}
