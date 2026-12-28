using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

public sealed class PortTests
{
    static string[] Petals(Wheel mode, params string[] files) =>
        Registry.For(mode,files,macLayout:true).Select(c=>c.Id).ToArray();

    [Fact]
    public void Mac_order_and_common_formats()
    {
        Assert.Equal(["jpg","heic","webp","tiff","avif","gif","bmp","pdf","pptx"],Petals(Wheel.Convert,"Lake.png"));
        Assert.Equal(["pdf","rtf","html","txt","md","odt","epub"],Petals(Wheel.Convert,"letter.docx"));
        Assert.Equal(["png","jpg","svg","docx","txt","md","epub","pptx","xlsx"],Petals(Wheel.Convert,"report.pdf"));
        Assert.Equal(["zip","tar","gz"],Petals(Wheel.Convert,"other.xyz"));
        Assert.Equal(["gif","zip","tar","gz"],Petals(Wheel.Convert,"Lake.png","Clip.mp4"));
        Assert.Equal(["pdf","zip","tar","gz"],Petals(Wheel.Convert,"report.xlsx","letter.docx","deck.pptx","book.epub"));
        Assert.DoesNotContain("jpg",Petals(Wheel.Convert,"a.JPEG","b.png"));
        Assert.DoesNotContain("png",Petals(Wheel.Convert,"a.JPEG","b.png"));
        Assert.Equal(["copy","copy-path","reveal","terminal","share-files","copy-to","zip","float"],Petals(Wheel.Actions,"x.png"));
        Assert.Equal(["compress","strip","half","rotate","extract-text","resize","frame","qr","adjust","annotate","crop","redact","background","compress-to"],Petals(Wheel.Tools,"x.png"));
        Assert.Contains("makepdf",Petals(Wheel.Tools,"a.jpg","b.jpg"));
        Assert.Contains("merge",Petals(Wheel.Tools,"a.pdf","b.jpg"));
        Assert.Contains("split",Petals(Wheel.Tools,"x.mp4"));
        Assert.DoesNotContain("editpdf",Petals(Wheel.Tools,"x.pdf","y.pdf"));
    }

    [Fact]
    public void Racing_destination_is_never_replaced_or_deleted()
    {
        var dir = Directory.CreateTempSubdirectory("YO-test");
        try
        {
            string path=Path.Combine(dir.FullName,"x.png");
            using (var pending=new PendingFile(path))
            {
                File.WriteAllText(pending.Path,"mine");
                File.WriteAllText(path,"earlier");
                Assert.Throws<IOException>(()=>pending.Commit());
            }
            Assert.Equal("earlier", File.ReadAllText(path));
            Assert.Single(dir.GetFiles());
        }
        finally { dir.Delete(true); }
    }

    [Fact]
    public void Redaction_regions_stay_on_the_frame()
    {
        var r=Movie.Box("10,25,400,320,black,1.0,2.5",640,480);
        Assert.Equal(400,r.W);
        Assert.Contains("between",r.Range);
        Assert.Throws<UserFacingException>(()=>Movie.Box("-1,4,50,5",320,200));
        Assert.Throws<UserFacingException>(()=>Movie.Box("20,4,310,5",320,200));
        Assert.Throws<UserFacingException>(()=>Movie.Box("1,2,3,4,black,3,1",320,200));
    }
}
