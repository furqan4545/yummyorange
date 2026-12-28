namespace YummyOrange.Core;

public interface ITextBoxes
{
    Task<string> FindBoxesAsync(string file, CancellationToken ct);
}

public interface IShellActions
{
    Task<IReadOnlyList<string>> InvokeAsync(string id,IReadOnlyList<string> files,CancellationToken ct);
}

internal static class Extra
{
    internal static string ResizeSize(ToolOptions o) =>
        o.Str("mode","") switch { "width" => o.Str("value","1280"), "percent" => o.Str("value","50")+"%", _ => o.Str("size","50%") };

    internal static string Text(string input,string text,string? label,string extension="txt")
    {
        if (string.IsNullOrWhiteSpace(text)) throw new UserFacingException("No text found.");
        using var output = new PendingFile(OutputPaths.Next(input,extension,label));
        File.WriteAllText(output.Path,text);
        return output.Commit();
    }

    static OptionField Choice(string key,string title,params string[] choices) => new(key,title,choices[0],FieldKind.Choice,choices);
    static IReadOnlyList<OptionField> Fields(string id) => id switch
    {
        "frame" => [new("padding","Border (%)","5"),new("color","Colour","#FFFFFF")],
        "collage" => [new("columns","Columns","2"),new("color","Colour","#FFFFFF")],
        "adjust" => [new("exposure","Exposure","0"),new("contrast","Contrast","1"),new("saturation","Saturation","1")],
        "annotate" => [new("text","Text",""),new("size","Font size","36"),new("color","Colour","#E64362"),new("x","X","20"),new("y","Y","60")],
        "background" => [Choice("canvas","Canvas","Square","Original"),new("color","Colour","#E8B4D3"),new("padding","Padding (%)","5")],
        "crop" or "crop-video" => [new("x","Left","0"),new("y","Top","0"),new("w","Width",""),new("h","Height","")],
        "redact" or "redact-video" => [new("boxes","Area","",Hint:"x,y,width,height,black")],
        "channels" => [Choice("layout","Channels","Stereo","Mono","Left","Right")],
        "visualize" => [Choice("style","Style","bars","waves"),Choice("size","Shape","wide","square")],
        "bleep" => [new("ranges","Ranges","",Hint:"0:02-0:04, 0:12-0:16"),Choice("mode","Sound","Tone","Silence")],
        "password" or "unlock" => [new("password","Password","",FieldKind.Password)],
        "organize" => [new("order","Page order","1-",Hint:"3, 1, 2")],
        "editpdf" => [new("find","Find",""),new("replace","Replace","",Hint:"Same length")],
        _ => []
    };

    internal static IEnumerable<Command> Commands()
    {
        foreach (var (id,title) in new (string,string)[] {
            ("strip","Strip Metadata"),("half","Half Size"),("audio","Extract Audio"),("makepdf","Make PDF"),
            ("extract-text","Extract Text"),("password","Add Password…"),("unlock","Remove Password…"),
            ("organize","Organize…"),("pdfa","PDF/A"),("editpdf","Edit PDF…"),("frame","Add Frame…"),("collage","Collage…"),
            ("qr","Read QR Code"),("adjust","Adjust…"),("annotate","Annotate…"),("crop","Crop…"),("redact","Redact…"),
            ("background","Add Background…"),("crop-video","Crop…"),("redact-video","Redact…"),("bleep","Bleep…"),
            ("channels","Channels…"),("visualize","Visualize…"),("slide-text","Extract Text")})
        {
            yield return new Command {
                Wheel = Wheel.Tools, Id=id, Title=title, Fields = _=>Fields(id),
                Combines = id is "collage" or "makepdf",
                Applies = files => id switch
                {
                    "strip" => Kinds.All(files,MediaKind.Image,MediaKind.Pdf,MediaKind.Video,MediaKind.Audio),
                    "audio" or "crop-video" or "redact-video" => Kinds.All(files,MediaKind.Video),
                    "bleep" or "channels" => Kinds.All(files,MediaKind.Video,MediaKind.Audio),
                    "visualize" => Kinds.All(files,MediaKind.Audio),
                    "makepdf" or "collage" => files.Count > 1 && Kinds.All(files,MediaKind.Image),
                    "extract-text" => Kinds.All(files,MediaKind.Image,MediaKind.Pdf),
                    "password" or "unlock" or "organize" or "pdfa" => Kinds.All(files,MediaKind.Pdf),
                    "editpdf" => files.Count == 1 && Kinds.All(files,MediaKind.Pdf),
                    "slide-text" => files.Count > 0 && files.All(f=>Conversions.Category(f)=="slides"),
                    _ => Kinds.All(files,MediaKind.Image)
                },
                Run = async (files,o,p,ct) =>
                {
                    var path = files[0];
                    var kind = Kinds.Of(path);
                    ct.ThrowIfCancellationRequested();
                    if (id=="makepdf") return [await PdfTools.ImagesToPdfAsync(files,p,ct)];
                    if (id=="slide-text") return await Office.Convert(path,id,ct);
                    if (id=="extract-text")
                    {
                        string text = kind == MediaKind.Pdf ? await PdfExtras.Read(path,ct) : await PictureText.ReadAsync(files,p,ct);
                        return [Text(path,text,null)];
                    }
                    if (id=="audio") return [await Converter.ConvertAsync(path,"m4a",p,ct)];
                    if (kind==MediaKind.Pdf) return [await PdfExtras.Modify(id,path,o,ct)];
                    if (id=="redact" && o.Str("find","").Equals("text",StringComparison.OrdinalIgnoreCase) && Platform.Current is ITextBoxes ocr)
                    {
                        o = new ToolOptions(o) { ["boxes"] = await ocr.FindBoxesAsync(path,ct) };
                    }
                    if (kind==MediaKind.Image) return [Pictures.Edit(id,files,o,ct)];
                    if (id=="strip") return [await MediaTools.StripMetadataAsync(path,p,ct)];
                    return [await Movie.Edit(id,path,o,p,ct)];
                }
            };
        }
        foreach(var (id,title) in new[] {("copy","Copy"),("reveal","Reveal"),("terminal","Terminal"),("share-files","Share…"),("copy-to","Copy To…")})
            yield return new Command {
                Wheel=Wheel.Actions, Id=id,Title=title,Combines=true,
                Applies = f=>Registry.NotLinks(f) && (id!="share-files" || !f.Any(x=>Kinds.Of(x)==MediaKind.Folder)),
                DoneMessage = id == "copy" ? "Copied" : id=="copy-to" ? null : "",
                Run = (f,_,_,ct) => Platform.Current is IShellActions shell
                    ? shell.InvokeAsync(id,f,ct) : throw new UserFacingException("Open this action in YummyOrange for Windows.")
            };
    }
}
