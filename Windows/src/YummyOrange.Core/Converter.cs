namespace YummyOrange.Core;

/// <summary>Turns a picture, video or sound into another format with ffmpeg. The new file lands next to the original.</summary>
public static class Converter
{
    public static readonly string[] ImageTargets =
    [
        "jpg",
        "png",
        "heic",
        "webp",
        "avif",
        "gif",
        "bmp",
        "tiff",
        "ico",
        "pdf",
    ];
    public static readonly string[] VideoTargets =
    [
        "mp4",
        "mov",
        "mkv",
        "webm",
        "avi",
        "wmv",
        "gif",
        "mp3",
        "m4a",
        "wav", "wma",
    ];
    public static readonly string[] AudioTargets =
    [
        "mp3",
        "m4a",
        "wav",
        "flac",
        "ogg",
        "opus",
        "wma", "aiff",
    ];

    public static string Label(string id) =>
        id switch
        {
            "tiff" => "TIFF",
            "ico" => "ICO",
            _ => id.ToUpperInvariant(),
        };

    /// <summary>Formats one file can become (not the one it already is).</summary>
    public static IEnumerable<string> TargetsFor(string file)
    {
        var own = Kinds.Canonical(Kinds.Ext(file));
        var list = Kinds.Of(file) switch
        {
            MediaKind.Image => ImageTargets,
            MediaKind.Video => VideoTargets,
            MediaKind.Audio => AudioTargets,
            _ => [],
        };
        return list.Where(t => t != own || (own == "gif" && Kinds.Of(file) == MediaKind.Video));
    }

    /// <summary>Converts one file (images to PDF go through <see cref="PdfTools.ImagesToPdfAsync"/>).</summary>
    public static async Task<string> ConvertAsync(
        string input,
        string target,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        target = Kinds.Canonical(target);
        var kind = Kinds.Of(input);
        if (kind == MediaKind.Image && target == "pdf")
            return await PdfTools.ImagesToPdfAsync([input], progress, ct).ConfigureAwait(false);
        if (kind == MediaKind.Image)
        {
            if (Kinds.Ext(input) != "gif" && target != "ico")
                return Pictures.Convert(input, target, ct);
            if (target == "heic") return Pictures.Convert(input, target, ct);
            return await ConvertImageAsync(input, target, progress, ct).ConfigureAwait(false);
        }
        if (kind is MediaKind.Video or MediaKind.Audio)
            return await ConvertMediaAsync(input, target, progress, ct).ConfigureAwait(false);
        throw new UserFacingException($"{Path.GetFileName(input)} can't become {Label(target)}.");
    }

    // MARK: pictures

    /// <summary>A picture ffmpeg can read: the file itself, or a PNG the system decoded (HEIC on Windows). Dispose removes the copy.</summary>
    public sealed class ReadableImage : IDisposable
    {
        public required string Path { get; init; }
        public required MediaInfo Info { get; init; }
        public string? TempDir { get; init; }

        public void Dispose()
        {
            if (TempDir != null)
                OutputPaths.TryDeleteDir(TempDir);
        }
    }

    public static async Task<ReadableImage> OpenImageAsync(string input, CancellationToken ct)
    {
        try
        {
            var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
            if (info.HasVideo && info.Width > 0)
                return new ReadableImage { Path = input, Info = info };
        }
        catch (UserFacingException) { }
        var tmp = OutputPaths.TempDir();
        string? png;
        try
        {
            using var picture = Pictures.Read(input);
            png = Path.Combine(tmp, "decoded.png");
            picture.Write(png);
        }
        catch (ImageMagick.MagickException)
        {
            png = await Platform.Current.DecodeImageToPng(input, tmp, ct).ConfigureAwait(false);
        }
        if (png == null)
        {
            OutputPaths.TryDeleteDir(tmp);
            var ext = Kinds.Ext(input);
            throw new UserFacingException(
                ext is "heic" or "heif"
                    ? "This HEIC photo couldn't be read. On Windows, install \"HEIF Image Extensions\" from the Microsoft Store, then try again."
                    : $"{System.IO.Path.GetFileName(input)} couldn't be read as a picture."
            );
        }
        return new ReadableImage
        {
            Path = png,
            Info = await Ffmpeg.ProbeAsync(png, ct).ConfigureAwait(false),
            TempDir = tmp,
        };
    }

    static async Task<string> ConvertImageAsync(
        string input,
        string target,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        using var img = await OpenImageAsync(input, ct).ConfigureAwait(false);
        var output = OutputPaths.Next(input, target);
        var animated = Kinds.Ext(input) == "gif";
        await Ffmpeg
            .RunAsync(
                [
                    "-i",
                    img.Path,
                    .. await ImageArgsAsync(target, img.Info, animated).ConfigureAwait(false),
                ],
                output,
                0,
                progress,
                ct
            )
            .ConfigureAwait(false);
        return output;
    }

    /// <summary>Encoder settings for writing a still picture (or an animation, for GIF→WebP/GIF) as <paramref name="target"/>.</summary>
    internal static async Task<List<string>> ImageArgsAsync(
        string target,
        MediaInfo info,
        bool animated = false,
        string? extraFilter = null,
        bool plainJpeg = false
    )
    {
        var filters = new List<string>();
        if (extraFilter != null)
            filters.Add(extraFilter);
        var args = new List<string>();
        switch (target)
        {
            case "jpg":
                // 4:4:4 keeps colour edges sharp; plainJpeg (4:2:0) is for readers that only take the common kind.
                var chroma = plainJpeg ? "yuvj420p" : "yuvj444p";
                if (info.HasAlpha)
                    return FlattenArgs(extraFilter, chroma, ["-q:v", "2", "-frames:v", "1"]);
                filters.Add("format=" + chroma);
                args.AddRange(["-q:v", "2", "-frames:v", "1"]);
                break;
            case "png":
                args.AddRange(["-frames:v", "1"]);
                break;
            case "webp":
                if (animated)
                    args.AddRange(["-c:v", "libwebp_anim", "-quality", "80", "-loop", "0"]);
                else
                    args.AddRange(["-c:v", "libwebp", "-quality", "90", "-frames:v", "1"]);
                break;
            case "avif":
                filters.Add("scale=trunc(iw/2)*2:trunc(ih/2)*2");
                filters.Add("format=yuv420p");
                if (await Ffmpeg.HasEncoderAsync("libaom-av1").ConfigureAwait(false))
                    args.AddRange([
                        "-c:v",
                        "libaom-av1",
                        "-still-picture",
                        "1",
                        "-crf",
                        "28",
                        "-cpu-used",
                        "6",
                        "-frames:v",
                        "1",
                    ]);
                else if (await Ffmpeg.HasEncoderAsync("libsvtav1").ConfigureAwait(false))
                    args.AddRange([
                        "-c:v",
                        "libsvtav1",
                        "-crf",
                        "30",
                        "-preset",
                        "8",
                        "-frames:v",
                        "1",
                    ]);
                else
                    throw new UserFacingException(
                        "This ffmpeg can't write AVIF (it has no AV1 encoder)."
                    );
                break;
            case "gif":
                if (animated)
                    args.AddRange(["-loop", "0"]);
                else
                    args.AddRange(["-frames:v", "1"]);
                break;
            case "bmp":
                args.AddRange(["-frames:v", "1"]);
                break;
            case "tiff":
                args.AddRange(["-frames:v", "1", "-compression_algo", "deflate"]);
                break;
            case "ico":
                filters.Add(
                    "scale=w='min(256,iw)':h='min(256,ih)':force_original_aspect_ratio=decrease"
                );
                filters.Add("format=bgra");
                args.AddRange(["-frames:v", "1"]);
                break;
            default:
                throw new UserFacingException($"Pictures can't become {Label(target)}.");
        }
        // A square pixel aspect keeps the JPEG/PNG header complete (some readers, PDFsharp among them, refuse it otherwise).
        filters.Add("setsar=1");
        args.InsertRange(0, ["-vf", string.Join(",", filters)]);
        return args;
    }

    /// <summary>JPEG has no transparency: lay the picture on white instead of letting see-through parts turn black.</summary>
    static List<string> FlattenArgs(string? extraFilter, string chroma, string[] tail)
    {
        var pre = extraFilter != null ? extraFilter + "," : "";
        var graph =
            $"[0:v]{pre}format=rgba,split[a][b];[a]lutrgb=r=255:g=255:b=255:a=255[bg];[bg][b]overlay=format=auto,format={chroma},setsar=1[out]";
        return ["-filter_complex", graph, "-map", "[out]", .. tail];
    }

    // MARK: video and sound

    static readonly HashSet<string> VideoOut = ["mp4", "m4v", "mov", "mkv", "webm", "avi", "wmv"];
    static readonly HashSet<string> AudioOut =
    [
        "mp3",
        "m4a",
        "wav",
        "flac",
        "ogg",
        "opus",
        "wma",
        "aiff",
        "aac",
    ];

    /// <summary>The container a tool writes for this input: the same one when we can encode it, else MP4 or M4A.</summary>
    public static string SameOrDefault(string input)
    {
        var ext = Kinds.Canonical(Kinds.Ext(input));
        return Kinds.Of(input) == MediaKind.Video
            ? (VideoOut.Contains(ext) ? ext : "mp4")
            : (AudioOut.Contains(ext) ? ext : "m4a");
    }

    /// <summary>Video codec settings for a container, with an optional quality (CRF-like, lower is better).</summary>
    internal static List<string> VideoCodecArgs(string container, int? crf = null) =>
        container switch
        {
            "webm" =>
            [
                "-c:v",
                "libvpx-vp9",
                "-crf",
                (crf ?? 33).ToString(),
                "-b:v",
                "0",
                "-row-mt",
                "1",
                "-deadline",
                "good",
                "-cpu-used",
                "5",
            ],
            "avi" =>
            [
                "-c:v",
                "mpeg4",
                "-q:v",
                crf is int c1 ? Math.Clamp(c1 / 7, 2, 12).ToString() : "3",
                "-vtag",
                "xvid",
            ],
            "wmv" =>
            [
                "-c:v",
                "wmv2",
                "-q:v",
                crf is int c2 ? Math.Clamp(c2 / 7, 2, 12).ToString() : "3",
            ],
            _ =>
            [
                "-c:v",
                "libx264",
                "-preset",
                "veryfast",
                "-crf",
                (crf ?? 22).ToString(),
                "-pix_fmt",
                "yuv420p",
            ],
        };

    internal static List<string> AudioCodecArgs(string container, int? kbps = null) =>
        container switch
        {
            "mp3" or "avi" =>
            [
                "-c:a",
                "libmp3lame",
                .. kbps is int k ? new[] { "-b:a", $"{k}k" } : ["-q:a", "2"],
            ],
            "wav" => ["-c:a", "pcm_s16le"],
            "aiff" => ["-c:a", "pcm_s16be"],
            "flac" => ["-c:a", "flac"],
            "ogg" =>
            [
                "-c:a",
                "libvorbis",
                .. kbps is int k2 ? new[] { "-b:a", $"{k2}k" } : ["-q:a", "5"],
            ],
            "opus" or "webm" => ["-c:a", "libopus", "-b:a", $"{kbps ?? 128}k"],
            "wma" or "wmv" => ["-c:a", "wmav2", "-b:a", $"{kbps ?? 192}k"],
            _ => ["-c:a", "aac", "-b:a", $"{kbps ?? 160}k"],
        };

    internal static List<string> ContainerArgs(string container) =>
        container is "mp4" or "m4v" or "mov" or "m4a" ? ["-movflags", "+faststart"] : [];

    static async Task<string> ConvertMediaAsync(
        string input,
        string target,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var info = await Ffmpeg.ProbeAsync(input, ct).ConfigureAwait(false);
        var output = OutputPaths.Next(input, target);
        List<string> args = ["-i", input];
        if (AudioOut.Contains(target))
        {
            if (!info.HasAudio)
                throw new UserFacingException($"{Path.GetFileName(input)} has no sound to save.");
            args.AddRange(["-map", "0:a:0", "-vn"]);
            args.AddRange(AudioCodecArgs(target));
            args.AddRange(ContainerArgs(target));
        }
        else if (target == "gif")
        {
            if (!info.HasVideo)
                throw new UserFacingException("Only videos can become GIFs.");
            args.AddRange([
                "-map",
                "0:v:0",
                "-an",
                "-vf",
                "fps=12,scale='min(720,iw)':-2:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4",
                "-loop",
                "0",
            ]);
        }
        else
        {
            if (!info.HasVideo)
                throw new UserFacingException(
                    $"{Path.GetFileName(input)} has no picture to make a video from."
                );
            args.AddRange(["-map", "0:v:0", "-map", "0:a:0?"]);
            if (CanRemux(info, target))
            {
                args.AddRange(["-c", "copy"]);
                if (info.VideoCodec == "hevc" && target is "mp4" or "mov")
                    args.AddRange(["-tag:v", "hvc1"]);
            }
            else
            {
                args.AddRange(["-vf", "scale=trunc(iw/2)*2:trunc(ih/2)*2"]);
                args.AddRange(VideoCodecArgs(target));
                if (info.HasAudio)
                    args.AddRange(AudioCodecArgs(target));
            }
            args.AddRange(ContainerArgs(target));
        }
        await Ffmpeg.RunAsync(args, output, info.Duration, progress, ct).ConfigureAwait(false);
        return output;
    }

    /// <summary>MP4/MOV/MKV with H.264 or HEVC and AAC/MP3 only need repackaging, which is instant and lossless.</summary>
    internal static bool CanRemux(MediaInfo info, string target)
    {
        if (target is not ("mp4" or "mov" or "mkv" or "m4v"))
            return false;
        if (info.VideoCodec is not ("h264" or "hevc"))
            return false;
        return info.AudioCodec is null or "aac" or "mp3"
            || (target == "mkv" && info.AudioCodec is "opus" or "vorbis" or "flac" or "ac3");
    }
}
