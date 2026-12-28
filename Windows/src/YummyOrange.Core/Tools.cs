using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

namespace YummyOrange.Core;

/// <summary>A helper program (ffmpeg, yt-dlp) that isn't on this PC yet. The app offers to fetch it and runs the job again.</summary>
public sealed class MissingToolException(string tool) : Exception($"{tool} isn't installed yet.")
{
    public string Tool { get; } = tool;
}

/// <summary>A failure worth showing as is (short, plain words).</summary>
public sealed class UserFacingException(string message) : Exception(message);

/// <summary>Finds the helper programs: an override in the environment, YummyOrange's own copy, then PATH.</summary>
public static class ExternalTools
{
    static readonly bool IsWindows = RuntimeInformation.IsOSPlatform(OSPlatform.Windows);

    /// <summary>Where fetched helpers live: %LOCALAPPDATA%\YummyOrange\tools on Windows.</summary>
    public static string ToolsDir
    {
        get
        {
            var overrideDir = Environment.GetEnvironmentVariable("YUMMYORANGE_TOOLS");
            if (!string.IsNullOrWhiteSpace(overrideDir))
                return overrideDir;
            return Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "YummyOrangeWin",
                "tools"
            );
        }
    }

    public static string ExeName(string tool) => IsWindows ? tool + ".exe" : tool;

    /// <summary>The full path to a helper, or null when it can't be found.</summary>
    public static string? Find(string tool)
    {
        if (tool == "LibreOffice") return Office.Executable;
        var env = Environment.GetEnvironmentVariable(
            "YUMMYORANGE_" + tool.ToUpperInvariant().Replace("-", "")
        );
        if (!string.IsNullOrWhiteSpace(env) && File.Exists(env))
            return env;
        var own = Path.Combine(ToolsDir, ExeName(tool));
        if (File.Exists(own))
            return own;
        var next = Path.Combine(AppContext.BaseDirectory, ExeName(tool));
        if (File.Exists(next))
            return next;
        foreach (
            var dir in (Environment.GetEnvironmentVariable("PATH") ?? "").Split(
                Path.PathSeparator,
                StringSplitOptions.RemoveEmptyEntries
            )
        )
        {
            try
            {
                var candidate = Path.Combine(dir.Trim('"'), ExeName(tool));
                if (File.Exists(candidate))
                    return candidate;
            }
            catch (ArgumentException) { }
        }
        return null;
    }

    public static string Require(string tool) => Find(tool) ?? throw new MissingToolException(tool);
}

public sealed record ProcessResult(int ExitCode, string StdOut, string StdErr);

/// <summary>Runs a helper with arguments passed as a list (never through a shell), reading its output line by line.</summary>
public static class ProcessRunner
{
    public static async Task<ProcessResult> RunAsync(
        string exe,
        IEnumerable<string> args,
        CancellationToken ct = default,
        Action<string>? onStdOut = null,
        Action<string>? onStdErr = null,
        string? workingDir = null
    )
    {
        var psi = new ProcessStartInfo(exe)
        {
            UseShellExecute = false,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            RedirectStandardInput = true,
            CreateNoWindow = true,
            StandardOutputEncoding = Encoding.UTF8,
            StandardErrorEncoding = Encoding.UTF8,
        };
        if (workingDir != null)
            psi.WorkingDirectory = workingDir;
        foreach (var a in args)
            psi.ArgumentList.Add(a);

        using var p = new Process { StartInfo = psi, EnableRaisingEvents = true };
        var stdout = new StringBuilder();
        var stderr = new StringBuilder();
        var outDone = new TaskCompletionSource();
        var errDone = new TaskCompletionSource();
        p.OutputDataReceived += (_, e) =>
        {
            if (e.Data == null)
            {
                outDone.TrySetResult();
                return;
            }
            lock (stdout)
                stdout.AppendLine(e.Data);
            onStdOut?.Invoke(e.Data);
        };
        p.ErrorDataReceived += (_, e) =>
        {
            if (e.Data == null)
            {
                errDone.TrySetResult();
                return;
            }
            lock (stderr)
            {
                if (stderr.Length < 200_000)
                    stderr.AppendLine(e.Data);
            }
            onStdErr?.Invoke(e.Data);
        };
        try
        {
            p.Start();
        }
        catch (System.ComponentModel.Win32Exception ex)
        {
            throw new UserFacingException($"Couldn't start {Path.GetFileName(exe)}: {ex.Message}");
        }
        p.StandardInput.Close();
        p.BeginOutputReadLine();
        p.BeginErrorReadLine();
        using (
            ct.Register(() =>
            {
                try
                {
                    p.Kill(entireProcessTree: true);
                }
                catch { }
            })
        )
        {
            await p.WaitForExitAsync(CancellationToken.None).ConfigureAwait(false);
            await Task.WhenAll(outDone.Task, errDone.Task)
                .WaitAsync(TimeSpan.FromSeconds(5))
                .ContinueWith(_ => { })
                .ConfigureAwait(false);
        }
        ct.ThrowIfCancellationRequested();
        string o,
            e2;
        lock (stdout)
            o = stdout.ToString();
        lock (stderr)
            e2 = stderr.ToString();
        return new ProcessResult(p.ExitCode, o, e2);
    }
}
