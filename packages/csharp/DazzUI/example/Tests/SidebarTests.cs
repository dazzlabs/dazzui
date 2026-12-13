using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using UI = DazzUI;

namespace DazzUI.Example;

/// <summary>A non-collapsible sidebar and a group must measure complete before they are attached, and on every row change.</summary>
internal static class SidebarTests
{
    private static void Check(bool condition, string message)
    {
        if (!condition) throw new InvalidOperationException(message);
    }

    public static async Task RunAsync(Shell shell)
    {
        var group = new UI.SidebarGroup { Label = "Workspace" };
        group.Items.Add(new UI.NavItem { Content = "Translate" });
        group.Items.Add(new UI.NavItem { Content = "History" });
        group.Prepare();
        shell.ShowFixture(group);
        await Task.Delay(80);
        shell.UpdateLayout();
        Check(group.Content is StackPanel panel && panel.Children.OfType<UI.SectionLabel>().Any(),
            "A sidebar group did not build its section heading for its first measure.");
        var first = group.ActualHeight;
        Check(first > 2 * 28, $"A sidebar group measured {first}px; its heading and gaps were missing.");
        DazzUI.Appearance.Refresh(group);
        shell.UpdateLayout();
        Check(Math.Abs(group.ActualHeight - first) < 1,
            $"A sidebar group changed height from {first}px to {group.ActualHeight}px after a theme refresh.");

        group.Items.Clear();
        group.Items.Add(new UI.NavItem { Content = "Glossaries" });
        shell.UpdateLayout();
        Check(group.ActualHeight > 0, "Clearing and refilling a sidebar group left it with no height.");

        var secondary = new UI.Sidebar { Collapsible = UI.SidebarCollapsible.None };
        secondary.Items.Add(new UI.NavItem { Content = "One" });
        secondary.Prepare();
        shell.ShowFixture(secondary);
        await Task.Delay(80);
        shell.UpdateLayout();
        var before = secondary.ActualHeight;
        Check(before > 0, "A non-collapsible sidebar measured no height before its first theme pass.");

        secondary.Items.Clear();
        secondary.Items.Add(new UI.NavItem { Content = "Two" });
        shell.UpdateLayout();
        Check(secondary.ActualHeight > 0 && Math.Abs(secondary.ActualHeight - before) < 1,
            $"Replacing a sidebar's rows changed its height from {before}px to {secondary.ActualHeight}px.");

        foreach (var side in new[] { UI.SidebarSide.Left, UI.SidebarSide.Right })
        {
            var marker = new Border { Width = 16, Height = 16 };
            var section = new UI.SidebarGroup { Label = "Library" };
            section.Items.Add(new UI.SidebarMenuButton { Content = "Documents", Leading = marker });
            var rail = new UI.Sidebar
            {
                Side = side, Collapsible = UI.SidebarCollapsible.Icon,
                HorizontalAlignment = side == UI.SidebarSide.Left ? HorizontalAlignment.Left : HorizontalAlignment.Right,
                Header = new TextBlock { Text = "Workspace" },
            };
            rail.Items.Add(section);
            var host = new Grid { Width = 400, Height = 280, Children = { rail } };
            shell.ShowFixture(host);
            await Task.Delay(100);
            shell.UpdateLayout();
            Check(marker.IsLoaded, "The sidebar row template did not attach its leading icon.");
            Windows.Foundation.Point Center() => marker.TransformToVisual(host).TransformPoint(new Windows.Foundation.Point(8, 8));
            var start = Center();
            Check(Math.Abs(start.X - (side == UI.SidebarSide.Left ? 24 : 376)) < 0.5, $"Unexpected {side} inset: {start.X}");
            foreach (var closed in new[] { true, false })
            {
                rail.IsCollapsed = closed;
                for (var frame = 0; frame < 12; frame++)
                {
                    await Task.Delay(18);
                    shell.UpdateLayout();
                    var current = Center();
                    Check(Math.Abs(current.X - start.X) < 0.5 && Math.Abs(current.Y - start.Y) < 0.5,
                        $"{side} icon moved from {start} to {current} at frame {frame}");
                }
                Check(closed ? Math.Abs(rail.ActualWidth - 48) < 0.5 : rail.ActualWidth > 48, $"Unexpected rail width {rail.ActualWidth}");
            }
        }
    }
}
