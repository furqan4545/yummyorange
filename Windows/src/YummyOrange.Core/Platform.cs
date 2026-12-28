namespace YummyOrange.Core;

/// <summary>What only the app can do (Windows APIs, the clipboard, windows). The command line gets a plain version;
/// the Windows app plugs in the real one at startup.</summary>
public interface IPlatform
{
    /// <summary>Renders every page of a PDF into <paramref name="outDir"/> as "png" or "jpg"; returns the files in page order.
    /// Null when this platform can't render PDFs.</summary>
    Task<IReadOnlyList<string>>? RenderPdf(
        string pdf,
        string format,
        double scale,
        string outDir,
        IProgress<double>? progress,
        CancellationToken ct
    );

    /// <summary>Decodes a picture ffmpeg can't read (HEIC on Windows, through the system's codecs) to a PNG. Null when it can't.</summary>
    Task<string?> DecodeImageToPng(string image, string outDir, CancellationToken ct);

    /// <summary>Reads the text in a picture (offline, Windows' built-in text recognition). Null when this platform can't.
    /// The task fails when the picture can't be decoded, and gives "" when there's no text.</summary>
    Task<string>? RecognizeText(string image, CancellationToken ct);

    void CopyText(string text);

    /// <summary>Puts a picture on the clipboard; false when unsupported.</summary>
    bool CopyImage(string image);

    /// <summary>Shows a picture in a small always-on-top window; false when unsupported.</summary>
    bool Float(string image);
}

/// <summary>The command line's platform: no PDF rendering, prints instead of copying.</summary>
public sealed class ConsolePlatform : IPlatform
{
    public Task<IReadOnlyList<string>>? RenderPdf(
        string pdf,
        string format,
        double scale,
        string outDir,
        IProgress<double>? progress,
        CancellationToken ct
    ) => null;

    public Task<string?> DecodeImageToPng(string image, string outDir, CancellationToken ct) =>
        Task.FromResult<string?>(null);

    public Task<string>? RecognizeText(string image, CancellationToken ct) => null;

    public void CopyText(string text) => Console.WriteLine(text);

    public bool CopyImage(string image) => false;

    public bool Float(string image) => false;
}

public static class Platform
{
    public static IPlatform Current { get; set; } = new ConsolePlatform();
}
