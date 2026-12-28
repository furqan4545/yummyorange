using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

/// <summary>A fresh folder of small files made with ffmpeg for each test class; removed afterwards.</summary>
public sealed class Fixtures : IDisposable
{
    public string Dir { get; } = OutputPaths.TempDir();

    public Fixtures()
    {
        Ff("-f", "lavfi", "-i", "testsrc=s=320x240", "-frames:v", "1", P("photo.png"));
        Ff(
            "-f",
            "lavfi",
            "-i",
            "color=c=red@0.0:s=64x48,format=rgba",
            "-frames:v",
            "1",
            P("clear.png")
        );
        Ff("-f", "lavfi", "-i", "testsrc=s=320x240", "-frames:v", "1", "-q:v", "2", P("photo.jpg"));
        Ff(
            "-f",
            "lavfi",
            "-i",
            "testsrc2=s=320x240:d=4:r=25",
            "-f",
            "lavfi",
            "-i",
            "sine=f=440:d=4",
            "-shortest",
            "-c:v",
            "libx264",
            "-pix_fmt",
            "yuv420p",
            "-c:a",
            "aac",
            P("clip.mp4")
        );
        Ff(
            "-f",
            "lavfi",
            "-i",
            "testsrc2=s=160x120:d=2:r=25",
            "-c:v",
            "libx264",
            "-pix_fmt",
            "yuv420p",
            P("silent.mp4")
        );
        Ff("-f", "lavfi", "-i", "sine=f=330:d=3", "-c:a", "pcm_s16le", P("tone.wav"));
    }

    public string P(string name) => Path.Combine(Dir, name);

    /// <summary>A copy of a fixture in its own folder, so outputs of one test don't change another's names.</summary>
    public string Fresh(string name)
    {
        var dir = Path.Combine(Dir, Guid.NewGuid().ToString("N")[..8]);
        Directory.CreateDirectory(dir);
        var copy = Path.Combine(dir, name);
        File.Copy(P(name), copy);
        return copy;
    }

    public static void Ff(params string[] args)
    {
        var r = ProcessRunner
            .RunAsync(
                ExternalTools.Require("ffmpeg"),
                ["-hide_banner", "-loglevel", "error", "-y", .. args]
            )
            .GetAwaiter()
            .GetResult();
        if (r.ExitCode != 0)
            throw new InvalidOperationException("fixture failed: " + r.StdErr);
    }

    public static Task<MediaInfo> Probe(string path) => Ffmpeg.ProbeAsync(path);

    public void Dispose() => OutputPaths.TryDeleteDir(Dir);
}
