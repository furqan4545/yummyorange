using System;
using System.IO;
using System.Threading;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using ImageMagick;
using TesseractOCR;
using TesseractOCR.Enums;

namespace YummyOrange;

internal static class SparseText
{
    // Secondary local recognizer for small labels, light-on-dark text and missing system languages.
    internal static string Read(string path,List<string>? boxes,CancellationToken ct)
    {
        using var img = new MagickImage(path,new MagickReadSettings{ FrameCount=1, FrameIndex=0 });
        img.AutoOrient();
        img.BackgroundColor=MagickColors.White;
        img.Alpha(AlphaAction.Remove);
        int width=(int)img.Width,height=(int)img.Height;
        double scale=Math.Min(4,Math.Min(4800d/Math.Max(width,height),Math.Sqrt(16000000d/width/height)));
        img.Resize((uint)Math.Max(1,Math.Round(width*scale)),(uint)Math.Max(1,Math.Round(height*scale)));
        img.ColorSpace=ColorSpace.Gray;
        using var engine=new Engine(Path.Combine(AppContext.BaseDirectory,"tessdata"),Language.English,EngineMode.Default);
        var words = new List<string>();
        for(int pass=0;pass<2 && words.Count==0;pass++)
        {
            ct.ThrowIfCancellationRequested();
            if (pass==1) img.Negate();
            using var pix=TesseractOCR.Pix.Image.LoadFromMemory(img.ToByteArray(MagickFormat.Png));
            using var page=engine.Process(pix,PageSegMode.SparseText);
            foreach(string line in page.TsvText.Split('\n'))
            {
                string[] columns=line.Split('\t');
                if(columns.Length<12 || columns[0]!="5" || !double.TryParse(columns[10],CultureInfo.InvariantCulture,out double confidence)
                    || confidence<65 || columns[11].Count(char.IsLetterOrDigit)<Math.Max(2,columns[11].Length*.60)) continue;
                words.Add(columns[11].Trim());
                if (boxes==null) continue;
                double Value(int i)=>int.Parse(columns[i],CultureInfo.InvariantCulture)/scale;
                int x=Math.Max(0,(int)Value(6)-3),y=Math.Max(0,(int)Value(7)-3);
                int r=Math.Min(width,(int)Math.Ceiling(Value(6)+Value(8))+3);
                int b=Math.Min(height,(int)Math.Ceiling(Value(7)+Value(9))+3);
                boxes.Add($"{x},{y},{r-x},{b-y},black");
            }
        }
        return string.Join(" ",words);
    }
}
