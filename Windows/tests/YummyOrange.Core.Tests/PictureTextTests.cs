using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

public class PictureTextTests(Fixtures fx) : IClassFixture<Fixtures>
{
    /// <summary>Stands in for Windows: "reads" text from file names, renders PDFs as numbered blank pages.</summary>
    sealed class FakePlatform(
        Dictionary<string, string> text,
        int pdfPages = 2,
        bool decodeFails = false
    ) : IPlatform
    {
        public List<string> Copied { get; } = [];

        public Task<string>? RecognizeText(string image, CancellationToken ct)
        {
            var name = Path.GetFileName(image);
            if (decodeFails && name != "page.png")
                throw new InvalidOperationException("can't decode");
            return Task.FromResult(text.TryGetValue(name, out var t) ? t : "");
        }

        public Task<IReadOnlyList<string>>? RenderPdf(
            string pdf,
            string format,
            double scale,
            string outDir,
            IProgress<double>? progress,
            CancellationToken ct
        )
        {
            var pages = new List<string>();
            for (var i = 1; i <= pdfPages; i++)
            {
                var page = Path.Combine(outDir, $"page{i:D5}.png");
                File.WriteAllBytes(page, [0]);
                pages.Add(page);
            }
            return Task.FromResult<IReadOnlyList<string>>(pages);
        }

        public Task<string?> DecodeImageToPng(string image, string outDir, CancellationToken ct) =>
            Task.FromResult<string?>(null);

        public void CopyText(string t) => Copied.Add(t);

        public bool CopyImage(string image) => false;

        public bool Float(string image) => false;
    }

    static readonly string NL = Environment.NewLine;

    [Fact]
    public async Task Pictures_and_pdf_pages_in_order_a_blank_line_apart()
    {
        var fake = new FakePlatform(
            new()
            {
                ["a.png"] = "First picture\nsecond line",
                ["b.jpg"] = "  Second picture  ",
                ["page00001.png"] = "Page one",
                ["page00002.png"] = "Page two",
            }
        );
        var text = await PictureText.ReadAsync(
            ["x/a.png", "x/doc.pdf", "x/b.jpg"],
            null,
            default,
            fake
        );
        Assert.Equal(
            $"First picture\nsecond line{NL}{NL}Page one{NL}{NL}Page two{NL}{NL}Second picture",
            text
        );
    }

    [Fact]
    public async Task Blank_pages_and_pictures_are_skipped()
    {
        var fake = new FakePlatform(
            new() { ["b.png"] = "Only this", ["page00002.png"] = "Page two" }
        );
        var text = await PictureText.ReadAsync(["a.png", "d.pdf", "b.png"], null, default, fake);
        Assert.Equal($"Page two{NL}{NL}Only this", text);
    }

    [Fact]
    public async Task No_text_at_all_says_so()
    {
        var ex = await Assert.ThrowsAsync<UserFacingException>(() =>
            PictureText.ReadAsync(["blank.png"], null, default, new FakePlatform([]))
        );
        Assert.Equal("No text found in this file.", ex.Message);
    }

    [Fact]
    public async Task Without_the_windows_app_it_says_so()
    {
        var ex = await Assert.ThrowsAsync<UserFacingException>(() =>
            PictureText.ReadAsync(["a.png"], null, default, new ConsolePlatform())
        );
        Assert.Contains("Windows app", ex.Message);
    }

    [Fact]
    public async Task A_picture_windows_cant_decode_goes_through_ffmpeg_first()
    {
        var fake = new FakePlatform(
            new() { ["page.png"] = "Read after ffmpeg" },
            decodeFails: true
        );
        var text = await PictureText.ReadAsync([fx.P("photo.jpg")], null, default, fake);
        Assert.Equal("Read after ffmpeg", text);
    }

    [Fact]
    public async Task Progress_reaches_the_end()
    {
        var seen = new List<double>();
        var fake = new FakePlatform(new() { ["page00001.png"] = "x", ["a.png"] = "y" });
        await PictureText.ReadAsync(
            ["d.pdf", "a.png"],
            new JobRunner.Relay(seen.Add),
            default,
            fake
        );
        Assert.Equal(1, seen[^1], 3);
        Assert.Equal(seen.OrderBy(v => v), seen);
    }

    [Theory]
    [InlineData(new[] { "a.png" }, true)]
    [InlineData(new[] { "a.heic", "b.pdf" }, true)]
    [InlineData(new[] { "a.mp4" }, false)]
    [InlineData(new[] { "a.png", "song.mp3" }, false)]
    [InlineData(new[] { "https://example.com/a.png" }, false)]
    public void Copy_text_is_offered_for_pictures_and_pdfs(string[] items, bool offered) =>
        Assert.Equal(offered, Registry.For(Wheel.Actions, items).Any(c => c.Id == "copy-text"));
}
