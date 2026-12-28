using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Pipes;
using System.Linq;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Threading;
using YummyOrange.Core;

namespace YummyOrange;

/// <summary>The tray app. One copy runs per user; starting it again (or Send To) hands the files to the running copy.</summary>
public partial class App : Application
{
    const string InstanceName = "YummyOrangeWin";

    Mutex? single;
    Settings settings = new();
    GestureMonitor? gesture;
    WheelWindow? wheel;
    ResultsShelf? shelf;
    JobController? jobs;
    Tray? tray;
    DropPad? pad;
    Hotkey? hotkey;
    CancellationTokenSource pipeStop = new();

    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        single = new Mutex(true, $@"Local\{InstanceName}", out var first);
        if (!first)
        {
            Forward(e.Args);
            Shutdown();
            return;
        }

        DispatcherUnhandledException += (_, ex) =>
        {
            Log(ex.Exception);
            ex.Handled = true;
        };
        TaskScheduler.UnobservedTaskException += (_, ex) =>
        {
            Log(ex.Exception);
            ex.SetObserved();
        };

        Platform.Current = new WindowsPlatform();
        settings = Settings.Load();
        shelf = new ResultsShelf(settings);
        jobs = new JobController(shelf);
        wheel = new WheelWindow(settings);
        wheel.Chosen += (command, items) => jobs.Run(command, items);

        gesture = new GestureMonitor(Dispatcher) { HeldKeys = settings.HeldKeys, MouseOnly = settings.MouseOnly };
        int drag = 0;
        gesture.WheelRequested += (mode, at) =>
        {
            if (wheel.IsOpen && !wheel.InClickMode)
                wheel.SwitchMode(mode);
            else
                wheel.OpenForDrag(mode, at);
        };
        gesture.DragEnded += () =>
        {
            var completed = drag;
            DelayThen(250, () =>
            {
                if (completed == drag && wheel.IsOpen && !wheel.InClickMode) wheel.Dismiss();
            });
        };
        // A click wheel that Windows didn't let take focus still closes when you click elsewhere.
        gesture.ButtonDown += at =>
        {
            drag++;
            if (wheel.IsOpen && (!wheel.InClickMode || !wheel.Contains(at)))
                wheel.Dismiss();
        };
        gesture.EscapePressed += () =>
        {
            if (wheel.IsOpen)
                wheel.Dismiss();
        };
        gesture.Enabled = settings.GestureEnabled;

        tray = new Tray(this, settings);
        hotkey = new Hotkey();
        hotkey.Pressed += OpenWheelForClipboard;
        if (settings.ClipboardHotkey && !hotkey.SetEnabled(true))
            tray.Balloon(
                $"{Hotkey.Label} is taken",
                $"Another app already uses {Hotkey.Label}. Use \"Open Wheel for Clipboard\" in the tray menu, or Ctrl+V on the drop pad."
            );
        StartPipeServer();

        HandleArgs(e.Args);
        if (!settings.Welcomed)
        {
            settings.Welcomed = true;
            settings.Save();
            if (e.Args.Length == 0) ShowDropPad();
        }
    }

    void DelayThen(int ms, Action action)
    {
        var t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(ms) };
        t.Tick += (_, _) =>
        {
            t.Stop();
            action();
        };
        t.Start();
    }

    internal void MouseShortcuts(bool value)
    {
        settings.MouseOnly = value;
        settings.Save();
        if (gesture != null) gesture.MouseOnly = value;
    }

    internal void HeldShortcuts(bool value)
    {
        settings.HeldKeys = value;
        settings.Save();
        if (gesture != null) gesture.HeldKeys = value;
    }

    internal bool GestureEnabled
    {
        get => settings.GestureEnabled;
        set
        {
            settings.GestureEnabled = value;
            if (!value) wheel?.Dismiss();
            settings.Save();
            if (gesture != null)
                gesture.Enabled = value;
        }
    }

    internal void ShowDropPad()
    {
        if (pad == null)
        {
            pad = new DropPad(settings);
            pad.Closed += (_, _) => pad = null;
            pad.Dropped += items => OpenWheelFor(items);
            pad.Pasted += OpenWheelForClipboard;
        }
        pad.Show();
        pad.Activate();
    }

    internal void OpenWheelFor(IReadOnlyList<string> items)
    {
        if (items.Count == 0)
        {
            ShowDropPad();
            return;
        }
        wheel?.OpenForClick(items, Native.Cursor());
    }

    /// <summary>Win+Alt+V, the tray item, or Ctrl+V on the drop pad: the wheel for whatever is on the clipboard.
    /// A pasted picture opens on Actions (Save, Copy Text, Float…); files and links on Convert.</summary>
    internal void OpenWheelForClipboard()
    {
        var clip = ClipboardInput.Read();
        if (clip.Items.Count == 0)
        {
            shelf?.Toast("Nothing on the clipboard to use");
            return;
        }
        wheel?.OpenForClick(
            clip.Items,
            Native.Cursor(),
            clip.IsPicture ? Wheel.Actions : Wheel.Convert
        );
    }

    internal bool ClipboardHotkeyOn => hotkey?.IsOn == true;

    /// <summary>Turns Win+Alt+V on or off; false when another app owns it.</summary>
    internal bool SetClipboardHotkey(bool on)
    {
        var ok = hotkey?.SetEnabled(on) ?? false;
        settings.ClipboardHotkey = on && ok;
        settings.Save();
        return ok;
    }

    internal void InstallTool(string tool) => jobs?.InstallFromMenu(tool);

    internal void Quit()
    {
        pipeStop.Cancel();
        hotkey?.Dispose();
        gesture?.Dispose();
        tray?.Dispose();
        Shutdown();
    }

    protected override void OnExit(ExitEventArgs e)
    {
        gesture?.Dispose();
        tray?.Dispose();
        try
        {
            single?.ReleaseMutex();
        }
        catch { }
        base.OnExit(e);
    }

    // MARK: arguments: "--wheel <files>" (Send To), "--background" (start with Windows), or files (open with)

    void HandleArgs(string[] args)
    {
        var files = args.Where(a => !a.StartsWith("--"))
            .Select(a => Kinds.IsLink(a) ? a : Path.GetFullPath(a))
            .Where(a => Kinds.IsLink(a) || File.Exists(a) || Directory.Exists(a))
            .ToList();
        if (files.Count > 0)
            OpenWheelFor(files);
        else if (args.Contains("--wheel"))
            ShowDropPad();
    }

    static string PipeName => $"{InstanceName}-{Environment.UserName}";

    static void Forward(string[] args)
    {
        try
        {
            // Explorer gave this copy the right to come to the front; pass it on so the wheel can take focus.
            Native.AllowSetForegroundWindow(Native.ASFW_ANY);
            using var client = new NamedPipeClientStream(
                ".",
                PipeName,
                PipeDirection.Out,
                PipeOptions.CurrentUserOnly
            );
            client.Connect(2000);
            var full = args.Select(a =>
                    a.StartsWith("--") || Kinds.IsLink(a) ? a : Path.GetFullPath(a)
                )
                .ToArray();
            using var w = new StreamWriter(client);
            w.Write(JsonSerializer.Serialize(full));
        }
        catch { }
    }

    void StartPipeServer()
    {
        var token = pipeStop.Token;
        Task.Run(async () =>
        {
            while (!token.IsCancellationRequested)
            {
                try
                {
                    await using var server = new NamedPipeServerStream(
                        PipeName,
                        PipeDirection.In,
                        1,
                        PipeTransmissionMode.Byte,
                        PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly
                    );
                    await server.WaitForConnectionAsync(token);
                    using var r = new StreamReader(server);
                    var text = await r.ReadToEndAsync(token);
                    var args = JsonSerializer.Deserialize<string[]>(text) ?? [];
                    await Dispatcher.InvokeAsync(() =>
                    {
                        if (args.Length == 0)
                            ShowDropPad();
                        else
                            HandleArgs(args);
                    });
                }
                catch (OperationCanceledException)
                {
                    return;
                }
                catch (Exception ex)
                {
                    Log(ex);
                    await Task.Delay(500);
                }
            }
        });
    }

    internal static string LogPath =>
        Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "YummyOrangeWin",
            "log.txt"
        );

    internal static void Log(Exception ex)
    {
        try
        {
            var path = LogPath;
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            if (File.Exists(path) && new FileInfo(path).Length > 512 * 1024)
                File.Delete(path);
            File.AppendAllText(path, $"{DateTime.Now:u} {ex}\n\n");
        }
        catch { }
    }
}
