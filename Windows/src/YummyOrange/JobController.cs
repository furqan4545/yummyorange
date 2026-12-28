using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using YummyOrange.Core;

namespace YummyOrange;

/// <summary>Runs a chosen petal: asks its questions, runs it off the UI thread, fetches ffmpeg or yt-dlp the first time
/// they're needed (after asking), and shows progress and results on the shelf.</summary>
internal sealed class JobController(ResultsShelf shelf)
{
    readonly HashSet<string> declined = [];

    public async void Run(Command command, IReadOnlyList<string> items)
    {
        try
        {
            await RunAsync(command, items);
        }
        catch (Exception ex)
        {
            shelf.Start(command.PlainTitle, new CancellationTokenSource()).Fail(ex.Message);
        }
    }

    async Task RunAsync(Command command, IReadOnlyList<string> items)
    {
        if (command.Wheel == Wheel.Actions && command.Id == "float" && shelf.Hang(items,null,pin:true)) return;
        var options = new ToolOptions();
        var fields = await Task.Run(()=>command.Fields?.Invoke(items));
        if (fields is { Count: > 0 })
        {
            if (command.Id is "crop-video" or "redact-video" or "trim" or "snapshot" or "bleep" or "split"
                && await Task.Run(() => ExternalTools.Find("ffmpeg")) == null)
            {
                using var prepare = new CancellationTokenSource();
                var setup = shelf.Start("ffmpeg", prepare);
                try
                {
                    bool ready = await InstallAsync("ffmpeg", setup, prepare.Token);
                    setup.SetTitle(ready ? "ffmpeg is ready" : "Cancelled");
                    setup.Finish([], [], quick: true);
                    if (!ready || prepare.IsCancellationRequested) return;
                }
                catch (OperationCanceledException) { return; }
                catch (Exception ex) { setup.Fail(ex.Message); return; }
            }
            ToolOptions? answers;
            if (command.Id is "redact" or "crop" or "crop-video" or "redact-video")
            {
                var editor = new RegionEditor(command, items[0]);
                answers = editor.ShowDialog()==true ? editor.Result : null;
            }
            else answers = AskWindow.Ask(command, fields, items);
            if (answers == null)
                return;
            options = answers;
        }

        var cts = new CancellationTokenSource();
        var quiet = command.DoneMessage != null;
        JobCard? card = quiet ? null : shelf.Start(Title(command, items), cts);
        double last = 0;
        var progress = new Progress<double>(p =>
        {
            last = p;
            card?.Report(p);
        });
        while (true)
        {
            try
            {
                var job = Task.Run(() =>
                    JobRunner.RunAsync(command, items, options, progress, cts.Token)
                );
                // A quiet action (copy, float) shows no card, unless it takes long enough to want a progress bar and Cancel.
                if (card == null && await Task.WhenAny(job, Task.Delay(700)) != job)
                {
                    card = shelf.Start(Title(command, items), cts);
                    card.Report(last);
                }
                var result = await job;
                if (cts.IsCancellationRequested) return;
                if (result.Errors.Count==0 && shelf.Hang(result.Outputs,card)) return;
                if (card == null)
                {
                    if (result.Errors.Count > 0)
                        shelf.Start(command.PlainTitle, cts).Finish([], result.Errors);
                    else if (!string.IsNullOrEmpty(command.DoneMessage))
                        shelf.Toast(command.DoneMessage);
                }
                else if (quiet && result.Outputs.Count == 0 && result.Errors.Count == 0)
                {
                    if (!string.IsNullOrEmpty(command.DoneMessage))
                        card.SetTitle(command.DoneMessage);
                    card.Finish([], [], quick: true);
                }
                else
                    card.Finish(result.Outputs, result.Errors);
                return;
            }
            catch (MissingToolException missing)
            {
                card ??= shelf.Start(Title(command, items), cts);
                if (!await InstallAsync(missing.Tool, card, cts.Token))
                {
                    card.Fail($"{command.PlainTitle} needs {missing.Tool}.");
                    return;
                }
                card.SetTitle(Title(command, items));
            }
            catch (OperationCanceledException)
            {
                return;
            }
        }
    }

    static string Title(Command c, IReadOnlyList<string> items)
    {
        var what = items.Count == 1 ? JobRunner.DisplayName(items[0]) : $"{items.Count} items";
        if (what.Length > 40)
            what = what[..39] + "…";
        return c.Wheel == Wheel.Convert ? $"{what} → {c.Title}" : $"{c.PlainTitle} · {what}";
    }

    async Task<bool> InstallAsync(string tool, JobCard card, CancellationToken ct)
    {
        if (declined.Contains(tool))
            return false;
        if (!ToolInstaller.CanInstall)
            return false;
        var answer = MessageBox.Show(
            $"YummyOrange needs {ToolInstaller.Describe(tool)}.\n\nIt's saved in your user folder and only fetched once. Download it now?",
            "YummyOrange for Windows",
            MessageBoxButton.YesNo,
            MessageBoxImage.Question
        );
        if (answer != MessageBoxResult.Yes)
        {
            declined.Add(tool);
            return false;
        }
        card.SetTitle($"Downloading {tool}…");
        var progress = new Progress<double>(card.Report);
        try
        {
            await Task.Run(() => ToolInstaller.InstallAsync(tool, progress, ct), ct);
            return ExternalTools.Find(tool) != null;
        }
        catch (UserFacingException ex)
        {
            card.Fail(ex.Message);
            throw new OperationCanceledException();
        }
    }

    /// <summary>Fetches a helper on request (the tray menu), or updates yt-dlp when sites change.</summary>
    public async void InstallFromMenu(string tool)
    {
        var cts = new CancellationTokenSource();
        var card = shelf.Start($"Downloading {tool}…", cts);
        try
        {
            var progress = new Progress<double>(card.Report);
            await Task.Run(() =>
                ToolInstaller.InstallAsync(tool, progress, cts.Token)
            );
            card.SetTitle($"{tool} is ready");
            card.Finish([], []);
        }
        catch (OperationCanceledException) { }
        catch (Exception ex)
        {
            card.Fail(ex.Message);
        }
    }
}
