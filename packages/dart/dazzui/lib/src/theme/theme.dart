// ignore_for_file: annotate_overrides

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/inline_outset.dart';
import '../foundation/theme_extension.dart';
import '../foundation/widget_size.dart';
import '../generated/theme_variables.dart';
import '../painting/varianted_widget_state_color.dart';
import '../painting/widget_property.dart';
import '../widgets/badge_theme.dart';
import '../widgets/button_theme.dart';
import '../widgets/callout_theme.dart';
import '../widgets/card_theme.dart';
import '../widgets/checkbox_theme.dart';
import '../widgets/key_cap_theme.dart';

/// A theme data.
class ThemeData extends ThemeExtension<ThemeData> with DiagnosticableTreeMixin {
  /// Lime Light — warm paper, ink navy, acid green marker. The default,
  /// and the instance every other theme is written against.
  static ThemeData limeLight({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariables.withVariant(variant, isDark: false),
      brightness: Brightness.light,
      variant: variant,
    );
  }

  /// Cobalt Light — clear blue on a pale blue canvas.
  static ThemeData cobaltLight({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesCobaltLight.withVariant(variant, isDark: false),
      brightness: Brightness.light,
      variant: variant,
    );
  }

  /// Cobalt Dark — sky blue on a deep navy canvas.
  static ThemeData cobaltDark({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesCobaltDark.withVariant(variant, isDark: true),
      brightness: Brightness.dark,
      variant: variant,
    );
  }

  /// Lime Dark — the same pair with the roles swapped.
  static ThemeData limeDark({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesLimeDark.withVariant(variant, isDark: true),
      brightness: Brightness.dark,
      variant: variant,
    );
  }

  /// Frost Light — slate-grey paper with a teal accent.
  static ThemeData frostLight({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesFrostLight.withVariant(variant, isDark: false),
      brightness: Brightness.light,
      variant: variant,
    );
  }

  /// Frost Dark — the same teal over a deep blue-slate canvas.
  static ThemeData frostDark({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesFrostDark.withVariant(variant, isDark: true),
      brightness: Brightness.dark,
      variant: variant,
    );
  }

  /// Graphite Light — monochrome, and the one family with tighter corners.
  static ThemeData graphiteLight({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesGraphiteLight.withVariant(variant, isDark: false),
      brightness: Brightness.light,
      variant: variant,
    );
  }

  /// Graphite Dark — the same, inverted: a near-white accent on near-black.
  static ThemeData graphiteDark({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesGraphiteDark.withVariant(variant, isDark: true),
      brightness: Brightness.dark,
      variant: variant,
    );
  }

  /// Ember Light — warm paper with a copper accent.
  static ThemeData emberLight({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesEmberLight.withVariant(variant, isDark: false),
      brightness: Brightness.light,
      variant: variant,
    );
  }

  /// Ember Dark — a charcoal canvas with that copper lifted to an amber.
  static ThemeData emberDark({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesEmberDark.withVariant(variant, isDark: true),
      brightness: Brightness.dark,
      variant: variant,
    );
  }

  /// Nocturne Light — cool white paper, blue-grey ink, a blurple accent.
  static ThemeData nocturneLight({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesNocturneLight.withVariant(variant, isDark: false),
      brightness: Brightness.light,
      variant: variant,
    );
  }

  /// Nocturne Dark — a blue-grey near-black, with the same blurple lifted.
  static ThemeData nocturneDark({ThemeVariant variant = ThemeVariant.tinted}) {
    return ThemeData(
      vars: themeVariablesNocturneDark.withVariant(variant, isDark: true),
      brightness: Brightness.dark,
      variant: variant,
    );
  }

  /// Creates a dark theme — Lime Dark under its older name.
  static ThemeData dark({ThemeVariant variant = ThemeVariant.tinted}) =>
      limeDark(variant: variant);

  /// Creates a light theme — Lime Light under its older name.
  static ThemeData light({ThemeVariant variant = ThemeVariant.tinted}) =>
      limeLight(variant: variant);

  const ThemeData({
    this.vars = themeVariables,
    required this.brightness,
    this.variant = ThemeVariant.tinted,
    this.badgeTheme = const BadgeThemeData(),
    this.buttonTheme = const ButtonThemeData(),
    this.calloutTheme = const CalloutThemeData(),
    this.cardTheme = const CardThemeData(),
    this.checkboxTheme = const CheckboxThemeData(),
    this.keyCapTheme = const KeyCapThemeData(),
  });

  /// The variables of the theme.
  final ThemeVariables vars;

  /// The brightness of the design theme.
  final Brightness brightness;

  /// The orthogonal theme variant (`tinted` or `minimal`).
  final ThemeVariant variant;

  /// Returns a copy wearing [variant], updating surface, ink and border tokens
  /// while keeping this theme's accent ramp, corners and metrics.
  ThemeData withVariant(ThemeVariant variant) {
    if (variant == this.variant) return this;
    return copyWith(
      vars: vars.withVariant(variant, isDark: brightness == Brightness.dark),
      variant: variant,
    );
  }

  /// The badge theme of the design theme.
  final BadgeThemeData badgeTheme;

  /// The button theme of the design theme.
  final ButtonThemeData buttonTheme;

  /// The callout theme of the design theme.
  final CalloutThemeData calloutTheme;

  /// The card theme of the design theme.
  final CardThemeData cardTheme;

  /// The checkbox theme of the design theme.
  final CheckboxThemeData checkboxTheme;

  /// The kbd theme of the design theme.
  final KeyCapThemeData keyCapTheme;

  /// Creates a copy of this object but with the given fields replaced with the
  /// new values.
  @override
  ThemeData copyWith({
    ThemeVariables? vars,
    Brightness? brightness,
    ThemeVariant? variant,
    BadgeThemeData? badgeTheme,
    ButtonThemeData? buttonTheme,
    CalloutThemeData? calloutTheme,
    CardThemeData? cardTheme,
    CheckboxThemeData? checkboxTheme,
    KeyCapThemeData? keyCapTheme,
  }) {
    return ThemeData(
      vars: vars ?? this.vars,
      brightness: brightness ?? this.brightness,
      variant: variant ?? this.variant,
      badgeTheme: badgeTheme ?? this.badgeTheme,
      buttonTheme: buttonTheme ?? this.buttonTheme,
      calloutTheme: calloutTheme ?? this.calloutTheme,
      cardTheme: cardTheme ?? this.cardTheme,
      checkboxTheme: checkboxTheme ?? this.checkboxTheme,
      keyCapTheme: keyCapTheme ?? this.keyCapTheme,
    );
  }

  /// Linearly interpolates between this [ThemeData] and another.
  @override
  ThemeData lerp(
    covariant ThemeExtension<ThemeData>? other,
    double t,
  ) {
    if (other is! ThemeData) return this;
    return ThemeData(
      vars: t < 0.5 ? vars : other.vars,
      brightness: t < 0.5 ? brightness : other.brightness,
      variant: t < 0.5 ? variant : other.variant,
      badgeTheme: t < 0.5 ? badgeTheme : other.badgeTheme,
      buttonTheme: t < 0.5 ? buttonTheme : other.buttonTheme,
      calloutTheme: t < 0.5 ? calloutTheme : other.calloutTheme,
      cardTheme: t < 0.5 ? cardTheme : other.cardTheme,
      checkboxTheme: t < 0.5 ? checkboxTheme : other.checkboxTheme,
      keyCapTheme: t < 0.5 ? keyCapTheme : other.keyCapTheme,
    );
  }

  @override
  int get hashCode => Object.hash(
    vars,
    brightness,
    variant,
    badgeTheme,
    buttonTheme,
    calloutTheme,
    checkboxTheme,
    keyCapTheme,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is ThemeData &&
        other.vars == vars &&
        other.brightness == brightness &&
        other.variant == variant &&
        other.badgeTheme == badgeTheme &&
        other.buttonTheme == buttonTheme &&
        other.calloutTheme == calloutTheme &&
        other.cardTheme == cardTheme &&
        other.checkboxTheme == checkboxTheme &&
        other.keyCapTheme == keyCapTheme;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('brightness', brightness))
      ..add(DiagnosticsProperty('variant', variant))
      ..add(DiagnosticsProperty('badgeTheme', badgeTheme))
      ..add(DiagnosticsProperty('buttonTheme', buttonTheme))
      ..add(DiagnosticsProperty('calloutTheme', calloutTheme))
      ..add(DiagnosticsProperty('cardTheme', cardTheme))
      ..add(DiagnosticsProperty('checkboxTheme', checkboxTheme))
      ..add(DiagnosticsProperty('keyCapTheme', keyCapTheme));
  }
}

/// A extension that provides the design theme data.
extension ThemeDataBuildContextProps on BuildContext {
  /// The design theme data.
  ThemeData get themeData => Theme.of(this);

  /// The design theme's variables.
  ThemeVariables get vars => Theme.of(this).vars;

  /// A separator is one *logical* pixel, whatever the display scale — the
  /// 1px the token holds, drawn as written.
  ///
  /// It used to halve on Retina, to land on one device pixel; the Nocturne
  /// mockups the system is drawn to rule at a full 1px, and against them a
  /// halved rule read as too thin to be a decision. Drawn control outlines
  /// use `stroke.control` instead, and always did.
  double get hairlineWidth => vars.strokeHairline;
}

/// A inherited widget that provides the design theme data.
///
/// It also sets the ambient text style the subtree is read in, which is the
/// one thing leaving material behind would otherwise have cost: Flutter has
/// no default face below an app the way a browser has one below `<body>`, and
/// a `Text` with nothing above it is drawn in the engine's error style. A
/// `Material` used to carry it; the theme carries it now, the way every other
/// kit's theme does.
class Theme extends InheritedTheme {
  Theme({
    super.key,
    required this.data,
    required Widget child,
  }) : super(
         child: _Ambient(data: data, child: child),
       );

  final ThemeData data;

  @override
  bool updateShouldNotify(Theme oldWidget) {
    return data != oldWidget.data;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return Theme(
      data: data,
      child: child,
    );
  }

  /// The theme the current subtree is rendered under, falling back to Lime
  /// Light so a widget dropped into a bare app still paints correctly rather
  /// than throwing on a missing ancestor.
  ///
  /// There is no second place to look: this widget is the only thing that
  /// carries a theme. A host whose app is someone else's — a `MaterialApp`,
  /// a `CupertinoApp` — wraps the subtree it draws this kit in, which is what
  /// the playground does around one window rather than around the process.
  static ThemeData of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<Theme>();
    return theme?.data ?? ThemeData.limeLight();
  }
}

/// The body face, merged in rather than set, and that is the whole of the
/// contract: `bodyMedium` names no family of its own by default — the design
/// asks for the platform's own UI face — so a family a host sets above the
/// theme reaches every label, and a component's own style merges over this
/// in turn.
class _Ambient extends StatelessWidget {
  const _Ambient({required this.data, required this.child});

  final ThemeData data;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: data.vars.bodyMedium.copyWith(color: data.vars.colorContent),
      child: IconTheme.merge(
        data: IconThemeData(size: data.vars.iconMedium),
        child: OutsetHitTestRegion(child: child),
      ),
    );
  }
}

extension ThemeVariablesX on ThemeVariables {
  /// The icon role in the shared control size profile.
  double controlIconSize(Size size) =>
      switch (size is WidgetSize ? size.namedSize : NamedSize.small) {
        NamedSize.small => controlSmallIconSize,
        NamedSize.medium => controlMediumIconSize,
        NamedSize.large => controlLargeIconSize,
      };

  double controlPaddingInline(WidgetSize size) => switch (size.namedSize) {
    NamedSize.small => controlSmallPaddingInline,
    NamedSize.medium => controlMediumPaddingInline,
    NamedSize.large => controlLargePaddingInline,
  };

  /// The control seed color.
  WidgetProperty<ColorSwatch<int>> get controlColor {
    return TintedWidgetProperty<ColorSwatch<int>>(
      primary: colorPrimary,
      neutral: colorNeutral,
      success: colorSuccess,
      info: colorInfo,
      warning: colorWarning,
      danger: colorDanger,
    );
  }

  WidgetProperty<Color> get controlColorSurface {
    return VariantedWidgetStateColor(
      normal: controlColorNormalSurface,
      recessed: controlColorRecessedSurface,
      part: 'surface',
      tintColor: tintColor,
      filled: controlColorFilledSurface,
      tinted: controlColorTintedSurface,
      outlined: controlColorOutlinedSurface,
      plain: controlColorPlainSurface,
    );
  }

  WidgetProperty<Color> get controlColorContent {
    return VariantedWidgetStateColor(
      normal: controlColorNormalContent,
      recessed: controlColorRecessedContent,
      part: 'content',
      tintColor: tintColor,
      filled: controlColorFilledContent,
      tinted: controlColorTintedContent,
      outlined: controlColorOutlinedContent,
      plain: controlColorPlainContent,
    );
  }

  WidgetProperty<Color> get controlColorBorder {
    return VariantedWidgetStateColor(
      normal: controlColorNormalBorder,
      recessed: controlColorRecessedBorder,
      filled: controlColorFilledBorder,
      tinted: controlColorTintedBorder,
      outlined: controlColorOutlinedBorder,
      plain: controlColorPlainBorder,
    );
  }
}
