using System.Collections.Immutable;
using Material.Icons;

namespace Aurelia.Presentation;

/// <summary>
/// Icon geometry, sourced from Material Design Icons via the <c>Material.Icons</c>
/// package (13,645 icons, netstandard2.0, no dependencies).
/// <para>
/// MDI ships <b>filled</b> paths on a 24x24 viewbox, so consumers set <c>Path.Fill</c>,
/// never <c>Stroke</c>. Outline variants are used where the design shows outlined icons.
/// </para>
/// Every name below was validated against <c>MaterialIconKind</c> before use.
/// </summary>
internal static class Icons
{
    private static string D(MaterialIconKind kind) => MaterialIconDataProvider.GetData(kind);

    // left nav
    public static string Home { get; } = D(MaterialIconKind.Home);
    public static string Folder { get; } = D(MaterialIconKind.FolderOutline);
    public static string DesignSystem { get; } = D(MaterialIconKind.ShieldOutline);
    public static string Components { get; } = D(MaterialIconKind.ShapeOutline);
    public static string Templates { get; } = D(MaterialIconKind.WidgetsOutline);
    public static string Team { get; } = D(MaterialIconKind.AccountGroupOutline);
    public static string Analytics { get; } = D(MaterialIconKind.ChartBar);
    public static string Settings { get; } = D(MaterialIconKind.CogOutline);
    public static string Collapse { get; } = D(MaterialIconKind.FormatIndentDecrease);

    // chrome
    public static string Search { get; } = D(MaterialIconKind.Magnify);
    public static string Bell { get; } = D(MaterialIconKind.BellOutline);
    public static string Sparkle { get; } = D(MaterialIconKind.StarFourPointsOutline);
    public static string SparkleFilled { get; } = D(MaterialIconKind.StarFourPoints);
    public static string Plus { get; } = D(MaterialIconKind.Plus);
    public static string Overflow { get; } = D(MaterialIconKind.DotsHorizontal);
    public static string ChevronDown { get; } = D(MaterialIconKind.ChevronDown);
    public static string Logo { get; } = D(MaterialIconKind.Creation);

    // stat tile chips
    public static string StatProjects { get; } = D(MaterialIconKind.FolderOutline);
    public static string StatBuilds { get; } = D(MaterialIconKind.ChartBoxOutline);
    public static string StatIssues { get; } = D(MaterialIconKind.AlertOutline);
    public static string StatTeam { get; } = D(MaterialIconKind.AccountGroupOutline);

    // recent project glyphs
    public static string GlyphChef { get; } = D(MaterialIconKind.ChefHat);
    public static string GlyphChart { get; } = D(MaterialIconKind.ChartBoxOutline);
    public static string GlyphCube { get; } = D(MaterialIconKind.CubeOutline);
    public static string GlyphDiamond { get; } = D(MaterialIconKind.RhombusOutline);

    // team activity trailing icons
    public static string GitBranch { get; } = D(MaterialIconKind.SourceBranch);
    public static string Warning { get; } = D(MaterialIconKind.AlertOutline);
    public static string Cube { get; } = D(MaterialIconKind.CubeOutline);
    public static string GitMerge { get; } = D(MaterialIconKind.SourceMerge);
    public static string Cloud { get; } = D(MaterialIconKind.CloudOutline);
}

public record NavItem(string Label, string Icon, bool IsActive, bool IsFilled);

public record StatTile(
    string Label,
    string Value,
    string DeltaText,
    bool DeltaIsUp,
    string Icon,
    string ChipBrush,
    string IconBrush);

public record ProjectRow(
    string Name,
    string Subtitle,
    string Updated,
    string Glyph,
    string GlyphBrush,
    string GlyphChipBrush,
    IImmutableList<string> Avatars);

public record ActivityRow(
    string Person,
    string Action,
    string Avatar,
    string Icon,
    string IconBrush);

public record PlatformTarget(string Name, string Glyph, string TileBrush);

public record ChartPoint(string Label, double Value);

/// <summary>Seed content for the dashboard. Static by design - there is no backing service.</summary>
internal static class DashboardSeed
{
    private const string A = "ms-appx:///Assets/Generated/";

    public static ImmutableList<NavItem> Nav { get; } =
    [
        new("Home", Icons.Home, IsActive: true, IsFilled: true),
        new("Projects", Icons.Folder, false, false),
        new("Design System", Icons.DesignSystem, false, false),
        new("Components", Icons.Components, false, false),
        new("Templates", Icons.Templates, false, false),
    ];

    public static ImmutableList<NavItem> NavSecondary { get; } =
    [
        new("Team", Icons.Team, false, false),
        new("Analytics", Icons.Analytics, false, false),
        new("Settings", Icons.Settings, false, false),
    ];

    public static ImmutableList<StatTile> Stats { get; } =
    [
        new("Projects", "24", "12% from last week", true, Icons.StatProjects, "StatChipProjectsBrush", "StatIconProjectsBrush"),
        new("Builds", "58", "18% from last week", true, Icons.StatBuilds, "StatChipBuildsBrush", "StatIconBuildsBrush"),
        new("Issues", "3", "25% from last week", false, Icons.StatIssues, "StatChipIssuesBrush", "StatIconIssuesBrush"),
        new("Team Activity", "87%", "8% from last week", true, Icons.StatTeam, "StatChipTeamBrush", "StatIconTeamBrush"),
    ];

    public static ImmutableList<ProjectRow> Projects { get; } =
    [
        new("Uno Chefs", "C# • Uno Platform", "Updated 2h ago", Icons.GlyphChef,
            "GlyphOrangeBrush", "GlyphChipOrangeBrush",
            [$"{A}avatar-mike.png", $"{A}avatar-alex.png", $"{A}avatar-you.png", $"{A}avatar-user.png"]),
        new("Finance Dashboard", "C# • Uno Platform", "Updated 5h ago", Icons.GlyphChart,
            "GlyphGreenBrush", "GlyphChipGreenBrush",
            [$"{A}avatar-user.png", $"{A}avatar-mike.png", $"{A}avatar-jenny.png"]),
        new("Inventory Mobile", "C# • Uno Platform", "Updated 1d ago", Icons.GlyphCube,
            "GlyphBlueBrush", "GlyphChipBlueBrush",
            [$"{A}avatar-alex.png", $"{A}avatar-you.png", $"{A}avatar-mike.png"]),
        new("Design System", "C# • Uno Platform", "Updated 2d ago", Icons.GlyphDiamond,
            "GlyphPurpleBrush", "GlyphChipPurpleBrush",
            [$"{A}avatar-jenny.png", $"{A}avatar-sarah.png", $"{A}avatar-user.png"]),
    ];

    public static ImmutableList<ActivityRow> Activity { get; } =
    [
        new("Sarah", "committed changes", $"{A}avatar-sarah.png", Icons.GitBranch, "AccentBrush"),
        new("Mike", "opened an issue", $"{A}avatar-mike.png", Icons.Warning, "DangerBrush"),
        new("Jenny", "updated a component", $"{A}avatar-jenny.png", Icons.Cube, "InfoBrush"),
        new("Alex", "merged a pull request", $"{A}avatar-alex.png", Icons.GitMerge, "PositiveBrush"),
        new("You", "deployed to staging", $"{A}avatar-you.png", Icons.Cloud, "InfoBrush"),
    ];

    public static ImmutableList<PlatformTarget> Platforms { get; } =
    [
        new("WebAssembly", $"{A}platform-wasm.png", "TileLavenderBrush"),
        new("Windows", $"{A}platform-windows.png", "TileBlueBrush"),
        new("Android", $"{A}platform-android.png", "TileGreenBrush"),
        new("iOS", $"{A}platform-ios.png", "TileNeutralBrush"),
        new("macOS", $"{A}platform-macos.png", "TileNeutralBrush"),
    ];

    public static ImmutableList<ChartPoint> Build { get; } =
    [
        new("Mon", 38), new("Tue", 50), new("Wed", 80),
        new("Thu", 48), new("Fri", 78), new("Sat", 52), new("Sun", 71),
    ];
}
