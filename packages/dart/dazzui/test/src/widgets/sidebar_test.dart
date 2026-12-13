import 'package:dazzui/dazzui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../host.dart' as app;

/// `Sidebar` and `SidebarGroup` — the column's vertical rhythm, which React
/// draws with `.dz-sidebar__content` and `.dz-sidebar__group`.
void main() {
  testWidgets('groups stand a step apart; a label sits on its rows', (
    tester,
  ) async {
    const ThemeVariables vars = themeVariables;
    await tester.pumpWidget(
      app.host(
        Sidebar(
          children: [
            SidebarGroup(
              label: 'Mailboxes',
              children: [
                NavItem(label: 'Inbox', onPressed: () {}),
                NavItem(label: 'Sent', onPressed: () {}),
              ],
            ),
            SidebarGroup(
              label: 'Labels',
              children: [NavItem(label: 'Work', onPressed: () {})],
            ),
          ],
        ),
      ),
    );

    Rect rect(String text) => tester.getRect(
      find.ancestor(of: find.text(text), matching: find.byType(NavItem)),
    );
    Rect label(String text) => tester.getRect(find.text(text));

    // Between two groups: the first one's bottom padding and the second's
    // top padding, then the label's own — not the rows' 3px nav gap.
    final double between = label('Labels').top - rect('Sent').bottom;
    expect(between, greaterThanOrEqualTo(vars.spacing15 * 2 + vars.spacing1));

    // Rows in a group keep the nav gap.
    expect(rect('Sent').top - rect('Inbox').bottom, vars.frameNavGap);

    // A label sits closer to its own rows than to the group above it.
    final double toRows = rect('Inbox').top - label('Mailboxes').bottom;
    expect(toRows, lessThan(between));
  });

  testWidgets('a column put away sweeps shut behind its own clip', (
    tester,
  ) async {
    const ThemeVariables vars = themeVariables;
    final SemanticsHandle semantics = tester.ensureSemantics();

    // What an assistive technology reads, rather than what the widget tree
    // still holds: a dropped semantics node can be stale on its render object.
    String tree() => tester
        .binding
        .renderViews
        .first
        .owner!
        .semanticsOwner!
        .rootSemanticsNode!
        .toStringDeep();

    Widget window({required bool collapsed}) => app.host(
      Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sidebar(
            collapsed: collapsed,
            children: [
              SidebarGroup(
                label: 'Mailboxes',
                children: [NavItem(label: 'Inbox', onPressed: () {})],
              ),
            ],
          ),
          const Expanded(child: SizedBox()),
        ],
      ),
    );

    await tester.pumpWidget(window(collapsed: false));
    final double open = tester.getSize(find.byType(Sidebar)).width;
    expect(open, vars.frameSidebarWidth);
    // The row is laid out on the column's open content box.
    final double row = tester.getSize(find.byType(NavItem)).width;
    expect(tree(), contains('Inbox'));

    await tester.pumpWidget(window(collapsed: true));
    await tester.pump();
    await tester.pump(vars.motionDuration ~/ 2);

    // The column is part of the way shut, and the pane beside it grew with
    // the edge rather than jumping a column's width in a frame.
    final double halfway = tester.getSize(find.byType(Sidebar)).width;
    expect(halfway, greaterThan(0));
    expect(halfway, lessThan(open));
    // And it is cut by that edge rather than laying itself out again: a row
    // still measures what it did when the column was open.
    expect(tester.getSize(find.byType(NavItem)).width, row);

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Sidebar)).width, 0);
    // Shut, there is nothing there to read.
    expect(tree(), isNot(contains('Inbox')));

    // And opening it again brings the row back — the column was never
    // unmounted, so it is the same row rather than a rebuilt one.
    await tester.pumpWidget(window(collapsed: false));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Sidebar)).width, open);
    expect(tree(), contains('Inbox'));

    semantics.dispose();
  });

  testWidgets('the edge is the separator recipe, not solid ink', (
    tester,
  ) async {
    const ThemeVariables vars = themeVariables;
    await tester.pumpWidget(
      app.host(
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Sidebar(
              children: [
                SidebarGroup(
                  children: [NavItem(label: 'Inbox', onPressed: () {})],
                ),
              ],
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );

    final Container column = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(Sidebar),
            matching: find.byType(Container),
          )
          .first,
    );
    final BoxDecoration decoration = column.decoration! as BoxDecoration;
    final BorderDirectional border = decoration.border! as BorderDirectional;
    // The separator is ink at a few percent — a hairline that kept the colour
    // but dropped the alpha would be a black rule down the window.
    expect(border.end.color, vars.colorBorder);
    expect(border.end.color.a, lessThan(0.2));
    expect(border.end.width, greaterThan(0));
  });

  testWidgets('a width the host changes lands on the spot', (tester) async {
    Widget window({required double width, bool collapsed = false}) => app.host(
      Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sidebar(
            width: width,
            collapsed: collapsed,
            children: [
              SidebarGroup(
                children: [NavItem(label: 'Inbox', onPressed: () {})],
              ),
            ],
          ),
          const Expanded(child: SizedBox()),
        ],
      ),
    );

    await tester.pumpWidget(window(width: 240));
    expect(tester.getSize(find.byType(Sidebar)).width, 240);

    // A divider being dragged re-points the width; the column takes it in the
    // frame it arrives, or the handle would trail the pointer over the token.
    await tester.pumpWidget(window(width: 300));
    await tester.pump();
    expect(tester.getSize(find.byType(Sidebar)).width, 300);

    // The same width while the column is put away is still no column.
    await tester.pumpWidget(window(width: 300, collapsed: true));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Sidebar)).width, 0);
  });

  testWidgets(
    'SidebarProvider coordinates Sidebar, SidebarTrigger, and SidebarInset',
    (
      tester,
    ) async {
      const ThemeVariables vars = themeVariables;
      await tester.pumpWidget(
        app.host(
          SidebarProvider(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Sidebar(
                  collapsible: SidebarCollapsible.icon,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SidebarHeader(child: Text('Workspace')),
                      Expanded(
                        child: SidebarContent(
                          children: [
                            SidebarGroup(
                              children: [
                                const SidebarGroupLabel('Library'),
                                SidebarGroupContent(
                                  child: SidebarMenu(
                                    children: [
                                      SidebarMenuItem(
                                        sub: SidebarMenuSub(
                                          children: [
                                            SidebarMenuSubItem(
                                              child: SidebarMenuSubButton(
                                                label: const Text('Inbox'),
                                                onPressed: () {},
                                              ),
                                            ),
                                          ],
                                        ),
                                        child: SidebarMenuButton(
                                          active: true,
                                          tooltip: 'Documents',
                                          label: const Text('Documents'),
                                          badge: const SidebarMenuBadge(
                                            child: Text('3'),
                                          ),
                                          onPressed: () {},
                                        ),
                                      ),
                                      const SidebarMenuItem(
                                        child: SidebarMenuSkeleton(
                                          showIcon: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SidebarSeparator(),
                          ],
                        ),
                      ),
                      const SidebarFooter(child: Text('v1.0')),
                    ],
                  ),
                ),
                const Expanded(
                  child: SidebarInset(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: SidebarTrigger(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(Sidebar)).width,
        vars.frameSidebarWidth,
      );
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);

      await tester.tap(find.byType(SidebarTrigger));
      await tester.pump();
      await tester.pump(vars.motionDuration + const Duration(milliseconds: 50));

      expect(
        tester.getSize(find.byType(Sidebar)).width,
        vars.frameSidebarIconWidth,
      );
      expect(find.text('Library').hitTestable(), findsNothing);
      expect(find.text('Inbox').hitTestable(), findsNothing);
    },
  );

  testWidgets('icons stay anchored throughout both directions of the sweep', (
    tester,
  ) async {
    const vars = themeVariables;
    for (final side in SidebarSide.values) {
      for (final density in SidebarDensity.values) {
        Widget window(bool closed) {
          final rail = Sidebar(
            side: side,
            density: density,
            collapsible: SidebarCollapsible.icon,
            collapsed: closed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SidebarHeader(child: Text('Workspace')),
                Expanded(
                  child: SidebarContent(
                    children: [
                      SidebarGroup(
                        label: 'A long group heading to wrap',
                        children: [
                          NavItem(
                            label: 'Legacy',
                            icon: const IconData(0x41),
                            onPressed: () {},
                          ),
                          const SidebarMenuSkeleton(showIcon: true),
                          for (final size in SidebarMenuButtonSize.values)
                            SidebarMenuItem(
                              sub: size == SidebarMenuButtonSize.small
                                  ? SidebarMenuSub(
                                      children: [
                                        SidebarMenuSubButton(
                                          label: const Text('Nested'),
                                          onPressed: () {},
                                        ),
                                      ],
                                    )
                                  : null,
                              child: SidebarMenuButton(
                                size: size,
                                icon: SizedBox.square(
                                  key: ValueKey(size),
                                  dimension: vars.iconMedium,
                                ),
                                label: const Text('Inbox'),
                                badge: const SidebarMenuBadge(child: Text('3')),
                                onPressed: () {},
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
          return app.host(
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (side == SidebarSide.right) const Spacer(),
                rail,
                if (side == SidebarSide.left) const Spacer(),
              ],
            ),
          );
        }

        List<Offset> centers() => [
          tester.getCenter(find.byIcon(const IconData(0x41))),
          tester.getCenter(find.byType(Skeleton).first),
          for (final size in SidebarMenuButtonSize.values)
            tester.getCenter(find.byKey(ValueKey(size))),
        ];
        // The skeleton keeps animating after the width settles.
        await tester.pumpWidget(window(false));
        await tester.pump(vars.motionDuration);
        final expected = centers();
        final rect = tester.getRect(find.byType(Sidebar));
        for (final center in expected) {
          expect(
            side == SidebarSide.left
                ? center.dx - rect.left
                : rect.right - center.dx,
            24,
          );
        }
        for (final closed in [true, false]) {
          await tester.pumpWidget(window(closed));
          for (var frame = 0; frame <= 6; frame++) {
            await tester.pump(vars.motionDuration ~/ 6);
            expect(
              centers(),
              expected,
              reason: '$side $density closed=$closed frame=$frame',
            );
          }
          await tester.pump(vars.motionDuration);
          expect(centers(), expected);
        }
      }
    }
  });

  testWidgets('non-collapsible left sidebar uses secondary width and surface', (
    tester,
  ) async {
    const ThemeVariables vars = themeVariables;
    await tester.pumpWidget(
      app.host(
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Sidebar(
              collapsible: SidebarCollapsible.none,
              child: SidebarContent(
                children: [
                  SidebarGroup(
                    children: [
                      SidebarMenu(
                        children: [
                          SidebarMenuItem(
                            child: SidebarMenuButton(
                              size: SidebarMenuButtonSize.small,
                              label: const Text('General'),
                              onPressed: () {},
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );

    expect(tester.getSize(find.byType(Sidebar)).width, vars.frameRailWidth);
  });
}
