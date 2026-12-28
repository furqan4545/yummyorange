using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

public class ShareTests(Fixtures fx) : IClassFixture<Fixtures>
{
    static Share.Preset P(string id) => Share.Find(id)!;

    /// <summary>A preset with a tiny limit, so the exact-size path runs on small test files.</summary>
    static Share.Preset Tiny(long bytes) => new("tiny", "Tiny", "Tiny", bytes, 1920, 4096, 2);

    string Make(string name, params string[] ffArgs)
    {
        var dir = Path.Combine(fx.Dir, Guid.NewGuid().ToString("N")[..8]);
        Directory.CreateDirectory(dir);
        var path = Path.Combine(dir, name);
        Fixtures.Ff([.. ffArgs, path]);
        return path;
    }

    [Fact]
    public async Task Discord_video_is_an_h264_mp4_under_10_mb()
    {
        var output = await Share.RunAsync(fx.Fresh("clip.mp4"), P("discord"), null, default);
        Assert.Equal("clip (Discord).mp4", Path.GetFileName(output));
        var info = await Fixtures.Probe(output);
        Assert.Equal("h264", info.VideoCodec);
        Assert.Equal("aac", info.AudioCodec);
        Assert.True(new FileInfo(output).Length <= 10 * 1024 * 1024);
        Assert.Equal((320, 240), info.DisplaySize);
    }

    [Fact]
    public async Task A_video_over_the_limit_is_fitted_under_it()
    {
        var output = await Share.RunAsync(fx.Fresh("clip.mp4"), Tiny(80 * 1024), null, default);
        Assert.True(
            new FileInfo(output).Length <= 80 * 1024,
            $"{new FileInfo(output).Length} bytes"
        );
        Assert.Equal("h264", (await Fixtures.Probe(output)).VideoCodec);
    }

    [Fact]
    public async Task Whatsapp_shrinks_big_video_to_720p_class()
    {
        var big = Make(
            "wide.mp4",
            "-f",
            "lavfi",
            "-i",
            "testsrc2=s=1920x1080:d=1:r=25",
            "-c:v",
            "libx264",
            "-pix_fmt",
            "yuv420p"
        );
        var info = await Fixtures.Probe(await Share.RunAsync(big, P("whatsapp"), null, default));
        Assert.Equal((1280, 720), info.DisplaySize);
    }

    [Fact]
    public async Task Portrait_video_keeps_its_long_side_limit_on_the_height()
    {
        var tall = Make(
            "tall.mp4",
            "-f",
            "lavfi",
            "-i",
            "testsrc2=s=1080x1920:d=1:r=25",
            "-c:v",
            "libx264",
            "-pix_fmt",
            "yuv420p"
        );
        var info = await Fixtures.Probe(await Share.RunAsync(tall, P("email"), null, default));
        Assert.Equal((720, 1280), info.DisplaySize);
    }

    [Fact]
    public async Task Instagram_video_is_a_1080x1920_frame()
    {
        var output = await Share.RunAsync(fx.Fresh("clip.mp4"), P("instagram"), null, default);
        Assert.Equal("clip (Instagram 9-16).mp4", Path.GetFileName(output));
        var info = await Fixtures.Probe(output);
        Assert.Equal((1080, 1920), info.DisplaySize);
        Assert.Equal("h264", info.VideoCodec);
        Assert.Equal("aac", info.AudioCodec);
    }

    [Theory]
    [InlineData("photo.png")]
    [InlineData("clear.png")]
    [InlineData("photo.jpg")]
    public async Task Instagram_picture_is_a_1080x1920_jpeg(string name)
    {
        var output = await Share.RunAsync(fx.Fresh(name), P("instagram"), null, default);
        Assert.EndsWith(".jpg", output);
        Assert.Equal((1080, 1920), (await Fixtures.Probe(output)).DisplaySize);
    }

    [Fact]
    public async Task Whatsapp_picture_fits_2048_without_enlarging_small_ones()
    {
        var big = Make("big.png", "-f", "lavfi", "-i", "testsrc=s=4000x3000", "-frames:v", "1");
        Assert.Equal(
            (2048, 1536),
            (
                await Fixtures.Probe(await Share.RunAsync(big, P("whatsapp"), null, default))
            ).DisplaySize
        );
        Assert.Equal(
            (320, 240),
            (
                await Fixtures.Probe(
                    await Share.RunAsync(fx.Fresh("photo.png"), P("whatsapp"), null, default)
                )
            ).DisplaySize
        );
    }

    [Fact]
    public async Task A_picture_over_the_limit_is_fitted_under_it()
    {
        var big = Make(
            "noise.png",
            "-f",
            "lavfi",
            "-i",
            "nullsrc=s=1200x900,geq=random(1)*255:128:128",
            "-frames:v",
            "1"
        );
        var output = await Share.RunAsync(big, Tiny(60 * 1024), null, default);
        Assert.True(
            new FileInfo(output).Length <= 60 * 1024,
            $"{new FileInfo(output).Length} bytes"
        );
    }

    [Fact]
    public async Task Sound_becomes_m4a_and_fits_the_limit()
    {
        var output = await Share.RunAsync(fx.Fresh("tone.wav"), P("email"), null, default);
        Assert.Equal("tone (Email).m4a", Path.GetFileName(output));
        Assert.Equal("aac", (await Fixtures.Probe(output)).AudioCodec);
        var small = await Share.RunAsync(fx.Fresh("tone.wav"), Tiny(20 * 1024), null, default);
        Assert.True(new FileInfo(small).Length <= 20 * 1024, $"{new FileInfo(small).Length} bytes");
    }

    [Fact]
    public async Task Sound_too_long_for_the_limit_says_so()
    {
        var ex = await Assert.ThrowsAsync<UserFacingException>(() =>
            Share.RunAsync(fx.Fresh("tone.wav"), Tiny(4 * 1024), null, default)
        );
        Assert.Contains("won't fit", ex.Message);
    }

    [Fact]
    public async Task Animated_gif_becomes_mp4_but_a_small_one_is_fine_for_discord_as_is()
    {
        var gif = Make("wave.gif", "-f", "lavfi", "-i", "testsrc2=s=160x120:d=1:r=10");
        var ex = await Assert.ThrowsAsync<UserFacingException>(() =>
            Share.RunAsync(gif, P("discord"), null, default)
        );
        Assert.Contains("ready for Discord", ex.Message);
        var mp4 = await Share.RunAsync(gif, P("whatsapp"), null, default);
        Assert.EndsWith(".mp4", mp4);
        Assert.Equal("h264", (await Fixtures.Probe(mp4)).VideoCodec);
    }

    [Fact]
    public void Instagram_is_only_offered_for_pictures_and_videos()
    {
        Assert.DoesNotContain(Share.For(["a.mp3"]), p => p.Id == "instagram");
        Assert.Equal(4, Share.For(["a.png", "b.mp4"]).Count);
        Assert.Equal(3, Share.For(["a.png", "b.wav"]).Count);
    }

    [Theory]
    [InlineData("discord", "discord")]
    [InlineData("Discord (under 10 MB)", "discord")]
    [InlineData("WHATS", "whatsapp")]
    [InlineData("insta", "instagram")]
    [InlineData("e", null)]
    [InlineData("fax", null)]
    public void Presets_are_found_by_id_label_or_start(string text, string? id) =>
        Assert.Equal(id, Share.Find(text)?.Id);

    [Theory]
    [InlineData(new[] { "a.mp4" }, true)]
    [InlineData(new[] { "a.png", "b.mp3" }, true)]
    [InlineData(new[] { "a.pdf" }, false)]
    [InlineData(new[] { "https://example.com/v" }, false)]
    public void Share_is_on_the_tools_wheel_for_media(string[] items, bool offered) =>
        Assert.Equal(offered, Registry.For(Wheel.Tools, items).Any(c => c.Id == "share"));

    [Fact]
    public async Task The_command_line_picks_a_preset_by_name_and_remembers_it()
    {
        var share = Registry.All.Single(c => c.Id == "share");
        var outputs = await share.Run(
            [fx.Fresh("photo.jpg")],
            new ToolOptions { ["for"] = "email" },
            null,
            default
        );
        Assert.EndsWith("photo (Email).jpg", Assert.Single(outputs));
        Assert.Equal("email", Share.LastId);
        Assert.Equal("Email (under 15 MB)", share.Fields!(["x.png"])[0].Default);
        Share.LastId = "discord";
    }
}
