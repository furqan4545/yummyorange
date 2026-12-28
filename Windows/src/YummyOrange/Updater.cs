using System;
using System.Reflection;
using System.Text.Json;
using System.Threading.Tasks;
using System.Windows;
using YummyOrange.Core;

namespace YummyOrange;


internal static class Updater
{
    public const string Repo = "AndreaZero/yummyorange-win";
    public static string BugReportPage =>
        $"https://github.com/{Repo}/issues/new";
    public static string FeatureRequestPage =>
        $"https://github.com/{Repo}/issues/new";
    public static string ReleasesPage => $"https://github.com/{Repo}/releases";

    public static Version Current
    {
        get
        {
            var info =
                Assembly
                    .GetExecutingAssembly()
                    .GetCustomAttribute<AssemblyInformationalVersionAttribute>()
                    ?.InformationalVersion
                ?? "0.0.0";
            return VersionText.Parse(info) ?? new Version(0, 0, 0);
        }
    }

    /// <summary>The version as people see it: 1.0, 1.0.1, 1.1 (no ".0" patch).</summary>
    public static string Display => VersionText.Format(Current);

}
