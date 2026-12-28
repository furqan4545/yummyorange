using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Shapes;
using ImageMagick;
using YummyOrange.Core;
using Path = System.IO.Path;

namespace YummyOrange;

internal sealed class RegionEditor : Window
{
    readonly Canvas surface = new() { Background=Brushes.Black, ClipToBounds=true };
    readonly ComboBox style = new() { ItemsSource=new[]{"Black","Blur","Pixelate"},SelectedIndex=0,MinWidth=105, Margin=new Thickness(4) };
    readonly TextBlock dimensions = new() { Foreground=Theme.SubText,VerticalAlignment=VerticalAlignment.Center };
    readonly Button apply;
    readonly List<(Int32Rect region,string effect,Rectangle shape)> areas=[];
    readonly CancellationTokenSource stop = new();
    readonly bool redact;
    readonly string input;
    Point? start;
    Rectangle? rubber;
    double zoom;
    int width,height;
    internal ToolOptions? Result { get; private set; }

    internal RegionEditor(Command command,string file)
    {
        input=file;
        redact=command.Id.StartsWith("redact");
        Title=command.PlainTitle+" · "+Path.GetFileName(file);
        WindowStartupLocation=WindowStartupLocation.CenterScreen;
        Background=Theme.Panel;
        SizeToContent=SizeToContent.WidthAndHeight;
        ResizeMode=ResizeMode.NoResize;
        var body=new StackPanel { Margin=new Thickness(18),MinWidth=420 };
        var controls=new DockPanel { Margin=new Thickness(0,14,0,0) };
        apply=new Button { IsDefault=true,IsEnabled=false,Content=command.PlainTitle,Background=Theme.Pink,
            Foreground=Brushes.White,BorderThickness=new Thickness(0),Padding=new Thickness(22,8,22,8),Margin=new Thickness(4) };
        var cancel=new Button { Content="Cancel", IsCancel=true,Padding=new Thickness(12,6,12,6),Margin=new Thickness(4) };
        var undo=new Button { Content="Undo",Padding=cancel.Padding,Margin=cancel.Margin };
        foreach(var b in new[]{apply,cancel,undo}) {DockPanel.SetDock(b,Dock.Right);controls.Children.Add(b);}
        if (redact) controls.Children.Add(style);
        controls.Children.Add(dimensions);
        body.Children.Add(surface);
        body.Children.Add(controls);
        Content=body;
        dimensions.Text="Opening…";
        surface.Width=500; surface.Height=280;
        Loaded += async (_,_)=>{
            try
            {
                var preview=await Task.Run(()=>Preview(input,stop.Token),stop.Token);
                if (stop.IsCancellationRequested) return;
                width=preview.w;height=preview.h;
                zoom=Math.Min(Math.Min(SystemParameters.WorkArea.Width*.74/width,SystemParameters.WorkArea.Height*.68/height),3);
                surface.Width=width*zoom;surface.Height=height*zoom;
                surface.Background=new ImageBrush(preview.bitmap){Stretch=Stretch.Fill};
                dimensions.Text=$"{width} × {height}";
                surface.Cursor=Cursors.Cross;
            }
            catch(OperationCanceledException) { }
            catch(Exception e) { dimensions.Text=e.Message; }
        };
        Closed+=(_,_)=>stop.Cancel();
        surface.MouseLeftButtonDown+=(_,e)=>{
            if(zoom==0)return;
            if(!redact) Undo();
            start=e.GetPosition(surface);
            rubber=new Rectangle {Stroke=Theme.Pink,StrokeThickness=2,Fill=new SolidColorBrush(Color.FromArgb(56,226,102,156))};
            surface.Children.Add(rubber);
            surface.CaptureMouse();
        };
        surface.MouseMove+=(_,e)=>{if(start.HasValue) Update(e.GetPosition(surface));};
        surface.MouseLeftButtonUp+=(_,e)=>{
            if(start==null||rubber==null)return;
            var region=Update(e.GetPosition(surface));
            surface.ReleaseMouseCapture();
            if(region.Width>=2 && region.Height>=2)
            {
                string kind=((string)style.SelectedItem).ToLowerInvariant();
                if(redact) rubber.Fill=kind=="black" ? Brushes.Black : new SolidColorBrush(Color.FromArgb(193,50,45,58));
                areas.Add((region,kind,rubber));
            }
            else surface.Children.Remove(rubber);
            start=null; rubber=null; apply.IsEnabled=areas.Count!=0;
        };
        undo.Click+=(_,_)=>Undo();
        apply.Click+=(_,_)=>{
            if(areas.Count==0)return;
            var area=areas[0].region;
            Result=redact ? new ToolOptions{["boxes"]=string.Join(";",areas.Select(a=>$"{a.region.X},{a.region.Y},{a.region.Width},{a.region.Height},{a.effect}"))}
                : new ToolOptions{["x"]=area.X.ToString(),["y"]=area.Y.ToString(),["w"]=area.Width.ToString(),["h"]=area.Height.ToString()};
            DialogResult=true;
        };
    }

    void Undo()
    {
        if(areas.Count==0)return;
        surface.Children.Remove(areas[^1].shape);
        areas.RemoveAt(areas.Count-1);
        apply.IsEnabled=areas.Count>0;
        dimensions.Text=$"{width} × {height}";
    }

    Int32Rect Update(Point cursor)
    {
        var rect=new Rect(start!.Value,new Point(Math.Clamp(cursor.X,0,surface.Width),Math.Clamp(cursor.Y,0,surface.Height)));
        var shape=rubber!;
        Canvas.SetLeft(shape,rect.X);Canvas.SetTop(shape,rect.Y);shape.Width=rect.Width;shape.Height=rect.Height;
        var region=Pixels(rect,zoom,width,height);
        dimensions.Text=$"{region.Width} × {region.Height}";
        return region;
    }

    internal static Int32Rect Pixels(Rect rect,double scale,int w,int h)
    {
        int x=Math.Clamp((int)Math.Floor(rect.Left/scale),0,w);
        int y=Math.Clamp((int)Math.Floor(rect.Top/scale),0,h);
        return new Int32Rect(x,y,Math.Clamp((int)Math.Ceiling(rect.Right/scale),x,w)-x,
            Math.Clamp((int)Math.Ceiling(rect.Bottom/scale),y,h)-y);
    }

    static async Task<(BitmapSource bitmap,int w,int h)> Preview(string source,CancellationToken ct)
    {
        var dir=OutputPaths.TempDir();
        try
        {
            if (Kinds.Of(source)==MediaKind.Video)
            {
                var info=await Ffmpeg.ProbeAsync(source,ct);
                var frame=Path.Combine(dir,"preview.png");
                await Ffmpeg.RunAsync(["-ss",TimeText.Ff(info.Duration*.5),"-i",source,"-frames:v","1","-update","1"],frame,0,null,ct);
                source=frame;
            }
            using var image=Pictures.Read(source);
            int w=(int)image.Width,h=(int)image.Height;
            if(w>1920 || h>1200) image.Resize(1920,1200);
            using var data=new MemoryStream(image.ToByteArray(MagickFormat.Png));
            var bitmap=BitmapFrame.Create(data,BitmapCreateOptions.IgnoreColorProfile,BitmapCacheOption.OnLoad);
            bitmap.Freeze();
            return (bitmap,w,h);
        }
        finally {OutputPaths.TryDeleteDir(dir);}
    }
}
