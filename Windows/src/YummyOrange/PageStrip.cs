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
using Windows.Data.Pdf;
using Windows.Storage.Streams;
using YummyOrange.Core;

namespace YummyOrange;

// Reordering changes only the page expression. Export always uses the source PDF, never the previews.
internal sealed class PageStrip : StackPanel
{
    readonly TextBox order;
    readonly StackPanel pages = new() { Orientation = Orientation.Horizontal };
    readonly Dictionary<int, BitmapSource> thumbnails = [];
    readonly CancellationTokenSource stop = new();
    readonly ScrollViewer viewport;
    readonly TextBlock position = new() { Foreground=Theme.SubText, VerticalAlignment=VerticalAlignment.Center };
    List<int> sequence = [];
    int current, total;
    int? dragged;
    const int Card = 102;

    internal PageStrip(string path, TextBox order)
    {
        this.order = order;
        Width = 518;
        Margin = new Thickness(0,0,0,12);
        viewport = new ScrollViewer
        {
            Height=169, Content=pages, VerticalScrollBarVisibility=ScrollBarVisibility.Disabled,
            HorizontalScrollBarVisibility=ScrollBarVisibility.Auto, Background=Theme.PetalEdge
        };
        Children.Add(viewport);
        var actions = new DockPanel { Margin=new Thickness(0,7,0,0) };
        Children.Add(actions);
        void ActionButton(string caption, Action action)
        {
            var button=new Button { Content=caption, Padding=new Thickness(10,3,10,3), Margin=new Thickness(0,0,5,0) };
            button.Click+=(_,_)=>action();
            actions.Children.Add(button);
        }
        ActionButton("←",()=>Move(current-1));
        ActionButton("→",()=>Move(current+1));
        ActionButton("Remove",()=>
        {
            if (sequence.Count <= 1) return;
            sequence.RemoveAt(current);
            Write(Math.Min(current,sequence.Count-1));
        });
        ActionButton("Reset",()=> { current=0; order.Text="1-"; });
        actions.Children.Add(position);

        pages.MouseLeftButtonDown += (_,e)=>
        {
            int index=(int)(e.GetPosition(pages).X/Card);
            if (index < 0 || index >= sequence.Count) return;
            Select(index);
            dragged=index;
            pages.CaptureMouse();
        };
        pages.MouseLeftButtonUp += (_,e)=>
        {
            if (!dragged.HasValue) return;
            int index=(int)(e.GetPosition(pages).X/Card);
            pages.ReleaseMouseCapture();
            Move(index);
        };
        pages.LostMouseCapture+=(_,_)=>dragged=null;
        order.TextChanged+=(_,_)=>Refresh();
        Unloaded+=(_,_)=>stop.Cancel();
        Loaded+=async (_,_) =>
        {
            var update = new Progress<(int page, BitmapSource image)>(item=>
            {
                if (stop.IsCancellationRequested) return;
                thumbnails[item.page]=item.image;
                for (int i=0;i<sequence.Count;i++)
                    if (sequence[i]==item.page) ImageAt(i).Source=item.image;
            });
            try
            {
                total = await Task.Run(()=>PdfTools.PageCount(path),stop.Token);
                if (stop.IsCancellationRequested) return;
                if (total is < 1 or > 200) { Visibility=Visibility.Collapsed; return; }
                Refresh();
                await Task.Run(()=>Render(path,update,stop.Token),stop.Token);
            }
            catch (OperationCanceledException) { }
            catch { Visibility=Visibility.Collapsed; }
        };
    }

    Image ImageAt(int index) => (Image)((StackPanel)((Border)pages.Children[index]).Child).Children[0];

    internal static async Task Render(string file, IProgress<(int,BitmapSource)> progress,CancellationToken ct)
    {
        using var source = File.OpenRead(file);
        using var input = source.AsRandomAccessStream();
        var document = await PdfDocument.LoadFromStreamAsync(input);
        for (uint i=0; i<document.PageCount && i<200;i++)
        {
            ct.ThrowIfCancellationRequested();
            using var page=document.GetPage(i);
            using var stream=new InMemoryRandomAccessStream();
            double scale=Math.Min(164/page.Size.Width,208/page.Size.Height);
            var options=new PdfPageRenderOptions
            {
                DestinationWidth=(uint)Math.Max(1,Math.Round(page.Size.Width*scale)),
                DestinationHeight=(uint)Math.Max(1,Math.Round(page.Size.Height*scale)),
                BitmapEncoderId=Windows.Graphics.Imaging.BitmapEncoder.PngEncoderId,
                BackgroundColor=Windows.UI.Color.FromArgb(255,255,255,255)
            };
            await page.RenderToStreamAsync(stream,options);
            stream.Seek(0);
            using var data=stream.AsStreamForRead();
            // Windows can return more pixels than requested on a scaled monitor.
            // Decode directly at the two-times thumbnail size and close the input immediately.
            var frame = new BitmapImage();
            frame.BeginInit();
            frame.StreamSource = data;
            frame.CacheOption = BitmapCacheOption.OnLoad;
            frame.CreateOptions = BitmapCreateOptions.IgnoreColorProfile;
            frame.DecodePixelWidth = (int)options.DestinationWidth;
            frame.DecodePixelHeight = (int)options.DestinationHeight;
            frame.EndInit();
            frame.Freeze();
            progress.Report(((int)i+1,frame));
        }
    }

    internal static void Reorder(List<int> list,int from,int to)
    {
        if (from==to || from<0 || to<0 || from>=list.Count || to>=list.Count) return;
        int n=list[from];
        list.RemoveAt(from);
        list.Insert(to,n);
    }

    void Move(int to)
    {
        if (to==current || to<0 || to>=sequence.Count) return;
        Reorder(sequence,current,to);
        Write(to);
    }

    void Write(int index)
    {
        current=index;
        order.Text=string.Join(", ",sequence);
        Select(index);
    }

    void Select(int index)
    {
        current=index;
        for(int i=0; i<pages.Children.Count;i++)
            ((Border)pages.Children[i]).BorderBrush = i==current ? Theme.Pink : Brushes.Transparent;
        position.Text = $"{index+1} / {sequence.Count}";
        if(index*Card<viewport.HorizontalOffset) viewport.ScrollToHorizontalOffset(index*Card);
        else if((index+1)*Card>viewport.HorizontalOffset+viewport.ViewportWidth)
            viewport.ScrollToHorizontalOffset((index+1)*Card-viewport.ViewportWidth);
    }

    void Refresh()
    {
        if (total is <1 or >200) return;
        pages.Children.Clear();
        sequence.Clear();
        try
        {
            if (order.Text.Length <= 1600) sequence=PdfTools.ParsePages(order.Text,total);
            if (sequence.Count>200) sequence.Clear();
        }
        catch(UserFacingException) { }
        if(sequence.Count==0) { position.Text=""; return; }
        foreach(int n in sequence)
        {
            var content=new StackPanel();
            content.Children.Add(new Image { Width=82, Height=104, Source=thumbnails.GetValueOrDefault(n), Stretch=Stretch.Uniform });
            content.Children.Add(new TextBlock { Text=n.ToString(), Foreground=Theme.Text, TextAlignment=TextAlignment.Center, Margin=new Thickness(0,3,0,0) });
            pages.Children.Add(new Border
            {
                Width=Card-8, BorderThickness=new Thickness(2), Background=Theme.Panel, Cursor=Cursors.Hand,
                CornerRadius=new CornerRadius(5), Margin=new Thickness(4), Padding=new Thickness(3), Child=content
            });
        }
        Select(Math.Clamp(current,0,sequence.Count-1));
    }
}
