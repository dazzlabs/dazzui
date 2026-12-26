import 'package:dazzui/dazzui.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, kIsWeb;
import 'package:flutter_test/flutter_test.dart';

import '../../host.dart';

void main() {
  const mono = FontFace(family: 'HostMono', fallback: ['BackupMono']);
  const features = [FontFeature.tabularFigures(), FontFeature.disable('kern')];

  test('macOS uses the full theme code stack only on digit runs', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final style = themeVariables.labelMedium;
    const text = '周五 Oct 16 · 11:07 → 20:00';
    final span = style.tabularSpan(text, mono);
    expect(span.toPlainText(), text);
    expect(span.style, style);
    final runs = span.children!.cast<TextSpan>();
    final digits = runs.where((run) => run.style != null);
    expect(digits.map((run) => run.text), ['16', '11', '07', '20', '00']);
    for (final run in digits) {
      expect(
        run.style,
        (kIsWeb ? style : style.inFace(mono)).copyWith(fontFeatures: features),
      );
    }
    expect(style.fontFeatures, isNull);
    expect(
      style.copyWith(fontFamily: 'SF Pro Text').tabularDigits(mono).fontFamily,
      kIsWeb ? 'SF Pro Text' : mono.family,
    );
  });

  test('an explicit UI face keeps its unrelated OpenType features', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    const style = TextStyle(
      fontFamily: 'Arial',
      fontFeatures: [
        FontFeature.slashedZero(),
        FontFeature.proportionalFigures(),
        FontFeature.enable('kern'),
        FontFeature.disable('tnum'),
      ],
    );
    final digits = style.tabularDigits(mono);
    expect(digits.fontFamily, 'Arial');
    expect(digits.fontFeatures, const [FontFeature.slashedZero(), ...features]);
    expect(digits.tabularDigits(mono), digits);
  });

  test('other desktop platforms keep the resolved UI stack', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in [TargetPlatform.linux, TargetPlatform.windows]) {
      debugDefaultTargetPlatformOverride = platform;
      final style = themeVariables.bodyMedium;
      expect(style.tabularDigits(mono), style.copyWith(fontFeatures: features));
    }
  });

  testWidgets('calendar years and days use tabular digits', (tester) async {
    final day = DateTime(2026, 10, 16);
    await tester.pumpWidget(
      host(
        Center(
          child: Calendar(initialValue: day, today: day),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('16')).style!.fontFeatures, features);
    final title =
        tester.widget<Text>(find.text('October 2026')).textSpan! as TextSpan;
    expect((title.children!.first as TextSpan).style, isNull);
    expect(title.children!.last.style!.fontFeatures, features);
  });

  testWidgets('only the count uses tabular digits in both pill states', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PillTabs<int>(
          items: const [
            PillTabItem(value: 1, label: 'Inbox', count: 11),
            PillTabItem(value: 2, label: 'Sent', count: 77),
          ],
          value: 1,
          onChanged: (_) {},
        ),
      ),
    );
    for (final count in ['11', '77']) {
      expect(
        tester.widget<Text>(find.text(count)).style!.fontFeatures,
        features,
      );
    }
    expect(tester.widget<Text>(find.text('Inbox')).style!.fontFeatures, isNull);
  });

  testWidgets('picker applies tabular figures to off-step time values', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.topCenter,
          child: DateRangePicker(
            initialValue: DateRangeValue(
              start: DateTime(2026, 10, 16, 11, 7),
              end: DateTime(2026, 10, 16, 20),
            ),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(DateRangePicker));
    await tester.pumpAndSettle();
    // Select also lays out an invisible copy to size the field.
    final clocks = tester.widgetList<Text>(find.text('11:07'));
    expect(clocks, hasLength(2));
    for (final value in clocks) {
      final clock = value.textSpan! as TextSpan;
      expect(clock.children!.first.style!.fontFeatures, features);
      expect(clock.children!.last.style!.fontFeatures, features);
    }
    expect(find.textContaining('11:07 → 20:00'), findsWidgets);
  });
}
