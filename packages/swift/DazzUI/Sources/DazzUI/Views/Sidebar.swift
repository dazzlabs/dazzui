import SwiftUI

/// How far the divider may travel. Below the floor the labels stop fitting
/// their rows; above the ceiling the sidebar starts competing with the pane it
/// is meant to serve.
///
/// These are behaviour rather than design: the React component hard-codes them
/// in the module too, because the token graph has no role for the reach of a
/// drag.
public let sidebarMinimumWidth: CGFloat = 150
public let sidebarMaximumWidth: CGFloat = 320

/// Drag this far past the floor and the sidebar collapses instead of
/// shrinking. A desktop divider does this, and it is the only way to close a
/// sidebar without going back to the toolbar button.
private let collapseSlop: CGFloat = 32

/// Arrow keys walk the divider; shift makes the step a coarse one.
private let keyStep: CGFloat = 8
private let coarseKeyStep: CGFloat = 32

/// The separator lights up under the pointer and goes solid while dragging.
private let resizerHintOpacity: Double = 0.6

// MARK: - Enums

/// Which side of the window a ``Sidebar`` attaches to.
public enum SidebarSide: String, CaseIterable, Sendable {
  case left
  case right
}

/// How a ``Sidebar`` relates visually to the window and ``SidebarInset``.
public enum SidebarVariant: String, CaseIterable, Sendable {
  /// Full-height column with a hairline on its inner edge.
  case sidebar
  /// Elevated card set in from the window edge.
  case floating
  /// Column resting on the window ground with ``SidebarInset`` raised beside it.
  case inset
}

/// How a ``Sidebar`` collapses when closed.
public enum SidebarCollapsible: String, CaseIterable, Sendable {
  /// Slides completely out of view (0pt width, non-interactive).
  case offcanvas
  /// Collapses to the compact icon rail (`frameSidebarIconWidth`, 48pt),
  /// keeping navigation icons interactive with tooltips.
  case icon
  /// Stays visible and cannot collapse (used for a secondary navigation column
  /// or pinned inspector column).
  case none
}

/// How tightly a ``Sidebar`` packs its rows and gutters.
public enum SidebarDensity: String, CaseIterable, Sendable {
  case `default`
  case comfortable
}

/// Expanded or collapsed state of a ``SidebarProvider``.
public enum SidebarState: String, CaseIterable, Sendable {
  case expanded
  case collapsed
}

// MARK: - Context & Environment

/// Shared state published by ``SidebarProvider``, analogous to shadcn's
/// `useSidebar()` hook. Read it via `@Environment(\.sidebar)`.
public struct SidebarContext: Sendable {
  public var open: Bool
  public var state: SidebarState { open ? .expanded : .collapsed }
  public var setOpen: @Sendable @MainActor (Bool) -> Void
  public var toggleSidebar: @Sendable @MainActor () -> Void
  public var isInset: Bool
  var isProvided: Bool

  public init(
    open: Bool = true,
    isInset: Bool = false,
    setOpen: @escaping @Sendable @MainActor (Bool) -> Void = { _ in },
    toggleSidebar: @escaping @Sendable @MainActor () -> Void = {}
  ) {
    self.open = open
    self.isInset = isInset
    self.setOpen = setOpen
    self.toggleSidebar = toggleSidebar
    self.isProvided = true
  }

  static let unprovided = SidebarContext(
    open: true,
    isInset: false,
    isProvided: false,
    setOpen: { _ in },
    toggleSidebar: {}
  )

  init(
    open: Bool,
    isInset: Bool,
    isProvided: Bool,
    setOpen: @escaping @Sendable @MainActor (Bool) -> Void,
    toggleSidebar: @escaping @Sendable @MainActor () -> Void
  ) {
    self.open = open
    self.isInset = isInset
    self.isProvided = isProvided
    self.setOpen = setOpen
    self.toggleSidebar = toggleSidebar
  }
}

private struct SidebarContextKey: EnvironmentKey {
  static let defaultValue = SidebarContext.unprovided
}

private struct SidebarSideKey: EnvironmentKey {
  static let defaultValue: SidebarSide = .left
}

private struct SidebarVariantKey: EnvironmentKey {
  static let defaultValue: SidebarVariant = .sidebar
}

private struct SidebarCollapsedKey: EnvironmentKey {
  static let defaultValue = false
}

private struct SidebarCollapsibleKey: EnvironmentKey {
  static let defaultValue: SidebarCollapsible = .offcanvas
}

private struct SidebarDensityKey: EnvironmentKey {
  static let defaultValue: SidebarDensity = .default
}

private struct SidebarUsesInsetPreferenceKey: PreferenceKey {
  static let defaultValue = false
  static func reduce(value: inout Bool, nextValue: () -> Bool) {
    value = value || nextValue()
  }
}

public extension EnvironmentValues {
  /// The nearest ``SidebarProvider`` context (`useSidebar()`).
  var sidebar: SidebarContext {
    get { self[SidebarContextKey.self] }
    set { self[SidebarContextKey.self] = newValue }
  }

  /// Side of the enclosing ``Sidebar``.
  var sidebarSide: SidebarSide {
    get { self[SidebarSideKey.self] }
    set { self[SidebarSideKey.self] = newValue }
  }

  /// Visual variant of the enclosing ``Sidebar``.
  var sidebarVariant: SidebarVariant {
    get { self[SidebarVariantKey.self] }
    set { self[SidebarVariantKey.self] = newValue }
  }

  /// Whether the enclosing ``Sidebar`` is currently collapsed.
  var sidebarCollapsed: Bool {
    get { self[SidebarCollapsedKey.self] }
    set { self[SidebarCollapsedKey.self] = newValue }
  }

  /// Collapse mode of the enclosing ``Sidebar``.
  var sidebarCollapsible: SidebarCollapsible {
    get { self[SidebarCollapsibleKey.self] }
    set { self[SidebarCollapsibleKey.self] = newValue }
  }

  /// Row and gutter density of the enclosing ``Sidebar``.
  var sidebarDensity: SidebarDensity {
    get { self[SidebarDensityKey.self] }
    set { self[SidebarDensityKey.self] = newValue }
  }
}

// MARK: - SidebarProvider

/// The window row coordinating a collapsible ``Sidebar`` and ``SidebarInset``.
///
/// Holds open/collapsed state (controlled or uncontrolled), binds `⌘B` on
/// macOS, and supplies ``SidebarContext`` through `@Environment(\.sidebar)`.
public struct SidebarProvider<Content: View>: View {
  public var defaultOpen: Bool
  public var open: Binding<Bool>?
  public var onOpenChange: ((Bool) -> Void)?
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @State private var ownOpen: Bool
  @State private var usesInset = false

  public init(
    defaultOpen: Bool = true,
    open: Binding<Bool>? = nil,
    onOpenChange: ((Bool) -> Void)? = nil,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.defaultOpen = defaultOpen
    self.open = open
    self.onOpenChange = onOpenChange
    self.content = content
    self._ownOpen = State(initialValue: defaultOpen)
  }

  private var isOpen: Bool {
    open?.wrappedValue ?? ownOpen
  }

  private func updateOpen(_ next: Bool) {
    guard next != isOpen else { return }
    let motion = theme.vars.motion
    withAnimation(motion) {
      if let open {
        open.wrappedValue = next
      } else {
        ownOpen = next
      }
    }
    onOpenChange?(next)
  }

  public var body: some View {
    let vars = theme.vars
    let currentOpen = isOpen
    let context = SidebarContext(
      open: currentOpen,
      isInset: usesInset,
      isProvided: true,
      setOpen: { next in updateOpen(next) },
      toggleSidebar: { updateOpen(!currentOpen) }
    )

    HStack(spacing: 0) {
      content()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background(usesInset ? vars.colorSurfaceColumn : .clear)
    .environment(\.sidebar, context)
    .onPreferenceChange(SidebarUsesInsetPreferenceKey.self) { next in
      if usesInset != next { usesInset = next }
    }
    #if os(macOS)
      .background {
        SwiftUI.Button("") { updateOpen(!currentOpen) }
          .keyboardShortcut("b", modifiers: .command)
          .hidden()
      }
    #endif
  }
}

// MARK: - Sidebar

/// A collapsible or pinned navigation column, after shadcn's `Sidebar`.
///
/// Compose its interior with ``SidebarHeader``, ``SidebarContent``,
/// ``SidebarFooter``, ``SidebarSeparator``, ``SidebarInput``, and
/// ``SidebarGroup`` / ``SidebarMenu``, or pass a unified top `header` slot
/// that aligns with ``WindowToolbar`` on Windows / Linux and preserves
/// uninterrupted macOS traffic-light clearance when collapsed to its icon rail.
///
/// A secondary navigation column is a ``Sidebar`` with `collapsible: .none`
/// (taking `frameRailWidth` and `railSurface` by default); a trailing column
/// uses `side: .right`.
public struct Sidebar<Header: View, Content: View>: View {
  public var side: SidebarSide
  public var variant: SidebarVariant
  public var collapsible: SidebarCollapsible
  /// Explicit collapsed override. When `nil`, follows ``SidebarProvider`` if
  /// present, or stays expanded when used standalone.
  public var collapsed: Bool?
  public var density: SidebarDensity
  /// Let the inner edge separator be dragged to resize the column.
  public var resizable: Bool
  /// Controlled width. Leave `nil` and the sidebar manages its own width.
  public var width: Binding<CGFloat>?
  /// Starting width for the uncontrolled case; defaults to the frame token for
  /// this `side` and `collapsible` mode.
  public var defaultWidth: CGFloat?
  public var minWidth: CGFloat
  public var maxWidth: CGFloat
  /// Called when a drag past `minWidth` collapses the column. When `nil` and
  /// inside a ``SidebarProvider``, closes the provider.
  public var onCollapse: (() -> Void)?
  /// Accessible name for the resize handle.
  public var resizeLabel: String
  public var tint: Tint
  /// Optional explicit height for the unified ``header`` band. Defaults to
  /// `theme.vars.frameTitlebarSize` so the sidebar header aligns with an
  /// adjacent ``WindowTitlebar`` or ``WindowToolbar``.
  public var headerHeight: CGFloat?
  /// Enables native window drag and double-click behaviour on the unified
  /// ``header`` band.
  public var headerDraggable: Bool
  /// Controls the bottom hairline below the unified ``header`` band. When
  /// `nil`, draws the divider on non-macOS hosts and on macOS's collapsed
  /// continuous traffic-light header strip.
  public var headerDivider: Bool?
  /// Reserves a continuous chrome band across the top of a collapsed leading
  /// `.sidebar` on macOS so overhanging traffic lights are never clipped or
  /// split by a vertical border.
  public var reservesTrafficLightClearance: Bool
  /// Optional pinned top header slot coordinated with window chrome.
  public var header: (() -> Header)?
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebar) private var provider
  @State private var ownWidth: CGFloat?

  public init(
    side: SidebarSide = .left,
    variant: SidebarVariant = .sidebar,
    collapsible: SidebarCollapsible = .offcanvas,
    collapsed: Bool? = nil,
    density: SidebarDensity = .default,
    resizable: Bool = false,
    width: Binding<CGFloat>? = nil,
    defaultWidth: CGFloat? = nil,
    minWidth: CGFloat = sidebarMinimumWidth,
    maxWidth: CGFloat = sidebarMaximumWidth,
    onCollapse: (() -> Void)? = nil,
    resizeLabel: String = "Resize sidebar",
    tint: Tint = .primary,
    headerHeight: CGFloat? = nil,
    headerDraggable: Bool = true,
    headerDivider: Bool? = nil,
    reservesTrafficLightClearance: Bool = true,
    @ViewBuilder header: @escaping () -> Header,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(
      side: side,
      variant: variant,
      collapsible: collapsible,
      collapsed: collapsed,
      density: density,
      resizable: resizable,
      width: width,
      defaultWidth: defaultWidth,
      minWidth: minWidth,
      maxWidth: maxWidth,
      onCollapse: onCollapse,
      resizeLabel: resizeLabel,
      tint: tint,
      headerHeight: headerHeight,
      headerDraggable: headerDraggable,
      headerDivider: headerDivider,
      reservesTrafficLightClearance: reservesTrafficLightClearance,
      headerBuilder: header,
      content: content
    )
  }

  init(
    side: SidebarSide,
    variant: SidebarVariant,
    collapsible: SidebarCollapsible,
    collapsed: Bool?,
    density: SidebarDensity,
    resizable: Bool,
    width: Binding<CGFloat>?,
    defaultWidth: CGFloat?,
    minWidth: CGFloat,
    maxWidth: CGFloat,
    onCollapse: (() -> Void)?,
    resizeLabel: String,
    tint: Tint,
    headerHeight: CGFloat?,
    headerDraggable: Bool,
    headerDivider: Bool?,
    reservesTrafficLightClearance: Bool,
    headerBuilder: (() -> Header)?,
    content: @escaping () -> Content
  ) {
    self.side = side
    self.variant = variant
    self.collapsible = collapsible
    self.collapsed = collapsed
    self.density = density
    self.resizable = resizable
    self.width = width
    self.defaultWidth = defaultWidth
    self.minWidth = minWidth
    self.maxWidth = maxWidth
    self.onCollapse = onCollapse
    self.resizeLabel = resizeLabel
    self.tint = tint
    self.headerHeight = headerHeight
    self.headerDraggable = headerDraggable
    self.headerDivider = headerDivider
    self.reservesTrafficLightClearance = reservesTrafficLightClearance
    self.header = headerBuilder
    self.content = content
  }

  internal struct HeaderLayout: Equatable {
    let height: CGFloat
    let usesContinuousTrafficLightBand: Bool
    let showsHeaderContent: Bool
    let showsBottomDivider: Bool
    let leadingPadding: CGFloat
    let trailingPadding: CGFloat
  }

  internal static func resolveHeaderLayout(
    hasTrafficLights: Bool,
    side: SidebarSide,
    variant: SidebarVariant,
    isIconCompact: Bool,
    reservesTrafficLightClearance: Bool,
    explicitHeight: CGFloat?,
    defaultTitlebarHeight: CGFloat,
    iconRailWidth: CGFloat,
    hairline: CGFloat,
    expandedHorizontalPadding: CGFloat,
    compactTrailingPadding: CGFloat,
    iconContentWidth: CGFloat,
    headerDivider: Bool?
  ) -> HeaderLayout {
    let height: CGFloat
    if let explicitHeight, explicitHeight.isFinite, explicitHeight > 0 {
      height = explicitHeight
    } else {
      height = defaultTitlebarHeight
    }
    let usesContinuousTrafficLightBand =
      hasTrafficLights
      && side == .left
      && variant == .sidebar
      && isIconCompact
      && reservesTrafficLightClearance
    let showsHeaderContent = !usesContinuousTrafficLightBand
    let showsBottomDivider = headerDivider ?? (!hasTrafficLights || usesContinuousTrafficLightBand)
    let leadingPadding: CGFloat
    let trailingPadding: CGFloat
    if hasTrafficLights {
      leadingPadding = isIconCompact ? compactTrailingPadding : expandedHorizontalPadding
      trailingPadding = isIconCompact ? compactTrailingPadding : expandedHorizontalPadding
    } else {
      let brandInset = max(0, (iconRailWidth - hairline - iconContentWidth) / 2)
      leadingPadding = brandInset
      trailingPadding = isIconCompact ? brandInset : compactTrailingPadding
    }
    return HeaderLayout(
      height: height,
      usesContinuousTrafficLightBand: usesContinuousTrafficLightBand,
      showsHeaderContent: showsHeaderContent,
      showsBottomDivider: showsBottomDivider,
      leadingPadding: leadingPadding,
      trailingPadding: trailingPadding
    )
  }

  private var isCollapsed: Bool {
    guard collapsible != .none else { return false }
    if let collapsed { return collapsed }
    return provider.isProvided ? !provider.open : false
  }

  private var isOffcanvasHidden: Bool {
    isCollapsed && collapsible == .offcanvas
  }

  private var isIconCompact: Bool {
    isCollapsed && collapsible == .icon
  }

  private var isFramed: Bool {
    variant != .sidebar
  }

  private var resolvedWidth: CGFloat {
    width?.wrappedValue ?? ownWidth ?? naturalWidth
  }

  private var naturalWidth: CGFloat {
    if let defaultWidth { return defaultWidth }
    let vars = theme.vars
    if side == .right { return vars.frameAsideWidth }
    if collapsible == .none { return vars.frameRailWidth }
    return vars.frameSidebarWidth
  }

  private var surfaceColor: Color {
    let vars = theme.vars
    if side == .left && collapsible == .none {
      return vars.railSurface
    }
    return vars.colorSurfaceColumn
  }

  private var innerEdge: Edge {
    side == .left ? .trailing : .leading
  }

  private var innerAlignment: Alignment {
    side == .left ? .trailing : .leading
  }

  private var outerAlignment: Alignment {
    side == .left ? .leading : .trailing
  }

  private func commit(_ next: CGFloat) {
    guard next != resolvedWidth else { return }
    if let width {
      width.wrappedValue = next
    } else {
      ownWidth = next
    }
  }

  private var effectiveCollapseHandler: (() -> Void)? {
    guard collapsible != .none else { return nil }
    if let onCollapse { return onCollapse }
    if provider.isProvided {
      return { provider.setOpen(false) }
    }
    return nil
  }

  public var body: some View {
    let vars = theme.vars
    let hairline = vars.strokeHairline
    let pad = isFramed ? vars.spacing2 : 0
    let iconTarget = vars.frameSidebarIconWidth + (isFramed ? vars.spacing4 : 0)
    let targetWidth: CGFloat =
      isOffcanvasHidden ? 0 : (isIconCompact ? iconTarget : resolvedWidth)
    let innerEdgeInset =
      variant == .sidebar ? hairline : (variant == .floating ? hairline * 2 : 0)
    let innerWidth = max(0, (isIconCompact ? iconTarget : resolvedWidth) - pad * 2)

    let headerLayout = header.map { _ in
      Self.resolveHeaderLayout(
        hasTrafficLights: WindowChromeMetrics.platformTrafficLightClearance > 0,
        side: side,
        variant: variant,
        isIconCompact: isIconCompact,
        reservesTrafficLightClearance: reservesTrafficLightClearance,
        explicitHeight: headerHeight,
        defaultTitlebarHeight: vars.frameTitlebarSize,
        iconRailWidth: vars.frameSidebarIconWidth,
        hairline: hairline,
        expandedHorizontalPadding: vars.spacing4,
        compactTrailingPadding: vars.spacing2,
        iconContentWidth: vars.spacing5,
        headerDivider: headerDivider
      )
    }

    let bodyStack = VStack(alignment: .leading, spacing: 0) {
      content()
    }
    // Animate the viewport alone. Rows, headings and the scroll view
    // keep their expanded proposal throughout an icon collapse.
    .frame(width: max(0, resolvedWidth - pad * 2 - innerEdgeInset), alignment: outerAlignment)
    .frame(maxHeight: .infinity, alignment: .top)

    let innerStack = VStack(alignment: .leading, spacing: 0) {
      if let header, let headerLayout {
        if headerLayout.usesContinuousTrafficLightBand {
          Color.clear
            .frame(height: headerLayout.height)
        } else {
          let strip = HStack(spacing: 0) {
            header()
          }
          .padding(.leading, headerLayout.leadingPadding)
          .padding(.trailing, headerLayout.trailingPadding)
          .frame(maxWidth: .infinity, alignment: .leading)
          .frame(height: headerLayout.height)

          Group {
            if headerDraggable {
              strip.windowDragRegion()
            } else {
              strip
            }
          }
          .rule(
            headerLayout.showsBottomDivider ? vars.colorBorder : .clear,
            edge: .bottom,
            width: hairline
          )
          .frame(
            width: max(0, innerWidth - innerEdgeInset),
            alignment: outerAlignment
          )
          .clipped()
        }
      }
      bodyStack
    }
    // The floating border is an overlay here. Reserve the same space
    // inside it as the border-box on the web, including the outer edge.
    .padding(.vertical, variant == .floating ? hairline : 0)
    .padding(side == .left ? .trailing : .leading, variant == .sidebar ? hairline : 0)
    .frame(width: innerWidth, alignment: outerAlignment)
    .environment(\.sidebarSide, side)
    .environment(\.sidebarVariant, variant)
    .environment(\.sidebarCollapsed, isCollapsed)
    .environment(\.sidebarCollapsible, collapsible)
    .environment(\.sidebarDensity, density)

    let framedColumn: AnyView = {
      switch variant {
      case .sidebar:
        return AnyView(
          innerStack
            .background(surfaceColor)
            .rule(vars.colorBorder, edge: innerEdge, width: hairline)
            .overlay(alignment: .top) {
              if let headerLayout, headerLayout.usesContinuousTrafficLightBand {
                let band = vars.colorSurfaceChrome
                  .frame(height: headerLayout.height)
                  .rule(
                    headerLayout.showsBottomDivider ? vars.colorBorder : .clear,
                    edge: .bottom,
                    width: hairline
                  )
                if headerDraggable {
                  band.windowDragRegion()
                } else {
                  band
                }
              }
            }
        )
      case .floating:
        return AnyView(
          innerStack
            .background(surfaceColor)
            .clipShape(RoundedRectangle(cornerRadius: vars.radiusLarge, style: .circular))
            .border(vars.colorBorder, width: hairline, cornerRadius: vars.radiusLarge)
            .tokenShadow(vars.shadowSm)
            .padding(pad)
        )
      case .inset:
        return AnyView(
          innerStack
            .padding(pad)
        )
      }
    }()

    framedColumn
      .frame(width: targetWidth, alignment: outerAlignment)
      .clipped()
      .overlay(alignment: innerAlignment) {
        if resizable && !isCollapsed {
          SidebarResizer(
            vars: vars,
            side: side,
            tint: tint,
            minWidth: minWidth,
            maxWidth: maxWidth,
            naturalWidth: naturalWidth,
            resolvedWidth: resolvedWidth,
            resizeLabel: resizeLabel,
            onCollapse: effectiveCollapseHandler,
            commit: commit
          )
        }
      }
      .allowsHitTesting(!isOffcanvasHidden)
      .accessibilityHidden(isOffcanvasHidden)
      .preference(key: SidebarUsesInsetPreferenceKey.self, value: variant == .inset)
  }
}

public extension Sidebar where Header == EmptyView {
  /// A sidebar without a pinned top chrome header band (compose interior
  /// sections directly inside `content`).
  init(
    side: SidebarSide = .left,
    variant: SidebarVariant = .sidebar,
    collapsible: SidebarCollapsible = .offcanvas,
    collapsed: Bool? = nil,
    density: SidebarDensity = .default,
    resizable: Bool = false,
    width: Binding<CGFloat>? = nil,
    defaultWidth: CGFloat? = nil,
    minWidth: CGFloat = sidebarMinimumWidth,
    maxWidth: CGFloat = sidebarMaximumWidth,
    onCollapse: (() -> Void)? = nil,
    resizeLabel: String = "Resize sidebar",
    tint: Tint = .primary,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(
      side: side,
      variant: variant,
      collapsible: collapsible,
      collapsed: collapsed,
      density: density,
      resizable: resizable,
      width: width,
      defaultWidth: defaultWidth,
      minWidth: minWidth,
      maxWidth: maxWidth,
      onCollapse: onCollapse,
      resizeLabel: resizeLabel,
      tint: tint,
      headerHeight: nil,
      headerDraggable: true,
      headerDivider: nil,
      reservesTrafficLightClearance: true,
      headerBuilder: nil,
      content: content
    )
  }
}

// MARK: - SidebarTrigger

/// The toolbar button that toggles the nearest ``SidebarProvider``.
public struct SidebarTrigger<IconContent: View>: View {
  public var label: String
  public var size: ControlSize
  public var variant: ControlVariant
  public var tint: Tint
  public var action: (() -> Void)?
  @ViewBuilder public var icon: () -> IconContent

  @Environment(\.sidebar) private var sidebar

  public init(
    label: String = "Toggle sidebar",
    size: ControlSize = .medium,
    variant: ControlVariant = .plain,
    tint: Tint = .neutral,
    action: (() -> Void)? = nil,
    @ViewBuilder icon: @escaping () -> IconContent
  ) {
    self.label = label
    self.size = size
    self.variant = variant
    self.tint = tint
    self.action = action
    self.icon = icon
  }

  public var body: some View {
    IconButton(
      label: label,
      size: size,
      variant: variant,
      tint: tint,
      action: {
        action?()
        sidebar.toggleSidebar()
      }
    ) {
      icon()
    }
    .accessibilityValue(Text(sidebar.open ? "Expanded" : "Collapsed"))
  }
}

public extension SidebarTrigger where IconContent == Icon {
  /// A sidebar trigger with the default panel-left glyph.
  init(
    label: String = "Toggle sidebar",
    size: ControlSize = .medium,
    variant: ControlVariant = .plain,
    tint: Tint = .neutral,
    action: (() -> Void)? = nil
  ) {
    self.init(
      label: label,
      size: size,
      variant: variant,
      tint: tint,
      action: action,
      icon: { Icon(.panelLeft) }
    )
  }
}

// MARK: - SidebarRail

/// Thin clickable edge strip that toggles the nearest ``SidebarProvider`` on
/// click, matching shadcn's `SidebarRail`.
public struct SidebarRail: View {
  public var label: String

  @Environment(\.theme) private var theme
  @Environment(\.sidebar) private var sidebar
  @State private var hovering = false

  public init(label: String = "Toggle sidebar") {
    self.label = label
  }

  public var body: some View {
    let vars = theme.vars
    Color.clear
      .frame(width: vars.spacing4)
      .frame(maxHeight: .infinity)
      .contentShape(Rectangle())
      .overlay {
        Rectangle()
          .fill(hovering ? vars.colorBorder : .clear)
          .frame(width: vars.spacing05)
          .animation(vars.motion, value: hovering)
      }
      .onTapGesture {
        sidebar.toggleSidebar()
      }
      .onHover { hovering = $0 }
      .resizeCursor(horizontal: true, active: hovering)
      .onDisappear {
        hovering = false
      }
      .accessibilityLabel(label)
      .accessibilityAddTraits(.isButton)
  }
}

// MARK: - SidebarInset

/// Main content container sitting beside a ``Sidebar``.
///
/// When paired with a `Sidebar(variant: .inset)` inside a ``SidebarProvider``,
/// draws as the elevated rounded sheet over the sidebar ground.
public struct SidebarInset<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebar) private var sidebar

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    let sheet = VStack(alignment: .leading, spacing: 0) {
      content()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(vars.colorSurface)

    if sidebar.isInset {
      sheet
        .clipShape(RoundedRectangle(cornerRadius: vars.radiusLarge, style: .circular))
        .tokenShadow(vars.shadowSm)
        .padding(.vertical, vars.spacing2)
        .padding(.trailing, vars.spacing2)
        .padding(.leading, sidebar.open ? 0 : vars.spacing2)
    } else {
      sheet
    }
  }
}

// MARK: - SidebarHeader / SidebarFooter / SidebarContent / SidebarInput / SidebarSeparator

/// Pinned top strip of a ``Sidebar``, held at the titlebar height so it aligns
/// with the toolbar beside it.
public struct SidebarHeader<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebarCollapsed) private var sidebarCollapsed
  @Environment(\.sidebarCollapsible) private var sidebarCollapsible

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  private var isIconCompact: Bool {
    sidebarCollapsed && sidebarCollapsible == .icon
  }

  public var body: some View {
    let vars = theme.vars

    VStack(alignment: .leading, spacing: vars.spacing2) {
      content()
    }
    .frame(
      maxWidth: .infinity,
      minHeight: vars.frameTitlebarSize,
      alignment: .leading
    )
    .padding(.vertical, vars.spacing2)
    .padding(.horizontal, vars.sidebarPaddingInline)
    .background(isIconCompact ? vars.colorSurfaceChrome : .clear)
  }
}

/// Pinned bottom strip of a ``Sidebar``.
public struct SidebarFooter<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebarCollapsed) private var sidebarCollapsed
  @Environment(\.sidebarCollapsible) private var sidebarCollapsible

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  private var isIconCompact: Bool {
    sidebarCollapsed && sidebarCollapsible == .icon
  }

  public var body: some View {
    let vars = theme.vars

    VStack(alignment: .leading, spacing: vars.spacing2) {
      content()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .fixedSize(horizontal: false, vertical: true)
    .padding(.vertical, vars.spacing2)
    .padding(.horizontal, vars.sidebarPaddingInline)
    .rule(isIconCompact ? vars.colorBorder : .clear, edge: .top, width: vars.strokeHairline)
  }
}

/// The scrollable body of a ``Sidebar``.
public struct SidebarContent<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebarCollapsed) private var sidebarCollapsed
  @Environment(\.sidebarCollapsible) private var sidebarCollapsible

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  private var isIconCompact: Bool {
    sidebarCollapsed && sidebarCollapsible == .icon
  }

  public var body: some View {
    let vars = theme.vars
    let verticalPadding = sidebarCollapsible == .none ? vars.spacing25 : vars.spacing2
    let token = SidebarContentToken()

    GeometryReader { proxy in
      ScrollView(.vertical) {
        SidebarRowContent(token: token, verticalPadding: verticalPadding, content: content)
          .equatable()
          .frame(minHeight: proxy.size.height, alignment: .top)
      }
      .scrollDisabled(isIconCompact)
    }
  }
}

/// A text field sized to the sidebar's own scale.
public struct SidebarInput: View {
  @Binding public var text: String
  public var placeholder: String
  public var enabled: Bool
  public var onSubmit: (() -> Void)?

  public init(
    text: Binding<String>,
    placeholder: String = "",
    enabled: Bool = true,
    onSubmit: (() -> Void)? = nil
  ) {
    self._text = text
    self.placeholder = placeholder
    self.enabled = enabled
    self.onSubmit = onSubmit
  }

  public var body: some View {
    TextField(
      text: $text,
      placeholder: placeholder,
      size: .medium,
      enabled: enabled,
      onSubmit: onSubmit
    )
    .frame(maxWidth: .infinity)
  }
}

/// A horizontal divider inset to the sidebar's gutter.
public struct SidebarSeparator: View {
  public var tone: DividerTone

  @Environment(\.theme) private var theme

  public init(tone: DividerTone = .default) {
    self.tone = tone
  }

  public var body: some View {
    Divider(tone: tone)
      .padding(.horizontal, theme.vars.sidebarPaddingInline)
  }
}

// MARK: - Groups

/// A section heading inside a ``SidebarGroup``. Hidden automatically when the
/// enclosing sidebar collapses to its icons.
public struct SidebarGroupLabel<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebarCollapsed) private var sidebarCollapsed
  @Environment(\.sidebarCollapsible) private var sidebarCollapsible

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  private var isIconCompact: Bool {
    sidebarCollapsed && sidebarCollapsible == .icon
  }

  public var body: some View {
    let vars = theme.vars
    HStack(spacing: 0) {
      SectionLabel(faint: true) { content() }
      Spacer(minLength: 0)
    }
    .padding(.vertical, vars.spacing1)
    .padding(.horizontal, vars.sidebarItemPaddingInline)
    .frame(minHeight: vars.sidebarGroupLabelHeight)
    .sidebarPlaceholder(isIconCompact)
  }
}

public extension SidebarGroupLabel where Content == Text {
  init(_ title: String) {
    self.init { Text(title) }
  }
}

/// Trailing action button paired with a ``SidebarGroupLabel``. Hidden
/// automatically when the enclosing sidebar collapses to its icons.
public struct SidebarGroupAction<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.sidebarCollapsed) private var sidebarCollapsed
  @Environment(\.sidebarCollapsible) private var sidebarCollapsible

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  private var isIconCompact: Bool {
    sidebarCollapsed && sidebarCollapsible == .icon
  }

  public var body: some View {
    content()
      .padding(.leading, theme.vars.spacing1)
      .sidebarPlaceholder(isIconCompact)
  }
}

/// Content wrapper inside a ``SidebarGroup``.
public struct SidebarGroupContent<Content: View>: View {
  @ViewBuilder public var content: () -> Content


  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      content()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

/// A labelled or unlabelled section of rows inside ``SidebarContent``.
///
/// Supports both shadcn composable children (`SidebarGroupLabel`,
/// `SidebarGroupContent`, `SidebarMenu`) and shorthand `SidebarGroup("Title")`.
public struct SidebarGroup<Label: View, Action: View, Content: View>: View {
  public var label: (() -> Label)?
  public var action: (() -> Action)?
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    @ViewBuilder label: @escaping () -> Label,
    @ViewBuilder action: @escaping () -> Action,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(labelBuilder: label, actionBuilder: action, content: content)
  }

  init(
    labelBuilder: (() -> Label)?,
    actionBuilder: (() -> Action)?,
    content: @escaping () -> Content
  ) {
    self.label = labelBuilder
    self.action = actionBuilder
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    VStack(alignment: .leading, spacing: 0) {
      if let label {
        HStack(spacing: 0) {
          SidebarGroupLabel { label() }
          if let action {
            SidebarGroupAction { action() }
          }
        }
      }
      VStack(alignment: .leading, spacing: vars.frameNavGap) {
        content()
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.vertical, vars.spacing15)
    .padding(.horizontal, vars.sidebarPaddingInline)
  }
}

public extension SidebarGroup where Label == Text, Action == EmptyView {
  /// A group whose label is a plain string.
  init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
    self.init(labelBuilder: { Text(title) }, actionBuilder: nil, content: content)
  }
}

public extension SidebarGroup where Label == Text {
  /// A group whose label is a plain string, with a trailing header action.
  init(
    _ title: String,
    @ViewBuilder action: @escaping () -> Action,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(labelBuilder: { Text(title) }, actionBuilder: action, content: content)
  }
}

public extension SidebarGroup where Label == EmptyView, Action == EmptyView {
  /// An unlabelled group, or a composable shadcn group holding
  /// ``SidebarGroupLabel`` and ``SidebarGroupContent``.
  init(@ViewBuilder content: @escaping () -> Content) {
    self.init(labelBuilder: nil, actionBuilder: nil, content: content)
  }
}

public extension SidebarGroup where Action == EmptyView {
  /// A group with a custom label view.
  init(@ViewBuilder label: @escaping () -> Label, @ViewBuilder content: @escaping () -> Content) {
    self.init(labelBuilder: label, actionBuilder: nil, content: content)
  }
}

// MARK: - Internal helpers & Resizer

extension View {
  /// Retain the measured height without exposing hidden controls.
  func sidebarPlaceholder(_ hidden: Bool) -> some View {
    opacity(hidden ? 0 : 1)
      .allowsHitTesting(!hidden)
      .accessibilityHidden(hidden)
  }
}

private final class SidebarContentToken: @unchecked Sendable {}

/// Isolates the sidebar's row tree from `GeometryReader` viewport-height
/// updates while re-evaluating whenever `SidebarContent.body` runs with new inputs.
private struct SidebarRowContent<Content: View>: View, Equatable {
  let token: SidebarContentToken
  let verticalPadding: CGFloat
  let content: () -> Content

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.token === rhs.token && lhs.verticalPadding == rhs.verticalPadding
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      content()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.vertical, verticalPadding)
  }
}

private final class SidebarDragState {
  var origin: CGFloat?
  var collapsedByThisDrag = false
}

/// Isolated resizer handle so hover, focus, and drag state updates never
/// re-evaluate the sidebar's content subtree.
private struct SidebarResizer: View {
  var input = WindowInput()
  let vars: ThemeVariables
  let side: SidebarSide
  let tint: Tint
  let minWidth: CGFloat
  let maxWidth: CGFloat
  let naturalWidth: CGFloat
  let resolvedWidth: CGFloat
  let resizeLabel: String
  let onCollapse: (() -> Void)?
  let commit: (CGFloat) -> Void

  @Environment(\.isTouchDevice) private var isTouchDevice
  @State private var dragState = SidebarDragState()
  @State private var dragging = false
  @State private var hovering = false
  @FocusState private var focused: Bool

  private var lineOpacity: Double {
    if dragging { return 1 }
    return hovering || focused ? resizerHintOpacity : 0
  }

  private func clamp(_ value: CGFloat) -> CGFloat {
    min(maxWidth, max(minWidth, value)).rounded()
  }

  private func settle(_ change: () -> Void) {
    withAnimation(vars.motion, change)
  }

  var body: some View {
    let hitWidth = isTouchDevice ? max(vars.spacing2, 24) : vars.spacing2
    let isLeft = side == .left
    withResizerFocus(
      Color.clear
        .frame(width: hitWidth)
        .contentShape(Rectangle())
        .overlay(alignment: isLeft ? .trailing : .leading) {
          Rectangle()
            .fill(vars.ramp(tint)[600])
            .frame(width: vars.spacingPx)
            .padding(isLeft ? .trailing : .leading, hitWidth / 2)
            .opacity(lineOpacity)
            .animation(vars.motion, value: lineOpacity)
        }
        .offset(x: isLeft ? hitWidth / 2 : -hitWidth / 2)
        .onTapGesture(count: 2) {
          settle { commit(clamp(naturalWidth)) }
        }
        .gesture(drag)
        .onHover { hovering = $0 }
        .resizeCursor(horizontal: true, active: hovering)
        .onDisappear {
          hovering = false
          dragState.origin = nil
          dragState.collapsedByThisDrag = false
          dragging = false
        }
    )
    .accessibilityElement()
    .accessibilityLabel(resizeLabel)
    .accessibilityValue(Text("\(Int(resolvedWidth))"))
    .accessibilityAdjustableAction { direction in
      settle {
        switch direction {
        case .increment: commit(clamp(resolvedWidth + keyStep))
        case .decrement: commit(clamp(resolvedWidth - keyStep))
        @unknown default: break
        }
      }
    }
  }

  private var drag: some Gesture {
    DragGesture(minimumDistance: 1, coordinateSpace: .global)
      .onChanged { value in
        guard !dragState.collapsedByThisDrag else { return }
        let from = dragState.origin ?? resolvedWidth
        dragState.origin = from

        let delta = side == .left ? value.translation.width : -value.translation.width
        let raw = from + delta
        if let onCollapse, raw < minWidth - collapseSlop {
          commit(clamp(from))
          dragState.collapsedByThisDrag = true
          if dragging { dragging = false }
          onCollapse()
          return
        }
        if !dragging { dragging = true }
        commit(clamp(raw))
      }
      .onEnded { _ in
        dragState.origin = nil
        dragState.collapsedByThisDrag = false
        if dragging { dragging = false }
      }
  }

  @ViewBuilder
  private func withResizerFocus<V: View>(_ view: V) -> some View {
    #if os(macOS)
      if #available(macOS 14.0, *) {
        withResizerMoveCommands(view.focusable(true, interactions: .activate))
          .focusEffectDisabled()
      } else {
        withResizerMoveCommands(view.focusable(true))
      }
    #else
      view
    #endif
  }

  #if os(macOS)
    private func withResizerMoveCommands<V: View>(_ view: V) -> some View {
      view
        .focused($focused)
        .onMoveCommand { direction in
          let step = input.modifiers.contains(.shift) ? coarseKeyStep : keyStep
          let delta: CGFloat? =
            switch (side, direction) {
            case (.left, .left), (.right, .right): -step
            case (.left, .right), (.right, .left): step
            default: nil
            }
          if let delta {
            settle { commit(clamp(resolvedWidth + delta)) }
          }
        }
    }
  #endif
}
