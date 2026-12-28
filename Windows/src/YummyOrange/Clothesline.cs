using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Threading;

namespace YummyOrange;

// A pointer-safe row of hanging results on the work area's top edge.
internal sealed class Clothesline : Window
{
    readonly StackPanel row = new() { Orientation=Orientation.Horizontal };
    readonly DispatcherTimer expiry = new() { Interval=TimeSpan.FromSeconds(16) };
    readonly Settings settings;
    readonly List<string> recent = [];
    bool pinned;

    public Clothesline(Settings settings)
    {
        this.settings=settings;
        Title="YummyOrange · Files";
        ShowActivated=ShowInTaskbar=false;
        WindowStyle=WindowStyle.None;
        Topmost=AllowsTransparency=true;
        ResizeMode=ResizeMode.NoResize;
        Background=Brushes.Transparent;
        SizeToContent=SizeToContent.WidthAndHeight;
        Content=row;
        SourceInitialized+=(_,_)=>Native.MakeToolWindow(new WindowInteropHelper(this).Handle,true);
        expiry.Tick+=(_,_)=>Clear();
        MouseEnter+=(_,_)=>expiry.Stop();
        MouseLeave+=(_,_)=>Schedule();
        SizeChanged+=(_,_)=>Place();
    }
    void Schedule()
    {
        expiry.Stop();
        if (!pinned && !IsMouseOver) expiry.Start();
    }
    void Clear()
    {
        expiry.Stop();
        recent.Clear();
        row.Children.Clear();
        pinned=false;
        Hide();
    }
    void Place()
    {
        if (!IsVisible) return;
        var work=Native.WorkAreaAt(Native.Cursor());
        Native.PlaceAt(new WindowInteropHelper(this).Handle,new Native.POINT { X=(work.Left+work.Right)/2,Y=work.Top },true);
    }

    public void Add(IReadOnlyList<string> paths,bool pin=false)
    {
        pinned |= pin;
        foreach(var path in paths.Reverse())
        {
            recent.RemoveAll(x=>string.Equals(x,path,StringComparison.OrdinalIgnoreCase));
            recent.Insert(0,path);
        }
        if (recent.Count>8) recent.RemoveRange(8,recent.Count-8);
        row.Children.Clear();
        int i=0;
        foreach (var path in recent) row.Children.Add(Card(path,i++));
        var controls = new StackPanel { Margin=new Thickness(3,10,6,0) };
        var close = new Button { Content="×", Width=24, Height=24, Background=Theme.Panel, Foreground=Theme.Text, BorderThickness=new Thickness(0) };
        close.Click+=(_,_)=>Clear();
        var hold = new Button { Content="\uE718", FontFamily=new FontFamily("Segoe MDL2 Assets"), Width=24, Height=24, Background=Theme.Panel, Foreground=pinned ? Theme.Pink : Theme.Text, BorderThickness=new Thickness(0) };
        hold.Click+=(_,_)=> { pinned=!pinned; hold.Foreground=pinned ? Theme.Pink : Theme.Text; Schedule(); };
        controls.Children.Add(close);
        controls.Children.Add(hold);
        row.Children.Add(controls);
        if (!IsVisible) Show();
        Place();
        Schedule();
    }

    FrameworkElement Card(string path,int i)
    {
        double angle=i%2==0 ? -3.2 : 3.2;
        var rotation=new RotateTransform(angle);
        var wrapper = new Grid { Width=108, Height=136, Background=Brushes.Transparent,
            RenderTransform=rotation, RenderTransformOrigin=new Point(.5,0), Cursor=Cursors.Hand };
        var sheet=new Border { Background=Theme.Panel, BorderBrush=Theme.PetalEdge, BorderThickness=new Thickness(1),
            CornerRadius=new CornerRadius(8), Margin=new Thickness(6,23,6,9), Padding=new Thickness(7),
            Effect=new System.Windows.Media.Effects.DropShadowEffect { BlurRadius=8, ShadowDepth=3, Opacity=.24 } };
        var inner = new StackPanel();
        var picture = new Image { Width=78, Height=64, Margin=new Thickness(0,4,0,3), Stretch=Stretch.Uniform };
        inner.Children.Add(picture);
        inner.Children.Add(new TextBlock { Text=Path.GetFileName(path), Foreground=Theme.Text, FontSize=10.5, TextTrimming=TextTrimming.CharacterEllipsis, TextAlignment=TextAlignment.Center });
        sheet.Child=inner;
        wrapper.Children.Add(sheet);
        wrapper.Children.Add(new Border { Background=Theme.PetalText, Width=1.5, Height=28, VerticalAlignment=VerticalAlignment.Top });
        wrapper.Children.Add(new Border { Background=Theme.Pink, Width=11, Height=21, CornerRadius=new CornerRadius(3), Margin=new Thickness(0,13,0,0), VerticalAlignment=VerticalAlignment.Top });
        _ = Load();
        async Task Load()
        {
            var thumbnail=await Task.Run(()=>JobCard.Thumbnail(path));
            if (thumbnail != null) picture.Source=thumbnail;
            else inner.Children[0]=new TextBlock { Height=71,Text="\uE8B7",TextAlignment=TextAlignment.Center,FontSize=36,FontFamily=new FontFamily("Segoe MDL2 Assets"),Foreground=Theme.Pink };
        }
        if(settings.Animations && SystemParameters.ClientAreaAnimation)
        {
            var motion=new DoubleAnimationUsingKeyFrames();
            foreach(var (ms,factor) in new[] { (0,-5d),(160,2.4),(300,-.7),(435,1.55),(560,.8),(675,1.0) })
                motion.KeyFrames.Add(new EasingDoubleKeyFrame(angle*factor,KeyTime.FromTimeSpan(TimeSpan.FromMilliseconds(ms)),new SineEase{EasingMode=EasingMode.EaseInOut}));
            rotation.BeginAnimation(RotateTransform.AngleProperty,motion);
        }
        Point? start=null;
        wrapper.MouseLeftButtonDown+=(_,e)=>start=e.GetPosition(wrapper);
        wrapper.MouseMove+=(_,e)=>
        {
            if (start is not Point p || e.LeftButton != MouseButtonState.Pressed || (p-e.GetPosition(wrapper)).Length<5) return;
            start=null;
            expiry.Stop();
            try { DragDrop.DoDragDrop(wrapper,new DataObject(DataFormats.FileDrop,new[]{path}),DragDropEffects.Copy|DragDropEffects.Link); }
            finally { Schedule(); }
        };
        wrapper.MouseLeftButtonUp+=(_,_)=>{ if(start!=null) JobCard.Open(path); start=null; };
        wrapper.MouseRightButtonUp+=(_,_)=>JobCard.ShowInFolder(path);
        return wrapper;
    }
}
