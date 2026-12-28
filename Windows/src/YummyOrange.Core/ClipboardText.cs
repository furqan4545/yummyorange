namespace YummyOrange.Core;

/// <summary>What copied text can stand for on the wheel: a web link (to save a video from), or paths of files that exist.</summary>
public static class ClipboardText
{
    public static IReadOnlyList<string> Items(string? text)
    {
        if (string.IsNullOrWhiteSpace(text))
            return [];
        if (Kinds.LinkFromText(text) is string link)
            return [link];
        var paths = new List<string>();
        foreach (var raw in text.Split(['\r', '\n'], StringSplitOptions.RemoveEmptyEntries))
        {
            var line = raw.Trim().Trim('"').Trim();
            if (
                line.Length < 3
                || line.Length > 32767
                || line.IndexOfAny(Path.GetInvalidPathChars()) >= 0
            )
                continue;
            try
            {
                if (!Path.IsPathFullyQualified(line))
                    continue;
                var full = Path.GetFullPath(line);
                if (
                    (File.Exists(full) || Directory.Exists(full))
                    && !paths.Contains(full, StringComparer.OrdinalIgnoreCase)
                )
                    paths.Add(full);
            }
            catch { }
        }
        return paths;
    }
}
