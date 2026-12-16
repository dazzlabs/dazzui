import 'package:flutter/widgets.dart';

import '../foundation/font_face.dart';
import '../foundation/widget_tint.dart';
import '../generated/theme_variables.dart';
import '../theme/theme.dart';
import 'pressable.dart';

/// The ramp a chosen card is washed and drawn in.
enum OptionCardTint with WidgetTint {
  primary,
  neutral,
  info,
  success,
  warning,
  danger,
}

/// A selectable card — the shape a small set of mutually exclusive choices
/// takes when each needs a line of explanation and a radio row would not
/// carry it.
///
/// The type runs title-over-description in the strong/caption pair: a display
/// face title at the strong weight over a caption. The card is one of the two
/// places the hierarchy is carried by *both* size and weight, because the two
/// lines sit closer than anywhere else in the system.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.title,
    this.description,
    required this.selected,
    required this.onPressed,
    this.tint = OptionCardTint.primary,
    this.semanticsLabel,
    this.titleContent,
    this.padding,
    this.cornerRadius,
  });

  final String title;

  /// Rich content in place of the title text — a label with a badge beside it.
  final Widget? titleContent;

  /// The inset of the card's content. A card whose [titleContent] draws to
  /// its edge — a picture of what the option is — takes zero, and the
  /// content is clipped to the card's corner.
  final EdgeInsetsGeometry? padding;

  /// A corner fixed by the host rather than the theme's own radius.
  final double? cornerRadius;
  final String? description;
  final bool selected;

  /// The ramp the chosen state is washed and drawn in.
  final OptionCardTint tint;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final BorderRadius radius = BorderRadius.circular(
      cornerRadius ?? vars.radiusLarge,
    );
    final ColorSwatch<int> ramp = switch (tint.namedTint) {
      NamedTint.primary => vars.colorPrimary,
      NamedTint.neutral => vars.colorNeutral,
      NamedTint.info => vars.colorInfo,
      NamedTint.success => vars.colorSuccess,
      NamedTint.warning => vars.colorWarning,
      NamedTint.danger => vars.colorDanger,
    };

    return Pressable(
      onPressed: onPressed,
      enabled: _enabled,
      checked: selected,
      isButton: false,
      borderRadius: radius,
      semanticsLabel: semanticsLabel,
      builder: (context, states) {
        final bool hovered = states.contains(WidgetState.hovered);

        Color surface = vars.colorSurfaceMuted;
        Color border = vars.colorBorder;
        double borderWidth = context.hairlineWidth;
        Color descriptionColor = vars.colorContentSubtle;

        if (!_enabled) {
          surface = vars.controlColorNormalSurface.disabledColor!;
          descriptionColor = vars.controlColorNormalContent.disabledColor!;
        } else if (selected) {
          // The surface wash with the accent drawn around it at the control
          // stroke — the border *thickens* as well as colours, which is what
          // makes the chosen card survive a glance across its neighbours. The
          // wash, not the `tinted` recipe's chip fill: a card is a surface,
          // and the chip's 12% fills it rather than tinting it.
          surface = ramp[600]!.withValues(alpha: vars.washSurface);
          border = ramp[vars.controlColorOutlinedBorder.normalShade!]!;
          borderWidth = vars.strokeControl;
          descriptionColor = vars.colorContentMuted;
        } else if (hovered) {
          surface = vars.colorSurfaceSubtle;
        }

        return AnimatedContainer(
          duration: vars.motionDuration,
          curve: vars.motionEasing,
          padding:
              padding ??
              EdgeInsets.symmetric(
                vertical: vars.spacing35,
                horizontal: vars.spacing3,
              ),
          clipBehavior: padding == null ? Clip.none : Clip.antiAlias,
          // The border the layout counts is the hairline in both states;
          // the thicker stroke is laid over it, so choosing the card does not
          // move its content in by the difference.
          decoration: BoxDecoration(
            color: surface,
            border: Border.all(color: border, width: context.hairlineWidth),
            borderRadius: radius,
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.all(
              color: borderWidth > context.hairlineWidth
                  ? border
                  : const Color(0x00000000),
              width: borderWidth,
            ),
            borderRadius: radius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: padding == null ? vars.spacing15 : 0,
            children: [
              DefaultTextStyle.merge(
                style: vars.labelMedium
                    .inFace(vars.fontDisplay)
                    .copyWith(
                      fontWeight: FontWeight.w700,
                      color: _enabled
                          ? vars.colorContent
                          : vars.controlColorNormalContent.disabledColor,
                    ),
                child: titleContent ?? Text(title),
              ),
              if (description != null)
                Text(
                  description!,
                  style: vars.captionSmall.copyWith(
                    fontSize: vars.labelTiny.fontSize,
                    height: 1.5,
                    color: descriptionColor,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
