using System.Collections.Concurrent;
using System.Globalization;
using System.Text.RegularExpressions;

namespace YummyOrange.Core;

/// <summary>What ffmpeg says about a file: length, picture size, codecs.</summary>
public sealed record MediaInfo(
    double Duration,
    int Width,
    int Height,
    string? VideoCodec,
    string? AudioCodec,
    bool HasAlpha,
    int Rotation
)
{
    public bool HasVideo => VideoCodec != null;
    public bool HasAudio => AudioCodec != null;

    /// <summary>Picture size as shown (after the rotation stored in the file).</summary>
    public (int W, int H) DisplaySize =>
        Math.Abs(Rotation) % 180 == 90 ? (Height, Width) : (Width, Height);
}

public static partial class Ffmpeg
{
    static readonly ConcurrentDictionary<string, HashSet<string>> EncodersByExe = new();

    public static string Exe => ExternalTools.Require("ffmpeg");

    [GeneratedRegex(@"Duration:\s*(\d+):(\d{2}):(\d{2}(?:\.\d+)?)")]
    private static partial Regex DurationRx();

    [GeneratedRegex(
        @"Stream #\d+:\d+.*?: Video: (\w+)[^,]*,\s*([a-z0-9_]+)?.*?(\d{1,5})x(\d{1,5})"
    )]
    private static partial Regex VideoRx();

    [GeneratedRegex(@"Stream #\d+:\d+.*?: Audio: (\w+)")]
    private static partial Regex AudioRx();

    [GeneratedRegex(@"rotation of (-?\d+(?:\.\d+)?) degrees")]
    private static partial Regex RotationRx();

    [GeneratedRegex(@"^\s*[VASFXBD\.]{6}\s+(\S+)", RegexOptions.Multiline)]
    private static partial Regex EncoderRx();

    /// <summary>Reads a file's length, size and codecs from ffmpeg's banner (no ffprobe needed).</summary>
    public static async Task<MediaInfo> ProbeAsync(string path, CancellationToken ct = default)
    {
        var r = await ProcessRunner
            .RunAsync(Exe, ["-hide_banner", "-nostdin", "-i", path], ct)
            .ConfigureAwait(false);
        return ParseInfo(r.StdErr);
    }

    internal static MediaInfo ParseInfo(string banner)
    {
        double duration = 0;
        var d = DurationRx().Match(banner);
        if (d.Success)
            duration =
                int.Parse(d.Groups[1].Value) * 3600
                + int.Parse(d.Groups[2].Value) * 60
                + double.Parse(d.Groups[3].Value, CultureInfo.InvariantCulture);
        string? vcodec = null;
        int w = 0,
            h = 0;
        bool alpha = false;
        foreach (Match m in VideoRx().Matches(banner))
        {
            // Skip cover art when there is a real video stream; keep it for audio files only if nothing else.
            var line = banner[
                m.Index..Math.Min(
                    banner.Length,
                    banner.IndexOf('\n', m.Index) is var nl and >= 0 ? nl : banner.Length
                )
            ];
            var isCover = line.Contains("(attached pic)");
            if (vcodec != null && isCover)
                continue;
            if (isCover && AudioRx().IsMatch(banner))
                continue;
            vcodec = m.Groups[1].Value;
            var pix = m.Groups[2].Value;
            alpha =
                pix.Contains("rgba")
                || pix.Contains("bgra")
                || pix.Contains("argb")
                || pix.Contains("abgr")
                || pix.StartsWith("ya")
                || pix.StartsWith("yuva")
                || pix.Contains("gbrap")
                || pix == "pal8";
            w = int.Parse(m.Groups[3].Value);
            h = int.Parse(m.Groups[4].Value);
            break;
        }
        var a = AudioRx().Match(banner);
        var rot = RotationRx().Match(banner);
        var rotation = rot.Success
            ? (int)Math.Round(double.Parse(rot.Groups[1].Value, CultureInfo.InvariantCulture))
            : 0;
        if (vcodec == null && !a.Success && !d.Success)
            throw new UserFacingException(
                "This file couldn't be read. It may be damaged, or not a picture, video or sound."
            );
        return new MediaInfo(
            duration,
            w,
            h,
            vcodec,
            a.Success ? a.Groups[1].Value : null,
            alpha,
            rotation
        );
    }

    public static async Task<bool> HasEncoderAsync(string name)
    {
        var exe = Exe;
        if (!EncodersByExe.TryGetValue(exe, out var set))
        {
            var r = await ProcessRunner
                .RunAsync(exe, ["-hide_banner", "-encoders"])
                .ConfigureAwait(false);
            set = new HashSet<string>(
                EncoderRx().Matches(r.StdOut).Select(m => m.Groups[1].Value),
                StringComparer.Ordinal
            );
            EncodersByExe[exe] = set;
        }
        return set.Contains(name);
    }

    /// <summary>Runs ffmpeg writing <paramref name="output"/> (the last argument), reporting 0…1 as it goes.
    /// A failed or cancelled run leaves no half-written file behind.</summary>
    public static async Task RunAsync(
        IEnumerable<string> args,
        string output,
        double expectedSeconds,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var all = new List<string>
        {
            "-hide_banner",
            "-nostdin",
            "-y",
            "-progress",
            "pipe:1",
            "-nostats",
        };
        all.AddRange(args);
        using var pending = new PendingFile(output);
        all.Add(pending.Path);
        var r = await ProcessRunner
            .RunAsync(
                Exe,
                all,
                ct,
                onStdOut: line =>
                {
                    if (progress == null || expectedSeconds <= 0)
                        return;
                    if (line.StartsWith("out_time_us=") || line.StartsWith("out_time_ms="))
                    {
                        if (long.TryParse(line.AsSpan(12), out var us) && us > 0)
                            progress.Report(
                                Math.Clamp(us / 1_000_000.0 / expectedSeconds, 0, 0.999)
                            );
                    }
                }
            )
            .ConfigureAwait(false);
        if (r.ExitCode != 0 || !File.Exists(pending.Path) || new FileInfo(pending.Path).Length == 0)
            throw new UserFacingException(Explain(r.StdErr));
        ct.ThrowIfCancellationRequested();
        pending.Commit();
        progress?.Report(1);
    }

    /// <summary>Runs an analysis pass that writes nothing (the first pass of a two-pass encode, loudness scans).</summary>
    public static async Task<ProcessResult> RunNullAsync(
        IEnumerable<string> args,
        CancellationToken ct,
        string? workingDir = null
    )
    {
        var all = new List<string> { "-hide_banner", "-nostdin", "-y" };
        all.AddRange(args);
        all.AddRange(["-f", "null", "-"]);
        var r = await ProcessRunner
            .RunAsync(Exe, all, ct, workingDir: workingDir)
            .ConfigureAwait(false);
        if (r.ExitCode != 0)
            throw new UserFacingException(Explain(r.StdErr));
        return r;
    }

    /// <summary>The last meaningful lines of ffmpeg's complaint, in a sentence.</summary>
    internal static string Explain(string stderr)
    {
        var lines = stderr
            .Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Where(l =>
                !l.StartsWith("Input #")
                && !l.StartsWith("Output #")
                && !l.StartsWith("Stream")
                && !l.StartsWith("Metadata")
                && !l.StartsWith("Duration")
                && !l.StartsWith("encoder")
                && !l.StartsWith("Press [q]")
                && !l.Contains("Conversion failed!")
            )
            .ToList();
        var tail = lines.Count == 0 ? "ffmpeg stopped without saying why." : lines[^1];
        if (tail.Contains("does not contain any stream") || tail.Contains("matches no streams"))
            return "There's nothing of that kind in this file (for example, no sound to save).";
        if (tail.Contains("Invalid data found"))
            return "This file couldn't be read. It may be damaged or in a format ffmpeg doesn't know.";
        if (tail.Contains("Unknown encoder") || tail.Contains("Encoder not found"))
            return "This ffmpeg can't write that format. " + tail;
        return tail.Length > 300 ? tail[..300] + "…" : tail;
    }

    public static void TryDelete(string path)
    {
        try
        {
            if (File.Exists(path))
                File.Delete(path);
        }
        catch { }
    }
}
