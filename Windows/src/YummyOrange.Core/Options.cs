using System.Globalization;

namespace YummyOrange.Core;

/// <summary>Options a command collects before it runs: from a prompt in the app, from <c>--opt key=value</c> on the command line.</summary>
public sealed class ToolOptions : Dictionary<string, string>
{
    public ToolOptions()
        : base(StringComparer.OrdinalIgnoreCase) { }

    public ToolOptions(IDictionary<string, string> other)
        : base(other, StringComparer.OrdinalIgnoreCase) { }

    public string Str(string key, string fallback) =>
        TryGetValue(key, out var v) && !string.IsNullOrWhiteSpace(v) ? v.Trim() : fallback;

    public double Num(string key, double fallback) =>
        TryGetValue(key, out var v)
        && double.TryParse(
            v.Trim().Replace(',', '.'),
            NumberStyles.Float,
            CultureInfo.InvariantCulture,
            out var d
        )
        && double.IsFinite(d)
            ? d
            : fallback;

    public bool Flag(string key, bool fallback)
    {
        if (!TryGetValue(key, out var v))
            return fallback;
        return v.Trim().ToLowerInvariant() switch
        {
            "1" or "true" or "yes" or "on" => true,
            "0" or "false" or "no" or "off" => false,
            _ => fallback,
        };
    }
}

public enum FieldKind
{
    Text,
    Password,
    Number,
    Choice,
    Time,
}

/// <summary>One question a command asks before it runs. The app shows it in a small form; the command line uses the default.</summary>
public sealed record OptionField(
    string Key,
    string Label,
    string Default,
    FieldKind Kind = FieldKind.Text,
    string[]? Choices = null,
    string? Hint = null
);

public static class TimeText
{
    /// <summary>Reads "83", "83.5", "1:23", "01:01:23.5", "83s" as seconds. Null when it can't.</summary>
    public static double? Parse(string? text)
    {
        if (string.IsNullOrWhiteSpace(text))
            return null;
        var t = text.Trim().TrimEnd('s', 'S').Replace(',', '.');
        var parts = t.Split(':');
        if (parts.Length > 3)
            return null;
        double total = 0;
        foreach (var p in parts)
        {
            if (
                !double.TryParse(p, NumberStyles.Float, CultureInfo.InvariantCulture, out var v)
                || v < 0
                || !double.IsFinite(v)
            )
                return null;
            total = total * 60 + v;
        }
        return total;
    }

    public static string Format(double seconds)
    {
        if (!double.IsFinite(seconds) || seconds < 0)
            seconds = 0;
        var r = Math.Round(seconds * 10) / 10;
        var whole = (long)Math.Floor(r);
        var tenth = (int)Math.Round((r - whole) * 10);
        long h = whole / 3600,
            m = whole % 3600 / 60,
            sec = whole % 60;
        var text = h > 0 ? $"{h}:{m:00}:{sec:00}" : $"{m}:{sec:00}";
        return tenth > 0 ? $"{text}.{tenth}" : text;
    }

    /// <summary>Seconds as ffmpeg wants them, culture-proof.</summary>
    public static string Ff(double seconds) =>
        seconds.ToString("0.###", CultureInfo.InvariantCulture);
}
