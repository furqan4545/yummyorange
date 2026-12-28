namespace YummyOrange.Core;

/// <summary>
/// Version numbers as this project writes them: MAJOR.MINOR, plus .PATCH only when it isn't 0
/// (1.0, 1.0.1, 1.1, 2.0). Comparisons treat a missing patch as 0, so 1.0 == 1.0.0 &lt; 1.0.1.
/// </summary>
public static class VersionText
{
    /// <summary>Reads "v1.0", "1.0.1", "1.1-pre.1+abc" (pre-release and build parts are ignored).</summary>
    public static Version? Parse(string text)
    {
        var core = text.Trim().TrimStart('v', 'V').Split('+')[0].Split('-')[0];
        return Version.TryParse(core, out var v)
            ? new Version(v.Major, v.Minor, Math.Max(0, v.Build))
            : null;
    }

    /// <summary>1.0.0 → "1.0", 1.0.1 → "1.0.1", 1.1.0 → "1.1".</summary>
    public static string Format(Version v) =>
        v.Build > 0 ? $"{v.Major}.{v.Minor}.{v.Build}" : $"{v.Major}.{v.Minor}";
}
