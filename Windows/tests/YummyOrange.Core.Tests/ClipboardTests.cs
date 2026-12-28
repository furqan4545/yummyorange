using YummyOrange.Core;

namespace YummyOrange.Core.Tests;

/// <summary>Points the clipboard and Downloads folders at scratch folders for these tests.</summary>
public sealed class ClipboardFolders : IDisposable
{
    public string Root { get; } = OutputPaths.TempDir();
    public string Clip => Path.Combine(Root, "clipboard");
    public string Downloads => Path.Combine(Root, "Downloads");

    public ClipboardFolders()
    {
        Directory.CreateDirectory(Downloads);
        Environment.SetEnvironmentVariable("YUMMYORANGE_CLIPBOARD", Clip);
        Environment.SetEnvironmentVariable("YUMMYORANGE_DOWNLOADS", Downloads);
    }

    public void Dispose()
    {
        Environment.SetEnvironmentVariable("YUMMYORANGE_CLIPBOARD", null);
        Environment.SetEnvironmentVariable("YUMMYORANGE_DOWNLOADS", null);
        OutputPaths.TryDeleteDir(Root);
    }
}

public class ClipboardTests(ClipboardFolders folders) : IClassFixture<ClipboardFolders>
{
    [Fact]
    public void A_copied_link_is_a_link() =>
        Assert.Equal(
            ["https://www.youtube.com/watch?v=abc"],
            ClipboardText.Items("  https://www.youtube.com/watch?v=abc \r\n")
        );

    [Fact]
    public void Copied_paths_of_real_files_are_used_quotes_and_all()
    {
        var a = Path.Combine(folders.Root, "a b.txt");
        var b = Path.Combine(folders.Root, "c.txt");
        File.WriteAllText(a, "x");
        File.WriteAllText(b, "y");
        var text =
            $"\"{a}\"\r\n{b}\r\n{Path.Combine(folders.Root, "missing.txt")}\r\nnot a path\r\n{a}";
        Assert.Equal([a, b], ClipboardText.Items(text));
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("hello world")]
    [InlineData("relative/path.txt")]
    [InlineData(null)]
    public void Other_text_gives_nothing(string? text) => Assert.Empty(ClipboardText.Items(text));

    [Fact]
    public void A_pasted_picture_gets_a_dated_name_and_its_results_go_to_downloads()
    {
        var now = new DateTime(2026, 12, 8, 14, 30, 5);
        var first = OutputPaths.NewClipboardFile("png", now);
        Assert.Equal(Path.Combine(folders.Clip, "Clipboard 2026-12-08 at 14.30.05.png"), first);
        File.WriteAllBytes(first, [1]);
        Assert.Equal(
            "Clipboard 2026-12-08 at 14.30.05 2.png",
            Path.GetFileName(OutputPaths.NewClipboardFile("png", now))
        );

        Assert.True(OutputPaths.IsFromClipboard(first));
        Assert.False(OutputPaths.IsFromClipboard(Path.Combine(folders.Root, "elsewhere.png")));
        Assert.Equal(
            Path.Combine(folders.Downloads, "Clipboard 2026-12-08 at 14.30.05.jpg"),
            OutputPaths.Next(first, "jpg")
        );
    }

    [Fact]
    public void Pastes_older_than_a_day_are_cleared()
    {
        var old = OutputPaths.NewClipboardFile("png", new DateTime(2026, 12, 1, 9, 0, 0));
        File.WriteAllBytes(old, [1]);
        File.SetLastWriteTime(old, new DateTime(2026, 12, 1, 9, 0, 0));
        var recent = OutputPaths.NewClipboardFile("png", new DateTime(2026, 12, 8, 9, 0, 0));
        File.WriteAllBytes(recent, [1]);
        File.SetLastWriteTime(recent, new DateTime(2026, 12, 8, 9, 0, 0));
        OutputPaths.NewClipboardFile("png", new DateTime(2026, 12, 8, 10, 0, 0));
        Assert.False(File.Exists(old));
        Assert.True(File.Exists(recent));
    }

    [Fact]
    public async Task Save_copies_a_pasted_picture_to_downloads_and_is_only_offered_for_pastes()
    {
        var pasted = OutputPaths.NewClipboardFile("png", new DateTime(2026, 12, 8, 15, 0, 0));
        File.WriteAllBytes(pasted, [1, 2, 3]);
        var save = Registry.For(Wheel.Actions, [pasted]).Single(c => c.Id == "save");
        var output = Assert.Single(await save.Run([pasted], new ToolOptions(), null, default));
        Assert.Equal(
            Path.Combine(folders.Downloads, "Clipboard 2026-12-08 at 15.00.00.png"),
            output
        );
        Assert.Equal([1, 2, 3], File.ReadAllBytes(output));
        Assert.DoesNotContain(
            Registry.For(Wheel.Actions, [Path.Combine(folders.Root, "x.png")]),
            c => c.Id == "save"
        );
    }
}
