using System.Globalization;
using System.Text.RegularExpressions;

namespace YummyOrange.Core;

/// <summary>Tools for pictures, videos and sounds. Each writes a new file next to the original.</summary>
public static partial class MediaTools
{
    // MARK: compress

    public static async Task<string> CompressAsync(
        string input,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var kind = Kinds.Of(input);
        string output;
        if (kind == MediaKind.Pdf)
        {
            try { return await PdfTools.CompressAsync(input, ct).ConfigureAwait(false); }
            catch (UserFacingException) when (new FileInfo(input).Length > 1_000_000)
            {
                using var probe = UglyToad.PdfPig.PdfDocument.Open(input);
                if (probe.GetPages().Any(page => page.Letters.Count != 0)) throw;
                return await PdfExtras.Raster(input, (long)(new FileInfo(input).Length * .95),ct);
            }
        }
        if (kind == MediaKind.Image)
        {
            using var img = await Converter.OpenImageAsync(input, ct).ConfigureAwait(false);
            var ext = Kinds.Canonical(Kinds.Ext(input));
            List<string> args = ["-i", img.Path];
            switch (ext)
            {
                case "png":
                    output = OutputPaths.Next(input, "png", "compressed");
                    args.AddRange([
                        "-filter_complex",
                        "split[a][b];[a]palettegen=max_colors=256:reserve_transparent=1:stats_mode=single[p];[b][p]paletteuse=dither=sierra2_4a:alpha_threshold=128",
                        "-frames:v",
                        "1",
                    ]);
                    break;
                case "webp":
                    output = OutputPaths.Next(input, "webp", "compressed");
                    args.AddRange(["-c:v", "libwebp", "-quality", "70", "-frames:v", "1"]);
                    break;
                default:
                    output = OutputPaths.Next(input, "jpg", "compressed");
                    var jpg = await Converter.ImageArgsAsync("jpg", img.Info).ConfigureAwait(false);
                    jpg[jpg.IndexOf("-q:v") + 1] = "6";
                    args.AddRange(jpg);
                    break;
            }
            await Ffmpeg.RunAsync(args, output, 0, progress, ct).ConfigureAwait(false);
            return KeepIfSmaller(input, output);
        }
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (kind == MediaKind.Video)
        {
            if (!info.HasVideo)
                throw new UserFacingException($"{Path.GetFileName(input)} has no picture.");
            output = OutputPaths.Next(input, "mp4", "compressed");
            List<string> args =
            [
                "-i",
                input,
                "-map",
                "0:v:0",
                "-map",
                "0:a:0?",
                "-vf",
                "scale=-2:'min(1080,trunc(ih/2)*2)'",
                "-c:v",
                "libx264",
                "-preset",
                "medium",
                "-crf",
                "28",
                "-pix_fmt",
                "yuv420p",
                "-c:a",
                "aac",
                "-b:a",
                "128k",
                "-movflags",
                "+faststart",
            ];
            await Ffmpeg.RunAsync(args, output, info.Duration, progress, ct).ConfigureAwait(false);
            return KeepIfSmaller(input, output);
        }
        if (kind == MediaKind.Audio)
        {
            if (!info.HasAudio)
                throw new UserFacingException($"{Path.GetFileName(input)} has no sound.");
            var ext = Kinds.Canonical(Kinds.Ext(input));
            var (container, kbps) = ext switch
            {
                "mp3" => ("mp3", 128),
                "ogg" => ("ogg", 112),
                "opus" => ("opus", 64),
                "wma" => ("wma", 128),
                _ => ("m4a", ext is "m4a" or "aac" ? 128 : 192),
            };
            output = OutputPaths.Next(input, container, "compressed");
            List<string> args =
            [
                "-i",
                input,
                "-map",
                "0:a:0",
                "-vn",
                .. Converter.AudioCodecArgs(container, kbps),
                .. Converter.ContainerArgs(container),
            ];
            await Ffmpeg.RunAsync(args, output, info.Duration, progress, ct).ConfigureAwait(false);
            return KeepIfSmaller(input, output);
        }
        throw new UserFacingException($"{Path.GetFileName(input)} can't be compressed.");
    }

    /// <summary>A "compressed" file that came out bigger helps no one: remove it and say so.</summary>
    static string KeepIfSmaller(string input, string output)
    {
        if (new FileInfo(output).Length >= new FileInfo(input).Length)
        {
            Ffmpeg.TryDelete(output);
            throw new UserFacingException(
                $"{Path.GetFileName(input)} is already about as small as it gets."
            );
        }
        return output;
    }

    // MARK: compress to a size

    [GeneratedRegex(@"^\s*(\d+(?:[.,]\d+)?)\s*([kmg]?)i?b?\s*$", RegexOptions.IgnoreCase)]
    private static partial Regex SizeRx();

    /// <summary>Reads "25 MB", "500kb", "1.5 GB", "8" (MB) as bytes.</summary>
    public static long? ParseSize(string? text)
    {
        if (text == null)
            return null;
        var m = SizeRx().Match(text);
        if (!m.Success)
            return null;
        var n = double.Parse(m.Groups[1].Value.Replace(',', '.'), CultureInfo.InvariantCulture);
        var mult = m.Groups[2].Value.ToLowerInvariant() switch
        {
            "k" => 1024.0,
            "g" => 1024.0 * 1024 * 1024,
            _ => 1024.0 * 1024,
        };
        var bytes = n * mult;
        return bytes >= 1024 ? (long)bytes : null;
    }

    public static string FormatSize(long bytes) =>
        bytes switch
        {
            >= 1024L * 1024 * 1024 => (bytes / 1024.0 / 1024 / 1024).ToString(
                "0.#",
                CultureInfo.InvariantCulture
            ) + " GB",
            >= 1024L * 1024 => (bytes / 1024.0 / 1024).ToString("0.#", CultureInfo.InvariantCulture)
                + " MB",
            _ => Math.Max(1, bytes / 1024) + " KB",
        };

    /// <summary>A sensible target: about a quarter of the file, at least 100 KB.</summary>
    public static string DefaultTarget(string input)
    {
        long len = 0;
        try
        {
            len = new FileInfo(input).Length;
        }
        catch { }
        return FormatSize(Math.Max(100 * 1024, len / 4));
    }

    public static async Task<string> CompressToAsync(
        string input,
        long targetBytes,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var kind = Kinds.Of(input);
        if (kind == MediaKind.Image)
            return await CompressImageToAsync(input, targetBytes, progress, ct)
                .ConfigureAwait(false);
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (info.Duration <= 0)
            throw new UserFacingException(
                "This file's length is unknown, so it can't be fitted to a size."
            );
        // kbit/s that fit, with ~4% left for the container.
        var totalKbps = targetBytes * 8 / 1024.0 * 0.96 / info.Duration;
        if (kind == MediaKind.Audio || !info.HasVideo)
        {
            // Leave room for the container's own few kilobytes.
            var kbps = (int)
                Math.Clamp((targetBytes - 4096) * 8 / 1024.0 * 0.96 / info.Duration, 8, 320);
            var container = Kinds.Canonical(Kinds.Ext(input)) == "mp3" ? "mp3" : "m4a";
            var output = OutputPaths.Next(input, container, FormatSize(targetBytes));
            await Ffmpeg
                .RunAsync(
                    [
                        "-i",
                        input,
                        "-map",
                        "0:a:0",
                        "-vn",
                        .. Converter.AudioCodecArgs(container, kbps),
                        .. Converter.ContainerArgs(container),
                    ],
                    output,
                    info.Duration,
                    progress,
                    ct
                )
                .ConfigureAwait(false);
            return output;
        }
        var outPath = OutputPaths.Next(input, "mp4", FormatSize(targetBytes));
        await FitVideoAsync(input, info, targetBytes, outPath, progress, ct).ConfigureAwait(false);
        return outPath;
    }

    /// <summary>Two-pass H.264/AAC MP4 at or under <paramref name="limitBytes"/>, at a picture size that suits the bitrate.
    /// Checked afterwards: encoders don't land exactly, so an overshoot gets one tighter try.</summary>
    internal static async Task FitVideoAsync(
        string input,
        MediaInfo info,
        long limitBytes,
        string outPath,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var target = limitBytes * 97 / 100;
        for (var attempt = 0; ; attempt++)
        {
            await TwoPassAsync(input, info, target, outPath, progress, ct).ConfigureAwait(false);
            var size = new FileInfo(outPath).Length;
            if (size <= limitBytes)
                return;
            Ffmpeg.TryDelete(outPath);
            if (attempt == 1)
                throw new UserFacingException(
                    $"{Path.GetFileName(input)} can't get under {FormatSize(limitBytes)}. Try a bigger size, or trim it first."
                );
            target = (long)(target * (double)limitBytes / size * 0.92);
        }
    }

    static async Task TwoPassAsync(
        string input,
        MediaInfo info,
        long targetBytes,
        string outPath,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (info.Duration <= 0)
            throw new UserFacingException(
                "This file's length is unknown, so it can't be fitted to a size."
            );
        var totalKbps = targetBytes * 8 / 1024.0 * 0.96 / info.Duration;
        var audioKbps = info.HasAudio
            ? (
                totalKbps > 600 ? 128
                : totalKbps > 200 ? 96
                : 48
            )
            : 0;
        var videoKbps = (int)(totalKbps - audioKbps);
        if (videoKbps < 40)
            throw new UserFacingException(
                $"{FormatSize(targetBytes)} is too small for {TimeText.Format(info.Duration)} of video. Try a bigger size, or trim it first."
            );
        // Smaller targets look better at a smaller picture.
        var maxH =
            videoKbps < 400 ? 480
            : videoKbps < 1200 ? 720
            : 1080;
        var tmp = OutputPaths.TempDir();
        try
        {
            var log = Path.Combine(tmp, "pass");
            List<string> video =
            [
                "-map",
                "0:v:0",
                "-vf",
                $"scale=-2:'min({maxH},trunc(ih/2)*2)'",
                "-c:v",
                "libx264",
                "-preset",
                "medium",
                "-b:v",
                $"{videoKbps}k",
                "-pix_fmt",
                "yuv420p",
                "-passlogfile",
                log,
            ];
            progress?.Report(0.01);
            await Ffmpeg
                .RunNullAsync(["-i", input, .. video, "-pass", "1", "-an"], ct, tmp)
                .ConfigureAwait(false);
            progress?.Report(0.5);
            var second = new JobRunner.Relay(p => progress?.Report(0.5 + p / 2));
            List<string> pass2 = ["-i", input, .. video, "-pass", "2"];
            if (info.HasAudio)
                pass2.AddRange(["-map", "0:a:0", "-c:a", "aac", "-b:a", $"{audioKbps}k"]);
            pass2.AddRange(["-movflags", "+faststart"]);
            await Ffmpeg.RunAsync(pass2, outPath, info.Duration, second, ct).ConfigureAwait(false);
        }
        finally
        {
            OutputPaths.TryDeleteDir(tmp);
        }
    }

    /// <summary>Finds the best JPEG quality that fits (a few quick tries), shrinking the picture if even the lowest doesn't.</summary>
    static async Task<string> CompressImageToAsync(
        string input,
        long targetBytes,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var output = OutputPaths.Next(input, "jpg", FormatSize(targetBytes));
        await FitImageAsync(input, targetBytes, output, null, progress, ct).ConfigureAwait(false);
        return output;
    }

    /// <summary>The best-quality JPEG under <paramref name="targetBytes"/>, written to <paramref name="output"/>.
    /// <paramref name="startFilter"/> (a scale, say) is applied before any further shrinking.</summary>
    internal static async Task FitImageAsync(
        string input,
        long targetBytes,
        string output,
        string? startFilter,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        using var img = await Converter.OpenImageAsync(input, ct).ConfigureAwait(false);
        var tmp = OutputPaths.TempDir();
        try
        {
            string? best = null;
            var scale = 1.0;
            for (var round = 0; round < 6 && best == null; round++, scale *= 0.7)
            {
                int lo = 2,
                    hi = 31;
                while (lo <= hi)
                {
                    var q = (lo + hi) / 2;
                    var candidate = Path.Combine(tmp, $"s{round}q{q}.jpg");
                    var shrink =
                        scale < 1
                            ? $"scale=trunc(iw*{scale.ToString("0.###", CultureInfo.InvariantCulture)}):-1"
                            : null;
                    var filter =
                        startFilter != null && shrink != null
                            ? startFilter + "," + shrink
                            : startFilter ?? shrink;
                    var args = await Converter
                        .ImageArgsAsync("jpg", img.Info, extraFilter: filter)
                        .ConfigureAwait(false);
                    var qi = args.IndexOf("-q:v");
                    args[qi + 1] = q.ToString(CultureInfo.InvariantCulture);
                    await Ffmpeg
                        .RunAsync(["-i", img.Path, .. args], candidate, 0, null, ct)
                        .ConfigureAwait(false);
                    if (new FileInfo(candidate).Length <= targetBytes)
                    {
                        best = candidate;
                        hi = q - 1;
                    }
                    else
                        lo = q + 1;
                }
                progress?.Report(Math.Min(0.95, (round + 1) / 6.0));
            }
            if (best == null)
                throw new UserFacingException(
                    $"{Path.GetFileName(input)} can't get down to {FormatSize(targetBytes)}."
                );
            File.Copy(best, output);
            progress?.Report(1);
        }
        finally
        {
            OutputPaths.TryDeleteDir(tmp);
        }
    }

    // MARK: trim, speed

    public static async Task<string> TrimAsync(
        string input,
        double start,
        double? end,
        bool fast,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        var stop =
            end is double e && e > 0
                ? Math.Min(e, info.Duration > 0 ? info.Duration : e)
                : info.Duration;
        if (start < 0)
            start = 0;
        if (stop <= start)
            throw new UserFacingException("The end has to come after the start.");
        var container = Converter.SameOrDefault(input);
        var output = OutputPaths.Next(input, container, "trimmed");
        List<string> args =
        [
            "-ss",
            TimeText.Ff(start),
            "-i",
            input,
            "-t",
            TimeText.Ff(stop - start),
        ];
        if (fast)
            args.AddRange(["-map", "0", "-c", "copy", "-avoid_negative_ts", "make_zero"]);
        else
            args.AddRange(EncodeSame(info, container));
        args.AddRange(Converter.ContainerArgs(container));
        await Ffmpeg.RunAsync(args, output, stop - start, progress, ct).ConfigureAwait(false);
        return output;
    }

    /// <summary>Re-encode settings for writing the same kind of file back out.</summary>
    internal static List<string> EncodeSame(
        MediaInfo info,
        string container,
        string? videoFilter = null,
        string? audioFilter = null
    )
    {
        var args = new List<string>();
        var isAudioContainer =
            container
            is "mp3"
                or "m4a"
                or "wav"
                or "flac"
                or "ogg"
                or "opus"
                or "wma"
                or "aiff"
                or "aac";
        if (info.HasVideo && !isAudioContainer)
        {
            args.AddRange(["-map", "0:v:0"]);
            var vf =
                videoFilter == null
                    ? "scale=trunc(iw/2)*2:trunc(ih/2)*2"
                    : videoFilter + ",scale=trunc(iw/2)*2:trunc(ih/2)*2";
            args.AddRange(["-vf", vf]);
            args.AddRange(Converter.VideoCodecArgs(container));
        }
        else
            args.Add("-vn");
        if (info.HasAudio)
        {
            args.AddRange(["-map", "0:a:0"]);
            if (audioFilter != null)
                args.AddRange(["-af", audioFilter]);
            args.AddRange(Converter.AudioCodecArgs(container));
        }
        return args;
    }

    /// <summary>atempo takes 0.5…2 per step, so bigger changes chain several.</summary>
    internal static string TempoChain(double factor)
    {
        var parts = new List<string>();
        var f = factor;
        while (f > 2.0)
        {
            parts.Add("atempo=2.0");
            f /= 2.0;
        }
        while (f < 0.5)
        {
            parts.Add("atempo=0.5");
            f /= 0.5;
        }
        parts.Add("atempo=" + f.ToString("0.#####", CultureInfo.InvariantCulture));
        return string.Join(",", parts);
    }

    public static async Task<string> SpeedAsync(
        string input,
        double factor,
        IProgress<double>? progress,
        CancellationToken ct, bool keepPitch = true
    )
    {
        if (factor is <= 0.05 or > 100 || !double.IsFinite(factor))
            throw new UserFacingException("Pick a speed between 0.1× and 100×.");
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        var container = Converter.SameOrDefault(input);
        var label = factor.ToString("0.##", CultureInfo.InvariantCulture) + "x";
        var output = OutputPaths.Next(input, container, label);
        var vf = "setpts=PTS/" + factor.ToString("0.#####", CultureInfo.InvariantCulture);
        var args = new List<string> { "-i", input };
        args.AddRange(EncodeSame(info, container, vf, keepPitch ? TempoChain(factor) : $"aresample=48000,asetrate={Math.Round(48000 * factor)},aresample=48000"));
        args.AddRange(Converter.ContainerArgs(container));
        await Ffmpeg
            .RunAsync(args, output, info.Duration / factor, progress, ct)
            .ConfigureAwait(false);
        return output;
    }

    // MARK: resize, rotate, grayscale

    [GeneratedRegex(@"^\s*(\d+(?:[.,]\d+)?)\s*%\s*$")]
    private static partial Regex PercentRx();

    [GeneratedRegex(@"^\s*(\d+)\s*(?:px)?\s*$", RegexOptions.IgnoreCase)]
    private static partial Regex WidthRx();

    [GeneratedRegex(@"^\s*(\d+)\s*[x×*]\s*(\d+)\s*$")]
    private static partial Regex BoxRx();

    /// <summary>"50%", "1280" (width) or "1920x1080" (fit inside) as an ffmpeg scale filter. Videos keep even sides.</summary>
    public static string ScaleFilter(string size, bool video)
    {
        var even = video ? ",scale=trunc(iw/2)*2:trunc(ih/2)*2" : "";
        var m = PercentRx().Match(size);
        if (m.Success)
        {
            var p =
                double.Parse(m.Groups[1].Value.Replace(',', '.'), CultureInfo.InvariantCulture)
                / 100;
            if (p <= 0 || p > 10)
                throw new UserFacingException("Pick a size between 1% and 1000%.");
            var ps = p.ToString("0.####", CultureInfo.InvariantCulture);
            return $"scale=trunc(iw*{ps}):trunc(ih*{ps}):flags=lanczos" + even;
        }
        m = WidthRx().Match(size);
        if (m.Success)
        {
            var w = int.Parse(m.Groups[1].Value);
            if (w is < 2 or > 16384)
                throw new UserFacingException("Pick a width between 2 and 16384 pixels.");
            return $"scale={w}:{(video ? -2 : -1)}:flags=lanczos";
        }
        m = BoxRx().Match(size);
        if (m.Success)
        {
            var w = int.Parse(m.Groups[1].Value);
            var h = int.Parse(m.Groups[2].Value);
            if (w is < 2 or > 16384 || h is < 2 or > 16384)
                throw new UserFacingException("Pick sizes between 2 and 16384 pixels.");
            return $"scale={w}:{h}:force_original_aspect_ratio=decrease:flags=lanczos" + even;
        }
        throw new UserFacingException("Write a size like 50%, 1280 or 1920x1080.");
    }

    public static Task<string> ResizeAsync(
        string input,
        string size,
        IProgress<double>? progress,
        CancellationToken ct
    ) =>
        FilterAsync(
            input,
            ScaleFilter(size, Kinds.Of(input) == MediaKind.Video),
            "resized",
            progress,
            ct
        );

    public static Task<string> RotateAsync(
        string input,
        IProgress<double>? progress,
        CancellationToken ct
    ) => FilterAsync(input, "transpose=1", "rotated", progress, ct);

    public static Task<string> GrayscaleAsync(
        string input,
        IProgress<double>? progress,
        CancellationToken ct
    ) => FilterAsync(input, "hue=s=0", "gray", progress, ct);

    /// <summary>Applies a picture filter to an image or video, keeping its format.</summary>
    static async Task<string> FilterAsync(
        string input,
        string filter,
        string label,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (Kinds.Of(input) == MediaKind.Image)
        {
            using var img = await Converter.OpenImageAsync(input, ct).ConfigureAwait(false);
            var ext = Kinds.Canonical(Kinds.Ext(input));
            var target = Converter.ImageTargets.Contains(ext) && ext is not ("pdf" or "heic") ? ext : "png";
            var output = OutputPaths.Next(input, target, label);
            var args = await Converter
                .ImageArgsAsync(target, img.Info, animated: ext == "gif", extraFilter: filter)
                .ConfigureAwait(false);
            await Ffmpeg
                .RunAsync(["-i", img.Path, .. args], output, 0, progress, ct)
                .ConfigureAwait(false);
            return output;
        }
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (!info.HasVideo)
            throw new UserFacingException($"{Path.GetFileName(input)} has no picture.");
        var container = Converter.SameOrDefault(input);
        var outPath = OutputPaths.Next(input, container, label);
        await Ffmpeg
            .RunAsync(
                [
                    "-i",
                    input,
                    .. EncodeSame(info, container, filter),
                    .. Converter.ContainerArgs(container),
                ],
                outPath,
                info.Duration,
                progress,
                ct
            )
            .ConfigureAwait(false);
        return outPath;
    }

    // MARK: mute, snapshot, normalize, strip metadata

    public static async Task<string> MuteAsync(
        string input,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (!info.HasVideo)
            throw new UserFacingException($"{Path.GetFileName(input)} has no picture to keep.");
        var container = Converter.SameOrDefault(input);
        var output = OutputPaths.Next(input, container, "muted");
        await Ffmpeg
            .RunAsync(
                [
                    "-i",
                    input,
                    "-map",
                    "0:v:0",
                    "-c",
                    "copy",
                    "-an",
                    .. Converter.ContainerArgs(container),
                ],
                output,
                info.Duration,
                progress,
                ct
            )
            .ConfigureAwait(false);
        return output;
    }

    public static async Task<string> SnapshotAsync(
        string input,
        double? at,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (!info.HasVideo)
            throw new UserFacingException($"{Path.GetFileName(input)} has no picture.");
        var t = at ?? info.Duration / 2;
        if (info.Duration > 0)
            t = Math.Clamp(t, 0, Math.Max(0, info.Duration - 0.05));
        var output = OutputPaths.Next(
            input,
            "png",
            "frame at " + t.ToString("0.#", CultureInfo.InvariantCulture) + "s"
        );
        await Ffmpeg
            .RunAsync(
                ["-ss", TimeText.Ff(t), "-i", input, "-frames:v", "1", "-update", "1"],
                output,
                0,
                progress,
                ct
            )
            .ConfigureAwait(false);
        return output;
    }

    public static async Task<string> NormalizeAsync(
        string input,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (!info.HasAudio)
            throw new UserFacingException($"{Path.GetFileName(input)} has no sound.");
        var container = Converter.SameOrDefault(input);
        var output = OutputPaths.Next(input, container, "normalized");
        var args = new List<string> { "-i", input };
        args.AddRange(
            EncodeSame(
                info,
                container,
                audioFilter: "loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000"
            )
        );
        args.AddRange(Converter.ContainerArgs(container));
        await Ffmpeg.RunAsync(args, output, info.Duration, progress, ct).ConfigureAwait(false);
        return output;
    }

    /// <summary>A copy without the hidden details (location, camera, dates, titles).</summary>
    public static async Task<string> StripMetadataAsync(
        string input,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (Kinds.Of(input) == MediaKind.Image)
        {
            using var img = await Converter.OpenImageAsync(input, ct).ConfigureAwait(false);
            var ext = Kinds.Canonical(Kinds.Ext(input));
            var target = Converter.ImageTargets.Contains(ext) && ext != "pdf" ? ext : "png";
            var output = OutputPaths.Next(input, target, "clean");
            var args = await Converter
                .ImageArgsAsync(target, img.Info, animated: ext == "gif")
                .ConfigureAwait(false);
            await Ffmpeg
                .RunAsync(["-i", img.Path, "-map_metadata", "-1", .. args], output, 0, progress, ct)
                .ConfigureAwait(false);
            return output;
        }
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        var container = Converter.SameOrDefault(input);
        var outPath = OutputPaths.Next(input, container, "clean");
        List<string> copy =
        [
            "-i",
            input,
            "-map",
            "0:v?",
            "-map",
            "0:a?",
            "-map_metadata",
            "-1",
            "-map_chapters",
            "-1",
            "-c",
            "copy",
            .. Converter.ContainerArgs(container),
        ];
        try
        {
            await Ffmpeg.RunAsync(copy, outPath, info.Duration, progress, ct).ConfigureAwait(false);
        }
        catch (UserFacingException)
        {
            await Ffmpeg
                .RunAsync(
                    [
                        "-i",
                        input,
                        "-map_metadata",
                        "-1",
                        "-map_chapters",
                        "-1",
                        .. EncodeSame(info, container),
                        .. Converter.ContainerArgs(container),
                    ],
                    outPath,
                    info.Duration,
                    progress,
                    ct
                )
                .ConfigureAwait(false);
        }
        return outPath;
    }

    // MARK: merge

    /// <summary>Joins videos (or sounds) one after another. Videos are fitted to the first one's picture size.</summary>
    public static async Task<string> MergeAsync(
        IReadOnlyList<string> inputs,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (inputs.Count < 2)
            throw new UserFacingException("Drop two or more files to merge them.");
        var infos = new List<MediaInfo>();
        foreach (var i in inputs)
            infos.Add(await Ffmpeg.ProbeAsync(i, ct).ConfigureAwait(false));
        var total = infos.Sum(i => i.Duration);
        var allVideo =
            infos.All(i => i.HasVideo) && inputs.All(i => Kinds.Of(i) == MediaKind.Video);
        var args = new List<string>();
        foreach (var i in inputs)
            args.AddRange(["-i", i]);
        var graph = new System.Text.StringBuilder();
        string output;
        if (allVideo)
        {
            var (w0, h0) = infos[0].DisplaySize;
            int w = Math.Max(2, w0 / 2 * 2),
                h = Math.Max(2, h0 / 2 * 2);
            for (var n = 0; n < inputs.Count; n++)
            {
                graph.Append(
                    $"[{n}:v:0]scale={w}:{h}:force_original_aspect_ratio=decrease,pad={w}:{h}:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30,format=yuv420p[v{n}];"
                );
                if (infos[n].HasAudio)
                    graph.Append($"[{n}:a:0]aresample=48000,aformat=channel_layouts=stereo[a{n}];");
                else
                    graph.Append(
                        $"anullsrc=r=48000:cl=stereo,atrim=duration={TimeText.Ff(Math.Max(0.1, infos[n].Duration))}[a{n}];"
                    );
            }
            for (var n = 0; n < inputs.Count; n++)
                graph.Append($"[v{n}][a{n}]");
            graph.Append($"concat=n={inputs.Count}:v=1:a=1[v][a]");
            output = OutputPaths.Next(inputs[0], "mp4", "merged");
            args.AddRange([
                "-filter_complex",
                graph.ToString(),
                "-map",
                "[v]",
                "-map",
                "[a]",
                .. Converter.VideoCodecArgs("mp4"),
                .. Converter.AudioCodecArgs("mp4"),
                "-movflags",
                "+faststart",
            ]);
        }
        else
        {
            if (!infos.All(i => i.HasAudio))
                throw new UserFacingException("Every file needs sound to merge them as audio.");
            for (var n = 0; n < inputs.Count; n++)
                graph.Append($"[{n}:a:0]aresample=48000,aformat=channel_layouts=stereo[a{n}];");
            for (var n = 0; n < inputs.Count; n++)
                graph.Append($"[a{n}]");
            graph.Append($"concat=n={inputs.Count}:v=0:a=1[a]");
            var container =
                Kinds.Of(inputs[0]) == MediaKind.Audio ? Converter.SameOrDefault(inputs[0]) : "m4a";
            output = OutputPaths.Next(inputs[0], container, "merged");
            args.AddRange([
                "-filter_complex",
                graph.ToString(),
                "-map",
                "[a]",
                .. Converter.AudioCodecArgs(container),
                .. Converter.ContainerArgs(container),
            ]);
        }
        await Ffmpeg.RunAsync(args, output, total, progress, ct).ConfigureAwait(false);
        return output;
    }
}
