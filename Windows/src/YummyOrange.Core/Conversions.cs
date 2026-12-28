using System.Formats.Tar;
using System.IO.Compression;
using System.Text;
using System.Text.RegularExpressions;

namespace YummyOrange.Core;

// Stage in the destination directory. A racing writer can win a name, never lose a file.
internal sealed class PendingFile : IDisposable
{
    readonly string target;
    internal string Path { get; }
    public PendingFile(string target)
    {
        this.target = target;
        Path = System.IO.Path.Combine(System.IO.Path.GetDirectoryName(target)!,
            ".yo-" + Guid.NewGuid().ToString("N") + System.IO.Path.GetExtension(target));
    }
    public string Commit()
    {
        if (new FileInfo(Path).Length == 0) throw new UserFacingException("No data to save.");
        File.Move(Path, target, false);
        return target;
    }
    public void Dispose() => Ffmpeg.TryDelete(Path);
}

internal static class Conversions
{
    static readonly string[] ids = ("jpg png heic webp tiff avif gif bmp pdf mp4 mov mkv webm mp3 m4a wav flac ogg opus aiff " +
        "svg wma avi wmv vtt srt txt zip tar gz docx rtf html md odt epub pptx xlsx ods csv tsv ico").Split(' ');

    internal static string Category(string f) => Kinds.Of(f) switch
    {
        MediaKind.Other => Kinds.Ext(f) switch
        {
            "docx" or "doc" or "rtf" or "txt" or "html" or "htm" or "md" or "markdown" or "odt" => "text",
            "pages" or "epub" => "book",
            "xlsx" or "xls" or "ods" or "csv" or "tsv" => "sheet",
            "pptx" or "ppt" or "odp" => "slides",
            "srt" or "vtt" => "subtitle",
            _ => "other"
        },
        MediaKind.Image => "image", MediaKind.Video => "video", MediaKind.Audio => "audio",
        MediaKind.Pdf => "pdf", MediaKind.Archive => "archive", MediaKind.Link => "link", _ => "folder"
    };

    internal static string[] Targets(string f)
    {
        string type = Category(f);
        string source = Kinds.Canonical(Kinds.Ext(f));
        string[] targets = type switch
        {
            "image" => ["jpg","png","heic","webp","tiff","avif","gif","bmp","pdf","pptx"],
            "video" => ["mp4","mov","mkv","webm","gif","mp3","m4a","wma","avi","wmv"],
            "audio" => ["mp3","m4a","wav","flac","ogg","opus","aiff","wma"],
            "link" => ["mp4","mp3","m4a","wav"],
            "pdf" => ["png","jpg","svg","docx","txt","md","epub","pptx","xlsx"],
            "sheet" => ["xlsx","ods","csv","tsv","pdf"],
            "slides" => ["pdf","png","jpg","pptx"],
            "text" => ["pdf","docx","rtf","html","txt","md","odt","epub"],
            "book" => ["pdf","docx","txt","md","html","rtf","epub"],
            "subtitle" => ["vtt","srt","txt"],
            _ => []
        };
        return targets.Where(t => t != source).ToArray();
    }

    static bool OfferArchive(IReadOnlyList<string> items) => Registry.NotLinks(items) &&
        (Category(items[0]) is "folder" or "other" || items.Any(f => Category(f) != Category(items[0])));

    internal static string[] Order(IReadOnlyList<string> files) =>
        [.. Targets(files[0]), "zip", "tar", "gz"];

    public static IEnumerable<Command> Commands()
    {
        foreach (var target in ids)
        {
            bool archive = target is "zip" or "tar" or "gz";
            yield return new Command
            {
                Wheel = Wheel.Convert, Id = target, Title = target == "gz" ? "GZIP" : Converter.Label(target),
                Combines = archive,
                Applies = files => archive ? OfferArchive(files) :
                    files.Count != 0 && files.All(f => Registry.CanConvert(f, target) ||
                       (target == "ico" && Category(f) == "image") || (target == "wav" && Category(f) == "video")),
                Run = (files, _, p, ct) => Run(files, target, p, ct)
            };
        }
    }

    static async Task<IReadOnlyList<string>> Run(IReadOnlyList<string> files, string target, IProgress<double>? p, CancellationToken ct)
    {
        var f = files[0];
        if (target == "zip") return [Archives.Zip(files, p, ct)];
        if (target is "tar" or "gz") return [Archive(files, target, ct)];
        if (target == "pptx" && Category(f) == "image") return [await Office.Slides(files, f, ct)];
        return Category(f) switch
        {
            "link" => await LinkDownload.DownloadAsync(f, target, p, ct),
            "pdf" when target is "png" or "jpg" => await PdfTools.ToImagesAsync(f, target, p, ct),
            "pdf" => await PdfExtras.Convert(f, target, ct),
            "image" or "audio" or "video" => [await Converter.ConvertAsync(f, target, p, ct)],
            "subtitle" => [Subtitles(f, target)],
            _ => await Office.Convert(f, target, ct)
        };
    }

    static string Archive(IReadOnlyList<string> items, string target, CancellationToken ct)
    {
        bool single = items.Count == 1 && File.Exists(items[0]) && target == "gz";
        string name = items.Count > 1 ? "Archive" : Path.GetFileName(Path.TrimEndingDirectorySeparator(items[0]));
        var dir = Path.GetDirectoryName(OutputPaths.Next(items[0], target))!;
        using var output = new PendingFile(OutputPaths.Unique(dir, name, single || target == "tar" ? target : "tar.gz"));
        using (var stream = File.Open(output.Path, FileMode.CreateNew, FileAccess.Write))
        using (var gzip = target == "gz" ? new GZipStream(stream, CompressionLevel.Optimal) : null)
        {
            if (single)
            {
                using var input = File.OpenRead(items[0]);
                input.CopyTo(gzip!);
            }
            else
            {
                using var tar = new TarWriter((Stream?)gzip ?? stream, leaveOpen:true);
                var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                foreach (var raw in items)
                {
                    var path = Path.TrimEndingDirectorySeparator(raw);
                    string original = Path.GetFileName(path), entry = original;
                    if (entry.Length == 0) throw new UserFacingException("Choose a folder inside the drive.");
                    for (int n = 2; !seen.Add(entry); n++) entry = original + " " + n;
                    void Add(string source, string member)
                    {
                        ct.ThrowIfCancellationRequested();
                        if (File.GetAttributes(source).HasFlag(FileAttributes.ReparsePoint)) return;
                        tar.WriteEntry(source, member);
                        if (Directory.Exists(source))
                            foreach (var child in Directory.EnumerateFileSystemEntries(source))
                                Add(child, member + "/" + Path.GetFileName(child));
                    }
                    Add(path, entry);
                }
            }
        }
        ct.ThrowIfCancellationRequested();
        return output.Commit();
    }

    static string Subtitles(string input, string target)
    {
        var text = File.ReadAllText(input).ReplaceLineEndings("\n");
        var output = new StringBuilder(target == "vtt" ? "WEBVTT\n\n" : "");
        int n = 0;
        foreach (var cue in Regex.Split(text, @"\n\s*\n"))
        {
            var lines = cue.Split('\n');
            int i = Array.FindIndex(lines, line => line.Contains("-->"));
            if (i < 0) continue;
            n++;
            if (target == "srt") output.AppendLine(n.ToString());
            if (target != "txt")
                output.AppendLine(Regex.Replace(lines[i], @"(?<=\d)[,.](?=\d{3})", target == "srt" ? "," : "."));
            foreach (var line in lines.Skip(i + 1))
                output.AppendLine(target == "txt" ? Regex.Replace(line, "<[^>]*>", "") : line);
            if (target != "txt") output.AppendLine();
        }
        if (n == 0) throw new UserFacingException("No subtitles found.");
        using var pending = new PendingFile(OutputPaths.Next(input, target));
        File.WriteAllText(pending.Path, output.ToString());
        return pending.Commit();
    }
}
