using System.Runtime.InteropServices.WindowsRuntime;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation.Peers;
using Microsoft.UI.Xaml.Automation.Provider;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Media.Imaging;
using Windows.Graphics.Imaging;
using Windows.Storage;

namespace DazzUI.Example;

/// <summary>
/// Runs in a real WinUI window: every page in every theme, laid out and
/// rendered; a scene's live state; then the kit's own behavior and corner
/// fixtures.
/// </summary>
internal static class SmokeTest
{
    public static async Task RunAsync(Window window, Shell shell)
    {
        using var display = new DisplayWakeLock();
        var output = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_OUTPUT")
            ?? Path.Combine(AppContext.BaseDirectory, "smoke-results");
        Directory.CreateDirectory(output);
        var finishing = false;
        window.Closed += (_, _) =>
        {
            if (finishing) return;
            File.WriteAllText(Path.Combine(output, "result.txt"), "FAIL: the test window closed before verification finished.");
            Environment.Exit(1);
        };
        try
        {
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES")?.StartsWith("parity", StringComparison.Ordinal) == true)
            {
                await ParityAsync(shell, output);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: React detail parity in native fields, presentation, selection, overlays and feedback.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "geometry")
            {
                await GeometryTests.RunAsync(shell, output);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: geometry.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "behavior")
            {
                await LiveState(shell);
                await BehaviorTests.RunAsync(shell, output);
                await CornerTests.RunAsync(shell, output);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: live scene state, native component and popup interactions, and corners.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "appearance")
            {
                await AppearanceTests.RunAsync(shell, output, comparePages: true);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: live appearance across themes, sizing and native states.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "theme-swatches")
            {
                await PreferenceThemeSwatchesTests.RunAsync(shell, output);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: independent swatch palettes, native radio selection, external value updates, controlled refusal, theme preservation and wrapping.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "toast")
            {
                await ToastTests.RunAsync(shell);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: compact toast, expiry, dismiss, long text, action and theme.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "divider")
            {
                await DividerTests.RunAsync(shell);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: horizontal default and vertical divider layout.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "sidebar")
            {
                await SidebarTests.RunAsync(shell);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: sidebar group and rail measure complete before attachment and on every row change.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "window-chrome")
            {
                await WindowChromeTests.RunAsync(shell, output);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: titlebar band, compact band, caption sets, close request and inactive ink.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            await File.WriteAllTextAsync(Path.Combine(output, "stories.json"), System.Text.Json.JsonSerializer.Serialize(
                Stories.All.Select(story => new { id = story.Id, name = story.Name, examples = story.Examples.Select(example => example.Title) })));
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "secure-field")
            {
                await SecureFieldTests.RunAsync(shell);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: secure field masking, accessibility, editing, theme and validation.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            await AppearanceTests.RunAsync(shell, output);
            await ParityAsync(shell, output);
            await GeometryTests.RunAsync(shell, output);
            await SystemSizingTests.RunAsync(shell, output);
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "system-sizing")
            {
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: system sizing at 100%, 150%, 225%; native editing and selection; nested design sizing; palette and strokes.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            // DAZZUI_SMOKE_PAGES narrows the run to a few pages, by id.
            if (Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES") == "table")
            {
                await TableTests.RunAsync(shell, output);
                await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), "PASS: table layout, native automation, controlled interaction, theme preservation and dynamic rows.\n");
                finishing = true;
                window.Close();
                Environment.Exit(0);
                return;
            }
            var pageIds = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_PAGES")?.Split(',', StringSplitOptions.RemoveEmptyEntries);
            var pages = new string?[] { null }.Concat(Stories.All.Select(story => story.Id))
                .Where(page => pageIds is null || pageIds.Contains(page ?? "overview")).ToArray();
            // DAZZUI_SMOKE_THEMES narrows the run to a few themes, by name.
            var only = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_THEMES")?.Split(',', StringSplitOptions.RemoveEmptyEntries);
            ThemeChoice[] Halves(IEnumerable<ThemeFamily> families) => families
                .SelectMany(family => new[] { new ThemeChoice(family.Value), new ThemeChoice(family.Value, true) })
                .Where(theme => only is null || only.Contains(theme.Id)).ToArray();
            // Every page in the twelve themes DazzUI draws; the overview, which
            // holds every component, in each theme imported from elsewhere.
            // DAZZUI_SMOKE_EVERY_PAGE=1 renders every page in every theme it runs.
            var everyPage = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_EVERY_PAGE") == "1";
            var drawn = Halves(everyPage ? Themes.Groups.SelectMany(group => group.Families) : Themes.Groups[0].Families);
            var imported = everyPage ? [] : Halves(Themes.Groups.Skip(1).SelectMany(group => group.Families));
            var themes = drawn.Concat(imported).ToArray();
            var total = drawn.Length * pages.Length + imported.Length;
            // DAZZUI_SMOKE_SHOTS=all keeps a picture of every page in the first theme.
            var shots = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SHOTS") == "all";
            var examples = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_EXAMPLES") == "1";
            var renders = 0;
            foreach (var choice in themes)
            {
                var theme = choice.Theme;
                // Every state, variant and tint must be backed by a recipe.
                foreach (var tint in Enum.GetValues<WidgetTint>())
                    foreach (var variant in Enum.GetValues<ControlVariant>())
                        foreach (var state in new[] { "normal", "hovered", "pressed", "disabled" })
                            foreach (var part in new[] { "surface", "content", "border" })
                                _ = theme.Recipe(variant, tint, part, state);
                shell.Choose(choice);
                foreach (var page in drawn.Contains(choice) ? pages : [null])
                {
                    File.WriteAllText(Path.Combine(output, "progress.txt"), $"{choice.Id} · {page ?? "overview"} ({renders + 1}/{total})");
                    var clock = System.Diagnostics.Stopwatch.StartNew();
                    // Consecutive imported themes exercise the same overview.
                    // Switch its live theme instead of allocating a fresh tree
                    // of every component before each full-window capture.
                    if (page is not null || shell.CurrentPage is not Overview) shell.Open(page);
                    var opened = clock.ElapsedMilliseconds;
                    await Settle(shell);
                    if (page is null && (shell.CurrentPage is not Overview overview || Appearance.GetTheme(overview).Name != choice.Id))
                        throw new InvalidOperationException($"Overview did not inherit {choice.Id}.");
                    var settled = clock.ElapsedMilliseconds;
                    var bitmap = await CaptureAsync(shell);
                    File.AppendAllText(Path.Combine(output, "timings.txt"), $"{choice.Id} {page ?? "overview"} open={opened} settle={settled - opened} render={clock.ElapsedMilliseconds - settled} gc={GC.CollectionCount(2)}\n");
                    if (bitmap.PixelWidth == 0 || bitmap.PixelHeight == 0)
                        throw new InvalidOperationException($"Empty render: {choice.Id}, {page}");
                    CheckButtons(shell, choice.Id, page);
                    if (shots && choice == themes[0] || page is null or "button" && choice.Family == "bright")
                        await SaveAsync(shell, output, $"{choice.Id}-{page ?? "overview"}.png");
                    // DAZZUI_SMOKE_EXAMPLES=1 keeps each example's stage on its own, as React's are captured.
                    if (examples && choice == themes[0] && shell.CurrentPage is Document document)
                        for (var i = 0; i < document.Stages.Count; i++)
                            await SaveAsync(document.Stages[i], output, $"{page}-{i}.png");
                    renders++;
                }
            }

            await LiveState(shell);
            await BehaviorTests.RunAsync(shell, output);
            await CornerTests.RunAsync(shell, output);
            await File.WriteAllTextAsync(Path.Combine(output, "result.txt"),
                $"PASS: {Stories.All.Count} stories; every page in {drawn.Length} drawn themes and the overview in {imported.Length} imported ones, {renders} renders; button heights; live scene state; component and popup interactions (behavior.txt).\n");
            finishing = true;
            window.Close();
            Environment.Exit(0);
        }
        catch (Exception error)
        {
            await File.WriteAllTextAsync(Path.Combine(output, "result.txt"), error.ToString());
            finishing = true;
            window.Close();
            Environment.Exit(1);
        }
    }

    /// <summary>React's component details exercised through native controls.</summary>
    private static async Task ParityAsync(Shell shell, string output)
    {
        var selection = Environment.GetEnvironmentVariable("DAZZUI_SMOKE_SUITES");
        var only = selection?.StartsWith("parity-", StringComparison.Ordinal) == true ? selection[7..] : null;
        (string Name, Func<Task> Run)[] suites =
        [
            ("search", () => SearchFieldTests.RunAsync(shell)),
            ("select", () => SelectPopupTests.RunAsync(shell, output)),
            ("query", () => QueryFieldTests.RunAsync(shell, output)),
            ("presentation", () => PresentationParityTests.RunAsync(shell)),
            ("selection", () => SelectionParityTests.RunAsync(shell, output)),
            ("buttons", () => ButtonParityTests.RunAsync(shell, output)),
            ("overlays", () => OverlayParityTests.RunAsync(shell, output)),
            ("placement", () => OverlayPlacementTests.RunAsync(shell, output)),
            ("menus", () => PopupParityTests.RunAsync(shell, output)),
            ("open-scenes", () => OpenSceneTests.RunAsync(shell, output)),
            ("feedback", () => FeedbackParityTests.RunAsync(shell)),
        ];
        if (only is not null && !suites.Any(suite => suite.Name == only)) throw new ArgumentException($"Unknown parity suite: {only}");
        foreach (var suite in suites.Where(suite => only is null || suite.Name == only))
        {
            await File.WriteAllTextAsync(Path.Combine(output, "progress.txt"), $"React detail parity: {suite.Name}");
            await suite.Run();
        }
    }

    private static void CheckButtons(Shell shell, string theme, string? page)
    {
        if (shell.CurrentPage is not DependencyObject root) return;
        foreach (var button in Descendants(root).OfType<Button>().Where(button => button.GetType() == typeof(Button) && button.ActualHeight > 0))
        {
            var expected = button.Theme.Number($"control.{button.Size.ToString().ToLowerInvariant()}.size");
            // Layout rounds to whole device pixels: a 19px button at 150% is 28.5 of them.
            var pixel = 1 / (button.XamlRoot?.RasterizationScale ?? 1);
            if (Math.Abs(button.ActualHeight - expected) > pixel + 0.01)
                throw new InvalidOperationException($"{theme}, {page}: a {button.Size} button is {button.ActualHeight} tall, expected {expected}.");
        }
    }

    /// <summary>A scene keeps its slots live: choosing a sidebar row renames the page it heads.</summary>
    private static async Task LiveState(Shell shell)
    {
        shell.Choose(ThemeChoice.Default);
        shell.Open("sidebar");
        await Settle(shell);
        var rows = Descendants(shell.CurrentPage!).OfType<NavItem>().ToArray();
        static string? Label(NavItem row) => row.Content is TextBlock text ? text.Text : row.Content as string;
        var glossaries = rows.FirstOrDefault(row => Label(row) == "Glossaries")
            ?? throw new InvalidOperationException("The sidebar story drew no Glossaries row.");
        ((IToggleProvider)new ToggleButtonAutomationPeer(glossaries).GetPattern(PatternInterface.Toggle)).Toggle();
        await Settle(shell);
        var heading = Descendants(shell.CurrentPage!).OfType<StageText>().Any(text => text.Children.FirstOrDefault() is TextBlock { Text: "Glossaries" });
        var documents = rows.First(row => Label(row) == "Documents");
        if (!heading || glossaries.IsChecked != true || documents.IsChecked != false)
            throw new InvalidOperationException("Choosing a sidebar row did not update the scene's slot.");
    }

    internal static async Task Settle(Shell shell)
    {
        // Let the new page's Loaded handlers run before layout.
        await Task.Delay(10);
        shell.UpdateLayout();
    }

    private static IEnumerable<DependencyObject> Descendants(DependencyObject root)
    {
        for (var i = 0; i < VisualTreeHelper.GetChildrenCount(root); i++)
        {
            var child = VisualTreeHelper.GetChild(root, i);
            yield return child;
            foreach (var descendant in Descendants(child)) yield return descendant;
        }
    }

    private static int captures;
    internal static async Task<RenderTargetBitmap> CaptureAsync(UIElement element)
    {
        // The wrappers are tiny, but every readback owns a full-window GPU
        // surface. Release earlier batches before native surface memory fills
        // up; the managed allocation alone does not trigger collection.
        if (++captures % 8 == 0)
        {
            GC.Collect();
            await Task.Delay(20);
        }
        var bitmap = new RenderTargetBitmap();
        await bitmap.RenderAsync(element).AsTask().WaitAsync(TimeSpan.FromSeconds(30));
        return bitmap;
    }

    internal static async Task SaveAsync(UIElement element, string directory, string name)
    {
        var bitmap = await CaptureAsync(element);
        var pixels = (await bitmap.GetPixelsAsync()).ToArray();
        var folder = await StorageFolder.GetFolderFromPathAsync(Path.GetFullPath(directory));
        var file = await folder.CreateFileAsync(name, CreationCollisionOption.ReplaceExisting);
        using var stream = await file.OpenAsync(FileAccessMode.ReadWrite);
        var encoder = await BitmapEncoder.CreateAsync(BitmapEncoder.PngEncoderId, stream);
        encoder.SetPixelData(BitmapPixelFormat.Bgra8, BitmapAlphaMode.Premultiplied,
            (uint)bitmap.PixelWidth, (uint)bitmap.PixelHeight, 96, 96, pixels);
        await encoder.FlushAsync();
    }
}
