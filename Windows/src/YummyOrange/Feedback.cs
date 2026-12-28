using System;
using System.IO;
using System.Linq;
using System.Media;
using System.Threading;
using System.Threading.Tasks;
using static System.Math;

namespace YummyOrange;

internal enum TickStyle { Off, Dial, Click, Wood, Pop, Glass }

// Mechanical contacts from ThemeSound.swift. The low level hook never does audio work.
internal static class Feedback
{
    static int busy;
    internal static void Tick(TickStyle style)
    {
        if (style == TickStyle.Off || Interlocked.Exchange(ref busy,1)!=0) return;
        _ = Task.Run(() =>
        {
            try
            {
                using var sound = new MemoryStream(Wave(style));
                using var player = new SoundPlayer(sound);
                player.PlaySync();
            }
            catch { }
            finally { Interlocked.Exchange(ref busy,0); }
        });
    }

    internal static byte[] Wave(TickStyle style)
    {
        const int sr=48000;
        (double duration,double rise,double burst,double noise,double low,double level,(double hz,double decay,double gain)[] modes) = style switch
        {
            TickStyle.Glass => (.13,.0004,.0004,.6,0d,.39,new[]{(3150d,.04,1d),(7420d,.022,.35),(5190d,.028,.2)}),
            TickStyle.Click => (.035,.0008,.0008,1.6,9000d,1d,new[]{(3300d,.005,.8),(5800d,.0035,.5)}),
            TickStyle.Wood => (.07,.0004,.0008,.9,0d,.74,new[]{(620d,.02,1d),(1720d,.011,.5),(3050d,.005,.25)}),
            TickStyle.Pop => (.04,.0005,.0005,.2,0d,.75,Array.Empty<(double,double,double)>()),
            _ => (.075,.003,.004,1.6,7000d,1d,new[]{(3700d,.012,.3),(5900d,.007,.25),(8300d,.004,.2),(1900d,.03,.06)})
        };
        ulong seed=0x5EEDD1A1;
        double White()
        {
            seed=unchecked(seed*6364136223846793005UL+1442695040888963407UL);
            return (seed>>11)/(double)(1UL<<53)*2-1;
        }
        double phase=0, previous=White(), smooth=0;
        var samples=new double[(int)(duration*sr)];
        for(int i=0;i<samples.Length;i++)
        {
            double t=i/(double)sr, raw=White();
            double n=style is TickStyle.Wood or TickStyle.Glass ? raw : (raw-previous)*.7;
            previous=raw;
            smooth+=(low>0 ? 1-Exp(-2*PI*low/sr):1)*(n-smooth);
            double amp=t>=rise ? 1 : Pow(Sin(PI/2*t/rise),2);
            double v=noise*smooth*(low>0 ? Sqrt(1+20000/low)*.5 : 1)*Exp(-t/burst)*amp;
            foreach(var mode in modes)
                v+=mode.gain*amp*Exp(-t/mode.decay)*Sin(2*PI*mode.hz*t+mode.hz*.0007);
            if(style==TickStyle.Pop)
            {
                phase+=2*PI*(900+1000*Exp(-t/.004))/sr;
                v+=Min(1,t/.001)*Exp(-t/.008)*Sin(phase);
            }
            samples[i]=v*Min(1,(samples.Length-1-i)/96d);
        }
        double volume=.14*level*short.MaxValue/samples.Max(x=>Abs(x));
        using var buffer = new MemoryStream();
        using var writer = new BinaryWriter(buffer);
        writer.Write("RIFF"u8); writer.Write(36+samples.Length*2); writer.Write("WAVEfmt "u8);
        writer.Write(16); writer.Write((short)1); writer.Write((short)1); writer.Write(sr);
        writer.Write(sr*2); writer.Write((short)2); writer.Write((short)16);
        writer.Write("data"u8); writer.Write(samples.Length*2);
        foreach (var sample in samples) writer.Write((short)(sample*volume));
        return buffer.ToArray();
    }
}
