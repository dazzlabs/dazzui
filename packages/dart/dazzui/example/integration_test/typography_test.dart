// Run on a desktop embedder. The widget-test binding substitutes synthetic fonts.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dazzui/dazzui.dart';
import 'package:dazzui_example/host.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const encoded = String.fromEnvironment('TYPOGRAPHY_SUITE');
  testWidgets('desktop text uses the host font collection', (tester) async {
    final spec =
        jsonDecode(utf8.decode(base64Decode(encoded))) as Map<String, dynamic>;
    final rows = (spec['rows'] as List).cast<Map<String, dynamic>>();
    final vars = ThemeData.cobaltLight().vars;
    final token = vars.bodyMedium;
    final key = GlobalKey();
    final readings = <String, dynamic>{};
    final labels = <Widget>[];
    // The engine does not expose a glyph-to-family map. Compare the actual
    // raster with an explicit face and a different-face negative control.
    Future<List<int>> glyphs(String sample, String? family) async {
      final painter = TextPainter(
        text: TextSpan(
          text: sample,
          style: token.copyWith(
            fontFamily: family,
            color: const Color(0xff000000),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(2);
      painter.paint(canvas, const Offset(2, 2));
      painter.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(220, 52);
      final bytes = await image.toByteData();
      image.dispose();
      picture.dispose();
      return bytes!.buffer.asUint8List();
    }

    for (final sample in ['Agypqj', '同步导出设置', '😄']) {
      final base = await glyphs(sample, null);
      expect(base.any((value) => value != 0), isTrue);
      readings['matching-$sample'] = [
        for (final family in [
          'Arial',
          'Menlo',
          'SF Pro Text',
          'PingFang SC',
          'Apple Color Emoji',
        ])
          if (listEquals(base, await glyphs(sample, family))) family,
      ];
    }
    // The right-edge sentinel is for the PNG reader. Check unmarked time
    // strings as well, so kerning next to that glyph cannot hide a shift.
    for (final family in [null, 'Arial', 'SF Pro Text', 'Menlo']) {
      for (final kern in [true, false]) {
        final widths = <double>[];
        for (final clock in ['11:11', '00:00']) {
          final style = token.copyWith(
            fontFamily: family,
            fontFeatures: [
              const ui.FontFeature.tabularFigures(),
              if (!kern) const ui.FontFeature.disable('kern'),
            ],
          );
          final painter = TextPainter(
            text: TextSpan(text: clock, style: style),
            textDirection: TextDirection.ltr,
          )..layout();
          widths.add(painter.width);
          painter.dispose();
        }
        readings['clock-${family ?? 'default'}-$kern'] = widths;
        if (family == 'Menlo') expect(widths.first, closeTo(widths.last, 0.01));
      }
    }
    for (var column = 0; column < 2; column++) {
      final style = token.copyWith(
        color: const Color(0xff000000),
        fontFamily: column == 1 ? 'Arial' : null,
      );
      double advance(String value) {
        final painter = TextPainter(
          text: style.tabularSpan(value, vars.fontCode),
          textDirection: TextDirection.ltr,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width;
      }

      final clocks = [advance('11:11'), advance('00:00')];
      readings['clock-tabular-$column'] = clocks;
      for (var i = 0; i <= 9; i++) {
        expect(
          advance('$i$i:$i$i'),
          closeTo(clocks.first, 0.01),
          reason: 'column $column digit $i',
        );
      }
      for (final row in rows) {
        final id = '$column-${row['id']}';
        final text = row['text'] as String;
        final span = row['tabular'] == true
            ? style.tabularSpan(text, vars.fontCode)
            : TextSpan(text: text, style: style);
        final width = (row['width'] as num).toDouble();
        final limit = row['limit'] as int?;
        final painter = TextPainter(
          text: span,
          textDirection: TextDirection.ltr,
          maxLines: limit,
          ellipsis: limit == null ? null : '…',
        )..layout(maxWidth: width);
        final lines = painter.computeLineMetrics();
        expect(lines.length, row['lines'] ?? 1, reason: id);
        if (limit != null) expect(painter.didExceedMaxLines, isTrue);
        readings[id] = {
          'family': style.fontFamily,
          if (row['tabular'] == true)
            'digitFamily': style.tabularDigits(vars.fontCode).fontFamily,
          'fallback': style.fontFamilyFallback,
          'baselines': [for (final line in lines) line.baseline],
          'width': lines.first.width,
        };
        painter.dispose();
        labels.add(
          Positioned(
            top: (row['top'] as num).toDouble(),
            left: 8.0 + column * 288,
            width: width,
            child: RichText(
              text: span,
              maxLines: limit,
              overflow: limit == null
                  ? TextOverflow.clip
                  : TextOverflow.ellipsis,
            ),
          ),
        );
      }
    }
    final height = (spec['height'] as num).toDouble();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: OverflowBox(
          maxWidth: 576,
          minWidth: 576,
          minHeight: height,
          maxHeight: height,
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: const Color(0xffffffff),
              child: Stack(children: labels),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The macOS runner is sandboxed. Export into its own temporary directory.
    final out = await Directory.systemTemp.createTemp('dazzui-type-');
    await _saveRender(key, File('${out.path}/flutter.png'));
    await _captureWidgets(tester, out, readings);
    await File('${out.path}/flutter.json').writeAsString(jsonEncode(readings));
    debugPrint('DAZZUI_CAPTURE=${out.path}');
  }, skip: encoded.isEmpty);
}

// Exercise the actual control styles as well as the body token in the sheet.
Future<void> _captureWidgets(
  WidgetTester tester,
  Directory out,
  Map<String, dynamic> readings,
) async {
  final key = GlobalKey();
  final theme = ThemeData.cobaltLight();
  final day = DateTime(2026, 10, 16);
  final controls = Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final n in [11, 0])
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              PillTabs<int>(
                items: [
                  PillTabItem(
                    value: 1,
                    label: 'Files',
                    count: n == 11 ? 1111 : 8888,
                  ),
                ],
                value: 1,
                onChanged: (_) {},
              ),
              SizedBox(
                width: 268,
                child: DateRangePicker(
                  today: day,
                  initialValue: DateRangeValue(
                    start: day.copyWith(hour: n, minute: n),
                    end: day.copyWith(hour: 20),
                  ),
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
    ],
  );
  await tester.pumpWidget(
    Host(
      title: 'Typography',
      home: Theme(
        data: theme,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(color: theme.vars.colorCanvas, child: controls),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  readings['pill'] = [
    for (final pill in find.byType(PillTabs<int>).evaluate()) pill.size!.width,
  ];
  readings['summary'] = [
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byType(DateRangePicker),
        matching: find.byType(RichText),
      ),
    ))
      if (paragraph.text.toPlainText().contains('20:00'))
        paragraph.getMaxIntrinsicWidth(double.infinity),
  ];
  await _saveRender(key, File('${out.path}/flutter-widgets.png'));

  // The first picker has an off-step start and a regular end. Measure
  // the visible labels, not the copies Select lays out for sizing.
  await tester.tap(find.byType(DateRangePicker).first);
  await tester.pumpAndSettle();
  double labelWidth(Finder finder) {
    final paragraph = tester.renderObject<RenderParagraph>(finder);
    expect(paragraph.didExceedMaxLines, isFalse);
    return paragraph.getMaxIntrinsicWidth(double.infinity);
  }

  readings['days'] = [
    for (final day in ['11', '22']) labelWidth(find.text(day)),
  ];
  readings['times'] = [
    for (final time in ['11:11', '20:00'])
      labelWidth(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.overflow == TextOverflow.ellipsis &&
              w.textSpan?.toPlainText() == time,
        ),
      ),
  ];
  for (final name in ['pill', 'summary', 'days', 'times']) {
    final widths = readings[name] as List<double>;
    expect(widths, hasLength(2), reason: name);
    expect(widths.first, closeTo(widths.last, 0.01), reason: name);
  }
}

Future<void> _saveRender(GlobalKey key, File file) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}
