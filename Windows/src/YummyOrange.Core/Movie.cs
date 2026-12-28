using System.Globalization;
namespace YummyOrange.Core;

internal static class Movie
{
    internal record Region(int X,int Y,int W,int H,string Kind,string Range);
    internal static Region Box(string text, int width, int height)
    {
        var fields = text.Split(',', StringSplitOptions.TrimEntries);
        if (fields.Length < 4 || !int.TryParse(fields[0], out int x) || !int.TryParse(fields[1], out int y) ||
            !int.TryParse(fields[2], out int w) || !int.TryParse(fields[3], out int h) ||
            x < 0 || y < 0 || w < 1 || h < 1 || x > width-w || y > height-h)
            throw new UserFacingException("Choose a rectangle inside the image.");
        string range = "";
        if (fields.Length > 6)
        {
            double from = TimeText.Parse(fields[5]) ?? -1, to = TimeText.Parse(fields[6]) ?? -1;
            if (from < 0 || to <= from) throw new UserFacingException("Check the time range.");
            range = $":enable='between(t,{TimeText.Ff(from)},{TimeText.Ff(to)})'";
        }
        return new(x,y,w,h,fields.Length > 4 ? fields[4] : "black",range);
    }

    internal static async Task<IReadOnlyList<string>> Split(string f, ToolOptions o, IProgress<double>? p, CancellationToken ct)
    {
        var duration = (await Ffmpeg.ProbeAsync(f,ct)).Duration;
        if (duration <= 0) throw new UserFacingException("Unknown duration.");
        var cuts = new List<double>{0};
        if (o.Str("at","") is {Length:>0} markers)
        {
            foreach (string mark in markers.Split(','))
            {
                double d = TimeText.Parse(mark) ?? -1;
                if (d <= cuts[^1] || d >= duration) throw new UserFacingException("Check the split points.");
                cuts.Add(d);
            }
        }
        else
        {
            int n = (int)o.Num("parts",2);
            double interval = o.Str("mode","") == "every" ? o.Num("seconds",0) : duration / n;
            if (!(interval > 0 && interval < duration) || duration / interval > 200)
                throw new UserFacingException("Choose between 2 and 200 parts.");
            for (int i=1; i*interval < duration-.001; i++) cuts.Add(i*interval);
        }
        cuts.Add(duration);
        var results = new List<string>();
        for (int i=1; i<cuts.Count; i++)
        {
            var j = i;
            results.Add(await MediaTools.TrimAsync(f,cuts[i-1],cuts[i],false,
                new JobRunner.Relay(t=>p?.Report((j-1+t)/(cuts.Count-1))),ct));
        }
        return results;
    }

    internal static async Task<string> Edit(string id, string f, ToolOptions o, IProgress<double>? p, CancellationToken ct)
    {
        var info = await Ffmpeg.ProbeAsync(f,ct);
        var (w,h) = info.DisplaySize;
        var container = id == "visualize" ? "mp4" : Converter.SameOrDefault(f);
        var output = OutputPaths.Next(f,container,id);
        var args = new List<string> { "-i", f };
        switch (id)
        {
            case "visualize":
                string shape = o.Str("size","wide") == "square" ? "720x720" : "1280x720";
                string filter = o.Str("style","bars") == "bars"
                    ? $"showfreqs=s={shape}:mode=bar:ascale=sqrt:fscale=log:colors=0xE2669C|0xFAAC75"
                    : $"showwaves=s={shape}:mode=cline:colors=0xE2669C|0xFAAC75:rate=30";
                args.AddRange(["-filter_complex",$"[0:a]{filter},format=yuv420p[v]","-map","[v]","-map","0:a:0","-c:v","libx264","-c:a","aac","-shortest"]);
                break;
            case "channels":
                var layout = o.Str("layout","stereo").ToLowerInvariant();
                args.AddRange(MediaTools.EncodeSame(info, container, audioFilter:layout switch
                {
                    "left" => "pan=mono|c0=c0", "right" => "pan=mono|c0=c1", "mono" => "aformat=channel_layouts=mono",
                    _ => "aformat=channel_layouts=stereo"
                }));
                break;
            case "bleep":
                if (!info.HasAudio) throw new UserFacingException("No audio track.");
                var ranges = o.Str("ranges","").Split(',').Select(pair =>
                {
                    var ends = pair.Split('-');
                    var start = TimeText.Parse(ends[0]) ?? -1;
                    var stop = ends.Length == 2 ? TimeText.Parse(ends[1]) ?? -1 : -1;
                    if (start < 0 || stop <= start || start >= info.Duration) throw new UserFacingException("Check the time ranges.");
                    return $"between(t,{TimeText.Ff(start)},{TimeText.Ff(stop)})";
                }).ToList();
                var active = string.Join("+",ranges);
                if (info.HasVideo) args.AddRange(["-map","0:v:0","-c:v","copy"]);
                var graph = $"[0:a]volume=0:enable='{active}'[clean]";
                if (o.Str("mode","tone").Equals("silence",StringComparison.OrdinalIgnoreCase))
                    args.AddRange(["-filter_complex",graph,"-map","[clean]"]);
                else
                    args.AddRange(["-filter_complex",graph+$";sine=f=960:d={TimeText.Ff(info.Duration)},volume=0:enable='not({active})'[tone];[clean][tone]amix=inputs=2:duration=first:normalize=0[out]","-map","[out]"]);
                args.AddRange(Converter.AudioCodecArgs(container));
                break;
            case "crop-video":
                var crop = Box($"{o.Num("x",0)},{o.Num("y",0)},{o.Num("w",w)},{o.Num("h",h)}",w,h);
                args.AddRange(MediaTools.EncodeSame(info,container,$"crop={crop.W}:{crop.H}:{crop.X}:{crop.Y}"));
                break;
            case "redact-video":
                var areas = o.Str("boxes","").Split(';',StringSplitOptions.RemoveEmptyEntries);
                if (areas.Length == 0) throw new UserFacingException("Select the area to hide.");
                var chain = new List<string>();
                string prev = "[0:v]";
                for (int i=0;i<areas.Length;i++)
                {
                    var r = Box(areas[i],w,h);
                    var next = $"[v{i}]";
                    if (r.Kind is "blur" or "pixelate")
                    {
                        string effect = r.Kind == "blur" ? "gblur=sigma=16" :
                            $"scale={Math.Max(1,r.W/18)}:{Math.Max(1,r.H/18)},scale={r.W}:{r.H}:flags=neighbor";
                        chain.Add($"{prev}split[base{i}][copy{i}];[copy{i}]crop={r.W}:{r.H}:{r.X}:{r.Y},{effect}[mask{i}];[base{i}][mask{i}]overlay={r.X}:{r.Y}{r.Range}{next}");
                    }
                    else chain.Add($"{prev}drawbox={r.X}:{r.Y}:{r.W}:{r.H}:black:fill{r.Range}{next}");
                    prev = next;
                }
                args.AddRange(["-filter_complex",string.Join(";",chain),"-map",prev,"-map","0:a?","-c:a","copy"]);
                args.AddRange(Converter.VideoCodecArgs(container));
                break;
            default: throw new UserFacingException("Unknown operation.");
        }
        args.AddRange(Converter.ContainerArgs(container));
        await Ffmpeg.RunAsync(args,output,info.Duration,p,ct);
        return output;
    }
}
