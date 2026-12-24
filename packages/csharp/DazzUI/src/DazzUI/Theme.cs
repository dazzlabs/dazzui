using System.Collections.Frozen;
using System.Text.Json;
using System.Text;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Windows.UI;
using Windows.UI.Text;

namespace DazzUI;

public enum WidgetTint { Neutral, Primary, Success, Warning, Danger, Info }
public enum ControlVariant { Normal, Recessed, Filled, Tinted, Outlined, Plain }
public enum ControlSize { Small, Medium, Large }
public enum ThemeSizing { Design, System }
public enum ThemeVariant { Tinted, Minimal }

/// <summary>A shared ds token snapshot with an optional live Windows sizing policy.</summary>
public sealed class Theme
{
    private readonly record struct NumberToken(double Value, bool ScalableLength, bool IsControlSize);
    private readonly record struct TypeStyleToken(double FontSize, double LineHeight, ushort FontWeight, bool IsControl);

    private sealed class ThemeData
    {
        public required FrozenDictionary<string, NumberToken> Numbers { get; init; }
        public required FrozenDictionary<string, Color> Colors { get; init; }
        public required FrozenDictionary<string, TypeStyleToken> Types { get; init; }
        public required FrozenDictionary<string, (Color Color, double X, double Y, double Blur, double Spread, bool Inset)[]> Shadows { get; init; }
        public required FrozenDictionary<string, double[]> Curves { get; init; }
        public required FrozenDictionary<string, JsonElement> Raw { get; init; }
        public required Color[] Recipes { get; init; }
        public required FrozenDictionary<string, Color>? TintedRecipes { get; init; }
        public required double BodyMediumFontSize { get; init; }
        public required double ControlMediumFontSize { get; init; }
        public required double ControlMediumSize { get; init; }
    }

    private const int VariantCount = 6;
    private const int TintCount = 6;
    private const int PartCount = 3;
    private const int StateCount = 4;

    private static readonly string[] VariantKeys = ["normal", "recessed", "filled", "tinted", "outlined", "plain"];
    private static readonly string[] TintKeys = ["neutral", "primary", "success", "warning", "danger", "info"];
    private static readonly string[] PartKeys = ["surface", "content", "border"];
    private static readonly string[] StateKeys = ["normal", "hovered", "pressed", "disabled"];

    private static readonly (FrozenDictionary<string, (ThemeData Tinted, ThemeData Minimal)> Map, string[] Order) Loaded = Load();
    private static readonly FrozenDictionary<string, (ThemeData Tinted, ThemeData Minimal)> Themes = Loaded.Map;

    [ThreadStatic]
    private static Dictionary<Color, SolidColorBrush>? brushPool;

    private readonly ThemeData data;
    private double cachedSystemFontSize = double.NaN;
    private double cachedTextScale = double.NaN;
    private double cachedLayoutScale = 1;
    private double cachedControlTypeScale = 1;
    public string Name { get; }
    public ThemeSizing Sizing { get; }
    public ThemeVariant Variant { get; }
    /// <summary>Runtime font/layout scale in logical pixels. Display DPI remains XAML's responsibility.</summary>
    public double LayoutScale
    {
        get
        {
            if (Sizing != ThemeSizing.System) return 1;
            EnsureScales();
            return cachedLayoutScale;
        }
    }
    public bool IsDark { get; }
    public FontFamily CodeFont => PlatformFonts.Code;
    public static IReadOnlyList<string> Names => Loaded.Order;
    public static bool Has(string name) => Themes.ContainsKey(name);
    public static Theme Default { get; } = new("lime-light");

    public Theme(string name, ThemeSizing sizing = ThemeSizing.Design, ThemeVariant variant = ThemeVariant.Tinted)
    {
        if (!Themes.TryGetValue(name, out var resolved))
            throw new ArgumentException($"Unknown DazzUI theme: {name}", nameof(name));
        data = variant == ThemeVariant.Minimal ? resolved.Minimal : resolved.Tinted;
        Name = name;
        Sizing = sizing;
        Variant = variant;
        IsDark = name.EndsWith("-dark", StringComparison.Ordinal);
    }

    public Theme WithVariant(ThemeVariant variant) => variant == Variant ? this : new(Name, Sizing, variant);

    private void EnsureScales()
    {
        var fontSize = SystemStyle.FontSize;
        var textScale = SystemStyle.TextScale;
        if (fontSize == cachedSystemFontSize && textScale == cachedTextScale) return;
        cachedSystemFontSize = fontSize;
        cachedTextScale = textScale;
        cachedLayoutScale = fontSize / data.BodyMediumFontSize * textScale;
        cachedControlTypeScale = fontSize / data.ControlMediumFontSize * textScale;
    }

    private static JsonElement? TryLoadResource(string resource)
    {
        using var stream = typeof(Theme).Assembly.GetManifestResourceStream(resource);
        if (stream is null) return null;
        using var document = JsonDocument.Parse(stream);
        return document.RootElement.Clone();
    }

    private static (FrozenDictionary<string, (ThemeData Tinted, ThemeData Minimal)>, string[]) Load()
    {
        var root = TryLoadResource("DazzUI.Generated.tokens.json")
            ?? throw new InvalidOperationException("The generated design token resource DazzUI.Generated.tokens.json is missing.");
        JsonElement? minimalLight = null;
        JsonElement? minimalDark = null;
        if (TryLoadResource("DazzUI.Generated.variants.json") is { } variantsRoot
            && variantsRoot.TryGetProperty("minimal", out var minimalRoot))
        {
            if (minimalRoot.TryGetProperty("light", out var lightPatch)) minimalLight = lightPatch;
            if (minimalRoot.TryGetProperty("dark", out var darkPatch)) minimalDark = darkPatch;
        }

        var names = new List<string>();
        Dictionary<string, JsonElement>? baseRaw = null;
        if (root.TryGetProperty("lime-light", out var baseElement))
        {
            baseRaw = new Dictionary<string, JsonElement>(StringComparer.Ordinal);
            foreach (var prop in baseElement.EnumerateObject())
                if (prop.Value.ValueKind != JsonValueKind.Null) baseRaw[prop.Name] = prop.Value;
        }

        var map = new Dictionary<string, (ThemeData Tinted, ThemeData Minimal)>(StringComparer.Ordinal);
        foreach (var themeProp in root.EnumerateObject())
        {
            names.Add(themeProp.Name);
            var isDiff = baseRaw is not null
                && themeProp.Name != "lime-light"
                && !themeProp.Value.TryGetProperty("spacing.1", out _);
            var merged = isDiff
                ? new Dictionary<string, JsonElement>(baseRaw!, StringComparer.Ordinal)
                : new Dictionary<string, JsonElement>(StringComparer.Ordinal);
            foreach (var prop in themeProp.Value.EnumerateObject())
            {
                if (prop.Value.ValueKind == JsonValueKind.Null) merged.Remove(prop.Name);
                else merged[prop.Name] = prop.Value;
            }
            var tinted = Materialize(merged, null);
            var patch = themeProp.Name.EndsWith("-dark", StringComparison.Ordinal) ? minimalDark : minimalLight;
            var minimal = patch is { } p ? Materialize(merged, p) : tinted;
            map[themeProp.Name] = (tinted, minimal);
        }
        return (map.ToFrozenDictionary(StringComparer.Ordinal), names.ToArray());
    }

    private static bool IsFixedLength(string token) =>
        token.StartsWith("radius.", StringComparison.Ordinal) || token.EndsWith(".radius", StringComparison.Ordinal)
        || token.StartsWith("stroke.", StringComparison.Ordinal) || token.StartsWith("focus.", StringComparison.Ordinal)
        || token.EndsWith(".thickness", StringComparison.Ordinal) || token.EndsWith(".edge-width", StringComparison.Ordinal)
        || token == "spacing.px";

    private static ThemeData Materialize(Dictionary<string, JsonElement> sourceRaw, JsonElement? variantPatch)
    {
        var raw = variantPatch is null
            ? sourceRaw
            : new Dictionary<string, JsonElement>(sourceRaw, StringComparer.Ordinal);
        JsonElement? variantTints = null;
        if (variantPatch is { } patch)
        {
            foreach (var prop in patch.EnumerateObject())
            {
                if (prop.Name == "control.color.tints")
                    variantTints = prop.Value;
                else
                    raw[prop.Name] = prop.Value;
            }
        }

        var numbers = new Dictionary<string, NumberToken>(StringComparer.Ordinal);
        var colors = new Dictionary<string, Color>(StringComparer.Ordinal);
        var types = new Dictionary<string, TypeStyleToken>(StringComparer.Ordinal);
        var shadows = new Dictionary<string, (Color, double, double, double, double, bool)[]>(StringComparer.Ordinal);
        var curves = new Dictionary<string, double[]>(StringComparer.Ordinal);
        Dictionary<string, Color>? tintedRecipes = null;

        foreach (var (key, value) in raw)
        {
            if (key == "control.color.tints" && value.ValueKind == JsonValueKind.Object)
            {
                tintedRecipes = new Dictionary<string, Color>(StringComparer.Ordinal);
                foreach (var paint in value.EnumerateObject())
                    tintedRecipes[paint.Name] = ReadColor(paint.Value);
                if (variantTints is { ValueKind: JsonValueKind.Object } vt)
                {
                    foreach (var paint in vt.EnumerateObject())
                        tintedRecipes[paint.Name] = ReadColor(paint.Value);
                }
                continue;
            }
            switch (value.ValueKind)
            {
                case JsonValueKind.Number:
                    numbers[key] = new NumberToken(value.GetDouble(), false, false);
                    break;
                case JsonValueKind.Array:
                    var len = value.GetArrayLength();
                    if (len == 4 && value[0].ValueKind == JsonValueKind.Number)
                    {
                        if (key.EndsWith("easing", StringComparison.Ordinal))
                            curves[key] = [value[0].GetDouble(), value[1].GetDouble(), value[2].GetDouble(), value[3].GetDouble()];
                        else
                            colors[key] = ReadColor(value);
                    }
                    else if (len > 0 && value[0].ValueKind == JsonValueKind.Object && value[0].TryGetProperty("offsetX", out _))
                    {
                        var layers = new (Color, double, double, double, double, bool)[len];
                        var i = 0;
                        foreach (var layer in value.EnumerateArray())
                        {
                            layers[i++] = (
                                ReadColor(layer.GetProperty("color")),
                                ReadDimension(layer.GetProperty("offsetX")),
                                ReadDimension(layer.GetProperty("offsetY")),
                                ReadDimension(layer.GetProperty("blur")),
                                ReadDimension(layer.GetProperty("spread")),
                                layer.TryGetProperty("inset", out var inset) && inset.GetBoolean());
                        }
                        shadows[key] = layers;
                    }
                    break;
                case JsonValueKind.Object:
                    if (value.TryGetProperty("unit", out var unitProp))
                    {
                        var unit = unitProp.GetString();
                        var num = value.GetProperty("value").GetDouble();
                        if (unit is "px" or "rem")
                        {
                            var px = unit == "rem" ? num * 16 : num;
                            var scalable = !IsFixedLength(key);
                            var isControlSize = scalable
                                && key.StartsWith("control.", StringComparison.Ordinal)
                                && key.EndsWith(".size", StringComparison.Ordinal);
                            numbers[key] = new NumberToken(px, scalable, isControlSize);
                        }
                        else if (unit == "ms")
                        {
                            numbers[key] = new NumberToken(num, false, false);
                        }
                    }
                    else if (value.TryGetProperty("fontSize", out var fontSizeProp))
                    {
                        types[key] = new TypeStyleToken(
                            ReadDimension(fontSizeProp),
                            ReadDimension(value.GetProperty("lineHeight")),
                            (ushort)value.GetProperty("fontWeight").GetInt32(),
                            key.StartsWith("control.", StringComparison.Ordinal));
                    }
                    break;
            }
        }

        var recipes = new Color[VariantCount * TintCount * PartCount * StateCount];
        for (var v = 0; v < VariantCount; v++)
        {
            var vk = VariantKeys[v];
            for (var t = 0; t < TintCount; t++)
            {
                var tk = TintKeys[t];
                for (var p = 0; p < PartCount; p++)
                {
                    var pk = PartKeys[p];
                    for (var s = 0; s < StateCount; s++)
                    {
                        var sk = StateKeys[s];
                        var prefix = $"control.color.{vk}.{pk}.{sk}";
                        Color c;
                        if (tintedRecipes is not null && tintedRecipes.TryGetValue($"{vk}.{pk}.{sk}.{tk}", out var painted))
                            c = painted;
                        else if (colors.TryGetValue(prefix + ".color", out var literal))
                            c = literal;
                        else if (numbers.TryGetValue(prefix + ".shade", out var shade))
                            c = colors[$"color.{tk}.{shade.Value}"];
                        else
                            c = default;
                        if (numbers.TryGetValue(prefix + ".alpha", out var alpha))
                            c.A = (byte)Math.Round(c.A * alpha.Value);
                        recipes[RecipeIndex(v, t, p, s)] = c;
                    }
                }
            }
        }

        return new ThemeData
        {
            Numbers = numbers.ToFrozenDictionary(StringComparer.Ordinal),
            Colors = colors.ToFrozenDictionary(StringComparer.Ordinal),
            Types = types.ToFrozenDictionary(StringComparer.Ordinal),
            Shadows = shadows.ToFrozenDictionary(StringComparer.Ordinal),
            Curves = curves.ToFrozenDictionary(StringComparer.Ordinal),
            Raw = raw.ToFrozenDictionary(StringComparer.Ordinal),
            Recipes = recipes,
            TintedRecipes = tintedRecipes?.ToFrozenDictionary(StringComparer.Ordinal),
            BodyMediumFontSize = types.TryGetValue("bodyMedium", out var bodyMedium) ? bodyMedium.FontSize : 14,
            ControlMediumFontSize = types.TryGetValue("control.medium.content", out var controlMedium) ? controlMedium.FontSize : 13,
            ControlMediumSize = numbers.TryGetValue("control.medium.size", out var controlMediumSize) ? controlMediumSize.Value : 32,
        };
    }

    private static int RecipeIndex(int variant, int tint, int part, int state) =>
        (((variant * TintCount) + tint) * PartCount + part) * StateCount + state;

    private static int PartIndex(string part) => part switch
    {
        "surface" => 0,
        "content" => 1,
        "border" => 2,
        _ => -1,
    };

    private static int StateIndex(string state) => state switch
    {
        "normal" => 0,
        "hovered" => 1,
        "pressed" => 2,
        "disabled" => 3,
        _ => -1,
    };

    internal static SolidColorBrush BrushFor(Color color)
    {
        var pool = brushPool ??= new Dictionary<Color, SolidColorBrush>(64);
        if (!pool.TryGetValue(color, out var brush))
        {
            brush = new SolidColorBrush(color);
            pool[color] = brush;
        }
        return brush;
    }

    public double Number(string token)
    {
        var entry = data.Numbers[token];
        if (Sizing != ThemeSizing.System || !entry.ScalableLength) return entry.Value;
        if (entry.IsControlSize)
            return entry.Value / data.ControlMediumSize * SystemStyle.ControlHeight * SystemStyle.TextScale;
        return entry.Value * LayoutScale;
    }

    /// <summary>A duration token, in milliseconds — motion is not a length and never scales with text.</summary>
    public double Milliseconds(string token) => data.Numbers[token].Value;

    private double TypeScale(bool isControl)
    {
        if (Sizing != ThemeSizing.System) return 1;
        EnsureScales();
        return isControl ? cachedControlTypeScale : cachedLayoutScale;
    }

    private static double ReadDimension(JsonElement value)
    {
        if (value.ValueKind == JsonValueKind.Number) return value.GetDouble();
        var unit = value.GetProperty("unit").GetString();
        var number = value.GetProperty("value").GetDouble();
        // CSS rem is resolved against the same 16px root as the native ports.
        return unit switch { "px" => number, "rem" => number * 16, _ => throw new NotSupportedException($"Unsupported dimension: {unit}") };
    }

    public Color Color(string token) => data.Colors[token];
    private static Color ReadColor(JsonElement value) => Windows.UI.Color.FromArgb(
        value[0].GetByte(), value[1].GetByte(), value[2].GetByte(), value[3].GetByte());

    internal Color FieldColor(bool error) =>
        data.Colors.TryGetValue(error ? "color.field-error" : "color.field-label", out var value)
            ? value
            : Color(error ? (IsDark ? "color.danger.300" : "color.danger.700") : "color.content-subtle");

    internal SolidColorBrush FieldBrush(bool error) => BrushFor(FieldColor(error));
    public SolidColorBrush Brush(string token) => BrushFor(Color(token));

    internal Color AlphaColor(string token, double opacity)
    {
        var color = Color(token);
        color.A = (byte)Math.Round(color.A * opacity);
        return color;
    }

    public SolidColorBrush Alpha(string token, double opacity) => BrushFor(AlphaColor(token, opacity));
    public IEnumerable<string> TokenNames => data.Raw.Keys;
    public JsonElement Token(string name) => data.Raw[name];

    internal double[] Curve(string token) => data.Curves[token];

    internal Color RecipeColor(ControlVariant variant, WidgetTint tint, string part, string state = "normal")
    {
        var p = PartIndex(part);
        var s = StateIndex(state);
        if (p >= 0 && s >= 0) return data.Recipes[RecipeIndex((int)variant, (int)tint, p, s)];
        var vk = VariantKeys[(int)variant];
        var tk = TintKeys[(int)tint];
        var prefix = $"control.color.{vk}.{part}.{state}";
        Color color;
        if (data.TintedRecipes is not null && data.TintedRecipes.TryGetValue($"{vk}.{part}.{state}.{tk}", out var paint))
            color = paint;
        else if (data.Colors.TryGetValue(prefix + ".color", out var literal))
            color = literal;
        else
            color = Color($"color.{tk}.{data.Numbers[prefix + ".shade"].Value}");
        if (data.Numbers.TryGetValue(prefix + ".alpha", out var alpha))
            color.A = (byte)Math.Round(color.A * alpha.Value);
        return color;
    }

    public SolidColorBrush Recipe(ControlVariant variant, WidgetTint tint, string part, string state = "normal") =>
        BrushFor(RecipeColor(variant, tint, part, state));

    public void Typography(Control control, string token, FontWeight? weight = null)
    {
        control.UseLayoutRounding = false;
        Microsoft.UI.Xaml.Documents.Typography.SetKerning(control, true);
        var style = data.Types[token];
        var scale = TypeScale(style.IsControl);
        control.IsTextScaleFactorEnabled = Sizing != ThemeSizing.System;
        control.FontSize = style.FontSize * scale;
        control.FontWeight = weight ?? new FontWeight { Weight = style.FontWeight };
        control.FontFamily = PlatformFonts.Ui;
    }

    public TextBlock Text(string text, string token = "bodyMedium", FontWeight? weight = null)
    {
        var style = data.Types[token];
        var scale = TypeScale(style.IsControl);
        var block = new TextBlock
        {
            UseLayoutRounding = false,
            Text = text,
            IsTextScaleFactorEnabled = Sizing != ThemeSizing.System,
            FontSize = style.FontSize * scale,
            FontFamily = PlatformFonts.Ui,
            FontWeight = weight ?? new FontWeight { Weight = style.FontWeight },
            LineHeight = style.LineHeight * scale,
            LineStackingStrategy = Microsoft.UI.Xaml.LineStackingStrategy.BlockLineHeight,
            Foreground = Brush("color.content"),
            TextWrapping = Microsoft.UI.Xaml.TextWrapping.Wrap,
        };
        TextStyle.SetWeight(block, block.FontWeight);
        return block;
    }

    /// <summary>A shadow token's layers, outermost first, in device-independent pixels.</summary>
    internal IReadOnlyList<(Color Color, double X, double Y, double Blur, double Spread, bool Inset)> Shadow(string token) =>
        data.Shadows[token];

    /// <summary>A type style's weight, as WinUI takes it.</summary>
    internal FontWeight Weight(string token) => new() { Weight = data.Types[token].FontWeight };

    internal static string Key<T>(T value) where T : Enum => value switch
    {
        ControlVariant v => VariantKeys[(int)v],
        WidgetTint t => TintKeys[(int)t],
        ControlSize sz => sz switch { ControlSize.Small => "small", ControlSize.Medium => "medium", _ => "large" },
        _ => value.ToString().ToLowerInvariant(),
    };
}

internal static class TextStyle
{
    private static readonly DependencyProperty FeaturesProperty = DependencyProperty.RegisterAttached(
        "Features", typeof(bool), typeof(TextStyle), new PropertyMetadata(false));
    private static readonly DependencyProperty UpdatingProperty = DependencyProperty.RegisterAttached(
        "UpdatingFeatures", typeof(bool), typeof(TextStyle), new PropertyMetadata(false));
    private static readonly DependencyProperty KeyboardProperty = DependencyProperty.RegisterAttached(
        "KeyboardFeatures", typeof(bool), typeof(TextStyle), new PropertyMetadata(false));
    internal static void Keyboard(TextBlock text)
    {
        text.SetValue(KeyboardProperty, true);
        Features(text);
    }
    internal static void Features(TextBlock text)
    {
        if (!(bool)text.GetValue(FeaturesProperty))
        {
            text.SetValue(FeaturesProperty, true);
            foreach (var property in new[] { TextBlock.TextProperty, TextBlock.FontFamilyProperty, TextBlock.FontSizeProperty, TextBlock.FontWeightProperty, TextBlock.IsTextScaleFactorEnabledProperty })
                text.RegisterPropertyChangedCallback(property, (sender, _) => Features((TextBlock)sender));
        }
        if ((bool)text.GetValue(UpdatingProperty)) return;
        text.SetValue(UpdatingProperty, true);
        try
        {
            // XAML's plain-text fast path ignores kerning, even when enabled.
            // A span uses its OpenType formatter and keeps caller-owned runs.
            if ((bool)text.GetValue(KeyboardProperty))
            {
                var content = text.Text;
                text.Inlines.Clear();
                var formatted = new Microsoft.UI.Xaml.Documents.Span();
                Microsoft.UI.Xaml.Documents.Typography.SetKerning(formatted, true);
                var plain = new System.Text.StringBuilder();
                var effectiveSize = text.FontSize * (text.IsTextScaleFactorEnabled ? SystemStyle.TextScale : 1);
                var trailing = 0d;
                void Flush()
                {
                    if (plain.Length == 0) return;
                    formatted.Inlines.Add(new Microsoft.UI.Xaml.Documents.Run { Text = plain.ToString() });
                    plain.Clear();
                }
                foreach (var rune in content.EnumerateRunes())
                {
                    var character = rune.Value;
                    trailing = 0;
                    if ((character is >= 0x2190 and <= 0x21ff or 0x2318 or 0x2325 or 0x238b or 0x232b or 0x2326) && PlatformFonts.MathFallback((char)character))
                    {
                        Flush();
                        var tracking = PlatformFonts.BitmapTracking((char)character, effectiveSize, text.FontWeight);
                        trailing = tracking * effectiveSize / 1000;
                        formatted.Inlines.Add(new Microsoft.UI.Xaml.Documents.Run
                        {
                            Text = rune.ToString(), FontFamily = new FontFamily("Cambria Math"),
                            CharacterSpacing = tracking,
                        });
                    }
                    else plain.Append(rune.ToString());
                }
                Flush();
                text.Inlines.Add(formatted);
                // CharacterSpacing excludes the last character; retain the
                // installed bitmap glyph's trailing advance in its line box.
                text.Padding = new Thickness(0, 0, Math.Max(0, trailing), 0);
                text.Margin = new Thickness(0, 0, Math.Min(0, trailing), 0);
            }
            else if (text.Inlines.Count == 1 && text.Inlines[0] is Microsoft.UI.Xaml.Documents.Span span)
                Microsoft.UI.Xaml.Documents.Typography.SetKerning(span, true);
            else if (text.Inlines.Count > 0)
            {
                var runs = text.Inlines.ToArray();
                text.Inlines.Clear();
                var formatted = new Microsoft.UI.Xaml.Documents.Span();
                Microsoft.UI.Xaml.Documents.Typography.SetKerning(formatted, true);
                foreach (var run in runs) formatted.Inlines.Add(run);
                text.Inlines.Add(formatted);
            }
        }
        finally { text.SetValue(UpdatingProperty, false); }
    }
    // Store this on the native object: traversing the visual tree can return
    // another managed wrapper for the same TextBlock.
    private static readonly DependencyProperty RequestedProperty = DependencyProperty.RegisterAttached(
        "RequestedWeight", typeof(int), typeof(TextStyle), new PropertyMetadata(0));
    private static readonly DependencyProperty MatchedProperty = DependencyProperty.RegisterAttached(
        "MatchedWeight", typeof(int), typeof(TextStyle), new PropertyMetadata(0));
    internal static FontWeight RequestedWeight(TextBlock text) =>
        text.FontWeight.Weight == (int)text.GetValue(MatchedProperty)
            ? new FontWeight { Weight = (ushort)(int)text.GetValue(RequestedProperty) } : text.FontWeight;
    internal static void SetWeight(TextBlock text, FontWeight requested)
    {
        var matched = PlatformFonts.MatchWeight(text.FontFamily, requested);
        text.SetValue(RequestedProperty, (int)requested.Weight);
        text.SetValue(MatchedProperty, (int)matched.Weight);
        Microsoft.UI.Xaml.Documents.Typography.SetKerning(text, true);
        text.FontWeight = matched;
        Features(text);
    }
    /// <summary>Gives <paramref name="target"/> the face this styled text has, keeping its words and ink.</summary>
    public static void CopyTo(this TextBlock source, TextBlock target)
    {
        target.IsTextScaleFactorEnabled = source.IsTextScaleFactorEnabled;
        target.FontFamily = source.FontFamily;
        target.FontSize = source.FontSize;
        SetWeight(target, RequestedWeight(source));
        target.LineHeight = source.LineHeight;
        target.LineStackingStrategy = source.LineStackingStrategy;
    }
}
