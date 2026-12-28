using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Interop;
using Microsoft.Win32;
using Windows.ApplicationModel.DataTransfer;
using Windows.Storage;
using YummyOrange.Core;

namespace YummyOrange;

public sealed partial class WindowsPlatform : IShellActions
{
    readonly List<Window> shares = [];
    static string DirectoryOf(string file) => Directory.Exists(file) ? file : Path.GetDirectoryName(file)!;

    public async Task<IReadOnlyList<string>> InvokeAsync(string id,IReadOnlyList<string> files,CancellationToken ct)
    {
        if (Application.Current == null) throw new UserFacingException("Open YummyOrange to use this action.");
        var ui = Application.Current.Dispatcher;
        switch(id)
        {
            case "copy":
                await ui.InvokeAsync(() => {
                    var data = new StringCollection();
                    data.AddRange(files.ToArray());
                    System.Windows.Clipboard.SetFileDropList(data);
                });
                break;
            case "reveal":
                foreach (var group in files.GroupBy(Path.GetDirectoryName).Take(12))
                {
                    ct.ThrowIfCancellationRequested();
                    Process.Start(new ProcessStartInfo(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows),"explorer.exe"),
                        "/select,\"" + group.First() + "\"") { UseShellExecute = false });
                }
                break;
            case "terminal":
                Process.Start(new ProcessStartInfo(Path.Combine(Environment.SystemDirectory,@"WindowsPowerShell\v1.0\powershell.exe"), "-NoProfile")
                    { WorkingDirectory=DirectoryOf(files[0]), UseShellExecute=true });
                break;
            case "copy-to":
                var dest = await ui.InvokeAsync(() => {
                    var dialog = new OpenFolderDialog { Title="Copy to" };
                    return dialog.ShowDialog() == true ? dialog.FolderName : null;
                });
                if (dest == null) return [];
                var outputs = new List<string>();
                foreach(var f in files)
                {
                    ct.ThrowIfCancellationRequested();
                    string name = Path.GetFileName(Path.TrimEndingDirectorySeparator(f));
                    if (Directory.Exists(f))
                    {
                        if (name.Length == 0 || (dest + "\\").StartsWith(Path.TrimEndingDirectorySeparator(f)+"\\", StringComparison.OrdinalIgnoreCase))
                            throw new UserFacingException("Choose a folder outside the source.");
                        var result = OutputPaths.Unique(dest,name,"");
                        string staging = Path.Combine(dest,".yo-" + Guid.NewGuid().ToString("N"));
                        try
                        {
                            CopyFolder(f,staging,ct);
                            Directory.Move(staging,result);
                            outputs.Add(result);
                        }
                        finally { if (Directory.Exists(staging)) OutputPaths.TryDeleteDir(staging); }
                    }
                    else
                    {
                        string result = OutputPaths.Unique(dest,Path.GetFileNameWithoutExtension(f),Path.GetExtension(f).TrimStart('.'));
                        File.Copy(f,result,false);
                        outputs.Add(result);
                    }
                }
                return outputs;
            case "share-files":
                var storage = new List<IStorageItem>();
                foreach (var file in files)
                {
                    ct.ThrowIfCancellationRequested();
                    storage.Add(await StorageFile.GetFileFromPathAsync(file));
                }
                await ui.InvokeAsync(()=>Share(storage));
                break;
        }
        return [];
    }

    static void CopyFolder(string from,string dest,CancellationToken ct)
    {
        if (File.GetAttributes(from).HasFlag(System.IO.FileAttributes.ReparsePoint))
            throw new UserFacingException("Choose the original folder.");
        Directory.CreateDirectory(dest);
        foreach (var item in Directory.EnumerateFileSystemEntries(from))
        {
            ct.ThrowIfCancellationRequested();
            string target = Path.Combine(dest,Path.GetFileName(item));
            if (Directory.Exists(item)) CopyFolder(item,target,ct);
            else File.Copy(item,target,false);
        }
    }

    void Share(List<IStorageItem> items)
    {
        var owner = new Window {
            ShowInTaskbar=false, Width=1, Height=1, WindowStyle=WindowStyle.None, AllowsTransparency=true,
            Opacity=.01, WindowStartupLocation=WindowStartupLocation.CenterScreen,Title="YummyOrange"
        };
        shares.Add(owner);
        owner.Show();
        try
        {
            var hwnd = new WindowInteropHelper(owner).Handle;
            var manager = DataTransferManagerInterop.GetForWindow(hwnd);
            void Send(DataTransferManager sender,DataRequestedEventArgs args)
            {
                args.Request.Data.Properties.Title = items.Count == 1 ? items[0].Name : $"{items.Count} files";
                args.Request.Data.SetStorageItems(items);
            }
            manager.DataRequested += Send;
            owner.Closed += (_,_) => { manager.DataRequested -= Send; shares.Remove(owner); };
            DataTransferManagerInterop.ShowShareUIForWindow(hwnd);
            owner.Activated += (_,_)=>owner.Dispatcher.BeginInvoke(()=> { if (owner.IsVisible) owner.Close(); });
            _ = Task.Delay(TimeSpan.FromMinutes(2)).ContinueWith(_=> owner.Dispatcher.BeginInvoke(()=> { if(owner.IsVisible) owner.Close(); }));
        }
        catch { owner.Close(); shares.Remove(owner); throw; }
    }
}
