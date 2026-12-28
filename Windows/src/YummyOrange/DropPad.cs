using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using YummyOrange.Core;

namespace YummyOrange;

// First run and a keyboard-free route for Explorer, dragged browser links and pasted pictures.
internal sealed class DropPad : Window
{
    readonly WheelFace preview;
    readonly Settings settings;
    readonly Button[] modes=new Button[3];
    int revision;
    public event Action<IReadOnlyList<string>>? Dropped;
    public event Action? Pasted;

    public DropPad(Settings settings)
    {
        this.settings=settings;
        Title="YummyOrange";
        Width=460;
        Height=518;
        ResizeMode=ResizeMode.NoResize;
        WindowStartupLocation=WindowStartupLocation.CenterScreen;
        AllowDrop=true;
        Background=Theme.Panel;
        FontFamily=new FontFamily("Segoe UI Variable, Segoe UI");
        var root=new StackPanel { Margin=new Thickness(12,17,12,12) };
        root.Children.Add(new TextBlock{
            Text="Drag a file and tap a key", Foreground=Theme.Text, FontWeight=FontWeights.SemiBold,
            FontSize=23,HorizontalAlignment=HorizontalAlignment.Center
        });
        var keys=new StackPanel { Orientation=Orientation.Horizontal,HorizontalAlignment=HorizontalAlignment.Center,Margin=new Thickness(0,14,0,0) };
        foreach(var mode in Enum.GetValues<Wheel>())
        {
            var key=mode==Wheel.Convert ? "Shift" : mode==Wheel.Tools ? "Ctrl" : "Alt";
            var b=new Button { Content=key+"   "+mode,Padding=new Thickness(9,6,9,6),Margin=new Thickness(4,0,4,0),
                MinWidth=108,Cursor=Cursors.Hand,BorderThickness=new Thickness(0),FontWeight=FontWeights.SemiBold };
            b.Click+=(_,_)=>Demo(mode);
            modes[(int)mode]=b;
            keys.Children.Add(b);
        }
        root.Children.Add(keys);
        preview=new WheelFace { Width=332,Height=322,HorizontalAlignment=HorizontalAlignment.Center };
        preview.MouseMove+=(_,e)=>preview.Aim(e.GetPosition(preview));
        preview.MouseLeave+=(_,_)=>preview.Select(-1);
        root.Children.Add(preview);
        var drop=new Border {
            BorderBrush=Theme.PinkSoft, BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(10),
            Margin=new Thickness(11,0,11,0),Padding=new Thickness(12,10,12,10),
            Child=new TextBlock { Text="Drop here   ·   Ctrl + V to paste", HorizontalAlignment=HorizontalAlignment.Center, Foreground=Theme.Text }
        };
        root.Children.Add(drop);
        Content=root;
        PreviewKeyDown+=(_,e)=>{
            var key=e.Key==Key.System ? e.SystemKey : e.Key;
            if(key==Key.Escape) { Hide();return; }
            if(key==Key.V && Keyboard.Modifiers.HasFlag(ModifierKeys.Control)) { e.Handled=true; Dispatcher.BeginInvoke(()=>Pasted?.Invoke());return; }
            if(!e.IsRepeat && GestureMonitor.WheelFor((uint)KeyInterop.VirtualKeyFromKey(key)) is Wheel mode) Demo(mode);
        };
        IReadOnlyList<string> incoming=[];
        PreviewDragEnter+=(_,e)=>{ incoming=DropData.Items(e.Data); e.Effects=DropData.Effect(e.AllowedEffects,incoming);e.Handled=true; };
        PreviewDragOver+=(_,e)=>{e.Effects=DropData.Effect(e.AllowedEffects,incoming);e.Handled=true;};
        PreviewDragLeave+=(_,_)=>incoming=[];
        PreviewDrop+=(_,e)=>{
            var items=DropData.Items(e.Data);
            e.Effects=DropData.Effect(e.AllowedEffects,items);
            incoming=[];
            e.Handled=true;
            if(e.Effects!=DragDropEffects.None) Dispatcher.BeginInvoke(()=>{Hide();Dropped?.Invoke(items);});
        };
        IsVisibleChanged+=(_,_)=>{ if(IsVisible) Demo(Wheel.Convert); else {revision++;preview.Stop();} };
    }

    async void Demo(Wheel mode)
    {
        var ticket=++revision;
        foreach(var b in modes)
        {
            bool selected=b==modes[(int)mode];
            b.Background=selected ? Theme.Pink : Theme.Petal;
            b.Foreground=selected ? Brushes.White : Theme.Text;
        }
        var commands=await Task.Run(()=>Registry.For(mode,["Lake.png"],macLayout:true));
        if(ticket!=revision) return;
        preview.Zoom=commands.Count>8 ? .75 : 1;
        preview.Finish=settings.Finish;
        preview.Animate=settings.Animations;
        preview.Tick=settings.Tick;
        preview.Present(mode,commands);
        preview.Select(0);
    }
}
