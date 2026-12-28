namespace YummyOrange.Core;

/// <summary>What a dropped item is, decided by its extension (or by being a web link).</summary>
public enum MediaKind
{
    Image,
    Video,
    Audio,
    Pdf,
    Archive,
    Folder,
    Link,
    Other,
}

public static class Kinds
{
    static readonly HashSet<string> Images = Set(
        "jpg",
        "jpeg",
        "jpe",
        "jfif",
        "png",
        "webp",
        "gif",
        "bmp",
        "dib",
        "tif",
        "tiff",
        "heic",
        "heif",
        "avif",
        "ico",
        "tga",
        "jxl",
        "jp2",
        "ppm",
        "pgm",
        "pbm",
        "qoi",
        "psd",
        "dds", "svg", "dng", "cr2", "nef", "arw", "raf", "orf", "rw2"
    );
    static readonly HashSet<string> Videos = Set(
        "mp4",
        "m4v",
        "mov",
        "qt",
        "mkv",
        "webm",
        "avi",
        "wmv",
        "asf",
        "flv",
        "mpg",
        "mpeg",
        "ts",
        "mts",
        "m2ts",
        "3gp",
        "3g2",
        "ogv",
        "vob",
        "divx",
        "f4v"
    );
    static readonly HashSet<string> Audios = Set(
        "mp3",
        "m4a",
        "aac",
        "wav",
        "flac",
        "ogg",
        "oga",
        "opus",
        "wma",
        "aif",
        "aiff",
        "alac",
        "amr",
        "ape",
        "wv",
        "mka",
        "ac3",
        "mid",
        "caf"
    );
    static readonly HashSet<string> Archives = Set(
        "zip",
        "tar",
        "tgz",
        "gz",
        "7z",
        "rar",
        "bz2",
        "xz",
        "tbz2",
        "txz"
    );

    static HashSet<string> Set(params string[] items) =>
        new(items, StringComparer.OrdinalIgnoreCase);

    /// <summary>Lowercase extension without the dot ("" when there is none). ".tar.gz" counts as "tgz".</summary>
    public static string Ext(string path)
    {
        if (IsLink(path))
            return "";
        var name = Path.GetFileName(path).ToLowerInvariant();
        if (name.EndsWith(".tar.gz"))
            return "tgz";
        if (name.EndsWith(".tar.bz2"))
            return "tbz2";
        if (name.EndsWith(".tar.xz"))
            return "txz";
        var ext = Path.GetExtension(name);
        return ext.Length > 1 ? ext[1..] : "";
    }

    public static bool IsLink(string item) =>
        item.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
        || item.StartsWith("https://", StringComparison.OrdinalIgnoreCase);

    // Applies predicates are synchronous and can share one stat per path within a menu build.
    [ThreadStatic] static Dictionary<string, MediaKind>? known;
    sealed class Cache : IDisposable { public void Dispose() => known = null; }
    internal static IDisposable Scope() { known = new(StringComparer.OrdinalIgnoreCase); return new Cache(); }
    public static MediaKind Of(string item)
    {
        if (known == null) return Classify(item);
        if (!known.TryGetValue(item, out var kind)) known[item] = kind = Classify(item);
        return kind;
    }
    static MediaKind Classify(string item)
    {
        if (IsLink(item))
            return MediaKind.Link;
        if (Directory.Exists(item))
            return MediaKind.Folder;
        var ext = Ext(item);
        if (ext == "pdf")
            return MediaKind.Pdf;
        if (Images.Contains(ext))
            return MediaKind.Image;
        if (Videos.Contains(ext))
            return MediaKind.Video;
        if (Audios.Contains(ext))
            return MediaKind.Audio;
        if (Archives.Contains(ext))
            return MediaKind.Archive;
        return MediaKind.Other;
    }

    public static bool All(IReadOnlyList<string> items, MediaKind kind) =>
        items.Count > 0 && items.All(i => Of(i) == kind);

    public static bool All(IReadOnlyList<string> items, params MediaKind[] kinds) =>
        items.Count > 0 && items.All(i => kinds.Contains(Of(i)));

    /// <summary>The one kind every item shares, or null for a mixed selection.</summary>
    public static MediaKind? Common(IReadOnlyList<string> items)
    {
        if (items.Count == 0)
            return null;
        var first = Of(items[0]);
        return items.All(i => Of(i) == first) ? first : null;
    }

    /// <summary>Normalizes an extension to the id we use for it ("jpeg" → "jpg").</summary>
    public static string Canonical(string ext) =>
        ext.ToLowerInvariant() switch
        {
            "jpeg" or "jpe" or "jfif" => "jpg",
            "tif" => "tiff",
            "dib" => "bmp",
            "heif" => "heic",
            "aif" => "aiff",
            "qt" => "mov",
            "oga" => "ogg",
            var e => e,
        };

    /// <summary>Pulls a web link out of text a browser hands over when a link is dragged (may hold a title line, or be a .url file).</summary>
    public static string? LinkFromText(string? text)
    {
        if (string.IsNullOrWhiteSpace(text))
            return null;
        foreach (var raw in text.Split('\n', '\r', '\0'))
        {
            var line = raw.Trim();
            if (line.StartsWith("URL=", StringComparison.OrdinalIgnoreCase))
                line = line[4..];
            if (
                IsLink(line)
                && Uri.TryCreate(line, UriKind.Absolute, out var uri)
                && !line.Contains(' ')
            )
                return uri.ToString();
        }
        return null;
    }
}
