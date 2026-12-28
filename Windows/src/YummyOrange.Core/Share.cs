namespace YummyOrange.Core;

/// <summary>Share for…: one tap to make a picture, video or sound ready for a place people send things,
/// within that place's size limit and in a format it plays everywhere.</summary>
public static class Share
{
    const long MB = 1024 * 1024;

    /// <param name="Id">Name for the command line (<c>--opt for=discord</c>).</param>
    /// <param name="Label">What the prompt shows; also the label in the new file's name.</param>
    /// <param name="MaxBytes">The limit to stay under, or null for none.</param>
    /// <param name="VideoSide">Longest side for video (no upscaling).</param>
    /// <param name="ImageSide">Longest side for pictures (no upscaling).</param>
    /// <param name="JpegQuality">ffmpeg's -q:v for pictures (2 is best).</param>
    /// <param name="Portrait">Instagram's 9:16 frame (1080×1920) with a blurred fill instead of black bars.</param>
    public sealed record Preset(
        string Id,
        string Name,
        string Label,
        long? MaxBytes,
        int VideoSide,
        int ImageSide,
        int JpegQuality,
        bool Portrait = false
    )
    {
        public bool Takes(MediaKind kind) =>
            kind is MediaKind.Image or MediaKind.Video || (kind == MediaKind.Audio && !Portrait);
    }

    /// <summary>Discord's free upload limit is 10 MB. WhatsApp keeps 16 MB-and-under videos at their quality. Email stays at 15 MB
    /// because Gmail's 25 MB and Outlook's 20 MB count the attachment after email encoding (about a third bigger).</summary>
    public static readonly IReadOnlyList<Preset> Presets =
    [
        new("discord", "Discord", "Discord (under 10 MB)", 10 * MB, 1920, 4096, 2),
        new("whatsapp", "WhatsApp", "WhatsApp (under 16 MB)", 16 * MB, 1280, 2048, 3),
        new("email", "Email", "Email (under 15 MB)", 15 * MB, 1280, 2048, 4),
        new(
            "instagram",
            "Instagram 9-16",
            "Instagram Story / Reel (9:16)",
            null,
            1920,
            1920,
            2,
            Portrait: true
        ),
    ];

    /// <summary>The last one used this session, offered first next time.</summary>
    public static string LastId { get; set; } = "discord";

    public static IReadOnlyList<Preset> For(IReadOnlyList<string> items) =>
        Presets.Where(p => items.All(i => p.Takes(Kinds.Of(i)))).ToList();

    /// <summary>Finds a preset by id ("discord"), label, or the start of either; null when nothing matches.</summary>
    public static Preset? Find(string text)
    {
        var t = text.Trim();
        return Presets.FirstOrDefault(p =>
                p.Id.Equals(t, StringComparison.OrdinalIgnoreCase)
                || p.Label.Equals(t, StringComparison.OrdinalIgnoreCase)
            )
            ?? Presets.FirstOrDefault(p =>
                t.Length >= 2
                && (
                    p.Id.StartsWith(t, StringComparison.OrdinalIgnoreCase)
                    || p.Label.StartsWith(t, StringComparison.OrdinalIgnoreCase)
                )
            );
    }

    public static async Task<string> RunAsync(
        string input,
        Preset preset,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var kind = Kinds.Of(input);
        if (!preset.Takes(kind))
            throw new UserFacingException($"{preset.Name} needs a picture or a video.");
        // An animated GIF is a video as far as sending goes: MP4 is far smaller and plays everywhere.
        if (Kinds.Ext(input) == "gif" && await IsAnimatedAsync(input, ct).ConfigureAwait(false))
        {
            if (
                preset.MaxBytes is long limit
                && !preset.Portrait
                && new FileInfo(input).Length <= limit
                && preset.Id == "discord"
            )
                throw new UserFacingException(
                    $"{Path.GetFileName(input)} is already under {MediaTools.FormatSize(limit)}, so it's ready for Discord as it is."
                );
            kind = MediaKind.Video;
        }
        return kind switch
        {
            MediaKind.Video => await VideoAsync(input, preset, progress, ct).ConfigureAwait(false),
            MediaKind.Image => await ImageAsync(input, preset, progress, ct).ConfigureAwait(false),
            _ => await AudioAsync(input, preset, progress, ct).ConfigureAwait(false),
        };
    }

    static async Task<bool> IsAnimatedAsync(string gif, CancellationToken ct)
    {
        try
        {
            return (await Ffmpeg.ProbeAsync(gif, ct).ConfigureAwait(false)).Duration > 0.1;
        }
        catch (UserFacingException)
        {
            return false;
        }
    }

    /// <summary>Fits within <paramref name="side"/> on the longest side, never enlarging, with even sides for video.</summary>
    public static string FitFilter(int side) =>
        $"scale='if(gte(iw,ih),trunc(min({side},iw)/2)*2,-2)':'if(gte(iw,ih),-2,trunc(min({side},ih)/2)*2)'";

    /// <summary>The 9:16 frame: the picture as large as fits, over a blurred, darkened, zoomed copy of itself.</summary>
    public static string PortraitFilter(string pixelFormat) =>
        "split[a][b];"
        + "[a]scale=270:480:force_original_aspect_ratio=increase,crop=270:480,boxblur=10:2,eq=brightness=-0.08,scale=1080:1920[bg];"
        + "[b]scale=1080:1920:force_original_aspect_ratio=decrease,scale=trunc(iw/2)*2:trunc(ih/2)*2[fg];"
        + $"[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1,format={pixelFormat}";

    static async Task<string> VideoAsync(
        string input,
        Preset preset,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (!info.HasVideo)
            return await AudioAsync(input, preset, progress, ct).ConfigureAwait(false);
        var output = OutputPaths.Next(input, "mp4", preset.Name);
        List<string> args =
        [
            "-i",
            input,
            "-map",
            "0:v:0",
            "-map",
            "0:a:0?",
            "-vf",
            preset.Portrait
                ? PortraitFilter("yuv420p")
                : FitFilter(preset.VideoSide) + ",setsar=1,format=yuv420p",
            "-c:v",
            "libx264",
            "-preset",
            "medium",
            "-crf",
            preset.Portrait ? "20" : "23",
            "-profile:v",
            "high",
            "-maxrate",
            "12M",
            "-bufsize",
            "24M",
            "-c:a",
            "aac",
            "-b:a",
            "128k",
            "-ac",
            "2",
            "-movflags",
            "+faststart",
        ];

        // Already too big to fit at good quality? Go straight to the exact-size encode.
        if (preset.MaxBytes is long limit && new FileInfo(input).Length > limit)
        {
            await MediaTools
                .FitVideoAsync(input, info, limit, output, progress, ct)
                .ConfigureAwait(false);
            return output;
        }
        await Ffmpeg.RunAsync(args, output, info.Duration, progress, ct).ConfigureAwait(false);
        if (preset.MaxBytes is long max && new FileInfo(output).Length > max)
        {
            Ffmpeg.TryDelete(output);
            await MediaTools
                .FitVideoAsync(input, info, max, output, progress, ct)
                .ConfigureAwait(false);
        }
        return output;
    }

    static async Task<string> ImageAsync(
        string input,
        Preset preset,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        using var img = await Converter.OpenImageAsync(input, ct).ConfigureAwait(false);
        var output = OutputPaths.Next(input, "jpg", preset.Name);
        if (preset.Portrait)
        {
            // Lay any transparency on white first (JPEG has none), then build the 9:16 frame from that.
            var tmp = OutputPaths.TempDir();
            try
            {
                var flat = Path.Combine(tmp, "flat.jpg");
                await Ffmpeg
                    .RunAsync(
                        [
                            "-i",
                            img.Path,
                            .. await Converter
                                .ImageArgsAsync("jpg", img.Info)
                                .ConfigureAwait(false),
                        ],
                        flat,
                        0,
                        null,
                        ct
                    )
                    .ConfigureAwait(false);
                await Ffmpeg
                    .RunAsync(
                        [
                            "-i",
                            flat,
                            "-vf",
                            PortraitFilter("yuvj444p"),
                            "-q:v",
                            "2",
                            "-frames:v",
                            "1",
                        ],
                        output,
                        0,
                        progress,
                        ct
                    )
                    .ConfigureAwait(false);
            }
            finally
            {
                OutputPaths.TryDeleteDir(tmp);
            }
            return output;
        }
        var fit = FitFilter(preset.ImageSide);
        var args = await Converter
            .ImageArgsAsync("jpg", img.Info, extraFilter: fit, plainJpeg: true)
            .ConfigureAwait(false);
        args[args.IndexOf("-q:v") + 1] = preset.JpegQuality.ToString();
        await Ffmpeg
            .RunAsync(["-i", img.Path, .. args], output, 0, progress, ct)
            .ConfigureAwait(false);
        if (preset.MaxBytes is long max && new FileInfo(output).Length > max)
        {
            Ffmpeg.TryDelete(output);
            await MediaTools
                .FitImageAsync(input, max * 97 / 100, output, fit, progress, ct)
                .ConfigureAwait(false);
        }
        return output;
    }

    static async Task<string> AudioAsync(
        string input,
        Preset preset,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        if (!info.HasAudio)
            throw new UserFacingException($"{Path.GetFileName(input)} has no sound.");
        var kbps = 160;
        if (preset.MaxBytes is long max && info.Duration > 0)
        {
            // Leave room for the container's own few kilobytes, then check: encoders don't hit a bitrate exactly.
            var fits = (int)((max - 4096) * 8 / 1024.0 * 0.95 / info.Duration);
            if (fits < 24)
                throw new UserFacingException(
                    $"{TimeText.Format(info.Duration)} of sound won't fit in {MediaTools.FormatSize(max)}. Trim it first."
                );
            kbps = Math.Min(kbps, fits);
        }
        var output = OutputPaths.Next(input, "m4a", preset.Name);
        for (var attempt = 0; ; attempt++)
        {
            await Ffmpeg
                .RunAsync(
                    [
                        "-i",
                        input,
                        "-map",
                        "0:a:0",
                        "-vn",
                        .. Converter.AudioCodecArgs("m4a", kbps),
                        .. Converter.ContainerArgs("m4a"),
                    ],
                    output,
                    info.Duration,
                    progress,
                    ct
                )
                .ConfigureAwait(false);
            if (preset.MaxBytes is not long limit)
                return output;
            var size = new FileInfo(output).Length;
            if (size <= limit)
                return output;
            Ffmpeg.TryDelete(output);
            kbps = (int)(kbps * (double)limit / size * 0.9);
            if (attempt == 2 || kbps < 24)
                throw new UserFacingException(
                    $"{Path.GetFileName(input)} can't get under {MediaTools.FormatSize(limit)}. Trim it first."
                );
        }
    }
}
