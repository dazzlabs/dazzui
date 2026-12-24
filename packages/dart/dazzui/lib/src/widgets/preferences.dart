import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../foundation/inline_outset.dart';
import '../foundation/widget_tint.dart';
import '../generated/theme_variables.dart';
import '../theme/theme.dart';
import 'divider.dart';
import 'pressable.dart';
import 'section_label.dart';
import 'tooltip.dart';

bool _hasWords(Object? value) => value != null && value != '';
Widget _words(Object value, TextStyle style, {bool truncate = false}) =>
    value is Widget
    ? DefaultTextStyle.merge(
        style: style,
        maxLines: truncate ? 1 : null,
        overflow: truncate ? TextOverflow.ellipsis : null,
        child: value,
      )
    : Text(
        value as String,
        style: style,
        maxLines: truncate ? 1 : null,
        overflow: truncate ? TextOverflow.ellipsis : null,
      );

/// The settings column.
///
/// The spacing is the whole design here. Rows sit close together, a heading
/// sits further from the section above it than from its own rows, a group
/// title stands further still, and one group stands furthest from the next —
/// so a heading always reads as belonging to what follows it rather than
/// floating between two blocks. The ladder is decided in ds — one
/// `preferences*Gap` per level, and the pad a row's text wears — and nothing
/// here restates a step.

/// A run of children at one step, with a rule drawn in the run rather than
/// added to it.
///
/// A `Column`'s own `spacing` would put the whole step on each side of a
/// [Divider], and two sections with a rule between them would then stand
/// further apart than two groups. So the run is laid by hand: half the step
/// on either side of a rule, the whole step everywhere else.
List<Widget> _run(List<Widget> children, double step) {
  final List<Widget> out = [];
  for (int i = 0; i < children.length; i++) {
    if (i > 0) {
      final bool rule = children[i - 1] is Divider || children[i] is Divider;
      out.add(SizedBox(height: rule ? step / 2 : step));
    }
    out.add(children[i]);
  }
  return out;
}

/// The settings column, and the root the rest of this file sits in.
///
/// It owns the two things no group or section can: the run between groups,
/// which is the widest step of the spacing ladder this column climbs, and the
/// width. The column is capped rather than filling its pane — a row puts its
/// label on one edge and its control on the other, and past
/// [ThemeVariables.preferencesWidth] the two stop reading as one line.
class Preferences extends StatelessWidget {
  const Preferences({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;

    // Full width up to the cap, so it fills a narrow pane and stops in a wide
    // one: `width: 100%; max-width` in the stylesheet. The inner box is what
    // makes it the former — under a loose constraint alone a centred column
    // would shrink to its rows.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: vars.preferencesWidth),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: _run(children, vars.preferencesGroupGap),
          ),
        ),
      ),
    );
  }
}

/// A group of sections, with a title that outranks them.
class PreferenceGroup extends StatelessWidget {
  const PreferenceGroup({
    super.key,
    required this.title,
    this.description,
    this.action,
    required this.children,
  }) : assert(title is String || title is Widget),
       assert(
         description == null || description is String || description is Widget,
       );

  final Object title;
  final Object? description;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: vars.preferencesTitleGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: vars.spacing4,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  // Half a step: the title's leading and the description's
                  // already open the pair.
                  spacing: vars.spacing05,
                  children: [
                    // The group outranks its sections typographically, and
                    // it has to outrank the rows by more than a weight: a
                    // row's title is the same 12px, so a title one grade
                    // heavier read as one more row. `titleMedium` — two
                    // sizes up, at the label weight — is the first face that
                    // stands over a row. A section heading stays a
                    // SectionLabel.
                    _words(
                      title,
                      vars.titleMedium.copyWith(
                        color: vars.colorContent,
                      ),
                    ),
                    if (_hasWords(description))
                      _words(
                        description!,
                        vars.captionSmall.copyWith(
                          height: 1.7,
                          color: vars.colorContentSubtle,
                        ),
                      ),
                  ],
                ),
              ),
              if (action != null) _HeadingAction(child: action!),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: _run(children, vars.preferencesSectionGap),
        ),
      ],
    );
  }
}

/// A labelled run of rows.
class PreferenceSection extends StatelessWidget {
  const PreferenceSection({
    super.key,
    this.label,
    this.footer,
    this.action,
    required this.children,
  }) : assert(label == null || label is String || label is Widget),
       assert(footer == null || footer is String || footer is Widget);

  final Object? label;
  final Object? footer;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_hasWords(label) || action != null)
          Padding(
            padding: EdgeInsets.only(bottom: vars.preferencesHeadingGap),
            child: Row(
              spacing: vars.spacing4,
              children: [
                Expanded(
                  child: !_hasWords(label)
                      ? const SizedBox.shrink()
                      : label is String
                      ? SectionLabel(label! as String)
                      : _words(
                          label!,
                          vars.labelTiny.copyWith(
                            color: vars.colorContentSubtle,
                          ),
                        ),
                ),
                if (action != null) _HeadingAction(child: action!),
              ],
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: vars.preferencesRowGap,
          children: children,
        ),
        if (_hasWords(footer))
          Padding(
            padding: EdgeInsets.only(top: vars.preferencesFooterGap),
            child: _words(
              footer!,
              vars.captionSmall.copyWith(
                height: 1.7,
                color: vars.colorContentSubtle,
              ),
            ),
          ),
      ],
    );
  }
}

/// A heading's control sits in a zero-height slot it overhangs on both sides.
///
/// Letting a full-height control size the line would make a heading with a
/// button taller than one without, and two sections on the same page would
/// then start at different heights. Zero rather than a negative margin, so it
/// holds for any control height and any heading size.
///
/// This is `height: 0` on a flex item, and it takes a render object rather
/// than a composition because nothing off the shelf does both halves of it.
/// An `OverflowBox` sizes itself to the constraints it is handed, and a
/// `Row` hands a non-flex child an unbounded main axis — so the slot took an
/// infinite width and every heading with an action crashed. And a zero-height
/// box drops every press on what overhangs it, because `RenderBox.hitTest`
/// checks its own bounds before it reaches the child.
class _HeadingAction extends SingleChildRenderObjectWidget {
  const _HeadingAction({required Widget child}) : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderHeadingAction();
  }
}

class _RenderHeadingAction extends RenderShiftedBox {
  _RenderHeadingAction() : super(null);

  /// The child takes the slot's width constraints and none of its height: it
  /// is the one thing here allowed to be as tall as it likes.
  BoxConstraints _innerConstraints(BoxConstraints constraints) {
    return BoxConstraints(
      minWidth: constraints.minWidth,
      maxWidth: constraints.maxWidth,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(double.infinity) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) => 0;

  @override
  double computeMaxIntrinsicHeight(double width) => 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final RenderBox? child = this.child;
    if (child == null) return constraints.smallest;
    final Size childSize = child.getDryLayout(_innerConstraints(constraints));
    return constraints.constrain(Size(childSize.width, 0));
  }

  @override
  void performLayout() {
    final RenderBox? child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_innerConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(Size(child.size.width, 0));
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      -child.size.height / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // Skipping the usual bounds check on purpose: the whole control lies
    // outside a box with no height, so testing this box first would mean a
    // heading's action could never be pressed.
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// The ramp an opening row previews on hover.
enum PreferenceRowTint with WidgetTint {
  primary,
  neutral,
  info,
  success,
  warning,
  danger,
}

/// One decision. An opening row owns its
/// expanded border box, hover wash, focus ring and button semantics.
class PreferenceRow extends StatelessWidget {
  const PreferenceRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.wrapControl = false,
    this.onOpen,
    this.tint = PreferenceRowTint.neutral,
    @Deprecated('Use onOpen, as in the React API.') this.onPressed,
  }) : assert(onOpen == null || onPressed == null),
       assert(title is String || title is Widget),
       assert(subtitle == null || subtitle is String || subtitle is Widget);

  final Object title;
  final Object? subtitle;
  final Widget? icon;

  /// Allow a composed trailing control, such as theme swatches, to wrap.
  final bool wrapControl;
  final Widget? trailing;
  final VoidCallback? onOpen;
  final PreferenceRowTint tint;
  @Deprecated('Use onOpen, as in the React API.')
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final VoidCallback? open = onOpen ?? onPressed;
    final bool interactive = open != null;
    final bool wraps =
        trailing != null &&
        (wrapControl || trailing is PreferenceThemeSwatches);

    final controlPadding = EdgeInsets.symmetric(
      vertical: vars.preferencesRowControlPadding,
    );

    Widget content(Set<WidgetState> states) {
      final bool hovered = states.contains(WidgetState.hovered);

      final Widget row = Row(
        spacing: vars.spacing25,
        children: [
          // Uncoloured on purpose: a Badge or a Switch in these slots keeps
          // its own ink rather than inheriting a wash.
          if (icon != null)
            IconTheme.merge(
              data: IconThemeData(size: vars.iconMedium),
              child: icon!,
            ),
          Flexible(
            fit: wraps ? FlexFit.loose : FlexFit.tight,
            flex: wraps ? 0 : 1,
            child: Padding(
              // The pad rides on the text, so a row that grows a subtitle
              // keeps air above the title and below it. A single line padded
              // this way is shorter than the control height, and the row's
              // minimum still centres it.
              padding: EdgeInsets.symmetric(
                vertical: vars.preferencesRowPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: vars.spacing1,
                children: [
                  // A row rests at medium weight, the way a list row does:
                  // every title at the label weight was a column of bold
                  // with nothing left to outrank it.
                  _words(
                    title,
                    vars.labelMedium.copyWith(
                      fontWeight: FontWeight.w500,
                      color: vars.colorContent,
                    ),
                    truncate: true,
                  ),
                  if (_hasWords(subtitle))
                    _words(
                      subtitle!,
                      vars.captionSmall.copyWith(
                        color: vars.colorContentSubtle,
                      ),
                      truncate: true,
                    ),
                ],
              ),
            ),
          ),
          if (wraps)
            Expanded(
              child: Padding(padding: controlPadding, child: trailing!),
            )
          else if (trailing != null || interactive)
            Padding(
              padding: controlPadding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: vars.spacing25,
                children: [
                  ?trailing,
                  if (interactive)
                    ExcludeSemantics(
                      child: Text(
                        '›',
                        style: vars.bodyMedium.copyWith(
                          color: vars.colorContent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      );

      if (!interactive) {
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: vars.preferencesRowMinHeight),
          child: row,
        );
      }

      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: vars.preferencesRowMinHeight),
        child: TweenAnimationBuilder<Color?>(
          duration: vars.motionDuration,
          curve: vars.motionEasing,
          tween: ColorTween(
            end: hovered
                ? vars.controlColor
                      .resolveWith(
                        {},
                        tint: tint,
                      )[vars.controlColorPlainSurface.hoveredShade!]!
                      .withValues(
                        alpha: vars.controlColorPlainSurface.hoveredOpacity,
                      )
                : const Color(0x00000000),
          ),
          builder: (context, color, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(vars.controlContainerRadius),
            ),
            child: child,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: vars.spacing2),
            child: row,
          ),
        ),
      );
    }

    if (!interactive) return content(const {});

    return InlineOutset(
      amount: vars.spacing2,
      radius: BorderRadius.circular(vars.controlContainerRadius),
      child: Pressable(
        onPressed: open,
        borderRadius: BorderRadius.circular(vars.controlContainerRadius),
        builder: (context, states) => content(states),
      ),
    );
  }
}

/// One theme preview. An empty [theme] names Lime Light, as on React.
@immutable
class PreferenceThemeOption<T> {
  const PreferenceThemeOption({
    required this.value,
    required this.label,
    this.theme,
  });

  final T value;
  final String label;
  final String? theme;

  ThemeVariables get variables => variablesFor(Brightness.light);

  ThemeVariables variablesFor(Brightness brightness) {
    final String id = theme ?? '$value';
    if (id.isEmpty) return themeVariables;
    final ThemeVariables? exact = themeVariablesByName[id];
    if (exact != null) return exact;
    final String adaptive =
        '$id-${brightness == Brightness.dark ? 'dark' : 'light'}';
    return themeVariablesByName[adaptive] ?? themeVariables;
  }
}

/// Theme previews in a preference row. Choosing one reports a value; the host
/// decides where to apply it. Each preview keeps its own palette.
class PreferenceThemeSwatches<T> extends StatefulWidget {
  const PreferenceThemeSwatches({
    super.key,
    required this.options,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.semanticsLabel,
  });

  final List<PreferenceThemeOption<T>> options;
  final T? value;
  final T? defaultValue;
  final ValueChanged<T>? onValueChange;
  final String? semanticsLabel;

  @override
  State<PreferenceThemeSwatches<T>> createState() =>
      _PreferenceThemeSwatchesState<T>();
}

class _PreferenceThemeSwatchesState<T>
    extends State<PreferenceThemeSwatches<T>> {
  late T? _own = widget.defaultValue;

  @override
  Widget build(BuildContext context) {
    final ThemeData host = Theme.of(context);
    final ThemeVariables page = host.vars;
    final Brightness brightness = host.brightness;
    final double radius = page.controlSmallRadius.clamp(
      0.0,
      page.controlSmallSize / 2,
    );
    final T? current = widget.value ?? _own;
    final gap = page.preferencesThemeSwatchesGap;
    final options = widget.options;
    final swatches = Wrap(
      alignment: WrapAlignment.end,
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final option in options)
          Tooltip(
            key: ValueKey(option.value),
            label: option.label,
            child: MergeSemantics(
              child: Semantics(
                inMutuallyExclusiveGroup: true,
                child: Pressable(
                  semanticsLabel: option.label,
                  checked: option.value == current,
                  borderRadius: BorderRadius.circular(radius),
                  onPressed: () {
                    setState(() => _own = option.value);
                    widget.onValueChange?.call(option.value);
                  },
                  builder: (context, states) => CustomPaint(
                    painter: _ThemeSwatchPainter(
                      vars: option.variablesFor(brightness),
                      page: page,
                      selected: option.value == current,
                      direction: Directionality.of(context),
                    ),
                    child: SizedBox(
                      width: page.controlSmallSize * 1.5,
                      height: page.controlSmallSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: page.preferencesThemeSwatchesPadding,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            double limit = constraints.maxWidth;
            if (limit.isFinite && options.isNotEmpty) {
              final stride = page.controlSmallSize * 1.5 + gap;
              final capacity = ((limit + gap) / stride).floor().clamp(
                1,
                options.length,
              );
              final rows = (options.length / capacity).ceil();
              limit = (options.length / rows).ceil() * stride - gap;
            }
            return Align(
              alignment: AlignmentDirectional.centerEnd,
              widthFactor: 1,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: limit),
                child: swatches,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ThemeSwatchPainter extends CustomPainter {
  const _ThemeSwatchPainter({
    required this.vars,
    required this.page,
    required this.selected,
    required this.direction,
  });

  final ThemeVariables vars;
  final ThemeVariables page;
  final bool selected;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double radius = page.controlSmallRadius.clamp(
      0.0,
      size.shortestSide / 2,
    );
    final RRect window = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius),
    );
    final Paint paint = Paint();
    if (selected) {
      final descriptor = page.controlColorOutlinedBorder;
      final Color border =
          (descriptor.normalColor ??
                  page.colorPrimary[descriptor.normalShade!]!)
              .withValues(
                alpha: descriptor.normalOpacity ?? 1,
              );
      RRect ring(double spread) => RRect.fromRectAndRadius(
        rect.inflate(spread),
        Radius.circular(radius > 0 ? radius + spread : 0),
      );
      canvas.drawRRect(
        ring(page.strokeHairline + page.strokeControl),
        paint..color = border,
      );
      canvas.drawRRect(
        ring(page.strokeHairline),
        paint..color = page.colorSurface,
      );
    }
    canvas.save();
    canvas.clipRRect(window);
    canvas.drawRect(rect, paint..color = vars.colorSurface);
    if (direction == TextDirection.rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final double rule = vars.strokeHairline;
    final double column = (size.width - rule * 2) * 0.3;
    canvas.drawRect(
      Rect.fromLTWH(rule, rule, column, size.height - rule * 2),
      paint..color = vars.colorSurfaceColumn,
    );
    canvas.drawRect(
      Rect.fromLTWH(rule + column - rule, rule, rule, size.height - rule * 2),
      paint..color = vars.colorBorderStrong,
    );
    final double left = rule + column + vars.spacing1;
    final double width = size.width - rule - vars.spacing1 - left;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, rule + vars.spacing1, width, vars.spacing05),
        Radius.circular(vars.spacingPx),
      ),
      paint..color = vars.colorContent,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          left,
          size.height - rule - vars.spacing1 - vars.spacing15,
          width * 0.6,
          vars.spacing15,
        ),
        Radius.circular(vars.spacingPx),
      ),
      paint..color = vars.colorPrimary[500]!,
    );
    canvas.restore();
    canvas.drawRRect(
      window.deflate(rule / 2),
      paint
        ..color = vars.colorBorderStrong
        ..style = PaintingStyle.stroke
        ..strokeWidth = rule,
    );
  }

  @override
  bool shouldRepaint(_ThemeSwatchPainter oldDelegate) =>
      oldDelegate.vars != vars ||
      oldDelegate.page != page ||
      oldDelegate.selected != selected ||
      oldDelegate.direction != direction;
}
