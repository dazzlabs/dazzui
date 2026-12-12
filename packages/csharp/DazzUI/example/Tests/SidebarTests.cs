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
    }
}
