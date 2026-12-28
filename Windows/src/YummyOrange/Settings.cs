using System;
using System.IO;
using System.Text.Json;
using Microsoft.Win32;

namespace YummyOrange;

/// <summary>Your choices, kept in %APPDATA%\YummyOrangeWin\settings.json. Nothing here leaves the PC.</summary>
internal sealed class Settings
{
    public WheelFinish Finish { get; set; }
    public bool Animations { get; set; } = true;
    public bool MouseOnly { get; set; }
    public bool HeldKeys { get; set; } = true;
    public bool GestureEnabled { get; set; } = true;
    public bool ClipboardHotkey { get; set; } = true;
    public bool Clothesline { get; set; } = true;
    public TickStyle Tick { get; set; } = TickStyle.Dial;
    public bool Welcomed { get; set; }

    static string Folder =>
        Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
            "YummyOrangeWin"
        );
    static string FilePath => Path.Combine(Folder, "settings.json");

    public static Settings Load()
    {
        try
        {
            if (File.Exists(FilePath))
                return JsonSerializer.Deserialize<Settings>(File.ReadAllText(FilePath))
                    ?? new Settings();
        }
        catch { }
        return new Settings();
    }

    public void Save()
    {
        try
        {
            Directory.CreateDirectory(Folder);
            var tmp = FilePath + ".tmp";
            File.WriteAllText(
                tmp,
                JsonSerializer.Serialize(this, new JsonSerializerOptions { WriteIndented = true })
            );
            File.Move(tmp, FilePath, overwrite: true);
        }
        catch { }
    }

    // MARK: start with Windows (a value under HKCU\...\Run; no admin rights needed)

    const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
    const string RunName = "YummyOrange Windows";

    public static bool StartsWithWindows
    {
        get
        {
            using var key = Registry.CurrentUser.OpenSubKey(RunKey);
            return key?.GetValue(RunName) is string;
        }
        set
        {
            using var key = Registry.CurrentUser.CreateSubKey(RunKey);
            if (value)
                key.SetValue(RunName, $"\"{Environment.ProcessPath}\" --background");
            else
                key.DeleteValue(RunName, throwOnMissingValue: false);
        }
    }

    // MARK: Explorer's Send To menu (right-click a file → Send to → YummyOrange)

    static string SendToShortcut =>
        Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.SendTo),
            "YummyOrange Windows.lnk"
        );

    public static bool InSendTo
    {
        get => File.Exists(SendToShortcut);
        set
        {
            if (!value)
            {
                try
                {
                    File.Delete(SendToShortcut);
                }
                catch { }
                return;
            }
            var shellType =
                Type.GetTypeFromProgID("WScript.Shell")
                ?? throw new InvalidOperationException("Windows Script Host is off.");
            dynamic shell = Activator.CreateInstance(shellType)!;
            try
            {
                dynamic link = shell.CreateShortcut(SendToShortcut);
                link.TargetPath = Environment.ProcessPath;
                link.Arguments = "--wheel";
                link.IconLocation = Environment.ProcessPath + ",0";
                link.Description = "Open the YummyOrange wheel for these files";
                link.Save();
            }
            finally
            {
                System.Runtime.InteropServices.Marshal.FinalReleaseComObject(shell);
            }
        }
    }
}
