using System.Formats.Tar;
using System.IO.Compression;
using System.Runtime.InteropServices;

namespace YummyOrange.Core;

/// <summary>ZIP files and folders; extract ZIP, TAR, TGZ and GZ (and 7Z/RAR through Windows' own tar where it can).</summary>
public static class Archives
{
    public static string Zip(
        IReadOnlyList<string> items,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        if (items.Count == 0)
            throw new UserFacingException("Nothing to zip.");
        var name =
            items.Count == 1
                ? Path.GetFileName(
                    items[0].TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
                )
                : "Archive";
        if (items.Count == 1 && File.Exists(items[0]))
            name = Path.GetFileNameWithoutExtension(items[0]);
        var dir = Path.GetDirectoryName(OutputPaths.Next(items[0], "zip"))!;
        var output = OutputPaths.Unique(dir, name, "zip");
        var files = new List<(string Path, string Entry)>();
        foreach (var item in items)
        {
            if (Directory.Exists(item))
            {
                var root = Path.GetFileName(
                    item.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
                );
                var baseDir = Path.GetDirectoryName(
                    Path.GetFullPath(
                        item.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
                    )
                )!;
                foreach (var f in Directory.EnumerateFiles(item, "*", new EnumerationOptions { RecurseSubdirectories = true, AttributesToSkip = FileAttributes.ReparsePoint, IgnoreInaccessible = false }))
                    files.Add((f, Path.GetRelativePath(baseDir, f).Replace('\\', '/')));
                if (!Directory.EnumerateFileSystemEntries(item).Any())
                    files.Add((item, root + "/"));
            }
            else if (File.Exists(item))
                files.Add((item, Path.GetFileName(item)));
        }
        using var pending = new PendingFile(output);
        {
            using var zip = ZipFile.Open(pending.Path, ZipArchiveMode.Create);
            var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            for (var i = 0; i < files.Count; i++)
            {
                ct.ThrowIfCancellationRequested();
                var (path, entry) = files[i];
                var unique = entry;
                for (var n = 2; !seen.Add(unique); n++)
                    unique =
                        Path.GetFileNameWithoutExtension(entry)
                        + $" {n}"
                        + Path.GetExtension(entry);
                if (unique.EndsWith('/'))
                    zip.CreateEntry(unique);
                else
                    zip.CreateEntryFromFile(path, unique, CompressionLevel.Optimal);
                progress?.Report((i + 1.0) / Math.Max(1, files.Count));
            }
        }
        return pending.Commit();
    }

    public static bool CanExtract(string path) => Kinds.Of(path) == MediaKind.Archive;

    /// <summary>Unpacks into a new folder next to the archive (a lone .gz becomes the file inside).</summary>
    public static async Task<string> ExtractAsync(string archive, CancellationToken ct)
    {
        var ext = Kinds.Ext(archive);
        var parent = Path.GetDirectoryName(OutputPaths.Next(archive, "x"))!;
        var stem = Path.GetFileNameWithoutExtension(archive);
        if (stem.EndsWith(".tar", StringComparison.OrdinalIgnoreCase))
            stem = stem[..^4];
        if (ext == "gz")
        {
            var inner = Path.GetFileNameWithoutExtension(archive);
            var output = OutputPaths.Unique(
                parent,
                Path.GetFileNameWithoutExtension(inner),
                Path.GetExtension(inner).TrimStart('.')
            );
            using var pending = new PendingFile(output);
            try
            {
                await using var src = File.OpenRead(archive);
                await using var gz = new GZipStream(src, CompressionMode.Decompress);
                await using var dst = File.Create(pending.Path);
                await gz.CopyToAsync(dst, ct).ConfigureAwait(false);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                throw new UserFacingException(
                    $"{Path.GetFileName(archive)} couldn't be unpacked ({ex.Message})."
                );
            }
            return pending.Commit();
        }
        var folder = OutputPaths.Unique(parent, stem, "");
        Directory.CreateDirectory(folder);
        try
        {
            switch (ext)
            {
                case "7z":
                    await ExtractSevenAsync(archive,folder,ct);
                    break;
                case "zip":
                    ZipFile.ExtractToDirectory(archive, folder);
                    break;
                case "tar":
                    await TarFile
                        .ExtractToDirectoryAsync(archive, folder, overwriteFiles: false, ct)
                        .ConfigureAwait(false);
                    break;
                case "tgz":
                    await using (var src = File.OpenRead(archive))
                    await using (var gz = new GZipStream(src, CompressionMode.Decompress))
                        await TarFile
                            .ExtractToDirectoryAsync(gz, folder, overwriteFiles: false, ct)
                            .ConfigureAwait(false);
                    break;
                default:
                    await ExtractWithSystemTarAsync(archive, folder, ct).ConfigureAwait(false);
                    break;
            }
        }
        catch (Exception ex) when (ex is not OperationCanceledException and not UserFacingException)
        {
            OutputPaths.TryDeleteDir(folder);
            throw new UserFacingException(
                $"{Path.GetFileName(archive)} couldn't be unpacked ({ex.Message})."
            );
        }
        catch
        {
            OutputPaths.TryDeleteDir(folder);
            throw;
        }
        return folder;
    }

    static async Task ExtractSevenAsync(string input, string dir, CancellationToken ct)
    {
        using var seven = SharpCompress.Archives.SevenZip.SevenZipArchive.Open(input, new SharpCompress.Readers.ReaderOptions());
        string root = Path.GetFullPath(dir)+Path.DirectorySeparatorChar;
        foreach (var entry in seven.Entries)
        {
            ct.ThrowIfCancellationRequested();
            string key = entry.Key ?? "";
            if (string.IsNullOrEmpty(key) || entry.LinkTarget != null) continue;
            var target = Path.GetFullPath(Path.Combine(root,key));
            if (key.Contains(':') || !target.StartsWith(root,StringComparison.OrdinalIgnoreCase))
                throw new UserFacingException("Unsafe archive path.");
            if (entry.IsDirectory) { Directory.CreateDirectory(target); continue; }
            Directory.CreateDirectory(Path.GetDirectoryName(target)!);
            using var source = entry.OpenEntryStream();
            await using var output = File.Open(target,FileMode.CreateNew,FileAccess.Write);
            await source.CopyToAsync(output,ct);
        }
    }

    /// <summary>Windows 10 and 11 ship bsdtar (tar.exe), which reads 7Z, RAR, BZ2 and XZ archives too.</summary>
    static async Task ExtractWithSystemTarAsync(string archive, string folder, CancellationToken ct)
    {
        string? tar = null;
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            var sys = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.System),
                "tar.exe"
            );
            if (File.Exists(sys))
                tar = sys;
        }
        tar ??= ExternalTools.Find("bsdtar") ?? ExternalTools.Find("tar");
        if (tar == null)
            throw new UserFacingException(
                $"{Path.GetFileName(archive)} needs a newer Windows to unpack."
            );
        var r = await ProcessRunner
            .RunAsync(tar, ["-xf", archive, "-C", folder], ct)
            .ConfigureAwait(false);
        if (r.ExitCode != 0)
            throw new UserFacingException(
                $"{Path.GetFileName(archive)} couldn't be unpacked: {r.StdErr.Trim().Split('\n').LastOrDefault()}"
            );
    }
}
