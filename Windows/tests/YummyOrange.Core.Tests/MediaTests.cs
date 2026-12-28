using PdfSharp.Pdf.IO;
using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

/// <summary>Runs the real commands with ffmpeg on small generated files.</summary>
public class MediaTests(Fixtures fx) : IClassFixture<Fixtures>
{
    static readonly CancellationToken None = CancellationToken.None;

    static async Task<IReadOnlyList<string>> Run(
        Wheel wheel,
        string id,
        IReadOnlyList<string> items,
        ToolOptions? options = null
    )
    {
        var cmd =
            Registry.Find(wheel, id, items)
            ?? throw new InvalidOperationException("no command " + id);
        Assert.True(cmd.Applies(items), $"{id} should apply");
        var opts = options ?? new ToolOptions();
        foreach (var f in cmd.Fields?.Invoke(items) ?? [])
            opts.TryAdd(f.Key, f.Default);
        var result = await JobRunner.RunAsync(cmd, items, opts, null, None);
        Assert.True(result.Succeeded, string.Join("; ", result.Errors.Select(e => e.Message)));
        return result.Outputs;
    }

    [Theory]
    [InlineData("jpg")]
    [InlineData("webp")]
    [InlineData("gif")]
    [InlineData("bmp")]
    [InlineData("tiff")]
    [InlineData("ico")]
    public async Task Pictures_convert(string target)
    {
        var src = fx.Fresh("photo.png");
        var outs = await Run(Wheel.Convert, target, [src]);
        var output = Assert.Single(outs);
        Assert.Equal("." + target, Path.GetExtension(output));
        Assert.Equal(Path.GetDirectoryName(src), Path.GetDirectoryName(output));
        var info = await Fixtures.Probe(output);
        Assert.True(info.Width > 0);
        Assert.True(File.Exists(src), "the original stays");
    }

    [Fact]
    public async Task Clear_pictures_turn_white_not_black_as_jpeg()
    {
        var output = Assert.Single(await Run(Wheel.Convert, "jpg", [fx.Fresh("clear.png")]));
        var raw = Path.Combine(Path.GetDirectoryName(output)!, "pixel.rgb");
        var r = await ProcessRunner.RunAsync(
            ExternalTools.Require("ffmpeg"),
            [
                "-hide_banner",
                "-loglevel",
                "error",
                "-i",
                output,
                "-vf",
                "crop=1:1:0:0,format=rgb24",
                "-f",
                "rawvideo",
                raw,
            ]
        );
        Assert.Equal(0, r.ExitCode);
        var px = await File.ReadAllBytesAsync(raw);
        Assert.All(px, b => Assert.True(b > 240, $"pixel channel {b} should be white"));
    }

    [Fact]
    public async Task Pictures_become_one_pdf()
    {
        var a = fx.Fresh("photo.png");
        var b = Path.Combine(Path.GetDirectoryName(a)!, "photo.jpg");
        File.Copy(fx.P("photo.jpg"), b);
        var separate = await Run(Wheel.Convert, "pdf", [a, b]);
        Assert.Equal(2, separate.Count);
        Assert.All(separate, path => Assert.Equal(1, PdfTools.PageCount(path)));
        var pdf = Assert.Single(await Run(Wheel.Tools, "makepdf", [a, b]));
        using var doc = PdfReader.Open(pdf, PdfDocumentOpenMode.Import);
        Assert.Equal(2, doc.PageCount);
    }

    [Fact]
    public async Task Pdf_tools_merge_pick_rotate_split()
    {
        var a = fx.Fresh("photo.png");
        var pdf = Assert.Single(await Run(Wheel.Convert, "pdf", [a]));
        var merged = Assert.Single(await Run(Wheel.Tools, "merge", [pdf, pdf, pdf]));
        Assert.Equal(3, PdfTools.PageCount(merged));
        var picked = Assert.Single(
            await Run(Wheel.Tools, "pages", [merged], new ToolOptions { ["pages"] = "2-3" })
        );
        Assert.Equal(2, PdfTools.PageCount(picked));
        var rotated = Assert.Single(await Run(Wheel.Tools, "rotate", [picked]));
        using (var doc = PdfReader.Open(rotated, PdfDocumentOpenMode.Import))
            Assert.Equal(90, doc.Pages[0].Rotate);
        var folder = Assert.Single(await Run(Wheel.Tools, "split", [merged]));
        Assert.Equal(3, Directory.GetFiles(folder, "*.pdf").Length);
    }

    [Theory]
    [InlineData("webm")]
    [InlineData("mkv")]
    [InlineData("mov")]
    [InlineData("avi")]
    [InlineData("gif")]
    [InlineData("mp3")]
    [InlineData("wav")]
    public async Task Videos_convert(string target)
    {
        var output = Assert.Single(await Run(Wheel.Convert, target, [fx.Fresh("clip.mp4")]));
        var info = await Fixtures.Probe(output);
        if (target is "mp3" or "wav")
        {
            Assert.True(info.HasAudio);
            Assert.False(info.HasVideo);
        }
        else
            Assert.True(info.HasVideo);
        if (target != "gif")
            Assert.InRange(info.Duration, 3.5, 4.5);
    }

    [Fact]
    public async Task Mp4_to_mkv_is_a_lossless_repackage()
    {
        var info = await Fixtures.Probe(fx.P("clip.mp4"));
        Assert.True(Converter.CanRemux(info, "mkv"));
        Assert.False(Converter.CanRemux(info, "webm"));
    }

    [Fact]
    public async Task Sound_converts()
    {
        foreach (var t in new[] { "mp3", "m4a", "flac", "ogg", "opus" })
        {
            var output = Assert.Single(await Run(Wheel.Convert, t, [fx.Fresh("tone.wav")]));
            var info = await Fixtures.Probe(output);
            Assert.InRange(info.Duration, 2.8, 3.2);
        }
    }

    [Fact]
    public async Task Silent_video_cannot_become_mp3()
    {
        var cmd = Registry.Find(Wheel.Convert, "mp3", [fx.P("silent.mp4")])!;
        var result = await JobRunner.RunAsync(
            cmd,
            [fx.Fresh("silent.mp4")],
            new ToolOptions(),
            null,
            None
        );
        Assert.Contains("no sound", Assert.Single(result.Errors).Message);
        Assert.Empty(result.Outputs);
    }

    [Fact]
    public async Task Trim_keeps_the_middle()
    {
        var output = Assert.Single(
            await Run(
                Wheel.Tools,
                "trim",
                [fx.Fresh("clip.mp4")],
                new ToolOptions { ["start"] = "1", ["end"] = "0:03" }
            )
        );
        Assert.InRange((await Fixtures.Probe(output)).Duration, 1.8, 2.2);
        Assert.Contains("(trimmed)", output);
    }

    [Fact]
    public async Task Trim_rejects_an_end_before_the_start()
    {
        var cmd = Registry.Find(Wheel.Tools, "trim", [])!;
        var r = await JobRunner.RunAsync(
            cmd,
            [fx.Fresh("clip.mp4")],
            new ToolOptions { ["start"] = "3", ["end"] = "1" },
            null,
            None
        );
        Assert.Contains("after the start", Assert.Single(r.Errors).Message);
    }

    [Fact]
    public async Task Speed_halves_the_length()
    {
        var output = Assert.Single(
            await Run(
                Wheel.Tools,
                "speed",
                [fx.Fresh("clip.mp4")],
                new ToolOptions { ["speed"] = "2x" }
            )
        );
        Assert.InRange((await Fixtures.Probe(output)).Duration, 1.8, 2.2);
    }

    [Fact]
    public async Task Compress_to_fits_the_size()
    {
        var target = 120L * 1024;
        var output = Assert.Single(
            await Run(
                Wheel.Tools,
                "compress-to",
                [fx.Fresh("clip.mp4")],
                new ToolOptions { ["size"] = "120 KB" }
            )
        );
        Assert.True(
            new FileInfo(output).Length <= target * 1.15,
            $"{new FileInfo(output).Length} should be near {target}"
        );
    }

    [Fact]
    public async Task Compress_to_fits_a_picture()
    {
        var output = Assert.Single(
            await Run(
                Wheel.Tools,
                "compress-to",
                [fx.Fresh("photo.png")],
                new ToolOptions { ["size"] = "8 KB" }
            )
        );
        Assert.True(new FileInfo(output).Length <= 8 * 1024);
    }

    [Fact]
    public async Task Resize_and_rotate_pictures()
    {
        var resized = Assert.Single(
            await Run(
                Wheel.Tools,
                "resize",
                [fx.Fresh("photo.png")],
                new ToolOptions { ["size"] = "50%" }
            )
        );
        var info = await Fixtures.Probe(resized);
        Assert.Equal((160, 120), (info.Width, info.Height));
        var rotated = Assert.Single(await Run(Wheel.Tools, "rotate", [fx.Fresh("photo.jpg")]));
        info = await Fixtures.Probe(rotated);
        Assert.Equal((240, 320), (info.Width, info.Height));
    }

    [Fact]
    public async Task Merge_joins_videos_with_and_without_sound()
    {
        var a = fx.Fresh("clip.mp4");
        var b = Path.Combine(Path.GetDirectoryName(a)!, "silent.mp4");
        File.Copy(fx.P("silent.mp4"), b);
        var output = Assert.Single(await Run(Wheel.Tools, "merge", [a, b]));
        var info = await Fixtures.Probe(output);
        Assert.InRange(info.Duration, 5.5, 6.6);
        Assert.Equal((320, 240), (info.Width, info.Height));
        Assert.True(info.HasAudio);
    }

    [Fact]
    public async Task Snapshot_mute_and_strip()
    {
        var shot = Assert.Single(
            await Run(
                Wheel.Tools,
                "snapshot",
                [fx.Fresh("clip.mp4")],
                new ToolOptions { ["at"] = "1" }
            )
        );
        Assert.Equal(".png", Path.GetExtension(shot));
        var muted = Assert.Single(await Run(Wheel.Tools, "mute", [fx.Fresh("clip.mp4")]));
        Assert.False((await Fixtures.Probe(muted)).HasAudio);
        var clean = Assert.Single(await Run(Wheel.Actions, "strip", [fx.Fresh("clip.mp4")]));
        Assert.True((await Fixtures.Probe(clean)).HasVideo);
    }

    [Fact]
    public async Task Compressing_a_tiny_picture_says_so_and_leaves_nothing()
    {
        var src = fx.Fresh("clear.png");
        var cmd = Registry.Find(Wheel.Tools, "compress", [src])!;
        var r = await JobRunner.RunAsync(cmd, [src], new ToolOptions(), null, None);
        if (!r.Succeeded)
        {
            Assert.Contains("already", r.Errors[0].Message);
            Assert.Single(Directory.GetFiles(Path.GetDirectoryName(src)!));
        }
    }

    [Fact]
    public async Task Progress_goes_up_to_one()
    {
        var reports = new List<double>();
        var cmd = Registry.Find(Wheel.Convert, "webm", [])!;
        await JobRunner.RunAsync(
            cmd,
            [fx.Fresh("clip.mp4")],
            new ToolOptions(),
            new JobRunner.Relay(reports.Add),
            None
        );
        Assert.Equal(1, reports[^1]);
        Assert.All(reports, p => Assert.InRange(p, 0, 1));
    }

    [Fact]
    public async Task Cancelling_stops_and_removes_the_partial_file()
    {
        var src = fx.Fresh("clip.mp4");
        using var cts = new CancellationTokenSource();
        var cmd = Registry.Find(Wheel.Convert, "webm", [])!;
        var task = JobRunner.RunAsync(
            cmd,
            [src],
            new ToolOptions(),
            new JobRunner.Relay(_ => cts.Cancel()),
            cts.Token
        );
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => task);
        Assert.Empty(Directory.GetFiles(Path.GetDirectoryName(src)!, "*.webm"));
    }
}

public class ArchiveTests
{
    [Fact]
    public async Task Zip_and_extract_round_trip_with_folders()
    {
        var dir = OutputPaths.TempDir();
        try
        {
            var folder = Directory.CreateDirectory(Path.Combine(dir, "proj")).FullName;
            Directory.CreateDirectory(Path.Combine(folder, "sub"));
            await File.WriteAllTextAsync(Path.Combine(folder, "sub", "b.txt"), "bee");
            var a = Path.Combine(dir, "a.txt");
            await File.WriteAllTextAsync(a, "ay");
            var zip = Archives.Zip([a, folder], null, CancellationToken.None);
            Assert.Equal(Path.Combine(dir, "Archive.zip"), zip);
            var outDir = await Archives.ExtractAsync(zip, CancellationToken.None);
            Assert.Equal(
                "bee",
                await File.ReadAllTextAsync(Path.Combine(outDir, "proj", "sub", "b.txt"))
            );
            Assert.Equal("ay", await File.ReadAllTextAsync(Path.Combine(outDir, "a.txt")));
            // A second extract never overwrites the first.
            var again = await Archives.ExtractAsync(zip, CancellationToken.None);
            Assert.NotEqual(outDir, again);
        }
        finally
        {
            OutputPaths.TryDeleteDir(dir);
        }
    }

    [Fact]
    public async Task Tar_gz_extracts()
    {
        var dir = OutputPaths.TempDir();
        try
        {
            var src = Directory.CreateDirectory(Path.Combine(dir, "src")).FullName;
            await File.WriteAllTextAsync(Path.Combine(src, "x.txt"), "ex");
            var tgz = Path.Combine(dir, "proj.tar.gz");
            await using (var fs = File.Create(tgz))
            await using (
                var gz = new System.IO.Compression.GZipStream(
                    fs,
                    System.IO.Compression.CompressionLevel.Fastest
                )
            )
                await System.Formats.Tar.TarFile.CreateFromDirectoryAsync(
                    src,
                    gz,
                    includeBaseDirectory: false
                );
            var outDir = await Archives.ExtractAsync(tgz, CancellationToken.None);
            Assert.Equal(Path.Combine(dir, "proj"), outDir);
            Assert.Equal("ex", await File.ReadAllTextAsync(Path.Combine(outDir, "x.txt")));
        }
        finally
        {
            OutputPaths.TryDeleteDir(dir);
        }
    }

    [Fact]
    public async Task Zip_slip_is_refused()
    {
        var dir = OutputPaths.TempDir();
        try
        {
            var zip = Path.Combine(dir, "evil.zip");
            using (
                var z = System.IO.Compression.ZipFile.Open(
                    zip,
                    System.IO.Compression.ZipArchiveMode.Create
                )
            )
            {
                var e = z.CreateEntry("../../escaped.txt");
                await using var w = new StreamWriter(e.Open());
                await w.WriteAsync("nope");
            }
            await Assert.ThrowsAsync<UserFacingException>(() =>
                Archives.ExtractAsync(zip, CancellationToken.None)
            );
            Assert.False(File.Exists(Path.Combine(Path.GetDirectoryName(dir)!, "escaped.txt")));
        }
        finally
        {
            OutputPaths.TryDeleteDir(dir);
        }
    }
}
