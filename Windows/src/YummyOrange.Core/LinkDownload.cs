using System.Globalization;
using System.Text.RegularExpressions;

namespace YummyOrange.Core;

/// <summary>Saves a video or its sound from a link (YouTube, X, Instagram, TikTok, Vimeo… anything yt-dlp knows) into Downloads.</summary>
public static partial class LinkDownload
{
    public static readonly string[] Targets = ["mp4", "mp3", "m4a", "wav"];

    [GeneratedRegex(@"\[download\]\s+(\d+(?:\.\d+)?)%")]
    private static partial Regex PercentRx();

    internal static List<string> Arguments(
        string url,
        string target,
        string outDir,
        string? ffmpegDir
    )
    {
        var args = new List<string>
        {
            "--no-playlist",
            "--newline",
            "--no-colors",
            "--progress",
            "--windows-filenames",
            "--no-mtime",
            "--no-simulate",
            "--print",
            "after_move:filepath",
            "-P",
            outDir,
            "-o",
            "%(title).120B [%(id)s].%(ext)s",
        };
        if (ffmpegDir != null)
            args.AddRange(["--ffmpeg-location", ffmpegDir]);
        if (target == "mp4")
            args.AddRange([
                "-f",
                "bv*[vcodec^=avc1]+ba[ext=m4a]/bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/bv*+ba/b",
                "--merge-output-format",
                "mp4",
                "--remux-video",
                "mp4",
            ]);
        else
            args.AddRange(["-f", "ba/b", "-x", "--audio-format", target, "--audio-quality", "0"]);
        args.Add("--");
        args.Add(url);
        return args;
    }

    public static async Task<IReadOnlyList<string>> DownloadAsync(
        string url,
        string target,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (!Kinds.IsLink(url))
            throw new UserFacingException("That isn't a web link.");
        var ytdlp = ExternalTools.Require("yt-dlp");
        var ffmpeg = ExternalTools.Require("ffmpeg");
        var outDir = OutputPaths.Downloads;
        var args = Arguments(url, target, outDir, Path.GetDirectoryName(ffmpeg));
        // yt-dlp downloads video and sound separately: count both halves of the bar.
        var part = 0;
        double last = 0;
        var r = await ProcessRunner
            .RunAsync(
                ytdlp,
                args,
                ct,
                onStdOut: line =>
                {
                    var m = PercentRx().Match(line);
                    if (!m.Success || progress == null)
                        return;
                    var p = double.Parse(m.Groups[1].Value, CultureInfo.InvariantCulture) / 100;
                    if (p + 0.2 < last)
                        part = Math.Min(part + 1, 1);
                    last = p;
                    progress.Report(Math.Min(0.98, target == "mp4" ? (part + p) / 2 : p * 0.9));
                }
            )
            .ConfigureAwait(false);
        var files = r
            .StdOut.Split(
                '\n',
                StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries
            )
            .Where(l => !l.StartsWith('[') && File.Exists(l))
            .Distinct()
            .ToList();
        if (r.ExitCode != 0 || files.Count == 0)
        {
            var err =
                r.StdErr.Split(
                        '\n',
                        StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries
                    )
                    .LastOrDefault(l => l.StartsWith("ERROR"))
                ?? "yt-dlp couldn't save this link.";
            if (err.Contains("Unsupported URL"))
                err = "This site isn't supported for saving videos.";
            else if (err.Contains("Sign in") || err.Contains("login") || err.Contains("private"))
                err = "This video is private or needs a sign-in, so it can't be saved.";
            throw new UserFacingException(err.Replace("ERROR: ", ""));
        }
        progress?.Report(1);
        return files;
    }
}
