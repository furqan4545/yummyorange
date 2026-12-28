using System.Text.Json;
using ImageMagick;
using ImageMagick.Drawing;
using ZXing;
using SkiaSharp;
using Svg.Skia;

namespace YummyOrange.Core;

internal static class Pictures
{
    internal static MagickImage Read(string path)
    {
        var settings = new MagickReadSettings { FrameIndex = 0, FrameCount = 1 };
        if (Kinds.Ext(path) == "svg")
        {
            // No external resources or scripts when rendering a dropped vector.
            var svg = File.ReadAllText(path);
            if (System.Text.RegularExpressions.Regex.IsMatch(svg,
                @"(?i)<!DOCTYPE|<!ENTITY|<script|@import|(?:href|src)\s*=\s*['""](?!#|data:image/)|url\(\s*['""]?(?:https?:|file:|/|\\)"))
                throw new UserFacingException("Save a self-contained SVG first.");
            using var renderer = new SKSvg();
            using var bytes = new MemoryStream(System.Text.Encoding.UTF8.GetBytes(svg));
            var picture = renderer.Load(bytes) ?? throw new UserFacingException("Can't read this SVG.");
            var bounds = picture.CullRect;
            if (!(bounds.Width > 0 && bounds.Height > 0 && bounds.Width * bounds.Height < 64_000_000))
                throw new UserFacingException("Choose a smaller SVG.");
            using var bitmap = new SKBitmap((int)Math.Ceiling(bounds.Width),(int)Math.Ceiling(bounds.Height));
            using var canvas = new SKCanvas(bitmap);
            canvas.Clear(SKColors.Transparent);
            canvas.DrawPicture(picture);
            using var encoded = bitmap.Encode(SKEncodedImageFormat.Png,100);
            return new MagickImage(encoded.ToArray());
        }
        using var source = File.OpenRead(path);
        var img = new MagickImage(source, settings);
        img.AutoOrient();
        return img;
    }

    public static string Convert(string path, string format, CancellationToken ct)
    {
        using var img = Read(path);
        if (format is "jpg" or "bmp")
        {
            img.BackgroundColor = MagickColors.White;
            img.Alpha(AlphaAction.Remove);
            img.Alpha(AlphaAction.Off);
            if (format=="bmp") img.Format=MagickFormat.Bmp3;
        }
        img.Quality = 92;
        return Save(img, OutputPaths.Next(path, format), ct);
    }

    static string Save(MagickImage img, string output, CancellationToken ct)
    {
        using var pending = new PendingFile(output);
        ct.ThrowIfCancellationRequested();
        img.Write(pending.Path);
        ct.ThrowIfCancellationRequested();
        return pending.Commit();
    }

    static int Number(ToolOptions o, string key, int fallback, int min, int max)
        => Math.Clamp((int)o.Num(key, fallback), min, max);
    static MagickColor Color(ToolOptions o, string fallback)
    {
        string c = o.Str("color", fallback);
        if (!System.Text.RegularExpressions.Regex.IsMatch(c, "^#[a-fA-F0-9]{6}$"))
            throw new UserFacingException("Use a colour like #EE77AA.");
        return new MagickColor(c);
    }

    public static string Edit(string id, IReadOnlyList<string> files, ToolOptions o, CancellationToken ct)
    {
        string path = files[0];
        if (id == "collage") return Collage(files, o, ct);
        using var img = Read(path);
        int w = (int)img.Width, h = (int)img.Height;
        switch (id)
        {
            case "half":
                img.Resize((uint)Math.Max(1,w / 2), (uint)Math.Max(1,h / 2));
                break;
            case "rotate":
                img.Rotate(90);
                break;
            case "strip":
                img.Strip();
                break;
            case "crop":
                int x = Number(o, "x", 0, 0, w - 1), y = Number(o, "y", 0, 0, h - 1);
                int width = Number(o, "w", w - x, 1, w - x), height = Number(o, "h", h - y, 1, h - y);
                var parts = o.Str("aspect","").Split(':');
                if (parts.Length == 2 && int.TryParse(parts[0], out int a) && int.TryParse(parts[1], out int b) && a > 0 && b > 0)
                {
                    width = Math.Clamp((int)((double)h * a / b), 1, w);
                    height = Math.Clamp((int)((double)w * b / a), 1, h);
                    x = (w-width)/2;
                    y = (h-height)/2;
                }
                img.Crop(new MagickGeometry(x, y, (uint)width, (uint)height));
                img.ResetPage();
                img.Rotate(o.Num("rotate",0));
                break;
            case "adjust":
                img.Evaluate(Channels.RGB, EvaluateOperator.Multiply, Math.Pow(2, Math.Clamp(o.Num("exposure",0),-4,4)));
                img.BrightnessContrast(new Percentage(0), new Percentage(Math.Clamp((o.Num("contrast",1)-1)*100,-99,99)));
                img.Modulate(new Percentage(100),new Percentage(Math.Clamp(o.Num("saturation",1)*100,0,300)),new Percentage(100));
                break;
            case "background":
            case "frame":
                int pad = Math.Max(1, (int)Math.Round(Math.Min(w,h) * Math.Clamp(o.Num("padding",5),0,100) / 100));
                int size = Math.Max(w,h);
                bool square = o.Str("canvas","").Equals("square",StringComparison.OrdinalIgnoreCase);
                img.BackgroundColor = Color(o, id == "frame" ? "#FFFFFF" : "#E8B4D3");
                img.Extent((uint)((square ? size : w)+pad*2), (uint)((square ? size : h)+pad*2), Gravity.Center);
                img.Alpha(AlphaAction.Remove);
                break;
            case "redact":
                var boxes = o.Str("boxes","");
                if (boxes.Length == 0) throw new UserFacingException("Select the area to hide.");
                foreach (var box in boxes.Split(';', StringSplitOptions.RemoveEmptyEntries))
                {
                    var r = Movie.Box(box,w,h);
                    using var part = img.Clone();
                    part.Crop(new MagickGeometry(r.X, r.Y, (uint)r.W, (uint)r.H));
                    part.ResetPage();
                    if (r.Kind == "blur") part.GaussianBlur(0, Math.Max(6, Math.Min(r.W,r.H)/14d));
                    else if (r.Kind == "pixelate")
                    {
                        part.Sample((uint)Math.Max(1,r.W/18),(uint)Math.Max(1,r.H/18));
                        part.Sample(new MagickGeometry((uint)r.W,(uint)r.H) { IgnoreAspectRatio = true });
                    }
                    else part.Colorize(MagickColors.Black, new Percentage(100));
                    img.Composite(part,r.X,r.Y,CompositeOperator.Copy);
                }
                img.Strip();
                break;
            case "annotate":
                var color = Color(o, "#E64362");
                var shapes = new Drawables().FillColor(color).StrokeColor(color).StrokeWidth(Math.Max(2, w/300d));
                var json = o.Str("annotations","");
                if (json.Length > 0)
                {
                    using var doc = JsonDocument.Parse(json);
                    foreach(var mark in doc.RootElement.EnumerateArray())
                    {
                        var from = mark.GetProperty("from");
                        var to = mark.GetProperty("to");
                        double x1 = from[0].GetDouble(), y1 = from[1].GetDouble(), x2 = to[0].GetDouble(), y2 = to[1].GetDouble();
                        shapes.Line(x1,y1,x2,y2);
                        if (mark.GetProperty("type").GetString() == "arrow")
                        {
                            double angle = Math.Atan2(y2-y1,x2-x1);
                            foreach(double edge in new[] { angle-.5, angle+.5 })
                                shapes.Line(x2, y2, x2-24*Math.Cos(edge), y2-24*Math.Sin(edge));
                        }
                    }
                }
                else
                {
                    string text = o.Str("text","");
                    if (text.Length == 0) throw new UserFacingException("Enter a label.");
                    shapes.Font("Arial").FontPointSize(Number(o,"size",36,6,512)).StrokeWidth(0)
                        .Text(Number(o,"x",20,0,w), Number(o,"y",60,0,h),text);
                }
                shapes.Draw(img);
                break;
            case "qr":
                img.BackgroundColor = MagickColors.White;
                img.Alpha(AlphaAction.Remove);
                if (w < 400) img.Resize(600,0);
                using (var pixels = img.GetPixels())
                {
                    var data = pixels.ToByteArray(PixelMapping.RGB)!;
                    var reader = new BarcodeReaderGeneric { AutoRotate = true };
                    reader.Options.TryHarder = true;
                    reader.Options.PossibleFormats = [BarcodeFormat.QR_CODE];
                    var qr = reader.Decode(data,(int)img.Width,(int)img.Height,RGBLuminanceSource.BitmapFormat.RGB24);
                    return Extra.Text(path,qr?.Text ?? throw new UserFacingException("No QR code found."),"QR");
                }
            default: throw new UserFacingException("Unknown picture operation.");
        }
        var original = Kinds.Canonical(Kinds.Ext(path));
        var ext = original is "jpg" or "webp" or "tiff" or "png" or "bmp" ? original : "png";
        return Save(img, OutputPaths.Next(path,ext,id),ct);
    }

    static string Collage(IReadOnlyList<string> files, ToolOptions o, CancellationToken ct)
    {
        if (files.Count > 100) throw new UserFacingException("Select up to 100 images.");
        int cols = Number(o,"columns",(int)Math.Ceiling(Math.Sqrt(files.Count)),1,files.Count);
        int rows = (files.Count+cols-1)/cols;
        int tile = Math.Min(800, 8192 / Math.Max(cols,rows));
        using var canvas = new MagickImage(Color(o, "#FFFFFF"), (uint)(cols*tile), (uint)(rows*tile));
        for (int i=0; i<files.Count; i++)
        {
            ct.ThrowIfCancellationRequested();
            using var image = Read(files[i]);
            uint side = (uint)(tile - 12);
            image.Resize(new MagickGeometry(side,side) { FillArea = true });
            image.Crop(side,side,Gravity.Center);
            image.ResetPage();
            canvas.Composite(image,i%cols*tile+6,i/cols*tile+6,CompositeOperator.Over);
        }
        return Save(canvas,OutputPaths.Next(files[0],"png","collage"),ct);
    }
}
