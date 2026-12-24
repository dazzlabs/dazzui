import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/widget_size.dart';
import '../foundation/widget_tint.dart';
import '../generated/theme_variables.dart';
import '../painting/widget_property.dart';
import '../theme/theme.dart';
import 'button.dart' show ButtonVariant;
import 'pressable.dart';

/// How the chosen segment is picked out.
enum SegmentedActiveStyle {
  /// Lifts a lighter capsule off the track, which is what a desktop
  /// segmented control does. The default.
  raised,

  /// Paints it with the tint — louder, and worth keeping for a choice that
  /// has to shout.
  filled,
}

/// The accent a `filled` active segment is painted with. A `raised` segment
/// keeps the neutral ink, so the tint only reaches the filled style.
enum SegmentedTint with WidgetTint {
  primary,
  neutral,
  info,
  success,
  warning,
  danger,
}

/// One segment.
@immutable
class SegmentedItem<T> {
  const SegmentedItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  final T value;

  /// The segment's name. With [SegmentedControl.iconOnly] it names the glyph
  /// to a screen reader instead.
  final String label;

  /// A glyph drawn before the label, or in its place with
  /// [SegmentedControl.iconOnly].
  final IconData? icon;

  final bool enabled;
}

/// A recessed track with one segment picked out.
///
/// The nesting is derived, not restated: the track takes the control corner,
/// the capsule sits `segmented-control.inset` inside it, and its corner is the
/// track's minus the inset — the only relationship that keeps the two curves
/// concentric. The segment's height is likewise the control height minus the
/// inset on both sides, so a segmented control lines up with the buttons
/// beside it.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.size = WidgetSize.medium,
    this.activeStyle = SegmentedActiveStyle.raised,
    this.stretch = false,
    this.tint = SegmentedTint.primary,
    this.iconOnly = false,
  });

  final List<SegmentedItem<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final WidgetSize size;
  final SegmentedActiveStyle activeStyle;
  final bool stretch;
  final SegmentedTint tint;

  /// Draws each segment's glyph alone, at the profile's full icon size; the
  /// label stays the segment's name for a screen reader. A segment with no
  /// glyph keeps its label.
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final double inset = vars.segmentedControlInset;

    final (
      double controlSize,
      double trackRadius,
      TextStyle face,
    ) = switch (size.namedSize) {
      // The medium track takes the regular control corner — one step above
      // the button beside it, because the track is a container for
      // capsules rather than a control face itself.
      NamedSize.medium => (
        vars.controlMediumSize,
        vars.radiusMedium,
        vars.controlMediumContent,
      ),
      NamedSize.large => (
        vars.controlLargeSize,
        vars.radiusMedium,
        vars.controlLargeContent,
      ),
      _ => (
        vars.controlSmallSize,
        vars.controlSmallRadius,
        vars.controlSmallContent,
      ),
    };

    final List<Widget> segments = [
      for (final SegmentedItem<T> item in items)
        _Segment<T>(
          item: item,
          selected: item.value == value,
          activeStyle: activeStyle,
          tint: tint,
          height: controlSize - 2 * inset,
          // A square track (Omarchy) leaves the capsule square, not negative.
          radius: math.max(0, trackRadius - inset),
          face: face,
          size: size,
          iconOnly: iconOnly,
          onPressed: onChanged == null || !item.enabled
              ? null
              : () => onChanged!(item.value),
        ),
    ];

    return Container(
      padding: EdgeInsets.all(inset),
      decoration: BoxDecoration(
        color: vars.colorSurfaceInset,
        borderRadius: BorderRadius.circular(trackRadius),
      ),
      child: Row(
        mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final Widget segment in segments)
            if (stretch) Expanded(child: segment) else segment,
        ],
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.item,
    required this.selected,
    required this.activeStyle,
    required this.tint,
    required this.height,
    required this.radius,
    required this.face,
    required this.size,
    required this.iconOnly,
    required this.onPressed,
  });

  final SegmentedItem<T> item;
  final bool selected;
  final SegmentedActiveStyle activeStyle;
  final SegmentedTint tint;
  final double height;
  final double radius;
  final TextStyle face;
  final WidgetSize size;
  final bool iconOnly;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final BorderRadius corner = BorderRadius.circular(radius);

    final bool enabled = item.enabled && onPressed != null;

    return Pressable(
      onPressed: onPressed,
      enabled: enabled,
      selected: selected,
      borderRadius: corner,
      builder: (context, states) {
        final bool hovered = enabled && states.contains(WidgetState.hovered);
        // A glyph beside a label is drawn and padded the way Button draws
        // it: `control.label-glyph.shrink` under the profile's icon, and the
        // start `control.label-glyph.inset` closer. A glyph alone keeps the
        // full icon and the full padding, and its label as its name.
        final IconData? icon = item.icon;
        final bool labelled = icon != null && !iconOnly;

        Color? surface;
        Color content = !enabled
            ? vars.colorContentFaint
            : hovered
            ? vars.colorContent
            : vars.colorContentSecondary;
        if (!enabled) {
          surface = selected ? vars.colorSurfaceSunken : null;
        } else if (selected) {
          switch (activeStyle) {
            case SegmentedActiveStyle.raised:
              surface = vars.colorSurfaceRaised;
              content = vars.colorContent;
            case SegmentedActiveStyle.filled:
              final seed = vars.controlColor.tinted<ColorSwatch<int>>(tint);
              surface = vars.controlColorSurface.varianted<Color>(
                ButtonVariant.filled,
                const {},
                seed,
              );
              content = vars.controlColorContent.varianted<Color>(
                ButtonVariant.filled,
                const {},
                seed,
              );
          }
        }

        final Widget label = Text(
          item.label,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: vars.labelMedium.copyWith(
            fontSize: face.fontSize,
            height: 1,
            // Selection is a weight shift as much as a fill.
            fontWeight: selected
                ? vars.labelMedium.fontWeight
                : FontWeight.w500,
            color: content,
          ),
        );
        final Widget? glyph = icon == null
            ? null
            : Icon(icon, semanticLabel: iconOnly ? item.label : null);

        return SizedBox(
          height: height,
          child: AnimatedContainer(
            duration: vars.motionDuration,
            curve: vars.motionEasing,
            padding: EdgeInsetsDirectional.only(
              start: labelled
                  ? vars.controlPaddingInline(size) -
                        vars.controlLabelGlyphInset
                  : vars.controlPaddingInline(size),
              end: vars.controlPaddingInline(size),
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: corner,
              // Both active styles lift with the hairline shadow; disabled flattens.
              boxShadow: selected && enabled
                  ? vars.shadow2xs
                  : const <BoxShadow>[],
            ),
            child: glyph == null
                ? label
                : IconTheme.merge(
                    data: IconThemeData(
                      size: labelled
                          ? vars.controlIconSize(size) -
                                vars.controlLabelGlyphShrink
                          : vars.controlIconSize(size),
                      color: content,
                    ),
                    child: labelled
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: _gap(vars),
                            children: [glyph, label],
                          )
                        : glyph,
                  ),
          ),
        );
      },
    );
  }

  double _gap(ThemeVariables vars) => switch (size.namedSize) {
    NamedSize.small => vars.controlSmallGap,
    NamedSize.medium => vars.controlMediumGap,
    NamedSize.large => vars.controlLargeGap,
  };
}
