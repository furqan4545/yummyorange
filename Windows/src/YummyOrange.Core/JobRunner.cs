namespace YummyOrange.Core;

public sealed record JobError(string Input, string Message);

public sealed record JobResult(IReadOnlyList<string> Outputs, IReadOnlyList<JobError> Errors)
{
    public bool Succeeded => Errors.Count == 0;
}

/// <summary>Runs a command over its items: once with all of them, or once per item (a failure on one doesn't stop the rest).
/// A missing helper (ffmpeg, yt-dlp) and cancelling stop the whole job, so the app can fetch the helper and run it again.</summary>
public static class JobRunner
{
    public static async Task<JobResult> RunAsync(
        Command command,
        IReadOnlyList<string> items,
        ToolOptions options,
        IProgress<double>? progress,
        CancellationToken ct
    )
    {
        var outputs = new List<string>();
        var errors = new List<JobError>();
        var batches = command.Combines || (command.Wheel == Wheel.Convert && command.Id == "pptx" && Kinds.All(items,MediaKind.Image))
            ? [items]
            : items.Select(i => (IReadOnlyList<string>)[i]).ToList();
        for (var b = 0; b < batches.Count; b++)
        {
            ct.ThrowIfCancellationRequested();
            var index = b;
            var sub =
                progress == null
                    ? null
                    : new Relay(p =>
                        progress.Report((index + Math.Clamp(p, 0, 1)) / batches.Count)
                    );
            try
            {
                outputs.AddRange(
                    await command.Run(batches[b], options, sub, ct).ConfigureAwait(false)
                );
            }
            catch (MissingToolException)
            {
                throw;
            }
            catch (OperationCanceledException)
            {
                throw;
            }
            catch (Exception ex)
            {
                var who = command.Combines
                    ? $"{batches[b].Count} items"
                    : DisplayName(batches[b][0]);
                errors.Add(
                    new JobError(
                        who,
                        ex is UserFacingException
                            ? ex.Message
                            : $"{ex.GetType().Name}: {ex.Message}"
                    )
                );
            }
        }
        progress?.Report(1);
        return new JobResult(outputs, errors);
    }

    public static string DisplayName(string item) =>
        Kinds.IsLink(item) ? item : Path.GetFileName(item.TrimEnd('\\', '/'));

    /// <summary>Reports straight away on the calling thread (Progress&lt;T&gt; would post, and reorder, its reports).</summary>
    public sealed class Relay(Action<double> report) : IProgress<double>
    {
        public void Report(double value) => report(value);
    }
}
