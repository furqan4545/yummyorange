using PdfSharp.Pdf;
using PdfSharp.Pdf.IO;
using PdfSharp.Drawing;
using System.Text;
using System.Text.RegularExpressions;
using Pig = UglyToad.PdfPig.PdfDocument;

namespace YummyOrange.Core;

internal static class PdfExtras
{
    public static async Task<string> Merge(IReadOnlyList<string> inputs, IProgress<double>? p, CancellationToken ct)
    {
        if (Kinds.All(inputs,MediaKind.Pdf)) return PdfTools.Merge(inputs);
        var temp = OutputPaths.TempDir();
        try
        {
            var pdfs = new List<string>();
            foreach (var item in inputs)
            {
                if (Kinds.Of(item)==MediaKind.Pdf) pdfs.Add(item);
                else
                {
                    var path = Path.Combine(temp,Guid.NewGuid().ToString("N")+Path.GetExtension(item));
                    File.Copy(item,path);
                    pdfs.Add(await PdfTools.ImagesToPdfAsync([path],p,ct));
                }
            }
            // Keep the staging output inside temp even if the first input is an existing PDF.
            var first = Path.Combine(temp,"first.pdf");
            File.Copy(pdfs[0],first);
            pdfs[0] = first;
            return Office.Publish(PdfTools.Merge(pdfs),inputs[0],"pdf","merged");
        }
        finally { OutputPaths.TryDeleteDir(temp); }
    }

    internal static async Task<string> Read(string path, CancellationToken ct)
    {
        using var pdf = Pig.Open(path);
        string text = string.Join("\n\n",pdf.GetPages().Select(page =>
            UglyToad.PdfPig.DocumentLayoutAnalysis.TextExtractor.ContentOrderTextExtractor.GetText(page)));
        if (!string.IsNullOrWhiteSpace(text)) return text.Trim();
        return await PictureText.ReadAsync([path],null,ct);
    }

    internal static async Task<IReadOnlyList<string>> Convert(string input, string target, CancellationToken ct)
    {
        var dir = OutputPaths.TempDir();
        try
        {
            if (target is "pptx" or "svg")
            {
                var pngs = await (Platform.Current.RenderPdf(input,"png",1.5,dir,null,ct)
                    ?? throw new UserFacingException("Windows PDF rendering is unavailable."));
                if (target == "pptx") return [await Office.Slides(pngs,input,ct)];
                var pages = new List<string>();
                foreach (var page in pngs)
                {
                    ct.ThrowIfCancellationRequested();
                    var info = new ImageMagick.MagickImageInfo(page);
                    var data = System.Convert.ToBase64String(File.ReadAllBytes(page));
                    var svg = $"""<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 {info.Width} {info.Height}"><image width="{info.Width}" height="{info.Height}" xlink:href="data:image/png;base64,{data}"/></svg>""";
                    pages.Add(Extra.Text(input,svg,pngs.Count>1 ? $"page {pages.Count+1:D3}" : null,"svg"));
                }
                return pages;
            }
            var text = await Read(input,ct);
            if (target is "txt" or "md") return [Extra.Text(input,text,null,target)];
            if (target == "xlsx")
            {
                var tsv = Path.Combine(dir,"content.tsv");
                string Cell(string c) => "\"" + (c.StartsWith('=') ? "'" : "") + c.Replace("\"","\"\"") + "\"";
                File.WriteAllLines(tsv,text.ReplaceLineEndings("\n").Split('\n').Select(l =>
                    string.Join("\t",Regex.Split(l,@"\t| {2,}").Select(Cell))));
                return [Office.Publish(await Office.Export(tsv,"xlsx",dir,ct),input,target)];
            }
            var file = Path.Combine(dir,"document.txt");
            File.WriteAllText(file,text,Encoding.UTF8);
            return [Office.Publish(await Office.Export(file,target,dir,ct),input,target)];
        }
        finally { OutputPaths.TryDeleteDir(dir); }
    }

    internal static async Task<string> Modify(string id, string f, ToolOptions o, CancellationToken ct)
    {
        ct.ThrowIfCancellationRequested();
        if (id == "organize") return PdfTools.ExtractPages(f,o.Str("order","1-"));
        if (id == "pdfa")
        {
            var temp = OutputPaths.TempDir();
            try
            {
                string pdf = await Office.Export(f,"pdf",temp,ct,"pdf:draw_pdf_Export:{\"SelectPdfVersion\":{\"type\":\"long\",\"value\":\"2\"}}");
                if (PdfTools.PageCount(pdf) != PdfTools.PageCount(f) || !Encoding.Latin1.GetString(File.ReadAllBytes(pdf)).Contains("pdfaid:part"))
                    throw new UserFacingException("The PDF/A export could not be verified.");
                return Office.Publish(pdf,f,"pdf","PDF-A");
            }
            finally { OutputPaths.TryDeleteDir(temp); }
        }
        string password = o.GetValueOrDefault("password","");
        if (id is "password" or "unlock" && password.Length == 0) throw new UserFacingException("Enter a password.");
        using var doc = id == "unlock" ? PdfReader.Open(f,password,PdfDocumentOpenMode.Modify) : PdfReader.Open(f,PdfDocumentOpenMode.Modify);
        switch (id)
        {
            case "password":
                doc.SecuritySettings.UserPassword = password;
                doc.SecuritySettings.OwnerPassword = password;
                doc.SecurityHandler.SetEncryptionToV5();
                break;
            case "unlock":
                doc.SecurityHandler.SetEncryptionToNoneAndResetPasswords();
                break;
            case "strip":
                foreach (var key in doc.Info.Elements.Keys.ToArray()) doc.Info.Elements.Remove(key);
                doc.Internals.Catalog.Elements.Remove("/Metadata");
                foreach (var page in doc.Pages) page.Elements.Remove("/Metadata");
                break;
            case "editpdf":
                return await PdfEdit.Replace(doc, f, o.Str("find",""), o.Str("replace",""), ct);
            default: throw new UserFacingException("Unknown PDF operation.");
        }
        string name = id switch { "password" => "protected", "unlock" => "unlocked", _ => "clean" };
        using var result = new PendingFile(OutputPaths.Unique(Path.GetDirectoryName(OutputPaths.Next(f,"pdf"))!,Path.GetFileNameWithoutExtension(f)+" "+name,"pdf"));
        doc.Save(result.Path);
        ct.ThrowIfCancellationRequested();
        return result.Commit();
    }

    // Only the explicit size target flattens pages. Normal compression keeps the text layer.
    internal static async Task<string> Raster(string pdf, long maxBytes, CancellationToken ct)
    {
        var temp = OutputPaths.TempDir();
        try
        {
            using var src = PdfReader.Open(pdf,PdfDocumentOpenMode.Import);
            foreach (double scale in new[] {1.5,1.0,.75,.5,.3,.2})
            {
                var pages = await (Platform.Current.RenderPdf(pdf,"jpg",scale,temp,null,ct)
                    ?? throw new UserFacingException("Windows PDF rendering is unavailable."));
                using var result = new PendingFile(OutputPaths.Next(pdf,"pdf","compressed"));
                using var doc = new PdfDocument();
                for(int i=0;i<pages.Count;i++)
                {
                    using var pixels = new ImageMagick.MagickImage(pages[i]);
                    pixels.Quality = scale <= .5 ? 46u : 78u;
                    using var data = new MemoryStream(pixels.ToByteArray(ImageMagick.MagickFormat.Jpeg));
                    using var img = XImage.FromStream(data);
                    var page = doc.AddPage();
                    page.Width = src.Pages[i].Width;
                    page.Height = src.Pages[i].Height;
                    using var g = XGraphics.FromPdfPage(page);
                    g.DrawImage(img,0,0,page.Width.Point,page.Height.Point);
                }
                doc.Save(result.Path);
                ct.ThrowIfCancellationRequested();
                if (new FileInfo(result.Path).Length <= maxBytes) return result.Commit();
            }
            throw new UserFacingException("Try a larger target size.");
        }
        finally { OutputPaths.TryDeleteDir(temp); }
    }
}
