using System.IO;
using System.Reflection;
using YummyOrange.Core;

// yo: everything the wheel does, from a terminal.
//   yo --list <files>                          petals each wheel shows for these files
//   yo --convert <id> <files>                  e.g. yo --convert jpg photo.heic
//   yo --tool <id> [--opt key=value] <files>   e.g. yo --tool trim --opt start=0:05 --opt end=0:20 clip.mp4
//   yo --action <id> <files>                   e.g. yo --action zip a.txt b.txt
//   yo --install ffmpeg|yt-dlp                 fetch a helper (Windows)

Platform.Current = new YummyOrange.WindowsPlatform();
return await Cli.Run(args);

static class Cli
{
    public static async Task<int> Run(string[] args)
    {
        if (args.Length == 0 || args[0] is "-h" or "--help" or "/?")
        {
            Usage();
            return args.Length == 0 ? 2 : 0;
        }
        if (args[0] is "--version" or "-v")
        {
            Console.WriteLine(
                Assembly
                    .GetExecutingAssembly()
                    .GetCustomAttribute<AssemblyInformationalVersionAttribute>()
                    ?.InformationalVersion?.Split('+')[0]
            );
            return 0;
        }
        var options = new ToolOptions();
        var files = new List<string>();
        string? mode = null,
            id = null;
        for (var i = 0; i < args.Length; i++)
        {
            var a = args[i];
            switch (a)
            {
                case "--protect" or "--unlock":
                    if (i + 1 >= args.Length) return Fail("Password required.");
                    mode = "tool";
                    id = a[2..];
                    options["password"] = args[++i];
                    break;
                case "--list":
                    mode = "list";
                    break;
                case "--convert" or "--tool" or "--action" or "--install":
                    if (i + 1 >= args.Length)
                        return Fail($"{a} needs a name.");
                    mode = a[2..];
                    id = args[++i];
                    break;
                case "--opt":
                    if (i + 1 >= args.Length || !args[i + 1].Contains('='))
                        return Fail("--opt needs key=value.");
                    var kv = args[++i].Split('=', 2);
                    options[kv[0]] = kv[1];
                    break;
                default:
                    if (a.StartsWith("--"))
                        return Fail($"Unknown option {a}.");
                    files.Add(Kinds.IsLink(a) ? a : Path.GetFullPath(a));
                    break;
            }
        }
        if (mode == null)
        {
            Usage();
            return 2;
        }
        if (mode == "install")
        {
            try
            {
                await ToolInstaller.InstallAsync(
                    id!,
                    new JobRunner.Relay(Bar),
                    CancellationToken.None
                );
                Console.Error.WriteLine();
                return 0;
            }
            catch (UserFacingException ex)
            {
                return Fail(ex.Message);
            }
        }
        var missing = files.FirstOrDefault(f =>
            !Kinds.IsLink(f) && !File.Exists(f) && !Directory.Exists(f)
        );
        if (missing != null)
            return Fail($"No such file: {missing}");
        if (mode == "list")
        {
            foreach (var wheel in Enum.GetValues<Wheel>())
            {
                var cmds =
                    files.Count == 0
                        ? Registry.All.Where(c => c.Wheel == wheel).ToList()
                        : Registry.For(wheel, files);
                Console.WriteLine(
                    $"{wheel}: {string.Join(", ", cmds.Select(c => c.Id).Distinct())}"
                );
            }
            return 0;
        }
        if (files.Count == 0)
            return Fail("Name at least one file.");
        var wheelOf = mode switch
        {
            "convert" => Wheel.Convert,
            "tool" => Wheel.Tools,
            _ => Wheel.Actions,
        };
        if (wheelOf == Wheel.Tools && id == "zip") wheelOf = Wheel.Actions;
        var command = Registry.Find(wheelOf, id!, files);
        if (command == null)
            return Fail($"There's no {mode} called {id}. Try: yo --list");
        if (!command.Applies(files))
            return Fail(
                $"{command.PlainTitle} doesn't apply to {(files.Count == 1 ? "this file" : "these files")}."
            );
        foreach (var field in command.Fields?.Invoke(files) ?? [])
            if (!options.ContainsKey(field.Key))
                options[field.Key] = field.Default;

        using var cts = new CancellationTokenSource();
        Console.CancelKeyPress += (_, e) =>
        {
            e.Cancel = true;
            cts.Cancel();
        };
        try
        {
            var result = await JobRunner.RunAsync(
                command,
                files,
                options,
                new JobRunner.Relay(Bar),
                cts.Token
            );
            if (lastPct >= 0 && !Console.IsErrorRedirected)
                Console.Error.Write("\r" + new string(' ', 40) + "\r");
            foreach (var o in result.Outputs)
                Console.WriteLine(o);
            if (
                result.Outputs.Count == 0
                && result.Errors.Count == 0
                && !string.IsNullOrEmpty(command.DoneMessage)
            )
                Console.Error.WriteLine(command.DoneMessage);
            foreach (var e in result.Errors)
                Console.Error.WriteLine($"{e.Input}: {e.Message}");
            return result.Errors.Count == 0 ? 0 : 1;
        }
        catch (MissingToolException ex)
        {
            if (ex.Tool == "LibreOffice") return Fail("Install LibreOffice or set YUMMYORANGE_OFFICE to soffice.com.");
            return Fail(
                $"{ex.Tool} isn't installed. Run: yo --install {ex.Tool}"
                    + (ToolInstaller.CanInstall ? "" : " (or install it with your package manager)")
            );
        }
        catch (OperationCanceledException)
        {
            return Fail("Cancelled.");
        }
    }

    static int lastPct = -1;

    static void Bar(double p)
    {
        if (Console.IsErrorRedirected)
            return;
        var pct = (int)(p * 100);
        if (pct == lastPct)
            return;
        lastPct = pct;
        Console.Error.Write($"\r[{new string('#', pct / 5), -20}] {pct, 3}%");
    }

    static int Fail(string message)
    {
        Console.Error.WriteLine("yo: " + message);
        return 1;
    }

    static void Usage() =>
        Console.WriteLine(
            """
            yo — YummyOrange for Windows from a terminal

              yo --list [files]                         what each wheel offers for these files
              yo --convert <format> <files>             jpg, png, webp, mp4, mp3, pdf, zip…
              yo --tool <id> [--opt key=value] <files>  compress, compress-to, resize, trim, speed, rotate, merge…
              yo --action <id> <files>                  zip, copy-path, strip
              yo --install ffmpeg|yt-dlp                fetch a helper into %LOCALAPPDATA%\YummyOrange\tools

            A web link in place of a file saves the video: yo --convert mp4 https://…
            Results land next to the originals (links: in Downloads). Originals are never changed.
            """
        );
}
