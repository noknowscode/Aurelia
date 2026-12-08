using Microsoft.UI.Text;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml.Markup;
using Microsoft.UI.Xaml.Media;

namespace Aurelia.Presentation;

/// <summary>
/// Turns SVG-style path data into a <see cref="Geometry"/>.
/// Needed because <c>Path.Data</c> is typed as Geometry: XAML applies the string type
/// conversion at parse time, but a runtime <c>{Binding}</c> does not. Every repeated
/// region (nav, stats, projects, activity) templates one Path and binds its geometry,
/// so this is what keeps those regions from being hand-copied blocks.
/// </summary>
public sealed partial class PathDataConverter : IValueConverter
{
    public object? Convert(object value, Type targetType, object parameter, string language)
        => value is string s && !string.IsNullOrWhiteSpace(s)
            ? (Geometry)XamlBindingHelper.ConvertValue(typeof(Geometry), s)
            : null;

    public object ConvertBack(object value, Type targetType, object parameter, string language)
        => throw new NotSupportedException();
}

/// <summary>Resolves a brush resource key from the model to the brush itself.</summary>
public sealed partial class BrushKeyConverter : IValueConverter
{
    public object? Convert(object value, Type targetType, object parameter, string language)
        => value is string key
           && Application.Current.Resources.TryGetValue(key, out var brush)
            ? brush
            : null;

    public object ConvertBack(object value, Type targetType, object parameter, string language)
        => throw new NotSupportedException();
}

/// <summary>Picks one of two brushes from a bool, passed as "TrueKey|FalseKey".</summary>
public sealed partial class BoolToBrushConverter : IValueConverter
{
    public object? Convert(object value, Type targetType, object parameter, string language)
    {
        if (parameter is not string keys) return null;
        var parts = keys.Split('|');
        if (parts.Length != 2) return null;
        var key = value is true ? parts[0] : parts[1];
        return Application.Current.Resources.TryGetValue(key, out var brush) ? brush : null;
    }

    public object ConvertBack(object value, Type targetType, object parameter, string language)
        => throw new NotSupportedException();
}

/// <summary>SemiBold when true, Normal otherwise - used for the active nav label.</summary>
public sealed partial class BoolToWeightConverter : IValueConverter
{
    public object Convert(object value, Type targetType, object parameter, string language)
        => value is true ? FontWeights.SemiBold : FontWeights.Normal;

    public object ConvertBack(object value, Type targetType, object parameter, string language)
        => throw new NotSupportedException();
}

/// <summary>Delta direction arrow. Both directions render green in this design.</summary>
public sealed partial class BoolToArrowConverter : IValueConverter
{
    public object Convert(object value, Type targetType, object parameter, string language)
        => value is true ? "↑" : "↓";

    public object ConvertBack(object value, Type targetType, object parameter, string language)
        => throw new NotSupportedException();
}
