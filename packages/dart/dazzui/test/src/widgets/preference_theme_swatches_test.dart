import 'dart:ui' as ui;

import 'package:dazzui/dazzui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../host.dart';

const options = [
  PreferenceThemeOption(value: 'paper', label: 'Cobalt', theme: ''),
  PreferenceThemeOption(
    value: 'night',
    label: 'Nocturne',
    theme: 'nocturne-dark',
  ),
];

void main() {
  testWidgets('independent palettes survive page changes and selection', (
    tester,
  ) async {
    final boundaryKey = GlobalKey();
    String? changed;
    Widget control(ThemeData theme) => host(
      Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: PreferenceThemeSwatches(
            options: options,
            defaultValue: 'paper',
            onValueChange: (value) => changed = value,
          ),
        ),
      ),
      theme: theme,
    );
    Future<List<int>> pixel(int x, int y) async =>
        (await tester.runAsync(() async {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final offset = (y * image.width + x) * 4;
          final result = bytes.buffer.asUint8List().sublist(offset, offset + 3);
          image.dispose();
          return result;
        }))!;

    List<int> rgb(Color color) => [
      (color.r * 255).round(),
      (color.g * 255).round(),
      (color.b * 255).round(),
    ];
    await tester.pumpWidget(control(ThemeData.cobaltDark()));
    await tester.pump();
    // Inside each window's column, clear of the border and rounded corner.
    expect(await pixel(4, 12), rgb(themeVariables.colorSurfaceColumn));
    expect(
      await pixel(46, 12),
      rgb(themeVariablesNocturneDark.colorSurfaceColumn),
    );
    final before = tester.getSize(find.byType(PreferenceThemeSwatches<String>));
    await tester.tap(find.byKey(const ValueKey('night')));
    await tester.pump();
    expect(changed, 'night');
    expect(
      tester.getSize(find.byType(PreferenceThemeSwatches<String>)),
      before,
    );
    expect(
      tester
          .widget<Pressable>(
            find.descendant(
              of: find.byKey(const ValueKey('night')),
              matching: find.byType(Pressable),
            ),
          )
          .checked,
      isTrue,
    );
    await tester.pumpWidget(control(ThemeData.limeLight()));
    await tester.pump();
    expect(await pixel(4, 12), rgb(themeVariables.colorSurfaceColumn));
    expect(
      await pixel(46, 12),
      rgb(themeVariablesNocturneDark.colorSurfaceColumn),
    );
  });

  testWidgets('controlled refusal, external updates and keyboard activation', (
    tester,
  ) async {
    String? changed;
    Widget control(String value) => host(
      Center(
        child: PreferenceThemeSwatches(
          options: options,
          value: value,
          onValueChange: (next) => changed = next,
        ),
      ),
    );
    await tester.pumpWidget(control('paper'));
    await tester.tap(find.byKey(const ValueKey('night')));
    await tester.pump();
    expect(changed, 'night');
    Pressable swatch(String value) => tester.widget<Pressable>(
      find.descendant(
        of: find.byKey(ValueKey(value)),
        matching: find.byType(Pressable),
      ),
    );
    expect(swatch('paper').checked, isTrue);
    expect(swatch('night').checked, isFalse);
    await tester.pumpWidget(control('night'));
    expect(swatch('night').checked, isTrue);
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(Pressable).last),
      matchesSemantics(
        label: 'Nocturne',
        hasCheckedState: true,
        isChecked: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(changed, 'paper');
  });

  testWidgets('adjacent theme rows balance their lines and clear both rings', (
    tester,
  ) async {
    final vars = ThemeData.limeLight().vars;
    final gap = vars.preferencesThemeSwatchesGap;
    final stride = vars.controlSmallSize * 1.5 + gap;
    const titleWidth = 50.0;
    for (final capacity in [6, 5, 4, 3, 2, 1, 6]) {
      await tester.pumpWidget(
        host(
          Center(
            child: SizedBox(
              width: titleWidth + vars.spacing25 + stride * capacity - gap,
              child: PreferenceSection(
                children: [
                  for (int row = 0; row < 2; row++)
                    PreferenceRow(
                      title: const SizedBox(
                        width: titleWidth,
                        child: Text('A'),
                      ),
                      trailing: PreferenceThemeSwatches(
                        value: '$row-5',
                        options: [
                          for (int i = 0; i < 6; i++)
                            PreferenceThemeOption(
                              value: '$row-$i',
                              label: 'Theme $i',
                              theme: 'cobalt-light',
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      Rect box(int row, int index) =>
          tester.getRect(find.byKey(ValueKey('$row-$index')));
      final columns = (6 / (6 / capacity).ceil()).ceil();
      for (int i = 0; i < 6; i++) {
        expect(
          box(0, i).top - box(0, 0).top,
          (i ~/ columns) * (vars.controlSmallSize + gap),
        );
      }
      final separation = box(1, 0).top - box(0, 5).bottom;
      expect(
        separation,
        vars.preferencesRowGap +
            2 *
                (vars.preferencesRowControlPadding +
                    vars.preferencesThemeSwatchesPadding),
      );
      expect(
        separation - 2 * (vars.strokeHairline + vars.strokeControl),
        greaterThan(gap),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a narrow preference row wraps swatches and retains its label', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Center(
          child: SizedBox(
            width: 150,
            child: PreferenceRow(
              title: 'Theme',
              trailing: PreferenceThemeSwatches(
                options: [
                  for (int i = 0; i < 6; i++)
                    PreferenceThemeOption(
                      value: '$i',
                      label: 'Theme $i',
                      theme: 'cobalt-light',
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final swatches = find.byType(PreferenceThemeSwatches<String>);
    expect(
      tester.getSize(swatches).height,
      greaterThan(themeVariables.controlSmallSize),
    );
    expect(
      tester.getRect(find.text('Theme')).right,
      lessThan(tester.getRect(swatches).left),
    );
  });

  testWidgets('swatch corner radius follows the active theme', (tester) async {
    for (final (theme, expected) in [
      (ThemeData.limeLight(), 12.0),
      (ThemeData.cobaltLight(), 8.0),
      (ThemeData.graphiteLight(), 7.0),
      (
        ThemeData.limeLight().copyWith(
          vars: themeVariablesByName['omarchy-tokyo-night-light']!,
        ),
        0.0,
      ),
    ]) {
      await tester.pumpWidget(
        host(
          const Center(
            child: PreferenceThemeSwatches(
              options: options,
              value: 'paper',
            ),
          ),
          theme: theme,
        ),
      );
      for (final pressable in tester.widgetList<Pressable>(
        find.byType(Pressable),
      )) {
        expect(
          pressable.borderRadius,
          BorderRadius.circular(expected),
          reason: '${theme.vars.controlSmallRadius}',
        );
      }
    }
  });

  testWidgets('family options adapt to light and dark themes', (tester) async {
    const families = [
      PreferenceThemeOption(value: 'lime', label: 'Lime'),
      PreferenceThemeOption(value: 'cobalt', label: 'Cobalt'),
    ];
    final boundaryKey = GlobalKey();
    Future<List<int>> pixel(int x, int y) async =>
        (await tester.runAsync(() async {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final offset = (y * image.width + x) * 4;
          final result = bytes.buffer.asUint8List().sublist(offset, offset + 3);
          image.dispose();
          return result;
        }))!;
    List<int> rgb(Color color) => [
      (color.r * 255).round(),
      (color.g * 255).round(),
      (color.b * 255).round(),
    ];
    Widget buildFor(ThemeData theme) => host(
      Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: const PreferenceThemeSwatches(
            options: families,
            value: 'lime',
          ),
        ),
      ),
      theme: theme,
    );
    await tester.pumpWidget(buildFor(ThemeData.cobaltLight()));
    await tester.pump();
    expect(await pixel(4, 12), rgb(themeVariables.colorSurfaceColumn));
    expect(
      await pixel(46, 12),
      rgb(themeVariablesCobaltLight.colorSurfaceColumn),
    );
    await tester.pumpWidget(buildFor(ThemeData.cobaltDark()));
    await tester.pump();
    expect(await pixel(4, 12), rgb(themeVariablesLimeDark.colorSurfaceColumn));
    expect(
      await pixel(46, 12),
      rgb(themeVariablesCobaltDark.colorSurfaceColumn),
    );
  });
}
