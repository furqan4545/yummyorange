using System;
using System.IO;
using System.Runtime.InteropServices;
using OleData = System.Runtime.InteropServices.ComTypes.IDataObject;
using System.Linq;
using System.Threading;
using System.Runtime.ExceptionServices;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using YummyOrange.Core;
using Xunit;

namespace YummyOrange.Windows.Tests;

public class WheelTests
{
    [Fact]
    public void Boundaries_and_gaps_are_inert_across_both_rings()
    {
        foreach (double scale in new[] { 1, 1.25, 1.5, 2 })
        for (int count = 1; count <= 24; count++)
        {
            var wheel = new WheelLayout(count);
            Assert.Equal(count <= 8 ? 372 : 514, wheel.Side);
            Assert.Equal(-1, wheel.Index(default, 0));
            Assert.Equal(-1, wheel.Index(new Point(122, 0), 0));
            Assert.Equal(-1, wheel.Index(new Point(207, 0), 0));
            for (int i = 0; i < count; i++)
            {
                var petal = wheel.Petals[i];
                var a = petal.Anchor;
                var point = new Point(Math.Round(a.X * scale) / scale, Math.Round(a.Y * scale) / scale);
                Assert.Equal(i, wheel.Index(point));
                double r = (petal.Inner + petal.Outer) / 2;
                var gap = WheelLayout.Petal.Polar(r, petal.Angle + petal.Sector / 2);
                Assert.Equal(-1, wheel.Index(gap));
                Assert.Equal(i, wheel.Index(gap, i));
            }
        }
        Assert.Equal(0, new WheelLayout(3).Index(new(-82, 0)));
        Assert.Equal(3, new WheelLayout(9).Index(new(0, -155)));
        Assert.InRange(WheelLayout.Spring(.1), .74, .76);
        Assert.InRange(WheelLayout.Spring(.2), .94, .96);
    }

    [Fact]
    public void Drag_payload_has_no_move_semantics() => Sta(() =>
    {
        string[] paths = [@"C:\Foto con spazi\città 日.png", @"D:\Documenti\β.pdf"];
        var data = new DataObject(DataFormats.FileDrop, paths);
        Assert.Equal(paths, DropData.Items(data));
        Assert.Empty(DropData.Items(new DataObject(DataFormats.UnicodeText, "plain text")));
        Assert.Equal(DragDropEffects.None, DropData.Effect(DragDropEffects.All, []));
        Assert.Equal(DragDropEffects.None, DropData.Effect(DragDropEffects.Move | DragDropEffects.Link, paths));
        Assert.Equal(DragDropEffects.Copy, DropData.Effect(DragDropEffects.All, paths));
        Assert.Equal(DragDropEffects.Link, DropData.Effect(DragDropEffects.Link, ["https://example.org/"]));
        Assert.Equal(Wheel.Convert, GestureMonitor.WheelFor(Native.VK_LSHIFT));
        Assert.Equal(Wheel.Tools, GestureMonitor.WheelFor(Native.VK_RCONTROL));
        Assert.Equal(Wheel.Actions, GestureMonitor.WheelFor(Native.VK_LMENU));
        Assert.Null(GestureMonitor.WheelFor(65));
    });

    [Fact]
    public void Real_WPF_face_renders_offscreen() => Sta(() =>
    {
        foreach (Wheel mode in Enum.GetValues<Wheel>())
        foreach (WheelFinish finish in new[] { WheelFinish.Light, WheelFinish.Dark })
        {
            var face = new WheelFace { Finish = finish, Animate = false };
            var list = Registry.For(mode, [@"C:\test\lake.png"], macLayout:true);
            face.Present(mode, list);
            face.Select(0);
            var side = (int)face.Layout.Side;
            face.Measure(new Size(side, side));
            face.Arrange(new Rect(0, 0, side, side));
            face.UpdateLayout();
            var render = new RenderTargetBitmap(2 * side, 2 * side, 192, 192, PixelFormats.Pbgra32);
            render.Render(face);
            byte[] pixel = new byte[4];
            render.CopyPixels(new Int32Rect(side, side, 1, 1), pixel, 4, 0);
            Assert.True(pixel[3] > 170);
            if (Environment.GetEnvironmentVariable("YO_RENDER_DIR") is string dir)
            {
                Directory.CreateDirectory(dir);
                var encoder = new PngBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(render));
                using var output = File.Create(Path.Combine(dir, $"{mode}-{finish}.png"));
                encoder.Save(output);
            }
        }
    });

    [DllImport("shell32.dll",CharSet=CharSet.Unicode)]
    static extern int SHParseDisplayName(string name,nint context,out nint pidl,uint attributes,out uint actual);
    [DllImport("shell32.dll")]
    static extern int SHCreateItemFromIDList(nint pidl,ref Guid iid,[MarshalAs(UnmanagedType.Interface)] out IShellItem item);
    [ComImport,Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IShellItem
    {
        void BindToHandler(nint ctx,ref Guid handler,ref Guid iid,[MarshalAs(UnmanagedType.Interface)] out OleData data);
    }
    [DllImport("ole32.dll")] static extern int OleInitialize(nint reserved);
    [DllImport("ole32.dll")] static extern void OleUninitialize();

    // Call through the actual COM boundary. A direct managed call can't detect an invalid
    // exposed interface, marshaling failure or a mismatched POINTL / DROPEFFECT signature.
    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    delegate int WithData(nint self, nint data, uint keys, long point, ref uint mask);
    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    delegate int Over(nint self, uint keys, long point, ref uint mask);
    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    delegate int Leave(nint self);

    static T Method<T>(nint self,int slot) where T : Delegate =>
        Marshal.GetDelegateForFunctionPointer<T>(Marshal.ReadIntPtr(Marshal.ReadIntPtr(self),slot*IntPtr.Size));

    [Fact]
    public void Native_drag_leave_cancels_the_selection() => Sta(() =>
    {
        bool cancelled=false;
        using var target = new ExplorerDropTarget(_=>true,_=>0,_=>Assert.Fail("Unexpected drop"),()=>cancelled=true);
        var ptr=Marshal.GetComInterfaceForObject(target,typeof(IOleDropTarget));
        try
        {
            Assert.Equal(0,Method<Leave>(ptr,5)(ptr));
            Assert.True(cancelled);
            uint mask=3;
            Assert.Equal(0,Method<Over>(ptr,4)(ptr,1,0,ref mask));
            Assert.Equal(0u,mask);
        }
        finally { Marshal.Release(ptr); }
    });

    [Fact]
    public void Shell_data_object_selects_a_real_petal_and_preserves_input() => Sta(() =>
    {
        // No Explorer window, desktop input or clipboard. The Windows shell creates the real IDataObject.
        Marshal.ThrowExceptionForHR(OleInitialize(0));
        string dir=Directory.CreateTempSubdirectory("YOWheel").FullName;
        nint pidl=0;
        try
        {
            string path=Path.Combine(dir,"Foto città 日.png");
            using(var pic = new ImageMagick.MagickImage(ImageMagick.MagickColors.Coral,32,24))
                pic.Write(path);
            byte[] original=File.ReadAllBytes(path);
            Marshal.ThrowExceptionForHR(SHParseDisplayName(path,0,out pidl,0,out _));
            Guid iid=typeof(OleData).GUID;
            var shell = typeof(IShellItem).GUID;
            Marshal.ThrowExceptionForHR(SHCreateItemFromIDList(pidl,ref shell,out var item));
            Guid bhid = new("B8C0BD9F-ED24-455C-83E6-D5390C4FE8C4");
            item.BindToHandler(0,ref bhid,ref iid,out var data);
            Assert.Equal(path,Assert.Single(ExplorerDropTarget.Files(data)),ignoreCase:true);
            var cmds=Registry.For(Wheel.Convert,[path],macLayout:true);
            var wheel=new WheelLayout(cmds.Count);
            int choice=-1;
            using var target = new ExplorerDropTarget(items=>string.Equals(items.Single(),path,StringComparison.OrdinalIgnoreCase),
                p=>wheel.Index(p),i=>choice=i,()=>{});
            const long top = -84L << 32;
            uint mask=3;
            var ptr=Marshal.GetComInterfaceForObject(target,typeof(IOleDropTarget));
            nint source=0;
            try
            {
                source=Marshal.GetComInterfaceForObject(data,typeof(OleData));
                Assert.Equal(0,Method<WithData>(ptr,3)(ptr,source,1,0,ref mask));
                Assert.Equal(0u,mask);
                mask=3;
                Assert.Equal(0,Method<Over>(ptr,4)(ptr,1,top,ref mask));
                Assert.Equal(1u,mask);
                mask=3;
                Assert.Equal(0,Method<WithData>(ptr,6)(ptr,source,0,top,ref mask));
                Assert.Equal(1u,mask);
            }
            finally
            {
                if (source!=0) Marshal.Release(source);
                Marshal.Release(ptr);
            }
            Assert.Equal(0,choice);
            Assert.Equal(1u,mask);
            Assert.Equal("jpg",cmds[choice].Id);
            var result=JobRunner.RunAsync(cmds[choice],[path],new(),null,default).GetAwaiter().GetResult();
            var jpg=Assert.Single(result.Outputs);
            using var converted = new ImageMagick.MagickImage(jpg);
            Assert.Equal(ImageMagick.MagickFormat.Jpeg,converted.Format);
            Assert.Equal(original,File.ReadAllBytes(path));
            mask=3; target.DragEnter(data,1,top,ref mask);
            mask=2; target.Drop(data,0,top,ref mask);
            Assert.Equal(0u,mask);
            Assert.Equal(-1,choice);
            mask=3; target.DragEnter(data,1,top,ref mask);
            target.DragLeave();
            mask=3; target.Drop(data,0,top,ref mask);
            Assert.Equal(0u,mask);
            mask=3; target.DragEnter(data,1,top,ref mask);
            var stale=(OleData)new DataObject(DataFormats.FileDrop,new[]{jpg});
            mask=3; target.Drop(stale,0,top,ref mask);
            Assert.Equal(0u,mask);
            Assert.Equal(-1,choice);
        }
        finally
        {
            if(pidl!=0) Marshal.FreeCoTaskMem(pidl);
            Directory.Delete(dir,true);
            OleUninitialize();
        }
    });

    [Fact]
    public void Selection_is_rounded_outward_and_clipped()
    {
        Assert.Equal(new Int32Rect(20,40,80,40),RegionEditor.Pixels(new Rect(10,20,45,20),.5,100,100));
        Assert.Equal(new Int32Rect(0,1,45,21),RegionEditor.Pixels(new Rect(.25,.5,22,10.3),.5,100,100));
        Assert.Equal(new Int32Rect(0,0,40,20),RegionEditor.Pixels(new Rect(-1,-1,21,11),.5,100,100));
    }

    [Fact]
    public void Feedback_is_short_deterministic_pcm_without_playback()
    {
        foreach(var style in Enum.GetValues<TickStyle>().Skip(1))
        {
            var bytes=Feedback.Wave(style);
            Assert.Equal("RIFF",System.Text.Encoding.ASCII.GetString(bytes,0,4));
            Assert.Equal(48000,BitConverter.ToInt32(bytes,24));
            Assert.InRange(bytes.Length,3000,13000);
            Assert.Equal(bytes,Feedback.Wave(style));
        }
    }

    [Fact]
    public void Clicking_a_cut_again_removes_it_and_marks_remain_sorted()
    {
        Assert.Equal("1.125, 3",MediaStrip.ToggleCut("0:03",1.125,5));
        Assert.Equal("3",MediaStrip.ToggleCut("1.125, 3",1.12,5));
        Assert.Equal("",MediaStrip.ToggleCut("",5,5));
    }

    [Theory]
    [InlineData("clip.mp4",false)]
    [InlineData("tone.wav",true)]
    public async System.Threading.Tasks.Task Media_strip_contains_eight_frames_or_a_waveform(string name,bool sound)
    {
        if (ExternalTools.Find("ffmpeg")==null) return;
        var source=Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "../../../../../../Tests/fixtures/core",name));
        using var limit=new CancellationTokenSource(TimeSpan.FromSeconds(30));
        var preview=await MediaStrip.Preview(source,sound,limit.Token);
        Assert.True(preview.Duration>0);
        Assert.True(preview.Image.IsFrozen);
        Assert.Equal(1056, preview.Image.PixelWidth);
        Assert.Equal(128, preview.Image.PixelHeight);
    }

    sealed class PreviewPages : IProgress<(int Page,BitmapSource Image)>
    {
        public readonly System.Collections.Generic.List<int> Numbers = [];
        public void Report((int Page,BitmapSource Image) item)
        {
            Assert.True(item.Image.IsFrozen);
            Assert.InRange(item.Image.PixelWidth,1,164);
            Assert.InRange(item.Image.PixelHeight,1,208);
            Numbers.Add(item.Page);
        }
    }

    [Fact]
    public async System.Threading.Tasks.Task Page_thumbnails_reorder_without_replacing_source_pages()
    {
        var file=Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "../../../../../../Tests/fixtures/core/report.pdf"));
        var previews=new PreviewPages();
        var original=File.ReadAllBytes(file);
        await PageStrip.Render(file,previews,CancellationToken.None);
        Assert.Equal(new[]{1,2,3},previews.Numbers);
        PageStrip.Reorder(previews.Numbers,2,0);
        PageStrip.Reorder(previews.Numbers,0,-1);
        Assert.Equal(new[]{3,1,2},PdfTools.ParsePages(string.Join(", ",previews.Numbers),3));
        Assert.Equal(original,File.ReadAllBytes(file));
    }

    [Fact]
    public void Fast_drags_keep_the_native_drop_surface_under_the_pointer()
    {
        var press=new Native.POINT { X=-1740,Y=-150 };
        var current=new Native.POINT { X=-1590,Y=-150 };
        Assert.Equal(current,WheelWindow.ProbeCenter(press,current,1));
        Assert.Equal(press,WheelWindow.ProbeCenter(press,current,1.5));
        Assert.Equal(press,WheelWindow.ProbeCenter(press,new Native.POINT { X=-1680,Y=-210 },1));
    }

    [Fact]
    public async System.Threading.Tasks.Task Rendering_from_a_file_stream_keeps_the_three_pdf_pages_in_order()
    {
        var file=Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "../../../../../../Tests/fixtures/core/report.pdf"));
        var dir=OutputPaths.TempDir();
        try
        {
            var pages=await new WindowsPlatform().RenderPdf(file,"png",.25,dir,null,CancellationToken.None)!;
            Assert.Equal(3,pages.Count);
            Assert.Equal("page00001.png",Path.GetFileName(pages[0]));
            Assert.All(pages,page=>Assert.True(new FileInfo(page).Length>0));
        }
        finally { OutputPaths.TryDeleteDir(dir); }
    }

    static void Sta(Action f)
    {
        Exception? error = null;
        var thread = new Thread(() => { try { f(); } catch (Exception ex) { error = ex; } });
        thread.SetApartmentState(ApartmentState.STA);
        thread.Start();
        thread.Join();
        if (error != null) ExceptionDispatchInfo.Capture(error).Throw();
    }
}
