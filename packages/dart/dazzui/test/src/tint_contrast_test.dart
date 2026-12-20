import 'package:dazzui/dazzui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('semantic fills choose ink separately from the primary action', () {
    const dark = themeVariablesCobaltDark;
    Color ink(ButtonTint tint) => dark.controlColorContent.resolveWith(
      {},
      variant: ButtonVariant.filled,
      tint: tint,
    );
    expect(ink(ButtonTint.primary), dark.colorOnAccent);
    expect(ink(ButtonTint.warning), dark.colorSurface);
    expect(
      themeVariables.controlColorContent.resolveWith(
        {},
        variant: ButtonVariant.filled,
        tint: ButtonTint.warning,
      ),
      Colors.ink[600],
    );
  });

  test('a pressed semantic fill follows its current ramp and state alpha', () {
    final theme = themeVariablesCobaltDark.copyWith(colorDanger: Colors.sky);
    expect(
      theme.controlColorSurface.resolveWith(
        {WidgetState.hovered, WidgetState.pressed},
        variant: ButtonVariant.filled,
        tint: ButtonTint.danger,
      ),
      Colors.sky[300]!.withValues(alpha: 0.9),
    );
  });

  test('imported themes retain their own filled ink', () {
    const theme = themeVariablesOmarchyTokyoNightDark;
    expect(
      theme.controlColorContent.resolveWith(
        {},
        variant: ButtonVariant.filled,
        tint: ButtonTint.warning,
      ),
      theme.colorOnAccent,
    );
  });
}
