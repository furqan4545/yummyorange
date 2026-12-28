using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using System.Text;
using System.Windows;
using YummyOrange.Core;
using OleData = System.Runtime.InteropServices.ComTypes.IDataObject;

namespace YummyOrange;

// Native IDropTarget: Win32 POINTL is passed by value, even on x64.
[ComVisible(true), Guid("00000122-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IOleDropTarget
{
    [PreserveSig] int DragEnter(OleData data, uint keys, long point, ref uint mask);
    [PreserveSig] int DragOver(uint keys, long point, ref uint mask);
    [PreserveSig] int DragLeave();
    [PreserveSig] int Drop(OleData data, uint keys, long point, ref uint mask);
}

[ComVisible(true), ClassInterface(ClassInterfaceType.None)]
internal sealed class ExplorerDropTarget : IOleDropTarget, IDisposable
{
    [DllImport("ole32.dll")] static extern int OleInitialize(nint reserved);
    [DllImport("ole32.dll")] static extern void OleUninitialize();
    [DllImport("ole32.dll")] static extern int RegisterDragDrop(nint hwnd,[MarshalAs(UnmanagedType.Interface)] IOleDropTarget target);
    [DllImport("ole32.dll")] static extern int RevokeDragDrop(nint hwnd);
    [DllImport("ole32.dll")] static extern void ReleaseStgMedium(ref STGMEDIUM data);
    [DllImport("shell32.dll",CharSet=CharSet.Unicode)] static extern uint DragQueryFileW(nint drop,uint index,StringBuilder? path,uint size);

    nint window;
    IReadOnlyList<string> payload = [];
    readonly Func<IReadOnlyList<string>,bool> enter;
    readonly Func<Point,int> aim;
    readonly Action<int> finish;
    readonly Action leave;

    internal ExplorerDropTarget(Func<IReadOnlyList<string>,bool> enter,Func<Point,int> aim,Action<int> finish,Action leave)
    {
        this.enter=enter;
        this.aim=aim;
        this.finish=finish;
        this.leave=leave;
    }

    internal bool Attach(nint hwnd)
    {
        if (OleInitialize(0) < 0) return false;
        if (RegisterDragDrop(hwnd,this) != 0)
        {
            OleUninitialize();
            return false;
        }
        window=hwnd;
        return true;
    }

    public void Dispose()
    {
        if (window!=0) { RevokeDragDrop(window); OleUninitialize(); }
        window=0;
        payload=[];
    }

    // Only read the shell's list of paths. Never request FileContents or open a file inside OLE.
    internal static IReadOnlyList<string> Files(OleData data)
    {
        var format = new FORMATETC { cfFormat=15, dwAspect=DVASPECT.DVASPECT_CONTENT, lindex=-1, tymed=TYMED.TYMED_HGLOBAL };
        if (data.QueryGetData(ref format)!=0) return DropData.Items(new DataObject(data));
        data.GetData(ref format,out STGMEDIUM storage);
        try
        {
            if (storage.tymed!=TYMED.TYMED_HGLOBAL || storage.unionmember==0) return [];
            uint count=DragQueryFileW(storage.unionmember,uint.MaxValue,null,0);
            if (count is 0 or > 10000) return [];
            var files = new List<string>((int)count);
            for (uint i=0;i<count;i++)
            {
                uint length=DragQueryFileW(storage.unionmember,i,null,0);
                if (length is 0 or > 32767) return [];
                var buffer = new StringBuilder((int)length+1);
                if (DragQueryFileW(storage.unionmember,i,buffer,length+1)!=length) return [];
                string path=buffer.ToString();
                if (!System.IO.Path.IsPathFullyQualified(path)) return [];
                files.Add(path);
            }
            return files;
        }
        finally { ReleaseStgMedium(ref storage); }
    }

    static Point Screen(long point) => new(unchecked((int)point),unchecked((int)(point >> 32)));
    internal void Reset() => payload = [];

    public int DragEnter(OleData data,uint keys,long point,ref uint mask)
    {
        Reset();
        try
        {
            var files=Files(data);
            if (DropData.Effect((DragDropEffects)mask,files)!=DragDropEffects.None && enter(files))
                payload=files;
            return DragOver(keys,point,ref mask);
        }
        catch { mask=0; return 0; }
    }

    public int DragOver(uint keys,long point,ref uint mask)
    {
        uint allowed=mask;
        mask=0;
        try
        {
            if (payload.Count>0 && aim(Screen(point))>=0)
                mask=(uint)DropData.Effect((DragDropEffects)allowed,payload);
        }
        catch { Reset(); }
        return 0;
    }

    public int DragLeave()
    {
        Reset();
        try { leave(); } catch { }
        return 0;
    }

    public int Drop(OleData data,uint keys,long point,ref uint mask)
    {
        var selected=payload;
        Reset();
        var effect=DropData.Effect((DragDropEffects)mask,selected);
        mask=0;
        try
        {
            int index=effect!=DragDropEffects.None && DropData.Same(selected, Files(data)) ? aim(Screen(point)) : -1;
            finish(index);
            if (index>=0) mask=(uint)effect;
        }
        catch { mask=0; }
        return 0;
    }
}
