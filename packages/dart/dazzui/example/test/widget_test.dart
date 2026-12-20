import 'package:dazzui/dazzui.dart';
import 'package:dazzui_example/app.dart';
import 'package:dazzui_example/lib/themes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the playground opens its component overview', (tester) async {
    tester.view.physicalSize = const Size(1360, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Button'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final width in [800.0, 1360.0]) {
    testWidgets('scaling stays accessible at $width and resets exactly', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const App());
      await tester.pump(const Duration(seconds: 1));
      final control = find.byType(SegmentedControl<double>);
      final base = tester.element(control).vars;
      final height = tester.getSize(control).height;
      for (final percent in [110, 115, 85, 100]) {
        final factor = percent / 100;
        await tester.tap(
          find.descendant(of: control, matching: find.text('$percent%')),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final vars = tester.element(control).vars;
        expect(tester.widget<SegmentedControl<double>>(control).value, factor);
        expect(tester.getSize(control).height, closeTo(height * factor, 0.01));
        expect(vars.bodyMedium.fontSize, base.bodyMedium.fontSize! * factor);
        expect(
          vars.headlineSmall.fontSize,
          base.headlineSmall.fontSize! * factor,
        );
        expect(vars.controlMediumIconSize, base.controlMediumIconSize * factor);
        expect(vars.controlMediumGap, base.controlMediumGap * factor);
        expect(vars.strokeHairline, base.strokeHairline);
        expect(vars.radiusFull, base.radiusFull);
        expect(tester.takeException(), isNull);
      }
    });
  }

  for (final width in [800.0, 1280.0, 1360.0]) {
    for (final dark in [false, true]) {
      testWidgets('Graphite overview fits at $width, dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 860);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          App(theme: ThemeChoice('graphite', dark: dark)),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Overview'), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
