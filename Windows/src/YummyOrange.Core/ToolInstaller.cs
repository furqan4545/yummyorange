using System.IO.Compression;
using System.Net.Http.Headers;
using System.Runtime.InteropServices;
using System.Security.Cryptography;

namespace YummyOrange.Core;

/// <summary>Fetches ffmpeg and yt-dlp into %LOCALAPPDATA%\YummyOrange\tools the first time they're needed, checking each
/// download against the checksum its publisher posts next to it.</summary>
public static class ToolInstaller
{
    sealed record Source(string Url, string SumsUrl, string FileName);

    static bool Arm => RuntimeInformation.OSArchitecture == Architecture.Arm64;

    static IEnumerable<Source> Sources(string tool) =>
        tool switch
        {
            "LibreOffice" => [
                new("https://download.documentfoundation.org/libreoffice/stable/26.2.7/win/x86_64/LibreOffice_26.2.7_Win_x86-64.msi",
                    "", "LibreOffice.msi")
            ],
            "ffmpeg" when Arm =>
            [
                new(
                    "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-winarm64-gpl.zip",
                    "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/checksums.sha256",
                    "ffmpeg-master-latest-winarm64-gpl.zip"
                ),
            ],
            "ffmpeg" =>
            [
                new(
                    "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip",
                    "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip.sha256",
                    "ffmpeg-release-essentials.zip"
                ),
                new(
                    "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip",
                    "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/checksums.sha256",
                    "ffmpeg-master-latest-win64-gpl.zip"
                ),
            ],
            "yt-dlp" =>
            [
                new(
                    "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe",
                    "https://github.com/yt-dlp/yt-dlp/releases/latest/download/SHA2-256SUMS",
                    "yt-dlp.exe"
                ),
            ],
            _ => throw new ArgumentException("Unknown tool " + tool),
        };

    public static string Describe(string tool) =>
        tool switch
        {
            "LibreOffice" => "LibreOffice for document conversion (356 MB, extracted locally without file associations)",
            "ffmpeg" =>
                "ffmpeg, the free engine YummyOrange uses for pictures, videos and sound (a one-time download of about 100 MB)",
            "yt-dlp" =>
                "yt-dlp, the free tool that saves videos from links (a one-time download of about 20 MB)",
            _ => tool,
        };

    public static bool CanInstall => RuntimeInformation.IsOSPlatform(OSPlatform.Windows);

    static HttpClient NewClient()
    {
        var http = new HttpClient { Timeout = TimeSpan.FromMinutes(30) };
        http.DefaultRequestHeaders.UserAgent.Add(
            new ProductInfoHeaderValue("YummyOrange-Windows", "0.1")
        );
        return http;
    }

    public static async Task InstallAsync(
        string tool,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (!CanInstall)
            throw new UserFacingException(
                $"Install {tool} with your package manager, then try again."
            );
        Directory.CreateDirectory(ExternalTools.ToolsDir);
        Exception? lastError = null;
        foreach (var source in Sources(tool))
        {
            try
            {
                await InstallFromAsync(tool, source, progress, ct).ConfigureAwait(false);
                return;
            }
            catch (OperationCanceledException)
            {
                throw;
            }
            catch (Exception ex)
            {
                lastError = ex;
            }
        }
        throw new UserFacingException($"Couldn't download {tool}: {lastError?.Message}");
    }

    static async Task InstallFromAsync(
        string tool,
        Source source,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        using var http = NewClient();
        var expected = tool=="LibreOffice" ? "480FECF759FC6393BD614FBF43753EB95A8198FC1A065D41B727E3B664CD1E59" :
            ExpectedHash(
                await http.GetStringAsync(source.SumsUrl, ct).ConfigureAwait(false),
                source.FileName
            )
            ?? throw new InvalidOperationException("no published checksum for " + source.FileName);
        var tmp = OutputPaths.TempDir();
        try
        {
            var download = Path.Combine(tmp, source.FileName);
            using (
                var resp = await http.GetAsync(
                        source.Url,
                        HttpCompletionOption.ResponseHeadersRead,
                        ct
                    )
                    .ConfigureAwait(false)
            )
            {
                resp.EnsureSuccessStatusCode();
                var total = resp.Content.Headers.ContentLength ?? 0;
                await using var net = await resp
                    .Content.ReadAsStreamAsync(ct)
                    .ConfigureAwait(false);
                await using var file = File.Create(download);
                var buffer = new byte[1 << 16];
                long done = 0;
                int n;
                while ((n = await net.ReadAsync(buffer, ct).ConfigureAwait(false)) > 0)
                {
                    await file.WriteAsync(buffer.AsMemory(0, n), ct).ConfigureAwait(false);
                    done += n;
                    if (total > 0)
                        progress?.Report(Math.Min(0.95, done * 0.95 / total));
                }
            }
            string actual;
            await using (var check = File.OpenRead(download))
                actual = Convert.ToHexString(
                    await SHA256.HashDataAsync(check, ct).ConfigureAwait(false)
                );
            if (!actual.Equals(expected, StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException(
                    "the download didn't match its published checksum"
                );

            if (tool == "LibreOffice")
            {
                string staged = Path.Combine(tmp, "office");
                var process = await ProcessRunner.RunAsync(Path.Combine(Environment.SystemDirectory,"msiexec.exe"),
                    ["/a", download, "/qn", "/norestart", "TARGETDIR=" + staged], ct);
                if (process.ExitCode != 0 || !File.Exists(Path.Combine(staged,"program","soffice.com")))
                    throw new UserFacingException("Install LibreOffice from libreoffice.org and retry.");
                Directory.Move(staged, Path.Combine(ExternalTools.ToolsDir,"office"));
            }
            else if (source.FileName.EndsWith(".zip", StringComparison.OrdinalIgnoreCase))
            {
                using var zip = ZipFile.OpenRead(download);
                var wanted = new[] { "ffmpeg.exe", "ffprobe.exe" };
                var found = 0;
                foreach (var entry in zip.Entries)
                {
                    if (
                        !wanted.Contains(entry.Name, StringComparer.OrdinalIgnoreCase)
                        || !entry.FullName.Contains("/bin/")
                    )
                        continue;
                    var dest = Path.Combine(ExternalTools.ToolsDir, entry.Name.ToLowerInvariant());
                    var partial = dest + ".partial";
                    entry.ExtractToFile(partial, overwrite: true);
                    File.Move(partial, dest, overwrite: true);
                    found++;
                }
                if (found == 0)
                    throw new InvalidOperationException("ffmpeg.exe wasn't in the download");
            }
            else
            {
                File.Move(
                    download,
                    Path.Combine(ExternalTools.ToolsDir, ExternalTools.ExeName(tool)),
                    overwrite: true
                );
            }
            progress?.Report(1);
        }
        finally
        {
            OutputPaths.TryDeleteDir(tmp);
        }
    }

    /// <summary>Finds a file's SHA-256 in a sums file ("hash  name" lines), or takes the only hash in a one-hash file.</summary>
    internal static string? ExpectedHash(string sums, string fileName)
    {
        var lines = sums.Split(
            '\n',
            StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries
        );
        foreach (var line in lines)
        {
            var parts = line.Split((char[])[' ', '\t', '*'], StringSplitOptions.RemoveEmptyEntries);
            if (
                parts.Length >= 2
                && parts[^1].Equals(fileName, StringComparison.OrdinalIgnoreCase)
                && IsHash(parts[0])
            )
                return parts[0];
        }
        if (lines.Length == 1)
        {
            var only = lines[0].Split(' ', StringSplitOptions.RemoveEmptyEntries)[0];
            if (IsHash(only))
                return only;
        }
        return null;
    }

    static bool IsHash(string s) => s.Length == 64 && s.All(Uri.IsHexDigit);
}
