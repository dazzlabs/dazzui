import 'package:flutter/widgets.dart';

import '../foundation/widget_size.dart';
import '../generated/theme_variables.dart';
import '../theme/theme.dart';
import 'pressable.dart';
import 'sidebar.dart';

/// One row of a navigation column, in a sidebar or a rail.
///
/// The idle row rests in the navigation ink at the quiet weight — a column of
/// full-ink rows would leave the selected one nothing to win by — and its
/// hover is the accent's quiet wash, a preview of the filled selection
/// sitting far below it. A menu item or a table row hovers neutral instead;
/// the difference is what the selected state is.
class NavItem extends StatelessWidget {
  const NavItem({
    super.key,
    required this.label,
    this.icon,
    this.trailing,
    this.current = false,
    this.size = WidgetSize.medium,
    required this.onPressed,
  });

  final String label;
  final IconData? icon;
  final Widget? trailing;

  /// The current page. It fills rather than washes.
  final bool current;

  /// The sidebar row is the regular control height; the rail row is a step
  /// tighter vertically.
  final WidgetSize size;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (icon != null && sidebarIconRailSide(context) != null) {
      return SidebarMenuButton(
        label: Text(label),
        icon: Icon(icon),
        active: current,
        size: size == WidgetSize.small
            ? SidebarMenuButtonSize.small
            : SidebarMenuButtonSize.medium,
        badge: trailing,
        onPressed: onPressed,
      );
    }
    final ThemeVariables vars = Theme.of(context).vars;
    final BorderRadius radius = BorderRadius.circular(vars.radiusSmall);
    final bool enabled = onPressed != null;

    return Pressable(
      onPressed: onPressed,
      enabled: enabled,
      selected: current,
      borderRadius: radius,
      builder: (context, states) {
        final bool hovered = states.contains(WidgetState.hovered);

        Color? surface;
        Color content = vars.colorContentNav;
        if (!enabled) {
          content = vars.controlColorNormalContent.disabledColor!;
        } else if (current) {
          surface =
              vars.colorPrimary[vars.controlColorFilledSurface.normalShade!]!;
          content = vars.colorOnAccent;
        } else if (hovered) {
          surface = vars
              .colorPrimary[vars.controlColorPlainSurface.hoveredShade!]!
              .withValues(alpha: vars.controlColorPlainSurface.hoveredOpacity);
          content = vars.colorContent;
        }

        return TweenAnimationBuilder<Color?>(
          // The row's surface is an `AnimatedContainer`; its ink has to cross
          // the same ground on the same token, or selecting a row would wash
          // it in and leave the label and its glyph a beat behind.
          tween: ColorTween(end: content),
          duration: vars.motionDuration,
          curve: vars.motionEasing,
          builder: (BuildContext row, Color? tweened, Widget? _) {
            final Color ink = tweened ?? content;

            return AnimatedContainer(
              duration: vars.motionDuration,
              curve: vars.motionEasing,
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: size == WidgetSize.small
                    ? vars.menuItemPadding
                    : vars.spacing2,
                horizontal: vars.sidebarItemPaddingInline,
              ),
              decoration: BoxDecoration(color: surface, borderRadius: radius),
              child: Row(
                spacing: vars.spacing15,
                children: [
                  if (icon != null)
                    // The glyph is taller than the label, so it is boxed to
                    // the row's line height and allowed to overflow rather
                    // than stretching the row.
                    SizedBox(
                      width: vars.iconMedium,
                      height: vars.labelMedium.fontSize,
                      child: OverflowBox(
                        maxHeight: vars.iconMedium,
                        child: Icon(icon, size: vars.iconMedium, color: ink),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vars.labelMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1,
                        color: ink,
                      ),
                    ),
                  ),
                  if (trailing != null)
                    IconTheme(
                      data: IconTheme.of(
                        context,
                      ).copyWith(color: ink, size: vars.iconMedium),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: ink),
                        child: trailing!,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
