import 'dart:math' as math;

import 'package:dazzui/dazzui.dart';
import 'package:dazzui/src/painting/varianted_widget_state_color.dart';
import 'package:dazzui/src/painting/widget_property.dart';
import 'package:flutter_test/flutter_test.dart';

import '../host.dart';

void main() {
  group('BP6 state-machine property tests', () {
    testWidgets('PillTabs handles 0..N random item/selection/disabled ops', (
      tester,
    ) async {
      final rng = math.Random(20260401);
      var count = 0;
      String? selected;
      var enabledMask = <bool>[];
      final events = <String>[];

      Widget build() {
        final items = [
          for (var i = 0; i < count; i++)
            PillTabItem<String>(
              value: 'tab-$i',
              label: 'T$i',
              count: i.isEven ? i * 3 : null,
              enabled: enabledMask[i],
            ),
        ];
        return host(
          Center(
            child: PillTabs<String>(
              items: items,
              value: selected,
              onChanged: (v) {
                events.add(v);
                selected = v;
              },
            ),
          ),
        );
      }

      for (var step = 0; step < 30; step++) {
        count = step == 0 ? 0 : rng.nextInt(6);
        enabledMask = [for (var i = 0; i < count; i++) rng.nextBool()];
        selected = count == 0 || rng.nextInt(4) == 0
            ? (rng.nextBool() ? null : 'missing')
            : 'tab-${rng.nextInt(count)}';

        await tester.pumpWidget(build());
        expect(find.byType(Opacity), findsNothing);
        expect(tester.takeException(), isNull);

        if (count > 0) {
          final target = rng.nextInt(count);
          final before = events.length;
          await tester.tap(find.text('T$target'));
          await tester.pump();
          if (enabledMask[target]) {
            expect(events.length, before + 1);
            expect(events.last, 'tab-$target');
          } else {
            expect(events.length, before);
          }
        }
      }
    });

    testWidgets(
      'SegmentedControl handles 0..N random ops and disables cleanly',
      (tester) async {
        final rng = math.Random(20260402);
        for (var step = 0; step < 20; step++) {
          final count = step == 0 ? 0 : rng.nextInt(5);
          final enabled = [for (var i = 0; i < count; i++) rng.nextBool()];
          String? value = count == 0 ? null : 's-${rng.nextInt(count)}';
          final fired = <String>[];

          await tester.pumpWidget(
            host(
              Center(
                child: SegmentedControl<String>(
                  activeStyle: step.isEven
                      ? SegmentedActiveStyle.raised
                      : SegmentedActiveStyle.filled,
                  value: value,
                  onChanged: (v) => fired.add(v),
                  items: [
                    for (var i = 0; i < count; i++)
                      SegmentedItem<String>(
                        value: 's-$i',
                        label: 'S$i',
                        enabled: enabled[i],
                      ),
                  ],
                ),
              ),
            ),
          );
          expect(find.byType(Opacity), findsNothing);
          expect(tester.takeException(), isNull);

          if (count > 0) {
            final idx = rng.nextInt(count);
            await tester.tap(find.text('S$idx'));
            await tester.pump();
            if (enabled[idx]) {
              expect(fired, ['s-$idx']);
            } else {
              expect(fired, isEmpty);
            }
          }
        }
      },
    );

    testWidgets(
      'Splitter preserves min/max bounds and sum=100 across random drags',
      (tester) async {
        final rng = math.Random(20260403);
        const mins = [15.0, 20.0, 15.0];
        const maxs = [60.0, 65.0, 60.0];
        var lastSizes = <double>[30, 40, 30];

        await tester.pumpWidget(
          host(
            Center(
              child: SizedBox(
                width: 600,
                height: 300,
                child: Splitter(
                  onSizesChanged: (sizes) => lastSizes = sizes,
                  panels: const [
                    SplitterPanel(
                      key: ValueKey('p0'),
                      defaultSize: 30,
                      minSize: 15,
                      maxSize: 60,
                      child: SizedBox.expand(),
                    ),
                    SplitterPanel(
                      key: ValueKey('p1'),
                      defaultSize: 40,
                      minSize: 20,
                      maxSize: 65,
                      child: SizedBox.expand(),
                    ),
                    SplitterPanel(
                      key: ValueKey('p2'),
                      defaultSize: 30,
                      minSize: 15,
                      maxSize: 60,
                      child: SizedBox.expand(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final seams = find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.slider == true,
        );
        expect(seams, findsNWidgets(2));

        for (var i = 0; i < 16; i++) {
          final seamIndex = rng.nextInt(2);
          final delta = (rng.nextDouble() * 500) - 250;
          final drag = await tester.startGesture(
            tester.getCenter(seams.at(seamIndex)),
          );
          await drag.moveBy(Offset(delta >= 0 ? 30 : -30, 0));
          await drag.moveBy(Offset(delta, 0));
          await tester.pump();
          await drag.up();
          await tester.pump();

          final sum = lastSizes.fold<double>(0, (a, b) => a + b);
          expect(sum, closeTo(100.0, 1e-4));
          for (var p = 0; p < 3; p++) {
            expect(lastSizes[p], greaterThanOrEqualTo(mins[p] - 1e-4));
            expect(lastSizes[p], lessThanOrEqualTo(maxs[p] + 1e-4));
            expect(find.byKey(ValueKey('p$p')), findsOneWidget);
          }
        }
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'disabled controls flatten to the groove with zero Opacity saveLayers',
      (tester) async {
        for (final theme in [ThemeData.limeLight(), ThemeData.nocturneDark()]) {
          final vars = theme.vars;
          await tester.pumpWidget(
            host(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Button(
                    variant: ButtonVariant.filled,
                    shortcut: Text('⌘S'),
                    onPressed: null,
                    child: Text('Save'),
                  ),
                  const Checkbox(
                    value: true,
                    onChanged: null,
                    label: Text('Check'),
                  ),
                  const Radio<int>(
                    value: 1,
                    groupValue: 1,
                    onChanged: null,
                    label: Text('Opt'),
                  ),
                  const PillTabs<String>(
                    items: [
                      PillTabItem(value: 'a', label: 'A', enabled: false),
                    ],
                    value: 'a',
                    onChanged: null,
                  ),
                  const SegmentedControl<String>(
                    items: [
                      SegmentedItem(value: 'a', label: 'A', enabled: false),
                    ],
                    value: 'a',
                    onChanged: null,
                  ),
                  const ShortcutRecorder(
                    value: '⌘K',
                    enabled: false,
                    onChanged: null,
                  ),
                  const Step(
                    status: StepStatus.idle,
                    label: 'Queued',
                    meta: '0s',
                  ),
                  const Switch(value: true, onChanged: null),
                  Tag(
                    label: const Text('Filter'),
                    selected: true,
                    enabled: false,
                    onSelectedChanged: (_) {},
                    onRemove: () {},
                  ),
                  const MenuRow(
                    item: MenuItem(
                      label: 'Item',
                      checked: false,
                      enabled: false,
                    ),
                  ),
                ],
              ),
              theme: theme,
            ),
          );

          expect(find.byType(Opacity), findsNothing);

          // Disabled Checkbox flattens to surface-sunken with no border.
          final checkboxBox =
              tester
                      .widget<AnimatedContainer>(
                        find.descendant(
                          of: find.byType(Checkbox),
                          matching: find.byType(AnimatedContainer),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          expect(checkboxBox.color, vars.colorSurfaceSunken);
          expect(checkboxBox.border, isNull);

          // Disabled Radio flattens to surface-sunken with no border.
          final radioBox =
              tester
                      .widget<AnimatedContainer>(
                        find.descendant(
                          of: find.byType(Radio<int>),
                          matching: find.byType(AnimatedContainer),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          expect(radioBox.color, vars.colorSurfaceSunken);
          expect(radioBox.border, isNull);

          // Disabled PillTab flattens to surface-sunken.
          final pillBox =
              tester
                      .widget<AnimatedContainer>(
                        find.descendant(
                          of: find.byType(PillTabs<String>),
                          matching: find.byType(AnimatedContainer),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          expect(pillBox.color, vars.colorSurfaceSunken);

          // Disabled ShortcutRecorder flattens to surface-sunken.
          final recorderBox =
              tester
                      .widget<AnimatedContainer>(
                        find.descendant(
                          of: find.byType(ShortcutRecorder),
                          matching: find.byType(AnimatedContainer),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          expect(recorderBox.color, vars.colorSurfaceSunken);
        }
      },
    );

    test(
      'VariantedWidgetStateColor zero-alloc resolveColor matches resolveWith across all 60 themes',
      () {
        const stateCombos = <Set<WidgetState>>[
          <WidgetState>{},
          <WidgetState>{WidgetState.hovered},
          <WidgetState>{WidgetState.pressed},
          <WidgetState>{WidgetState.disabled},
          <WidgetState>{WidgetState.hovered, WidgetState.disabled},
          <WidgetState>{WidgetState.pressed, WidgetState.hovered},
        ];

        for (final entry in themeVariablesByName.entries) {
          final vars = entry.value;
          for (final tint in ButtonTint.values) {
            final seed = vars.controlColor.tinted<ColorSwatch<int>>(tint);
            for (final variant in ButtonVariant.values) {
              for (final states in stateCombos) {
                for (final prop in [
                  vars.controlColorSurface,
                  vars.controlColorContent,
                  vars.controlColorBorder,
                ]) {
                  final varianted = prop as VariantedWidgetStateColor;
                  final direct = varianted.resolveColor(
                    states,
                    tint: tint,
                    variant: variant,
                    seedColor: seed,
                  );
                  final viaMap = varianted.resolveWith(
                    states,
                    tint: tint,
                    variant: variant,
                    extra: <String, dynamic>{'seedColor': seed},
                  );
                  expect(
                    direct,
                    viaMap,
                    reason: '${entry.key} $variant $tint $states',
                  );
                }
              }
            }
          }
        }
      },
    );

    test('StatedWidgetProperty enforces state precedence without maps', () {
      const prop = StatedWidgetProperty<String>(
        normal: 'normal',
        hovered: 'hovered',
        focused: 'focused',
        pressed: 'pressed',
        selected: 'selected',
        disabled: 'disabled',
      );
      expect(prop.resolve(const {}), 'normal');
      expect(prop.resolve(const {WidgetState.hovered}), 'hovered');
      expect(
        prop.resolve(const {WidgetState.hovered, WidgetState.focused}),
        'focused',
      );
      expect(
        prop.resolve(const {WidgetState.focused, WidgetState.pressed}),
        'pressed',
      );
      expect(
        prop.resolve(const {WidgetState.pressed, WidgetState.selected}),
        'selected',
      );
      expect(
        prop.resolve(const {WidgetState.selected, WidgetState.disabled}),
        'disabled',
      );
    });
  });
}
