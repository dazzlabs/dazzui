import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../foundation/font_face.dart';
import '../foundation/widget_size.dart';
import '../foundation/widget_tint.dart';
import '../foundation/widget_variant.dart';
import '../generated/theme_variables.dart';
import '../painting/varianted_widget_state_color.dart';
import '../painting/widget_property.dart';
import '../theme/theme.dart';
import '../widgets/button_theme.dart';
import 'pressable.dart';

/// The tint of a button.
enum ButtonTint with WidgetTint {
  /// A button indicating a primary action.
  primary,

  /// A button indicating a neutral action.
  neutral,

  /// A button indicating an info.
  info,

  /// A button indicating a success.
  success,

  /// A button indicating a warning.
  warning,

  /// A button indicating a danger.
  danger,
}

/// The variant of a button.
enum ButtonVariant with WidgetVariant {
  /// The neutral control: paper fill, hairline edge.
  normal,

  /// The workhorse neutral — the grey chip a toolbar button or default
  /// action is, one step deeper than the paper it sits on. The default.
  recessed,

  /// A filled button.
  filled,

  /// A tinted button.
  tinted,

  /// An outlined button.
  outlined,

  /// A plain button.
  plain,
}

/// A button widget.
///
/// Takes in a text or an icon that fades out and in on touch. May optionally have a
/// background.
class Button extends StatefulWidget {
  /// Creates an iOS-style button.
  const Button({
    super.key,
    required this.child,
    this.leading,
    this.trailing,
    this.tint,
    this.variant,
    this.size = WidgetSize.medium,
    this.shortcut,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHover,
    required this.onPressed,
  });

  /// The widget below this widget in the tree.
  ///
  /// Typically a [Text] widget.
  final Widget child;

  /// A glyph before the label, typically an [Icon].
  ///
  /// It is drawn `control.label-glyph.shrink` under the profile's icon, which
  /// is sized to fill a square button alone, and the end it sits at pads
  /// `control.label-glyph.inset` less: the glyph's frame carries whitespace
  /// of its own, so that end would otherwise read wider than the bare-text
  /// one. A button that is only a glyph is an [IconButton].
  final Widget? leading;

  /// A glyph after the label, typically an [Icon] — where the action goes
  /// next. Sized and inset as [leading] is, at the trailing end.
  final Widget? trailing;

  /// The tint of the button.
  ///
  /// Defaults to null.
  final ButtonTint? tint;

  /// The variant of the button.
  ///
  /// Defaults to null.
  final ButtonVariant? variant;

  /// The size of the button.
  ///
  /// Defaults to [WidgetSize.medium].
  final Size size;

  /// A trailing shortcut glyph, e.g. `⌘S`. It is a hint rather than part of
  /// the label, so it takes the display cut and steps back.
  final Widget? shortcut;

  /// Whether the button should expand to fill its container.
  ///
  /// Defaults to false.
  final bool expand;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// Handler called when the focus changes.
  ///
  /// Called with true if this widget's node gains focus, and false if it loses
  /// focus.
  final ValueChanged<bool>? onFocusChange;

  /// Handler called when the hover state changes.
  ///
  /// Called with true if this widget's node gains hover, and false if it loses
  /// hover.
  final ValueChanged<bool>? onHover;

  /// The callback that is called when the button is tapped or otherwise activated.
  ///
  /// If this is set to null, the button will be disabled.
  final VoidCallback? onPressed;

  /// Whether the button is enabled or disabled. Buttons are disabled by default. To
  /// enable a button, set its [onPressed] property to a non-null value.
  bool get enabled => onPressed != null;

  @override
  State<Button> createState() => _ButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: enabled, ifFalse: 'disabled'),
    );
  }
}

class _ButtonState extends State<Button> {
  @override
  Widget build(BuildContext context) {
    final ButtonThemeData buttonTheme = ButtonTheme.of(context);
    final ThemeVariables vars = Theme.of(context).vars;
    final ButtonVariant variant = widget.variant ?? ButtonVariant.recessed;
    final WidgetSize? widgetSize = widget.size is WidgetSize
        ? widget.size as WidgetSize
        : null;
    final ButtonTint resolvedTint = widget.tint ?? ButtonTint.primary;
    final Color seedColor = buttonTheme.color != null
        ? buttonTheme.color!.tinted<ColorSwatch<int>>(resolvedTint)
        : _ramp(vars, resolvedTint);
    Map<String, dynamic>? lazyExtra;
    Map<String, dynamic> extraMap() =>
        lazyExtra ??= <String, dynamic>{'seedColor': seedColor};

    final BorderRadius borderRadius = buttonTheme.borderRadius != null
        ? buttonTheme.borderRadius!.resolveWith(
            const <WidgetState>{},
            tint: widget.tint,
            size: widgetSize,
            variant: variant,
            extra: extraMap(),
          )
        : BorderRadius.circular(_radius(vars, widgetSize));

    final WidgetProperty<Color> surfaceProp =
        buttonTheme.surfaceColor ?? vars.controlColorSurface;
    final WidgetProperty<Color> contentProp =
        buttonTheme.contentColor ?? vars.controlColorContent;
    final WidgetProperty<Color> borderProp =
        buttonTheme.borderColor ?? vars.controlColorBorder;
    final double stroke = context.hairlineWidth;
    final double inset = vars.controlLabelGlyphInset;
    final double gap = _gap(vars, widget.size);
    final double iconSize =
        vars.controlIconSize(widget.size) - vars.controlLabelGlyphShrink;
    final bool lifted = variant == ButtonVariant.filled && widget.enabled;

    Color resolveColor(WidgetProperty<Color> prop, Set<WidgetState> states) {
      if (prop is VariantedWidgetStateColor) {
        return prop.resolveColor(
          states,
          tint: widget.tint,
          variant: variant,
          seedColor: seedColor,
        );
      }
      return prop.resolveWith(
        states,
        tint: widget.tint,
        size: widgetSize,
        variant: variant,
        extra: extraMap(),
      );
    }

    return Pressable(
      onPressed: widget.onPressed,
      enabled: widget.enabled,
      borderRadius: borderRadius,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onFocusChange: widget.onFocusChange,
      onHover: widget.onHover,
      builder: (context, states) {
        final double height = buttonTheme.minSize != null
            ? buttonTheme.minSize!
                  .resolveWith(
                    states,
                    tint: widget.tint,
                    size: widgetSize,
                    variant: variant,
                    extra: extraMap(),
                  )
                  .height
            : _height(vars, widgetSize);
        final EdgeInsets profile = buttonTheme.padding != null
            ? buttonTheme.padding!.resolveWith(
                states,
                tint: widget.tint,
                size: widgetSize,
                variant: variant,
                extra: extraMap(),
              )
            : _padding(vars, widgetSize);
        // The stroke is reserved on every side, inside the box and outside
        // the profile's padding, where CSS's border sits. Drawn in the
        // foreground it would otherwise take nothing, and every label would
        // stand a stroke closer to the edge than React's does. Directional,
        // so a leading glyph trims the start in either reading order, as the
        // stylesheet's `padding-inline-start` does.
        final EdgeInsetsDirectional padding = EdgeInsetsDirectional.fromSTEB(
          stroke + profile.left - (widget.leading != null ? inset : 0),
          stroke + profile.top,
          stroke + profile.right - (widget.trailing != null ? inset : 0),
          stroke + profile.bottom,
        );

        final Color surface = resolveColor(surfaceProp, states);
        final Color content = resolveColor(contentProp, states);
        final Color border = resolveColor(borderProp, states);
        final TextStyle labelStyle = buttonTheme.labelStyle != null
            ? buttonTheme.labelStyle!.resolveWith(
                states,
                tint: widget.tint,
                size: widgetSize,
                variant: variant,
                extra: extraMap(),
              )
            : _labelStyle(vars, widgetSize);
        final Color shortcutColor = content.withValues(alpha: content.a * 0.7);

        // Geometry is instant and only the colours crossfade, the way the
        // stylesheet transitions background-color, border-color and color and
        // nothing else. Animating the box as well would make a size change
        // slide rather than land.
        return SizedBox(
          width: widget.expand ? double.infinity : null,
          // The height is fixed rather than a minimum, so a taller glyph or a
          // CJK label can never push one button out of line with its
          // neighbours.
          height: height,
          child: AnimatedContainer(
            duration: vars.motionDuration,
            curve: vars.motionEasing,
            padding: padding,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: borderRadius,
              boxShadow: lifted ? vars.shadow2xs : const <BoxShadow>[],
            ),
            // The hairline rides in the *foreground* decoration, over the
            // stroke the padding reserves, so every variant keeps one box —
            // a clear border on a filled button holds the same room an
            // outlined one's does, as it does in CSS.
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: border, width: stroke),
              borderRadius: borderRadius,
            ),
            // CSS centres a glyph even when it is taller than the padded
            // line box. Keep that overflow instead of squeezing the Icon.
            child: OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              fit: OverflowBoxFit.deferToChild,
              child: DefaultTextStyle(
                // Layer the label face onto whatever the host set above so a
                // host's font family reaches the label, without allocating a
                // second AnimationController per button.
                style: DefaultTextStyle.of(
                  context,
                ).style.merge(labelStyle.copyWith(color: content)),
                softWrap: false,
                // Every glyph in a button is the profile's icon less the
                // label-glyph shrink: the profile's is sized to fill a square
                // button alone, and beside a label it would outweigh it.
                child: IconTheme(
                  data: IconTheme.of(
                    context,
                  ).copyWith(size: iconSize, color: content),
                  child: Row(
                    mainAxisSize: widget.expand
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: gap,
                    children: [
                      ?widget.leading,
                      widget.child,
                      ?widget.trailing,
                      // A trailing shortcut is a hint, not part of the label — it
                      // takes the display cut and steps back.
                      if (widget.shortcut != null)
                        IconTheme.merge(
                          data: IconThemeData(color: shortcutColor),
                          child: DefaultTextStyle.merge(
                            style: vars.labelMedium
                                .inFace(vars.fontDisplay)
                                .copyWith(
                                  fontSize: labelStyle.fontSize,
                                  fontWeight: labelStyle.fontWeight,
                                  height: 1,
                                  color: shortcutColor,
                                ),
                            child: widget.shortcut!,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static ColorSwatch<int> _ramp(ThemeVariables vars, ButtonTint tint) =>
      switch (tint) {
        ButtonTint.primary => vars.colorPrimary,
        ButtonTint.neutral => vars.colorNeutral,
        ButtonTint.info => vars.colorInfo,
        ButtonTint.success => vars.colorSuccess,
        ButtonTint.warning => vars.colorWarning,
        ButtonTint.danger => vars.colorDanger,
      };

  static double _height(ThemeVariables vars, WidgetSize? size) =>
      switch (size?.namedSize) {
        NamedSize.small => vars.controlSmallSize,
        NamedSize.large => vars.controlLargeSize,
        null || NamedSize.medium => vars.controlMediumSize,
      };

  static EdgeInsets _padding(ThemeVariables vars, WidgetSize? size) =>
      switch (size?.namedSize) {
        NamedSize.small => EdgeInsets.symmetric(
          horizontal: vars.controlSmallPaddingInline,
          vertical: vars.controlSmallPaddingBlock,
        ),
        NamedSize.large => EdgeInsets.symmetric(
          horizontal: vars.controlLargePaddingInline,
          vertical: vars.controlLargePaddingBlock,
        ),
        null || NamedSize.medium => EdgeInsets.symmetric(
          horizontal: vars.controlMediumPaddingInline,
          vertical: vars.controlMediumPaddingBlock,
        ),
      };

  static double _radius(ThemeVariables vars, WidgetSize? size) =>
      switch (size?.namedSize) {
        NamedSize.small => vars.controlSmallRadius,
        NamedSize.large => vars.controlLargeRadius,
        null || NamedSize.medium => vars.controlMediumRadius,
      };

  static TextStyle _labelStyle(ThemeVariables vars, WidgetSize? size) =>
      switch (size?.namedSize) {
        NamedSize.small => vars.controlSmallContent,
        NamedSize.large => vars.controlLargeContent,
        null || NamedSize.medium => vars.controlMediumContent,
      };

  static double _gap(ThemeVariables vars, Size size) {
    if (size is! WidgetSize) return vars.controlSmallGap;
    return switch (size.namedSize) {
      NamedSize.small => vars.controlSmallGap,
      NamedSize.medium => vars.controlMediumGap,
      NamedSize.large => vars.controlLargeGap,
    };
  }
}
