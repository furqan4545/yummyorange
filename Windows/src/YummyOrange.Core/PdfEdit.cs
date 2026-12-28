using System.Text;
using System.Text.RegularExpressions;
using PdfSharp.Pdf;
using PdfSharp.Pdf.Advanced;
using ImageMagick;
using Pig = UglyToad.PdfPig.PdfDocument;

namespace YummyOrange.Core;

// Conservative subset: a simple single-byte literal in a Tj operator. No guessed font mappings.
// Reopen both files and verify every unaffected baseline AND the rendered pixels outside the edit.
internal static class PdfEdit
{
    static UserFacingException Refuse() => new("This edit cannot be verified without moving other content.");
    internal static async Task<string> Replace(PdfDocument doc,string source,string find,string replacement,CancellationToken ct)
    {
        if (find.Length == 0 || replacement.Length == 0 || find == replacement || find.Length != replacement.Length ||
            (find+replacement).Any(c => c is < ' ' or > '~' or '(' or ')' or '\\')) throw Refuse();
        int changed = 0;
        foreach (var page in doc.Pages)
        {
            ct.ThrowIfCancellationRequested();
            for(int i=0;i<page.Contents.Elements.Count;i++)
            {
                if (page.Contents.Elements[i] is not PdfReference { Value: PdfDictionary content } || content.Stream == null) continue;
                string data = Encoding.Latin1.GetString(content.Stream.UnfilteredValue);
                if (!data.Contains(find,StringComparison.Ordinal)) continue;
                var updated = Regex.Replace(data,@"\(([^()\\]*)\)(?=\s*Tj\b)",match =>
                {
                    if (!match.Value.Contains(find,StringComparison.Ordinal)) return match.Value;
                    changed++;
                    return match.Value.Replace(find,replacement,StringComparison.Ordinal);
                },RegexOptions.None,TimeSpan.FromSeconds(2));
                if (data == updated) continue;
                content.Elements.Remove("/Filter");
                content.Elements.Remove("/DecodeParms");
                content.Stream.Value = Encoding.Latin1.GetBytes(updated);
            }
        }
        if (changed == 0) throw Refuse();
        using var output = new PendingFile(OutputPaths.Next(source,"pdf","edited"));
        doc.Save(output.Path);
        var before = OutputPaths.TempDir();
        var after = OutputPaths.TempDir();
        try
        {
            using var a = Pig.Open(source);
            using var b = Pig.Open(output.Path);
            if (a.NumberOfPages != b.NumberOfPages) throw Refuse();
            var oldImages = await (Platform.Current.RenderPdf(source,"png",1.5,before,null,ct) ?? throw Refuse());
            var newImages = await (Platform.Current.RenderPdf(output.Path,"png",1.5,after,null,ct) ?? throw Refuse());
            bool any = false;
            for (int i=0;i<a.NumberOfPages;i++)
            {
                ct.ThrowIfCancellationRequested();
                var p = a.GetPage(i+1);
                var q = b.GetPage(i+1);
                if (p.Width!=q.Width || p.Height!=q.Height || p.Letters.Count!=q.Letters.Count) throw Refuse();
                string oldText = string.Concat(p.Letters.Select(l=>l.Value));
                string newText = string.Concat(q.Letters.Select(l=>l.Value));
                if (oldText.Length != p.Letters.Count || newText != oldText.Replace(find,replacement,StringComparison.Ordinal))
                    throw Refuse();
                using var lhs = new MagickImage(oldImages[i]);
                using var rhs = new MagickImage(newImages[i]);
                if (lhs.Width!=rhs.Width || lhs.Height!=rhs.Height) throw Refuse();
                double sx = lhs.Width/p.Width, sy = lhs.Height/p.Height;
                for (int j=0;j<p.Letters.Count;j++)
                {
                    var x = p.Letters[j]; var y = q.Letters[j];
                    if (x.StartBaseLine != y.StartBaseLine || x.FontName != y.FontName || x.FontSize != y.FontSize) throw Refuse();
                    if (x.Value == y.Value) continue;
                    any = true;
                    foreach (var l in new[] {x,y})
                    {
                        var r = l.BoundingBox;
                        var mask = new ImageMagick.Drawing.Drawables().FillColor(MagickColors.White)
                            .Rectangle(r.Left*sx-2,(p.Height-r.Top)*sy-2,r.Right*sx+2,(p.Height-r.Bottom)*sy+2);
                        mask.Draw(lhs);
                        mask.Draw(rhs);
                    }
                }
                if (lhs.Compare(rhs, ErrorMetric.Absolute) != 0) throw Refuse();
            }
            if (!any) throw Refuse();
            ct.ThrowIfCancellationRequested();
            return output.Commit();
        }
        finally { OutputPaths.TryDeleteDir(before); OutputPaths.TryDeleteDir(after); }
    }
}
