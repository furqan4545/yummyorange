using System.IO.Compression;
using System.Net;
using System.Text;
using System.Xml.Linq;
using System.Text.RegularExpressions;
using HtmlAgilityPack;
using ImageMagick;

namespace YummyOrange.Core;

// Each job gets a private profile. Pre-existing LO documents, settings and running processes are untouched.
internal static class Office
{
    internal static string? Executable =>
        new[] {
            Environment.GetEnvironmentVariable("YUMMYORANGE_OFFICE"),
            Path.Combine(AppContext.BaseDirectory, "office", "program", "soffice.com"),
            Path.Combine(ExternalTools.ToolsDir,"office","program","soffice.com"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),"LibreOffice","program","soffice.com")
        }.FirstOrDefault(f => Path.IsPathFullyQualified(f ?? "") && File.Exists(f));

    internal static async Task<string> Export(string input, string target, string dir, CancellationToken ct, string? customFilter = null)
    {
        var exe = Executable ?? throw new MissingToolException("LibreOffice");
        string profile = Path.Combine(dir,Guid.NewGuid().ToString("N"));
        string dest = Path.Combine(dir,Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(dest);
        Directory.CreateDirectory(Path.Combine(profile,"user"));
        File.WriteAllText(Path.Combine(profile,"user","registrymodifications.xcu"),
            """<oor:items xmlns:oor="http://openoffice.org/2001/registry"><item oor:path="/org.openoffice.Office.Common/Security/Scripting"><prop oor:name="MacroSecurityLevel" oor:op="fuse"><value>3</value></prop></item><item oor:path="/org.openoffice.Office.Writer/Content/Update"><prop oor:name="Link" oor:op="fuse"><value>0</value></prop></item></oor:items>""");
        string filter = customFilter ?? (target switch {
            "txt" => "txt:Text (encoded):UTF8", "csv" => "csv:Text - txt - csv (StarCalc):44,34,76",
            "tsv" => "tsv:Text - txt - csv (StarCalc):9,34,76", "html" => "html:HTML (StarWriter):EmbedImages",
            "docx" => "docx:Office Open XML Text", "pptx" => "pptx:Impress MS PowerPoint 2007 XML",
            "xlsx" => "xlsx:Calc Office Open XML", _ => target
        });
        var args = new List<string> { "-env:UserInstallation=" + new Uri(profile).AbsoluteUri, "--headless", "--norestore",
            "--nodefault", "--nofirststartwizard", "--nolockcheck" };
        if (Kinds.Ext(input) is "tsv" or "csv")
            args.Add("--infilter=Text - txt - csv (StarCalc):" + (Kinds.Ext(input) == "tsv" ? "9" : "44") + ",34,76,1");
        args.AddRange(["--convert-to", filter, "--outdir", dest, Path.GetFullPath(input)]);
        using var limit = CancellationTokenSource.CreateLinkedTokenSource(ct);
        limit.CancelAfter(TimeSpan.FromMinutes(3));
        ProcessResult result;
        try { result = await ProcessRunner.RunAsync(exe, args, limit.Token, workingDir:dir); }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        { throw new UserFacingException("LibreOffice took too long."); }
        var file = Directory.GetFiles(dest,"*."+target).FirstOrDefault();
        if (result.ExitCode != 0 || file == null || new FileInfo(file).Length == 0)
            throw new UserFacingException($"LibreOffice couldn't export {Path.GetFileName(input)} to {target.ToUpperInvariant()}.");
        return file;
    }

    internal static string ContentText(string html)
    {
        var doc = new HtmlDocument();
        doc.LoadHtml(html);
        foreach (var tag in doc.DocumentNode.SelectNodes("//script|//style|//head")?.ToArray() ?? []) tag.Remove();
        foreach(var tag in doc.DocumentNode.SelectNodes("//p|//h1|//h2|//h3|//li|//tr|//br")?.ToArray() ?? [])
            tag.AppendChild(doc.CreateTextNode("\n"));
        return WebUtility.HtmlDecode(doc.DocumentNode.InnerText).Trim();
    }

    static string Ebook(string file)
    {
        using var book = ZipFile.OpenRead(file);
        var html = new StringBuilder();
        long bytes=0;
        foreach(var page in book.Entries.Where(e => Kinds.Ext(e.Name) is "html" or "xhtml" or "htm"))
        {
            if ((bytes += page.Length) > 50000000) throw new UserFacingException("Book is too large.");
            using var stream = page.Open();
            using var reader = new StreamReader(stream);
            html.Append("<p>").Append(WebUtility.HtmlEncode(ContentText(reader.ReadToEnd())).Replace("\n","<br>")).Append("</p>");
        }
        if (html.Length == 0) throw new UserFacingException("No readable chapters.");
        return html.ToString();
    }

    static string? LegacyPages(string file)
    {
        using var archive = ZipFile.OpenRead(file);
        var index = archive.GetEntry("index.xml.gz") ?? archive.GetEntry("index.xml");
        if (index == null) return null;
        using var data = index.Open();
        using var gzip = index.Name.EndsWith(".gz") ? new GZipStream(data, CompressionMode.Decompress) : null;
        using var xml = System.Xml.XmlReader.Create((Stream?)gzip ?? data, new System.Xml.XmlReaderSettings
            { DtdProcessing=System.Xml.DtdProcessing.Prohibit,MaxCharactersInDocument=32_000_000,XmlResolver=null });
        var document=XDocument.Load(xml);
        var html=new StringBuilder();
        foreach (var para in document.Descendants().Where(n=>n.Name.LocalName=="p"))
        {
            string tag = para.Attributes().Any(a=>a.Name.LocalName=="style" && a.Value.Contains("title",StringComparison.OrdinalIgnoreCase)) ? "h1" : "p";
            html.Append('<').Append(tag).Append('>');
            foreach (var node in para.DescendantNodes())
            {
                if (node is XText value) html.Append(WebUtility.HtmlEncode(value.Value));
                if (node is XElement el && el.Name.LocalName=="br") html.Append("<br>");
            }
            html.Append("</").Append(tag).Append('>');
        }
        return html.Length==0 ? null : html.ToString();
    }

    static string Prepare(string input, string dir)
    {
        string? html = Kinds.Ext(input) switch
        {
            "epub" => Ebook(input),
            "pages" => LegacyPages(input),
            "md" or "markdown" => Markdig.Markdown.ToHtml(File.ReadAllText(input)),
            "rtf" => RtfPipe.Rtf.ToHtml(File.ReadAllText(input,Encoding.Latin1)),
            _ => null
        };
        if (html == null) return input;
        string path = Path.Combine(dir,"document.html");
        File.WriteAllText(path, "<html><head><meta charset=\"utf-8\"></head><body>"+html+"</body></html>");
        return path;
    }

    internal static async Task<IReadOnlyList<string>> Convert(string input, string target, CancellationToken ct)
    {
        string tmp = OutputPaths.TempDir();
        try
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
            if (Kinds.Ext(input)=="pages" && target=="pdf")
            {
                using var book=ZipFile.OpenRead(input);
                if (book.GetEntry("QuickLook/Preview.pdf") is { Length: >0 and < 500_000_000 } preview)
                {
                    string path=Path.Combine(tmp,"preview.pdf");
                    preview.ExtractToFile(path);
                    if (PdfTools.PageCount(path)>0) return [Publish(path,input,"pdf")];
                }
            }
            var file = Prepare(input,tmp);
            if (target is "png" or "jpg")
            {
                string pdf = await Export(file,"pdf",tmp,ct);
                return await PdfTools.ToImagesAsync(pdf,target,null,ct,input);
            }
            if (target == "slide-text")
            {
                if (Kinds.Ext(file) != "pptx") file = await Export(file,"pptx",tmp,ct);
                using var deck = ZipFile.OpenRead(file);
                var slides = new List<string>();
                foreach (var slide in deck.Entries.Where(e=>Regex.IsMatch(e.FullName, @"^ppt/slides/slide\d+\.xml$"))
                             .OrderBy(e=>e.Name.Length).ThenBy(e=>e.Name))
                {
                    if (slide.Length > 20_000_000) throw new UserFacingException("Slide too large.");
                    using var xml = slide.Open();
                    slides.Add(string.Join("\n",XDocument.Load(xml).Descendants().Where(n=>n.Name.LocalName=="t").Select(n=>n.Value)));
                }
                return [Extra.Text(input,string.Join("\n\n",slides),"slides")];
            }
            if (target is "txt" or "md" && Conversions.Category(input) != "sheet")
            {
                var text = Kinds.Ext(file) is "html" or "htm" ? ContentText(File.ReadAllText(file)) :
                    File.ReadAllText(Kinds.Ext(file) == "txt" ? file : await Export(file,"txt",tmp,ct));
                if (target == "md") text = text.ReplaceLineEndings("\n\n");
                return [Extra.Text(input,text,null,target)];
            }
            if (target == "epub" && Kinds.Ext(file) is "html" or "htm") file = await Export(file,"odt",tmp,ct);
            string result = Kinds.Ext(file) == target ? file : await Export(file,target,tmp,ct);
            return [Publish(result,input,target)];
        }
        finally { OutputPaths.TryDeleteDir(tmp); }
    }

    internal static string Publish(string result, string input, string target, string? label = null)
    {
        using var output = new PendingFile(OutputPaths.Next(input,target,label));
        File.Copy(result,output.Path);
        return output.Commit();
    }

    // Write a self-contained OpenDocument presentation, then use Impress to export a full PPTX package.
    internal static async Task<string> Slides(IReadOnlyList<string> images, string source, CancellationToken ct)
    {
        string tmp = OutputPaths.TempDir();
        try
        {
            var odp = Path.Combine(tmp,"images.odp");
            using (var z = ZipFile.Open(odp,ZipArchiveMode.Create))
            {
                void Add(string name, string text)
                {
                    using var w = new StreamWriter(z.CreateEntry(name,CompressionLevel.NoCompression).Open(),new UTF8Encoding(false));
                    w.Write(text);
                }
                const string mime = "application/vnd.oasis.opendocument.presentation";
                Add("mimetype",mime);
                var pages = new StringBuilder();
                var manifest = new StringBuilder();
                for(int i=0;i<images.Count;i++)
                {
                    ct.ThrowIfCancellationRequested();
                    using var photo = Pictures.Read(images[i]);
                    string name = $"Pictures/image{i}.png";
                    using (var data = z.CreateEntry(name).Open()) photo.Write(data,MagickFormat.Png);
                    double k = Math.Min(28d/photo.Width,15.75d/photo.Height);
                    double w = photo.Width*k, h = photo.Height*k;
                    pages.Append(FormattableString.Invariant($"""<draw:page draw:name="Slide {i+1}" draw:master-page-name="Default"><draw:frame svg:x="{(28-w)/2:F4}cm" svg:y="{(15.75-h)/2:F4}cm" svg:width="{w:F4}cm" svg:height="{h:F4}cm"><draw:image xlink:href="{name}" xlink:type="simple" xlink:show="embed" xlink:actuate="onLoad"/></draw:frame></draw:page>"""));
                    manifest.Append($"""<manifest:file-entry manifest:full-path="{name}" manifest:media-type="image/png"/>""");
                }
                Add("META-INF/manifest.xml",$"""<manifest:manifest xmlns:manifest="urn:oasis:names:tc:opendocument:xmlns:manifest:1.0"><manifest:file-entry manifest:full-path="/" manifest:media-type="{mime}"/><manifest:file-entry manifest:full-path="content.xml" manifest:media-type="text/xml"/><manifest:file-entry manifest:full-path="styles.xml" manifest:media-type="text/xml"/>{manifest}</manifest:manifest>""");
                Add("styles.xml","""<office:document-styles xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0"><office:automatic-styles><style:page-layout style:name="Wide"><style:page-layout-properties fo:page-width="28cm" fo:page-height="15.75cm" style:print-orientation="landscape"/></style:page-layout></office:automatic-styles><office:master-styles><style:master-page style:name="Default" style:page-layout-name="Wide"/></office:master-styles></office:document-styles>""");
                Add("content.xml",$"""<office:document-content xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:draw="urn:oasis:names:tc:opendocument:xmlns:drawing:1.0" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0" xmlns:xlink="http://www.w3.org/1999/xlink"><office:body><office:presentation>{pages}</office:presentation></office:body></office:document-content>""");
            }
            return Publish(await Export(odp,"pptx",tmp,ct),source,"pptx");
        }
        finally {OutputPaths.TryDeleteDir(tmp);}
    }
}
