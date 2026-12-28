using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

public class PureTests
{
    [Theory]
    [InlineData("a.JPG", MediaKind.Image)]
    [InlineData("b.heic", MediaKind.Image)]
    [InlineData("c.mkv", MediaKind.Video)]
    [InlineData("d.flac", MediaKind.Audio)]
    [InlineData("e.pdf", MediaKind.Pdf)]
    [InlineData("f.tar.gz", MediaKind.Archive)]
    [InlineData("g.docx", MediaKind.Other)]
    [InlineData("https://example.com/watch?v=1", MediaKind.Link)]
    public void Kinds_by_extension(string name, MediaKind kind) =>
        Assert.Equal(kind, Kinds.Of(name));

    [Fact]
    public void Tar_gz_counts_as_tgz() => Assert.Equal("tgz", Kinds.Ext("x/proj.tar.gz"));

    [Theory]
    [InlineData("83", 83)]
    [InlineData("1:23", 83)]
    [InlineData("01:01:23.5", 3683.5)]
    [InlineData("2,5", 2.5)]
    [InlineData("12s", 12)]
    public void Time_text_parses(string text, double seconds) =>
        Assert.Equal(seconds, TimeText.Parse(text)!.Value, 3);

    [Theory]
    [InlineData("")]
    [InlineData("abc")]
    [InlineData("1:2:3:4")]
    [InlineData("-5")]
    public void Time_text_rejects(string text) => Assert.Null(TimeText.Parse(text));

    [Theory]
    [InlineData(83, "1:23")]
    [InlineData(3683.5, "1:01:23.5")]
    [InlineData(1.96, "0:02")]
    public void Time_text_formats(double s, string text) => Assert.Equal(text, TimeText.Format(s));

    [Theory]
    [InlineData("25 MB", 25L * 1024 * 1024)]
    [InlineData("500kb", 500L * 1024)]
    [InlineData("1.5 GB", (long)(1.5 * 1024 * 1024 * 1024))]
    [InlineData("8", 8L * 1024 * 1024)]
    public void Sizes_parse(string text, long bytes) =>
        Assert.Equal(bytes, MediaTools.ParseSize(text));

    [Fact]
    public void Pages_parse()
    {
        Assert.Equal([1, 2, 3, 5, 8, 9, 10], PdfTools.ParsePages("1-3, 5, 8-", 10));
        Assert.Equal([3, 2, 1], PdfTools.ParsePages("3-1", 3));
        Assert.Throws<UserFacingException>(() => PdfTools.ParsePages("0", 3));
        Assert.Throws<UserFacingException>(() => PdfTools.ParsePages("4", 3));
        Assert.Throws<UserFacingException>(() => PdfTools.ParsePages("x", 3));
    }

    [Theory]
    [InlineData(2.0, "atempo=2")]
    [InlineData(4.0, "atempo=2.0,atempo=2")]
    [InlineData(0.25, "atempo=0.5,atempo=0.5")]
    [InlineData(1.5, "atempo=1.5")]
    public void Tempo_chains_stay_in_range(double f, string chain) =>
        Assert.Equal(chain, MediaTools.TempoChain(f));

    [Theory]
    [InlineData("50%", false, "scale=trunc(iw*0.5):trunc(ih*0.5):flags=lanczos")]
    [InlineData("1280", true, "scale=1280:-2:flags=lanczos")]
    [InlineData(
        "1920x1080",
        false,
        "scale=1920:1080:force_original_aspect_ratio=decrease:flags=lanczos"
    )]
    public void Scale_filters(string size, bool video, string filter) =>
        Assert.Equal(filter, MediaTools.ScaleFilter(size, video));

    [Fact]
    public void Scale_rejects_nonsense() =>
        Assert.Throws<UserFacingException>(() => MediaTools.ScaleFilter("huge", false));

    [Fact]
    public void Unique_names_never_overwrite()
    {
        var dir = OutputPaths.TempDir();
        try
        {
            var first = OutputPaths.Unique(dir, "photo", "jpg");
            File.WriteAllText(first, "x");
            var second = OutputPaths.Unique(dir, "photo", "jpg");
            Assert.Equal(Path.Combine(dir, "photo 2.jpg"), second);
            Assert.Equal("a_b", OutputPaths.Sanitize("a:b"));
        }
        finally
        {
            OutputPaths.TryDeleteDir(dir);
        }
    }

    [Fact]
    public void Links_come_out_of_browser_text()
    {
        Assert.Equal(
            "https://youtu.be/abc",
            Kinds.LinkFromText("https://youtu.be/abc\nSome title")
        );
        Assert.Equal(
            "https://x.com/a/status/1",
            Kinds.LinkFromText("[InternetShortcut]\r\nURL=https://x.com/a/status/1\r\n")
        );
        Assert.Null(Kinds.LinkFromText("just words"));
    }

    [Fact]
    public void Checksums_are_found_by_name_or_alone()
    {
        var h = new string('a', 64);
        Assert.Equal(
            h,
            ToolInstaller.ExpectedHash(
                $"{new string('b', 64)}  other.zip\n{h}  yt-dlp.exe\n",
                "yt-dlp.exe"
            )
        );
        Assert.Equal(h, ToolInstaller.ExpectedHash(h + "\n", "ffmpeg-release-essentials.zip"));
        Assert.Null(ToolInstaller.ExpectedHash("nothing here", "x.zip"));
    }

    [Fact]
    public void Ytdlp_arguments_end_with_the_link_and_never_a_shell()
    {
        var args = LinkDownload.Arguments("https://example.com/v?a=1&b=2", "mp3", "C:/dl", null);
        Assert.Equal("--", args[^2]);
        Assert.Equal("https://example.com/v?a=1&b=2", args[^1]);
        Assert.Contains("--audio-format", args);
        Assert.Contains("--no-playlist", args);
    }

    [Fact]
    public void Ffmpeg_banner_is_read()
    {
        const string banner = """
            Input #0, mov,mp4,m4a,3gp,3g2,mj2, from 'a.mp4':
              Duration: 00:01:02.50, start: 0.000000, bitrate: 1000 kb/s
              Stream #0:0[0x1](und): Video: h264 (High) (avc1 / 0x31637661), yuv420p(progressive), 1920x1080 [SAR 1:1 DAR 16:9], 30 fps
                  displaymatrix: rotation of -90.00 degrees
              Stream #0:1[0x2](und): Audio: aac (LC) (mp4a / 0x6134706D), 48000 Hz, stereo, fltp, 128 kb/s
            """;
        var info = Ffmpeg.ParseInfo(banner);
        Assert.Equal(62.5, info.Duration, 3);
        Assert.Equal("h264", info.VideoCodec);
        Assert.Equal("aac", info.AudioCodec);
        Assert.Equal((1920, 1080), (info.Width, info.Height));
        Assert.Equal((1080, 1920), info.DisplaySize);
        Assert.False(info.HasAlpha);
    }

    [Fact]
    public void Cover_art_is_not_a_video()
    {
        const string banner = """
              Duration: 00:03:00.00, start: 0.025057, bitrate: 320 kb/s
              Stream #0:0: Audio: mp3, 44100 Hz, stereo, fltp, 320 kb/s
              Stream #0:1: Video: mjpeg (Baseline), yuvj420p(pc, bt470bg/unknown/unknown), 500x500 [SAR 1:1 DAR 1:1], 90k tbr, 90k tbn (attached pic)
            """;
        var info = Ffmpeg.ParseInfo(banner);
        Assert.Null(info.VideoCodec);
        Assert.Equal("mp3", info.AudioCodec);
    }

    [Fact]
    public void Wheels_offer_what_fits()
    {
        string[] photo = ["C:/a/photo.heic"],
            clip = ["C:/a/clip.mp4"],
            pdfs = ["C:/a/a.pdf", "C:/a/b.pdf"],
            link = ["https://youtu.be/x"];
        var ids = (Wheel w, string[] items) => Registry.For(w, items).Select(c => c.Id).ToList();
        Assert.Contains("jpg", ids(Wheel.Convert, photo));
        Assert.Contains("pdf", ids(Wheel.Convert, photo));
        Assert.DoesNotContain("mp3", ids(Wheel.Convert, photo));
        Assert.Contains("mp3", ids(Wheel.Convert, clip));
        Assert.DoesNotContain("mp4", ids(Wheel.Convert, clip));
        Assert.Contains("trim", ids(Wheel.Tools, clip));
        Assert.Contains("merge", ids(Wheel.Tools, pdfs));
        Assert.DoesNotContain("merge", ids(Wheel.Tools, [pdfs[0]]));
        Assert.Equal(["mp4", "mp3", "m4a", "wav"], ids(Wheel.Convert, link));
        Assert.Empty(ids(Wheel.Tools, link));
        // Mixed pictures and videos still share GIF.
        Assert.Contains("gif", ids(Wheel.Convert, ["C:/a/p.png", "C:/a/v.mov"]));
        Assert.DoesNotContain("jpg", ids(Wheel.Convert, ["C:/a/p.png", "C:/a/v.mov"]));
    }

    [Fact]
    public void Every_command_has_a_unique_id_per_wheel_and_defaults_for_its_fields()
    {
        foreach (var g in Registry.All.GroupBy(c => c.Wheel))
            Assert.Equal(g.Count(), g.Select(c => c.Id).Distinct().Count());
        foreach (var c in Registry.All.Where(c => c.Fields != null))
            Assert.All(c.Fields!(["C:/a/x.mp4"]), f => Assert.NotNull(f.Default));
    }
}

public class VersionTextTests
{
    [Theory]
    [InlineData("1.0", "1.0")]
    [InlineData("v1.0", "1.0")]
    [InlineData("1.0.0", "1.0")]
    [InlineData("1.0.1", "1.0.1")]
    [InlineData("1.1", "1.1")]
    [InlineData("v2.3.4-pre.1+abc", "2.3.4")]
    [InlineData("1.0+0123abcd", "1.0")]
    public void Drops_a_zero_patch(string text, string shown) =>
        Assert.Equal(shown, VersionText.Format(VersionText.Parse(text)!));

    [Fact]
    public void Missing_patch_compares_as_zero()
    {
        Assert.Equal(VersionText.Parse("1.0"), VersionText.Parse("1.0.0"));
        Assert.True(VersionText.Parse("v1.0.1") > VersionText.Parse("1.0"));
        Assert.True(VersionText.Parse("1.1") > VersionText.Parse("1.0.9"));
        Assert.True(VersionText.Parse("v1.0") > VersionText.Parse("v0.1.2"));
    }

    [Fact]
    public void Rejects_junk() => Assert.Null(VersionText.Parse("latest"));
}
