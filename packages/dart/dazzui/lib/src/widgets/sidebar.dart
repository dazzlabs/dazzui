import 'dart:math' as math;

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/widget_size.dart';
import '../foundation/widget_tint.dart';
import '../generated/theme_variables.dart';
import '../theme/theme.dart';
import 'divider.dart';
import 'icon_button.dart';
import 'popover.dart';
import 'pressable.dart';
import 'section_label.dart';
import 'skeleton.dart';
import 'text_field.dart';
import 'tooltip.dart';

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

/// Which edge of the window a [Sidebar] attaches to.
enum SidebarSide { left, right }

/// How a [Sidebar] relates visually to the window and [SidebarInset].
enum SidebarVariant {
  /// Full-height column with a hairline on its inner edge.
  sidebar,

  /// Elevated card set in from the window edge.
  floating,

  /// Column resting on the window ground with [SidebarInset] raised beside it.
  inset,
}

/// How a [Sidebar] leaves when collapsed.
enum SidebarCollapsible {
  /// Slides completely out of view (0px width, non-interactive).
  offcanvas,

  /// Compacts to the icon rail (`frameSidebarIconWidth`, 48px), keeping icon
  /// destinations interactive with tooltips.
  icon,

  /// Stays visible and cannot collapse (used for a secondary navigation column
  /// or pinned inspector column).
  none,
}

/// Row and gutter density of a [Sidebar].
enum SidebarDensity { standard, comfortable }

/// Expansion state published by [SidebarProvider].
enum SidebarExpansionState { expanded, collapsed }

/// Row height variants for [SidebarMenuButton].
enum SidebarMenuButtonSize { small, medium, large }

/// Visual selection recipes for [SidebarMenuButton].
enum SidebarMenuButtonVariant {
  filled,
  tinted,
  outlined,
  recessed,
  normal,
  plain,
}

/// Row height variants for [SidebarMenuSubButton].
enum SidebarMenuSubButtonSize { small, medium }

// ---------------------------------------------------------------------------
// Provider & Scope
// ---------------------------------------------------------------------------

/// Shared sidebar state published by [SidebarProvider], analogous to shadcn's
/// `useSidebar()` hook.
class SidebarContext {
  const SidebarContext({
    required this.open,
    required this.setOpen,
    required this.toggleSidebar,
    this.isInset = false,
  });

  final bool open;
  final ValueChanged<bool> setOpen;
  final VoidCallback toggleSidebar;
  final bool isInset;

  SidebarExpansionState get state =>
      open ? SidebarExpansionState.expanded : SidebarExpansionState.collapsed;
}

class _SidebarProviderScope extends InheritedWidget {
  const _SidebarProviderScope({
    required this.data,
    required super.child,
  });

  final SidebarContext data;

  @override
  bool updateShouldNotify(_SidebarProviderScope old) =>
      old.data.open != data.open || old.data.isInset != data.isInset;
}

class _SidebarColumnScope extends InheritedWidget {
  const _SidebarColumnScope({
    required this.side,
    required this.variant,
    required this.collapsible,
    required this.collapsed,
    required this.density,
    required super.child,
  });

  final SidebarSide side;
  final SidebarVariant variant;
  final SidebarCollapsible collapsible;
  final bool collapsed;
  final SidebarDensity density;

  bool get isIconCompact => collapsed && collapsible == SidebarCollapsible.icon;

  static _SidebarColumnScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SidebarColumnScope>();

  @override
  bool updateShouldNotify(_SidebarColumnScope old) =>
      old.side != side ||
      old.variant != variant ||
      old.collapsible != collapsible ||
      old.collapsed != collapsed ||
      old.density != density;
}

// Shared with NavItem, which can also be used outside a sidebar.
SidebarSide? sidebarIconRailSide(BuildContext context) {
  final scope = _SidebarColumnScope.maybeOf(context);
  return scope?.collapsible == SidebarCollapsible.icon ? scope?.side : null;
}

/// Window-level coordinator for a collapsible [Sidebar] and [SidebarInset].
///
/// Holds open/collapsed state (controlled or uncontrolled), binds `⌘B` /
/// `Ctrl+B`, and exposes [SidebarContext] via [SidebarProvider.of].
class SidebarProvider extends StatefulWidget {
  const SidebarProvider({
    super.key,
    this.defaultOpen = true,
    this.open,
    this.onOpenChange,
    this.inset = false,
    required this.child,
  });

  final bool defaultOpen;

  /// Controlled open state. Leave null for uncontrolled state initialized from
  /// [defaultOpen].
  final bool? open;
  final ValueChanged<bool>? onOpenChange;

  /// Set true when pairing with a `Sidebar(variant: SidebarVariant.inset)` so
  /// the provider paints the column ground and [SidebarInset] renders elevated.
  final bool inset;

  final Widget child;

  static SidebarContext of(BuildContext context) {
    final SidebarContext? data = maybeOf(context);
    assert(
      data != null,
      'SidebarProvider.of() called without a SidebarProvider.',
    );
    return data!;
  }

  static SidebarContext? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SidebarProviderScope>()?.data;

  @override
  State<SidebarProvider> createState() => _SidebarProviderState();
}

class _SidebarProviderState extends State<SidebarProvider> {
  late bool _ownOpen = widget.defaultOpen;

  bool get _open => widget.open ?? _ownOpen;

  void _setOpen(bool next) {
    if (next == _open) return;
    if (widget.open == null) {
      setState(() => _ownOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _toggle() => _setOpen(!_open);

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final SidebarContext data = SidebarContext(
      open: _open,
      setOpen: _setOpen,
      toggleSidebar: _toggle,
      isInset: widget.inset,
    );

    Widget content = _SidebarProviderScope(
      data: data,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.inset ? vars.colorSurfaceColumn : null,
        ),
        child: widget.child,
      ),
    );

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyB, meta: true): _toggle,
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): _toggle,
      },
      child: content,
    );
  }
}

// ---------------------------------------------------------------------------
// Sidebar
// ---------------------------------------------------------------------------

/// A collapsible or pinned navigation column, after shadcn's `Sidebar`.
///
/// Compose its interior using [SidebarHeader], [SidebarContent],
/// [SidebarFooter], [SidebarSeparator], [SidebarInput], and [SidebarGroup] /
/// [SidebarMenu] via [child], or pass [header]/[children] directly.
///
/// A secondary navigation column is a [Sidebar] with
/// `collapsible: SidebarCollapsible.none` (taking `frameRailWidth` and
/// `colorSurface` by default); a trailing column uses `side: SidebarSide.right`.
class Sidebar extends StatefulWidget {
  const Sidebar({
    super.key,
    this.side = SidebarSide.left,
    this.variant = SidebarVariant.sidebar,
    this.collapsible = SidebarCollapsible.offcanvas,
    this.collapsed,
    this.width,
    this.density = SidebarDensity.standard,
    this.header,
    this.footer,
    this.child,
    this.children = const <Widget>[],
  });

  final SidebarSide side;
  final SidebarVariant variant;
  final SidebarCollapsible collapsible;

  /// Explicit collapsed override. When null, follows [SidebarProvider] if
  /// present, otherwise defaults to expanded.
  final bool? collapsed;

  /// Explicit open width. Defaults to `frameSidebarWidth` (or `frameRailWidth`
  /// for left `collapsible: none`, `frameAsideWidth` for right).
  final double? width;

  final SidebarDensity density;

  /// Optional pinned header strip when using [children] shorthand.
  final Widget? header;

  /// Optional pinned footer strip when using [children] shorthand.
  final Widget? footer;

  /// Composable shadcn body (typically a [Column] of [SidebarHeader],
  /// [Expanded] [SidebarContent], and [SidebarFooter]).
  final Widget? child;

  /// Shorthand rows/groups rendered inside a scrollable body when [child] is
  /// omitted.
  final List<Widget> children;

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _initialized = false;

  bool _resolveCollapsed(BuildContext context) {
    if (widget.collapsible == SidebarCollapsible.none) return false;
    if (widget.collapsed != null) return widget.collapsed!;
    final SidebarContext? provider = SidebarProvider.maybeOf(context);
    return provider != null ? !provider.open : false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isCollapsed = _resolveCollapsed(context);
    final double target = isCollapsed ? 0 : 1;
    if (!_initialized) {
      _initialized = true;
      _sweep.value = target;
      return;
    }
    _animateTo(target);
  }

  @override
  void didUpdateWidget(Sidebar old) {
    super.didUpdateWidget(old);
    final bool isCollapsed = _resolveCollapsed(context);
    _animateTo(isCollapsed ? 0 : 1);
  }

  void _animateTo(double target) {
    if ((_sweep.value - target).abs() < 1e-6 && !_sweep.isAnimating) return;
    _sweep.duration = Theme.of(context).vars.motionDuration;
    if (target == 0) {
      _sweep.reverse();
    } else {
      _sweep.forward();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final bool isCollapsed = _resolveCollapsed(context);
    final bool isOffcanvasHidden =
        isCollapsed && widget.collapsible == SidebarCollapsible.offcanvas;
    final bool isFramed = widget.variant != SidebarVariant.sidebar;
    final double pad = isFramed ? vars.spacing2 : 0;

    final double openWidth =
        widget.width ??
        (widget.side == SidebarSide.right
            ? vars.frameAsideWidth
            : (widget.collapsible == SidebarCollapsible.none
                  ? vars.frameRailWidth
                  : vars.frameSidebarWidth));

    final double closedWidth = switch (widget.collapsible) {
      SidebarCollapsible.offcanvas => 0,
      SidebarCollapsible.icon =>
        vars.frameSidebarIconWidth + (isFramed ? vars.spacing4 : 0),
      SidebarCollapsible.none => openWidth,
    };

    final Color surface =
        widget.side == SidebarSide.left &&
            widget.collapsible == SidebarCollapsible.none
        ? (Color.lerp(vars.colorSurfaceColumn, vars.colorSurface, 0.5) ??
              vars.colorSurfaceColumn)
        : vars.colorSurfaceColumn;

    final double hairline = context.hairlineWidth;
    final double edgeReserve = widget.variant == SidebarVariant.sidebar
        ? hairline
        : (widget.variant == SidebarVariant.floating ? hairline * 2 : 0);

    final Widget body =
        widget.child ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.header != null)
              Container(
                height: vars.frameTitlebarSize,
                alignment: AlignmentDirectional.centerStart,
                padding: EdgeInsets.symmetric(
                  horizontal: vars.sidebarPaddingInline,
                ),
                child: widget.header!,
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  vertical: widget.collapsible == SidebarCollapsible.none
                      ? vars.spacing25
                      : vars.spacing2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A group already supplies its own gutter.
                    for (final child in widget.children)
                      if (child is SidebarGroup)
                        child
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: vars.sidebarPaddingInline,
                          ),
                          child: child,
                        ),
                  ],
                ),
              ),
            ),
            if (widget.footer != null)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: vars.spacing2,
                  horizontal: vars.sidebarPaddingInline,
                ),
                child: widget.footer!,
              ),
          ],
        );

    final Widget scopedBody = _SidebarColumnScope(
      side: widget.side,
      variant: widget.variant,
      collapsible: widget.collapsible,
      collapsed: isCollapsed,
      density: widget.density,
      child: body,
    );

    final AlignmentDirectional clipAlignment = widget.side == SidebarSide.left
        ? AlignmentDirectional.centerStart
        : AlignmentDirectional.centerEnd;

    return ExcludeFocus(
      excluding: isOffcanvasHidden,
      child: ExcludeSemantics(
        excluding: isOffcanvasHidden,
        child: IgnorePointer(
          ignoring: isOffcanvasHidden,
          child: AnimatedBuilder(
            animation: _sweep,
            builder: (BuildContext context, Widget? child) {
              final double t = vars.motionEasing.transform(_sweep.value);
              final double currentWidth =
                  closedWidth + (openWidth - closedWidth) * t;
              // Only the viewport moves. Measuring the content at its open
              // width keeps wrapping, scroll offsets and row heights stable.
              final double contentWidth = math.max(
                0,
                openWidth - pad * 2 - edgeReserve,
              );
              final BorderSide borderSide = BorderSide(
                color: vars.colorBorder.withValues(
                  alpha:
                      vars.colorBorder.a *
                      (widget.collapsible == SidebarCollapsible.offcanvas
                          ? t
                          : 1.0),
                ),
                width: hairline,
              );

              Widget inner = ClipRect(
                child: OverflowBox(
                  alignment: clipAlignment,
                  minWidth: contentWidth,
                  maxWidth: contentWidth,
                  child: child,
                ),
              );

              if (widget.variant == SidebarVariant.floating) {
                inner = DecoratedBox(
                  decoration: BoxDecoration(
                    color: surface,
                    border: Border.fromBorderSide(borderSide),
                    borderRadius: BorderRadius.circular(vars.radiusLarge),
                    boxShadow: vars.shadowSm,
                  ),
                  child: inner,
                );
              }

              return Container(
                width: currentWidth,
                padding: EdgeInsets.all(pad),
                decoration: widget.variant == SidebarVariant.sidebar
                    ? BoxDecoration(
                        color: surface,
                        border: widget.side == SidebarSide.left
                            ? BorderDirectional(end: borderSide)
                            : BorderDirectional(start: borderSide),
                      )
                    : const BoxDecoration(),
                child: inner,
              );
            },
            child: scopedBody,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Trigger, Rail, Inset, Structural Slots
// ---------------------------------------------------------------------------

/// Toolbar button that toggles the nearest [SidebarProvider].
class SidebarTrigger extends StatelessWidget {
  const SidebarTrigger({
    super.key,
    this.label = 'Toggle sidebar',
    this.icon,
    this.size = WidgetSize.medium,
    this.onPressed,
  });

  final String label;
  final Widget? icon;
  final WidgetSize size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final SidebarContext? provider = SidebarProvider.maybeOf(context);
    return IconButton(
      semanticsLabel: label,
      size: size,
      icon: icon ?? const Icon(FluentIcons.panel_left_20_regular),
      onPressed: () {
        onPressed?.call();
        provider?.toggleSidebar();
      },
    );
  }
}

/// Thin clickable strip along a sidebar's inner edge that toggles the nearest
/// [SidebarProvider] on click, matching shadcn's `SidebarRail`.
class SidebarRail extends StatefulWidget {
  const SidebarRail({
    super.key,
    this.label = 'Toggle sidebar',
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  State<SidebarRail> createState() => _SidebarRailState();
}

class _SidebarRailState extends State<SidebarRail> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final SidebarContext? provider = SidebarProvider.maybeOf(context);

    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            widget.onPressed?.call();
            provider?.toggleSidebar();
          },
          child: SizedBox(
            width: vars.spacing4,
            child: Center(
              child: AnimatedContainer(
                duration: vars.motionDuration,
                curve: vars.motionEasing,
                width: vars.spacing05,
                color: _hovered ? vars.colorBorder : const Color(0x00000000),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Main content container beside a [Sidebar]. Renders as an elevated rounded
/// sheet when inside an inset [SidebarProvider].
class SidebarInset extends StatelessWidget {
  const SidebarInset({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final SidebarContext? provider = SidebarProvider.maybeOf(context);
    final bool isInset = provider?.isInset ?? false;
    final bool open = provider?.open ?? true;

    if (!isInset) {
      return ColoredBox(
        color: vars.colorSurface,
        child: child,
      );
    }

    return AnimatedPadding(
      duration: vars.motionDuration,
      curve: vars.motionEasing,
      padding: EdgeInsetsDirectional.only(
        start: open ? 0 : vars.spacing2,
        top: vars.spacing2,
        end: vars.spacing2,
        bottom: vars.spacing2,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: vars.colorSurface,
          borderRadius: BorderRadius.circular(vars.radiusLarge),
          boxShadow: vars.shadowSm,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(vars.radiusLarge),
          child: child,
        ),
      ),
    );
  }
}

/// Pinned top strip of a [Sidebar], aligned to `frameTitlebarSize`.
class SidebarHeader extends StatelessWidget {
  const SidebarHeader({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);
    final bool compact = scope?.isIconCompact ?? false;

    return Container(
      constraints: BoxConstraints(minHeight: vars.frameTitlebarSize),
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsets.symmetric(
        vertical: vars.spacing2,
        horizontal: vars.sidebarPaddingInline,
      ),
      color: compact ? vars.colorSurfaceChrome : null,
      child: child,
    );
  }
}

/// Pinned bottom strip of a [Sidebar].
class SidebarFooter extends StatelessWidget {
  const SidebarFooter({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);
    final bool compact = scope?.isIconCompact ?? false;

    return Container(
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsets.symmetric(
        vertical: vars.spacing2,
        horizontal: vars.sidebarPaddingInline,
      ),
      foregroundDecoration: compact
          ? BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: vars.colorBorder,
                  width: context.hairlineWidth,
                ),
              ),
            )
          : null,
      child: child,
    );
  }
}

/// Scrollable body of a [Sidebar].
class SidebarContent extends StatelessWidget {
  const SidebarContent({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);
    final bool compact = scope?.isIconCompact ?? false;
    final bool isPinned = scope?.collapsible == SidebarCollapsible.none;
    final EdgeInsets padding = EdgeInsets.symmetric(
      vertical: isPinned ? vars.spacing25 : vars.spacing2,
    );

    final Widget column = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );

    return SingleChildScrollView(
      physics: compact ? const NeverScrollableScrollPhysics() : null,
      child: column,
    );
  }
}

/// Text field sized to the sidebar's own scale.
class SidebarInput extends StatelessWidget {
  const SidebarInput({
    super.key,
    this.controller,
    this.placeholder,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      placeholder: placeholder,
      size: WidgetSize.medium,
      enabled: enabled,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}

/// Horizontal divider inset to the sidebar's gutter.
class SidebarSeparator extends StatelessWidget {
  const SidebarSeparator({
    super.key,
    this.tone = DividerTone.normal,
  });

  final DividerTone tone;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: vars.sidebarPaddingInline),
      child: Divider(tone: tone),
    );
  }
}

// ---------------------------------------------------------------------------
// Groups
// ---------------------------------------------------------------------------

/// A labelled or unlabelled section of rows inside a [Sidebar].
///
/// Supports both shorthand (`label: 'Mailboxes'`) and composable shadcn
/// children ([SidebarGroupLabel], [SidebarGroupAction], [SidebarGroupContent]).
class SidebarGroup extends StatelessWidget {
  const SidebarGroup({
    super.key,
    this.label,
    this.action,
    required this.children,
  });

  final String? label;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);
    final bool insideContent = scope != null;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: vars.spacing15,
        horizontal: insideContent ? vars.sidebarPaddingInline : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Row(
              children: [
                Expanded(child: SidebarGroupLabel(label!)),
                if (action != null) SidebarGroupAction(child: action!),
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: vars.frameNavGap,
            children: children,
          ),
        ],
      ),
    );
  }
}

// Hidden parts keep their measured height but have no focus or semantics.
Widget _sidebarPlaceholder(bool compact, Widget child) => Visibility(
  visible: !compact,
  maintainState: true,
  maintainAnimation: true,
  maintainSize: true,
  child: child,
);

/// Section heading inside a [SidebarGroup]. Hidden when collapsed to icons.
class SidebarGroupLabel extends StatelessWidget {
  const SidebarGroupLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);

    final ThemeVariables vars = Theme.of(context).vars;
    return _sidebarPlaceholder(
      scope?.isIconCompact ?? false,
      Container(
        constraints: BoxConstraints(minHeight: vars.sidebarGroupLabelHeight),
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsets.symmetric(
          horizontal: vars.sidebarItemPaddingInline,
          vertical: vars.spacing1,
        ),
        child: SectionLabel(label, tone: SectionLabelTone.faint),
      ),
    );
  }
}

/// Trailing header action paired with a [SidebarGroupLabel].
class SidebarGroupAction extends StatelessWidget {
  const SidebarGroupAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);

    final ThemeVariables vars = Theme.of(context).vars;
    return _sidebarPlaceholder(
      scope?.isIconCompact ?? false,
      Padding(
        padding: EdgeInsetsDirectional.only(start: vars.spacing1),
        child: child,
      ),
    );
  }
}

/// Content container inside a [SidebarGroup].
class SidebarGroupContent extends StatelessWidget {
  const SidebarGroupContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

// ---------------------------------------------------------------------------
// Menus & Rows
// ---------------------------------------------------------------------------

/// Vertical stack of [SidebarMenuItem] rows.
class SidebarMenu extends StatelessWidget {
  const SidebarMenu({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: vars.frameNavGap,
      children: children,
    );
  }
}

/// Single entry inside a [SidebarMenu].
class SidebarMenuItem extends StatelessWidget {
  const SidebarMenuItem({
    super.key,
    required this.child,
    this.sub,
  });

  final Widget child;
  final Widget? sub;

  @override
  Widget build(BuildContext context) {
    if (sub == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        _sidebarPlaceholder(
          _SidebarColumnScope.maybeOf(context)?.isIconCompact ?? false,
          sub!,
        ),
      ],
    );
  }
}

/// One navigation row of a [SidebarMenu], matching shadcn's `SidebarMenuButton`.
class SidebarMenuButton extends StatefulWidget {
  const SidebarMenuButton({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.size = SidebarMenuButtonSize.medium,
    this.variant = SidebarMenuButtonVariant.filled,
    this.tint = NamedTint.primary,
    this.tooltip,
    this.badge,
    this.action,
    this.showActionOnHover = false,
    required this.onPressed,
  });

  final Widget label;
  final Widget? icon;
  final bool active;
  final SidebarMenuButtonSize size;
  final SidebarMenuButtonVariant variant;
  final NamedTint tint;
  final String? tooltip;
  final Widget? badge;
  final Widget? action;
  final bool showActionOnHover;
  final VoidCallback? onPressed;

  @override
  State<SidebarMenuButton> createState() => _SidebarMenuButtonState();
}

class _SidebarMenuButtonState extends State<SidebarMenuButton> {
  bool _rowHovered = false;

  ColorSwatch<int> _ramp(ThemeVariables vars) => switch (widget.tint) {
    NamedTint.primary => vars.colorPrimary,
    NamedTint.neutral => vars.colorNeutral,
    NamedTint.info => vars.colorInfo,
    NamedTint.success => vars.colorSuccess,
    NamedTint.warning => vars.colorWarning,
    NamedTint.danger => vars.colorDanger,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final _SidebarColumnScope? scope = _SidebarColumnScope.maybeOf(context);
    final bool compact = scope?.isIconCompact ?? false;
    final bool comfortable = scope?.density == SidebarDensity.comfortable;
    final bool trailing = sidebarIconRailSide(context) == SidebarSide.right;
    final bool enabled = widget.onPressed != null;
    final ColorSwatch<int> ramp = _ramp(vars);

    final BorderRadius radius = BorderRadius.circular(
      widget.size == SidebarMenuButtonSize.large && !compact
          ? vars.radiusLarge
          : vars.radiusSmall,
    );

    Widget button = Pressable(
      onPressed: widget.onPressed,
      enabled: enabled,
      selected: widget.active,
      borderRadius: radius,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool hovered =
            enabled &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed));

        Color? surface;
        Color? borderColor;
        Color ink = vars.colorContentNav;

        if (!enabled) {
          ink = vars.controlColorNormalContent.disabledColor!;
        } else {
          switch (widget.variant) {
            case SidebarMenuButtonVariant.filled:
              if (widget.active) {
                surface =
                    vars.tintColor(
                      'filled.surface.normal.${widget.tint.name}',
                    ) ??
                    ramp[vars.controlColorFilledSurface.normalShade!]!;
                ink =
                    vars.tintColor(
                      'filled.content.normal.${widget.tint.name}',
                    ) ??
                    vars.colorOnAccent;
              } else if (hovered) {
                surface = ramp[vars.controlColorPlainSurface.hoveredShade!]!
                    .withValues(
                      alpha: vars.controlColorPlainSurface.hoveredOpacity,
                    );
                ink = vars.colorContent;
              }
            case SidebarMenuButtonVariant.tinted:
              if (widget.active) {
                surface = ramp[vars.controlColorTintedSurface.normalShade!]!
                    .withValues(
                      alpha: vars.controlColorTintedSurface.normalOpacity,
                    );
                ink =
                    vars.tintColor(
                      'tinted.content.normal.${widget.tint.name}',
                    ) ??
                    ramp[vars.controlColorTintedContent.normalShade!]!;
              } else if (hovered) {
                surface = vars.colorSurfaceMuted;
                ink = vars.colorContent;
              }
            case SidebarMenuButtonVariant.outlined:
              if (widget.active) {
                borderColor =
                    ramp[vars.controlColorOutlinedBorder.normalShade!]!;
                ink =
                    vars.tintColor(
                      'outlined.content.normal.${widget.tint.name}',
                    ) ??
                    ramp[vars.controlColorOutlinedContent.normalShade!]!;
              } else if (hovered) {
                surface = vars.colorSurfaceMuted;
                ink = vars.colorContent;
              }
            case SidebarMenuButtonVariant.recessed:
              if (widget.active) {
                surface = vars.colorSurfaceMuted;
                ink = vars.colorContent;
              } else if (hovered) {
                surface = vars.colorSurfaceSubtle;
                ink = vars.colorContent;
              }
            case SidebarMenuButtonVariant.normal:
              surface = widget.active
                  ? vars.colorSurfaceSubtle
                  : vars.colorSurface;
              borderColor = vars.colorBorder;
              ink = widget.active ? vars.colorContent : vars.colorContentNav;
            case SidebarMenuButtonVariant.plain:
              ink =
                  vars.tintColor('plain.content.normal.${widget.tint.name}') ??
                  ramp[vars.controlColorPlainContent.normalShade!]!;
              if (hovered) {
                surface = ramp[vars.controlColorPlainSurface.hoveredShade!]!
                    .withValues(
                      alpha: vars.controlColorPlainSurface.hoveredOpacity,
                    );
              }
          }
        }

        final bool actionVisible =
            widget.action != null && (!widget.showActionOnHover || _rowHovered);
        final bool showBadge =
            widget.badge != null &&
            !(widget.showActionOnHover && actionVisible);
        final double padVertical =
            comfortable && widget.size == SidebarMenuButtonSize.medium
            ? 0
            : (widget.size == SidebarMenuButtonSize.small
                  ? vars.menuItemPadding
                  : vars.spacing2);
        final double padHorizontal = vars.sidebarItemPaddingInline;
        final double endPadding =
            !compact && (widget.badge != null || widget.action != null)
            ? vars.spacing1
            : padHorizontal;
        final double? minHeight = widget.size == SidebarMenuButtonSize.large
            ? vars.spacing12
            : (comfortable && widget.size == SidebarMenuButtonSize.medium
                  ? vars.iconMedium + vars.spacing2 * 2
                  : null);

        return AnimatedContainer(
          duration: vars.motionDuration,
          curve: vars.motionEasing,
          constraints: minHeight != null
              ? BoxConstraints(minHeight: minHeight)
              : null,
          padding: EdgeInsetsDirectional.only(
            start: trailing ? endPadding : padHorizontal,
            end: trailing ? padHorizontal : endPadding,
            top: padVertical,
            bottom: padVertical,
          ),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: radius,
          ),
          foregroundDecoration: borderColor == null
              ? null
              : BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: borderColor,
                    width: context.hairlineWidth,
                  ),
                ),
          child: IconTheme(
            data: IconThemeData(color: ink, size: vars.iconMedium),
            child: DefaultTextStyle(
              style: vars.labelMedium.copyWith(
                color: ink,
                fontWeight: widget.variant == SidebarMenuButtonVariant.plain
                    ? vars.labelMedium.fontWeight
                    : FontWeight.w500,
                height: 1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: SizedBox(
                height: vars.labelMedium.fontSize,
                child: Row(
                  textDirection: trailing
                      ? (Directionality.of(context) == TextDirection.ltr
                            ? TextDirection.rtl
                            : TextDirection.ltr)
                      : null,
                  spacing: vars.spacing15,
                  children: [
                    if (widget.icon != null)
                      SizedBox(
                        width: vars.iconMedium,
                        height: vars.labelMedium.fontSize,
                        child: OverflowBox(
                          maxHeight: vars.iconMedium,
                          child: widget.icon!,
                        ),
                      ),
                    if (!compact || widget.icon == null)
                      Expanded(child: widget.label),
                    if (!compact && showBadge)
                      OverflowBox(
                        fit: OverflowBoxFit.deferToChild,
                        maxHeight: double.infinity,
                        child: widget.badge!,
                      ),
                    if (!compact && actionVisible)
                      OverflowBox(
                        fit: OverflowBoxFit.deferToChild,
                        maxHeight: double.infinity,
                        child: widget.action!,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (widget.action != null && widget.showActionOnHover) {
      button = MouseRegion(
        onEnter: (_) => setState(() => _rowHovered = true),
        onExit: (_) => setState(() => _rowHovered = false),
        child: button,
      );
    }

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      button = Tooltip(
        enabled: compact,
        label: widget.tooltip!,
        side: trailing ? PopoverSide.left : PopoverSide.right,
        delay: Duration.zero,
        child: button,
      );
    }

    return Align(
      alignment: trailing
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: SizedBox(
        width: compact
            ? vars.iconMedium + 2 * vars.sidebarItemPaddingInline
            : double.infinity,
        child: button,
      ),
    );
  }
}

/// Trailing inline action button inside a [SidebarMenuButton].
class SidebarMenuAction extends StatelessWidget {
  const SidebarMenuAction({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool compact =
        _SidebarColumnScope.maybeOf(context)?.isIconCompact ?? false;
    if (compact) return const SizedBox.shrink();
    return child;
  }
}

/// A count at the trailing edge of a sidebar menu row.
///
/// Inherits the row's ink, including its selected and hovered states.
class SidebarMenuBadge extends StatelessWidget {
  const SidebarMenuBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool compact =
        _SidebarColumnScope.maybeOf(context)?.isIconCompact ?? false;
    if (compact) return const SizedBox.shrink();

    final ThemeVariables vars = Theme.of(context).vars;
    return Container(
      constraints: BoxConstraints(minWidth: vars.spacing5),
      height: vars.spacing5,
      padding: EdgeInsets.symmetric(horizontal: vars.spacing1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(vars.radiusSmall),
      ),
      child: DefaultTextStyle.merge(
        style: vars.captionSmall.copyWith(
          color: DefaultTextStyle.of(context).style.color,
          fontWeight: vars.labelMedium.fontWeight,
          height: vars.spacing5 / vars.captionSmall.fontSize!,
        ),
        child: Center(widthFactor: 1, child: child),
      ),
    );
  }
}

/// Nested rows indented under a [SidebarMenuItem] behind a hairline.
class SidebarMenuSub extends StatelessWidget {
  const SidebarMenuSub({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bool compact =
        _SidebarColumnScope.maybeOf(context)?.isIconCompact ?? false;

    final ThemeVariables vars = Theme.of(context).vars;
    return _sidebarPlaceholder(
      compact,
      Padding(
        padding: EdgeInsets.symmetric(horizontal: vars.spacing35),
        child: Container(
          padding: EdgeInsetsDirectional.only(
            start: vars.sidebarItemPaddingInline,
            top: vars.spacing05,
            bottom: vars.spacing05,
          ),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(
                color: vars.colorBorder,
                width: context.hairlineWidth,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: vars.frameNavGap,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Single entry inside a [SidebarMenuSub].
class SidebarMenuSubItem extends StatelessWidget {
  const SidebarMenuSubItem({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Nested navigation row inside a [SidebarMenuSub].
class SidebarMenuSubButton extends StatelessWidget {
  const SidebarMenuSubButton({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.size = SidebarMenuSubButtonSize.medium,
    this.variant = SidebarMenuButtonVariant.filled,
    this.tint = NamedTint.primary,
    required this.onPressed,
  });

  final Widget label;
  final Widget? icon;
  final bool active;
  final SidebarMenuSubButtonSize size;
  final SidebarMenuButtonVariant variant;
  final NamedTint tint;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SidebarMenuButton(
      label: label,
      icon: icon,
      active: active,
      size: size == SidebarMenuSubButtonSize.medium
          ? SidebarMenuButtonSize.medium
          : SidebarMenuButtonSize.small,
      variant: variant,
      tint: tint,
      onPressed: onPressed,
    );
  }
}

/// Loading placeholder for a sidebar menu row.
class SidebarMenuSkeleton extends StatelessWidget {
  const SidebarMenuSkeleton({
    super.key,
    this.showIcon = false,
    this.barWidth,
  });

  final bool showIcon;
  final double? barWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeVariables vars = Theme.of(context).vars;
    final bool compact =
        _SidebarColumnScope.maybeOf(context)?.isIconCompact ?? false;

    final bool trailing = sidebarIconRailSide(context) == SidebarSide.right;
    return Container(
      height: vars.controlMediumSize,
      padding: EdgeInsets.symmetric(horizontal: vars.sidebarItemPaddingInline),
      alignment: trailing
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        textDirection: trailing
            ? (Directionality.of(context) == TextDirection.ltr
                  ? TextDirection.rtl
                  : TextDirection.ltr)
            : null,
        spacing: vars.spacing15,
        children: [
          if (showIcon)
            Skeleton(
              shape: SkeletonShape.rect,
              width: vars.iconMedium,
              height: vars.iconMedium,
            ),
          if (!compact)
            barWidth != null
                ? Skeleton(shape: SkeletonShape.text, width: barWidth)
                : const Expanded(child: Skeleton(shape: SkeletonShape.text)),
        ],
      ),
    );
  }
}
