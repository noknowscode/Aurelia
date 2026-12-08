using System.Collections.Immutable;
using LiveChartsCore;
using LiveChartsCore.SkiaSharpView;
using LiveChartsCore.SkiaSharpView.Painting;
using SkiaSharp;

namespace Aurelia.Presentation;

public partial record MainModel
{
    public MainModel(IStringLocalizer localizer, IOptions<AppConfig> appInfo)
    {
        Greeting = "Good morning, Developer";
        GreetingSubtitle = "Here's what's happening with your projects today.";
    }

    public string Greeting { get; }

    public string GreetingSubtitle { get; }

    // Static chrome icons. Exposed as model properties so the view binds them through the
    // same PathDataConverter as every templated icon - one mechanism, no second path.
    public string IconSearch { get; } = Icons.Search;
    public string IconBell { get; } = Icons.Bell;
    public string IconSettings { get; } = Icons.Settings;
    public string IconSparkle { get; } = Icons.Sparkle;
    public string IconSparkleFilled { get; } = Icons.SparkleFilled;
    public string IconPlus { get; } = Icons.Plus;
    public string IconChevronDown { get; } = Icons.ChevronDown;
    public string IconCollapse { get; } = Icons.Collapse;
    public string IconOverflow { get; } = Icons.Overflow;
    public string IconLogo { get; } = Icons.Logo;

    // Read-only collections -> IListFeed<T>. Static seed, but the view binds to the model
    // rather than holding data in code-behind.
    public IListFeed<NavItem> NavItems =>
        ListFeed.Async(async ct => (IImmutableList<NavItem>)DashboardSeed.Nav);

    public IListFeed<NavItem> NavSecondaryItems =>
        ListFeed.Async(async ct => (IImmutableList<NavItem>)DashboardSeed.NavSecondary);

    public IListFeed<StatTile> Stats =>
        ListFeed.Async(async ct => (IImmutableList<StatTile>)DashboardSeed.Stats);

    public IListFeed<ProjectRow> RecentProjects =>
        ListFeed.Async(async ct => (IImmutableList<ProjectRow>)DashboardSeed.Projects);

    public IListFeed<ActivityRow> TeamActivity =>
        ListFeed.Async(async ct => (IImmutableList<ActivityRow>)DashboardSeed.Activity);

    public IListFeed<PlatformTarget> PlatformTargets =>
        ListFeed.Async(async ct => (IImmutableList<PlatformTarget>)DashboardSeed.Platforms);

    public IListFeed<ChartPoint> BuildActivity =>
        ListFeed.Async(async ct => (IImmutableList<ChartPoint>)DashboardSeed.Build);

    public IFeed<string> ActiveTargetsCaption =>
        Feed.Async(async ct => $"{DashboardSeed.Platforms.Count} / {DashboardSeed.Platforms.Count} Targets Active");

    // ---------------------------------------------------------------- chart ----
    // LiveCharts2 series/axes. Colours are the values sampled from the design:
    // stroke #6345E8, area #E7E2FC fading to transparent, separators #F5F5F8.
    // Default chrome (ticks, vertical separators, legend, hover tooltip) is switched
    // off so only what the design shows is drawn.

    public ISeries[] BuildSeries { get; } =
    [
        new LineSeries<double>
        {
            Values = DashboardSeed.Build.Select(p => p.Value).ToArray(),
            LineSmoothness = 0.65,
            GeometrySize = 0,
            GeometryStroke = null,
            GeometryFill = null,
            Stroke = new SolidColorPaint(new SKColor(0x63, 0x45, 0xE8)) { StrokeThickness = 2 },
            Fill = new LinearGradientPaint(
                [new SKColor(0xE7, 0xE2, 0xFC, 0xFF), new SKColor(0xE7, 0xE2, 0xFC, 0x00)],
                new SKPoint(0.5f, 0f),
                new SKPoint(0.5f, 1f)),
        }
    ];

    public Axis[] BuildXAxes { get; } =
    [
        new Axis
        {
            Labels = DashboardSeed.Build.Select(p => p.Label).ToArray(),
            LabelsPaint = new SolidColorPaint(new SKColor(0x3F, 0x43, 0x5B)),
            TextSize = 13,
            MinStep = 1,
            ForceStepToMin = true,
            SeparatorsPaint = null,   // design has no vertical gridlines
            TicksPaint = null,
            SubticksPaint = null,
            ZeroPaint = null,
        }
    ];

    // Pins the plot rectangle so it lands on the design's measured gridline span
    // (client x 328..1085, 100-line at y 423, 0-line at y 587). Without this, LiveCharts
    // sizes its own axis gutter and the whole plot - and the pinned "78" chip with it -
    // sits ~26px right of the design.
    public LiveChartsCore.Measure.Margin ChartDrawMargin { get; } = new(29, 6, 2, 26);

    public Axis[] BuildYAxes { get; } =
    [
        new Axis
        {
            MinLimit = 0,
            MaxLimit = 100,
            MinStep = 20,
            ForceStepToMin = true,
            LabelsPaint = new SolidColorPaint(new SKColor(0x60, 0x64, 0x76)),
            TextSize = 11,
            SeparatorsPaint = new SolidColorPaint(new SKColor(0xF5, 0xF5, 0xF8)) { StrokeThickness = 1 },
            TicksPaint = null,
            SubticksPaint = null,
            ZeroPaint = null,
        }
    ];
}
