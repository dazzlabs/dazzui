import FluentIcons
import SwiftUI

/// Which edge of the trigger the panel hangs from.
public enum MenuAlign: String, CaseIterable, Sendable {
  case start
  case center
  case end
}

/// What a ``Menu`` hands its trigger builder: whether the panel is open, and
/// the handler that flips it.
public struct MenuTriggerState {
  public var open: Bool
  public var toggle: () -> Void

  public init(open: Bool, toggle: @escaping () -> Void) {
    self.open = open
    self.toggle = toggle
  }
}

/// One row (or divider) of a ``Menu``.
///
/// The leading slots are data rather than a builder because a menu is a list
/// of choices rather than a layout — the row draws itself, and the item only
/// says what it is.
public struct MenuItem: Identifiable {
  public let id: String
  public var label: String
  public var icon: AnyView?
  /// Trailing hint; displaying it does not register a keyboard shortcut.
  public var shortcut: AnyView? {
    didSet { nativeShortcut = nil }
  }
  /// Plain hint carried into native menus without installing an accelerator.
  internal var nativeShortcut: String?
  /// Radio/checkbox-style check state. Works alongside submenus in the same
  /// menu list: when any sibling carries a check state, the leading column
  /// aligns across all rows.
  public var checked: Bool?
  public var disabled: Bool
  /// Whether this entry renders as a horizontal separator rule instead of a row.
  public var isSeparator: Bool
  public private(set) var isGroup = false
  public var tone: Tint?
  public var onSelect: (() -> Void)?
  /// What opens beside the row: the row becomes a branch wearing the
  /// chevron, and its list holds branches of its own — a menu nests as deep
  /// as its data does.
  public var items: [MenuItem]?

  public init(
    id: String? = nil,
    label: String,
    icon: AnyView? = nil,
    shortcut: AnyView? = nil,
    checked: Bool? = nil,
    disabled: Bool = false,
    tone: Tint? = nil,
    onSelect: (() -> Void)? = nil,
    items: [MenuItem]? = nil
  ) {
    self.id = id ?? label
    self.label = label
    self.icon = icon
    self.shortcut = shortcut
    self.checked = checked
    self.disabled = disabled
    self.tone = tone
    self.isSeparator = false
    self.onSelect = onSelect
    self.items = items
  }

  /// The common row: a label, optionally a Fluent icon and a shortcut set as
  /// glyphs rather than boxed as key caps.
  public init(
    _ label: String,
    icon: FluentIcon? = nil,
    shortcut: String? = nil,
    checked: Bool? = nil,
    disabled: Bool = false,
    tone: Tint? = nil,
    onSelect: (() -> Void)? = nil,
    items: [MenuItem]? = nil
  ) {
    self.init(
      id: label,
      label: label,
      icon: icon.map { AnyView(Icon($0)) },
      shortcut: shortcut.map { AnyView(Text($0)) },
      checked: checked,
      disabled: disabled,
      tone: tone,
      onSelect: onSelect,
      items: items
    )
    nativeShortcut = shortcut
  }

  /// A non-selectable heading. Use an explicit id for repeated titles.
  public static func group(_ title: String, id: String? = nil) -> MenuItem {
    var item = MenuItem(id: id ?? "group-" + title, label: title, disabled: true)
    item.isGroup = true
    return item
  }

  private init(separatorId: String) {
    self.id = separatorId
    self.label = ""
    self.icon = nil
    self.shortcut = nil
    self.nativeShortcut = nil
    self.checked = nil
    self.disabled = true
    self.isSeparator = true
    self.onSelect = nil
    self.items = nil
  }

  /// A horizontal divider separating groups of items inside a ``Menu``.
  public static func separator(id: String = UUID().uuidString) -> MenuItem {
    MenuItem(separatorId: id)
  }

  /// Convenience property for creating a horizontal divider item.
  public static var separator: MenuItem {
    .separator()
  }
}

/// A popover menu.
///
/// It closes on Escape, on selecting a row, and on a press outside it, so it
/// stays operable from the keyboard as well as the mouse. The panel is a
/// ``View/floatingPanel(isPresented:side:align:gap:modal:panel:)``, so it is
/// drawn above the whole window rather than only above the trigger's siblings,
/// and like Base UI's menu it is modal: the window behind waits while it is
/// open.
///
/// Named `Menu` rather than prefixed, and reached as `DazzUI.Menu` where
/// `SwiftUI.Menu` is also in scope.
public struct Menu<Trigger: View>: View {
  @ViewBuilder public var trigger: (MenuTriggerState) -> Trigger
  public var items: [MenuItem]
  public var side: PopoverSide
  public var align: MenuAlign
  /// Which colour ramp the row wash resolves against.
  public var tint: Tint

  @Environment(\.theme) private var theme
  @Environment(\.menuPresentation) private var presentation
  @State private var open = false

  public init(
    items: [MenuItem],
    side: PopoverSide = .bottom,
    align: MenuAlign = .end,
    tint: Tint = .neutral,
    @ViewBuilder trigger: @escaping (MenuTriggerState) -> Trigger
  ) {
    self.items = items
    self.side = side
    self.align = align
    self.tint = tint
    self.trigger = trigger
  }

  public var body: some View {
    let popoverAlign: PopoverAlign
    switch align {
    case .start: popoverAlign = .start
    case .center: popoverAlign = .center
    case .end: popoverAlign = .end
    }
    return trigger(MenuTriggerState(open: open, toggle: { open.toggle() }))
      // Modal, as Base UI's menu is by default: a press outside only closes
      // it, so pressing the trigger again closes rather than reopens.
      .floatingPanel(
        isPresented: Binding(get: { open && !presentation.usesNativeMenus }, set: { open = $0 }),
        side: side,
        align: popoverAlign,
        gap: theme.vars.spacing1,
        modal: true
      ) {
        panel
      }
      .nativeMenu(
        isPresented: $open,
        hasEntries: !items.isEmpty,
        entries: { items.map(NativeMenuEntry.item) },
        side: side,
        align: align
      )
  }

  private var panel: some View {
    MenuSheet {
      MenuRows(items: items, tint: tint) { open = false }
    }
  }
}

/// One level of a menu's rows, and the branch rows' child panels.
///
/// The open branch lives here rather than in a row, so opening one closes
/// the one that was open — as a submenu behaves, on the pointer as well as
/// from a press. Each level keeps its own; a child panel's rows are another
/// `MenuRows`, whose leaf presses still run the root's dismiss so choosing
/// anything closes the whole menu.
struct MenuRows: View {
  let items: [MenuItem]
  let tint: Tint
  let dismiss: () -> Void

  @Environment(\.theme) private var theme
  @State private var open: String?
  @State private var hoverTask: Task<Void, Never>?

  private var hasChecks: Bool {
    items.contains { !$0.isSeparator && $0.checked != nil }
  }

  var body: some View {
    let reserveChecks = hasChecks
    ForEach(items) { item in
      if item.isGroup {
        MenuGroupLabel(title: item.label).accessibilityAddTraits(.isHeader)
      } else if item.isSeparator {
        DazzUI.Divider()
          .padding(.vertical, theme.vars.spacing1)
          .padding(.horizontal, theme.vars.spacing1)
      } else {
        MenuRow(
          item: item,
          tint: tint,
          reserveCheckColumn: reserveChecks,
          childOpen: child(for: item)
        ) {
          dismiss()
        }
        .onHover { hovering in
          hover(item, hovered: hovering)
        }
      }
    }
  }

  private func child(for item: MenuItem) -> Binding<Bool> {
    Binding(
      get: { open == item.id },
      set: { shown in open = shown ? item.id : (open == item.id ? nil : open) }
    )
  }

  /// Base UI opens a branch `100 ms` after the pointer arrives and closes
  /// the open one the moment the pointer names another row.
  private func hover(_ item: MenuItem, hovered: Bool) {
    guard hovered else { return }
    hoverTask?.cancel()
    if item.items?.isEmpty == false {
      hoverTask = Task {
        try? await Task.sleep(for: .milliseconds(100))
        guard !Task.isCancelled else { return }
        open = item.id
      }
    } else {
      open = nil
      hoverTask = nil
    }
  }
}

/// The floating panel a menu's rows sit in.
///
/// `popup.css` gives it a `min-width` and no width at all, so the panel is as
/// wide as its widest row and never narrower than `menu.min-width` — a menu
/// narrower than its trigger reads as broken, whatever its labels.
///
/// A ``ContextMenu``, a ``Menubar`` and a ``Combobox``'s list wear the same
/// sheet, which is what keeps the four from drifting.
struct MenuSheet<Content: View>: View {
  var minWidth: CGFloat?
  var maxHeight: CGFloat
  @ViewBuilder var content: () -> Content

  @Environment(\.theme) private var theme
  @State private var scrollEdge = MenuScrollEdge()

  init(
    minWidth: CGFloat? = nil,
    maxHeight: CGFloat = 320,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.minWidth = minWidth
    self.maxHeight = maxHeight
    self.content = content
  }

  var body: some View {
    let vars = theme.vars
    let inset = vars.spacing1 + (theme.usesMacControls ? vars.strokeHairline : 0)

    #if os(Windows) || os(Linux) || os(WASI)
      return ScrollView(.vertical, showsIndicators: false) {
        VStack(spacing: 0) {
          content()
        }
        .padding(inset)
        .frame(minWidth: minWidth ?? vars.menuMinWidth, alignment: .leading)
      }
      .onScrollGeometryChange(for: MenuScrollEdge.self) { geo in
        let contentH = geo.contentSize.height > 0 ? geo.contentSize.height : nil
        let overflow = geo.contentSize.height > geo.containerSize.height + 1
        return MenuScrollEdge(
          contentHeight: contentH,
          canScrollUp: overflow && geo.contentOffset.y > 1,
          canScrollDown: overflow
            && (geo.contentOffset.y + geo.containerSize.height) < (geo.contentSize.height - 1)
        )
      } action: { _, next in
        scrollEdge = next
      }
      .frame(
        minWidth: minWidth ?? vars.menuMinWidth,
        idealHeight: scrollEdge.contentHeight.map { min($0, maxHeight) } ?? maxHeight,
        maxHeight: scrollEdge.contentHeight.map { min($0, maxHeight) } ?? maxHeight,
        alignment: .leading
      )
      .overlay(alignment: .top) {
        if scrollEdge.canScrollUp {
          MenuScrollIndicator(
            edge: .top,
            surface: vars.colorSurfaceOverlay,
            tint: vars.colorContentSubtle
          )
        }
      }
      .overlay(alignment: .bottom) {
        if scrollEdge.canScrollDown {
          MenuScrollIndicator(
            edge: .bottom,
            surface: vars.colorSurfaceOverlay,
            tint: vars.colorContentSubtle
          )
        }
      }
      .background(vars.colorSurfaceOverlay)
      .clipShape(RoundedRectangle(cornerRadius: theme.menuRadius, style: .circular))
      .border(vars.colorBorderStrong, width: vars.strokeHairline, cornerRadius: theme.menuRadius)
      .tokenShadow(vars.shadowLg)
      .fixedSize(horizontal: minWidth == nil, vertical: false)
      .accessibilityElement(children: .contain)
    #else
      return VStack(spacing: 0) {
        content()
      }
      .padding(inset)
      .frame(minWidth: minWidth ?? vars.menuMinWidth, alignment: .leading)
      .background(vars.colorSurfaceOverlay)
      .clipShape(RoundedRectangle(cornerRadius: theme.menuRadius, style: .circular))
      .border(vars.colorBorderStrong, width: vars.strokeHairline, cornerRadius: theme.menuRadius)
      .tokenShadow(vars.shadowLg)
      .fixedSize(horizontal: minWidth == nil, vertical: true)
      .accessibilityElement(children: .contain)
    #endif
  }
}

private struct MenuScrollEdge: Equatable {
  var contentHeight: CGFloat? = nil
  var canScrollUp = false
  var canScrollDown = false
}

private struct MenuScrollIndicator: View {
  enum Edge { case top, bottom }
  let edge: Edge
  let surface: Color
  let tint: Color

  var body: some View {
    ZStack {
      LinearGradient(
        colors: edge == .top
          ? [surface, surface.opacity(0.85), surface.opacity(0)]
          : [surface.opacity(0), surface.opacity(0.85), surface],
        startPoint: .top,
        endPoint: .bottom
      )
      Icon(edge == .top ? .chevronUp12Regular : .chevronDown12Regular, size: 12)
        .foregroundStyle(tint)
        .padding(edge == .top ? .top : .bottom, 2)
    }
    .frame(height: 22)
    .frame(maxWidth: .infinity)
    .allowsHitTesting(false)
  }
}

/// The sheet a list dropped from a field or a select wears: at least as wide
/// as what it dropped from — `min-width: var(--anchor-width)` — and wider
/// where a row needs it. The sheet sizes to its content, so the floor goes on
/// the content, less the sheet's own inset.
struct AnchoredMenuSheet<Rows: View>: View {
  let width: CGFloat
  @ViewBuilder let rows: () -> Rows

  @Environment(\.theme) private var theme

  var body: some View {
    let inset = theme.vars.spacing1 * 2

    MenuSheet {
      VStack(spacing: 0) { rows() }
        .frame(minWidth: max(0, width - inset))
    }
  }
}

/// A group heading inside the sheet: the section label's voice, on the row's
/// own inset. A ``Combobox``'s grouped list is what reaches for it.
struct MenuGroupLabel: View {
  let title: String

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars

    Text(title)
      .font(.system(size: vars.captionSmall.size, weight: vars.labelTiny.weight))
      .foregroundStyle(vars.colorContentSubtle)
      .lineLimit(1)
      // `line-height: 1`: the line box is the face's size, and the face's own
      // taller line overhangs it evenly, as CSS centres it.
      .frame(height: vars.captionSmall.size)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.top, vars.spacing15)
      .padding(.bottom, vars.spacing1)
      .padding(.horizontal, vars.spacing2)
  }
}

/// What the sheet says when a query matches nothing.
///
/// A line of prose in a panel of rows, so it takes the row's inset and the
/// faint ink rather than looking like a row that cannot be picked.
struct MenuEmpty: View {
  let label: String

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars

    Text(label)
      .font(vars.bodySmall.font)
      .foregroundStyle(vars.colorContentFaint)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.vertical, vars.menuItemPadding)
      .padding(.horizontal, vars.spacing2)
  }
}

/// A menu row: a quiet-weight label on a short row, where `menu.item-padding`
/// carries the odd value that squares the two.
///
/// The row's corner is the panel's minus its padding, so the hover wash stays
/// concentric with the panel edge.
///
/// A row whose item holds `items` is a branch: it wears the chevron where a
/// leaf wears its shortcut, pressing it toggles its list, and the list hangs
/// off it as a floating panel — a child window above the whole menu, the way
/// Base UI portals a submenu above the page. `FloatingPanel` already counts
/// presses inside a child panel as inside this one, and its Escape closes
/// the child alone.
struct MenuRow: View {
  let item: MenuItem
  let tint: Tint
  /// Reserves the leading checkmark column even on unchecked or submenu rows
  /// when any sibling in the menu carries a check state.
  var reserveCheckColumn: Bool = false
  /// Whether the row's submenu is open, when the row is a branch.
  var childOpen: Binding<Bool>? = nil
  let dismiss: () -> Void

  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool

  private var isBranch: Bool { item.items?.isEmpty == false }

  var body: some View {
    let vars = theme.vars
    let radius = max(0, theme.menuRadius - vars.spacing1)

    let row = Pressable(
      action: {
        if isBranch, let childOpen {
          childOpen.wrappedValue.toggle()
        } else {
          item.onSelect?()
          dismiss()
        }
      },
      enabled: !item.disabled,
      cornerRadius: radius
    ) { state in
      let highlighted = macHighlight(state)
      let detail = highlighted ? vars.colorOnAccent : vars.colorContentMuted
      HStack(spacing: vars.spacing2) {
        if item.checked != nil || reserveCheckColumn {
          // `Checkmark12Filled`, the glyph `menu.tsx` names. The column holds
          // its width whether or not the item is checked — including alongside
          // submenus — so the labels stay on one left edge.
          Icon(.checkmark12Filled, size: vars.iconSmall)
            .frame(width: vars.iconSmall)
            .opacity(item.checked == true ? 1 : 0)
        }
        if let icon = item.icon {
          icon.environment(\.dazzIconSize, vars.iconMedium).foregroundStyle(detail)
        }
        Text(item.label)
          .frame(maxWidth: .infinity, alignment: .leading)
        if let shortcut = item.shortcut, !isBranch {
          // A faint hint in the display cut — never a boxed key cap; a cap in
          // a row this short would be furniture.
          shortcut
            .environment(\.isHighlightedMenuItem, highlighted)
            .font(.system(size: vars.labelTiny.size, weight: vars.labelTiny.weight))
            .foregroundStyle(highlighted ? vars.colorOnAccent : vars.colorContentFaint)
        }
        if isBranch {
          // `.dz-popup__chevron`: the affordance a branch wears where a leaf
          // wears its shortcut.
          Icon(.chevronRight12Regular, size: vars.iconSmall)
            .foregroundStyle(detail)
        }
      }
      .font(theme.usesMacControls ? vars.bodyMedium.font : vars.labelMedium.font.weight(.medium))
      .lineLimit(1)
      .foregroundStyle(content(state: state))
      // Match the one-em line box even when an icon overhangs into the padding.
      .frame(height: theme.usesMacControls ? vars.bodyMedium.size : nil)
      .padding(.vertical, theme.usesMacControls ? vars.spacing15 : vars.menuItemPadding)
      .padding(.horizontal, vars.spacing2)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(surface(state: state))
      .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
      .animation(theme.usesMacControls ? nil : vars.motion, value: state.controlState)
    }
    .focused($focused)
    .focusRing(
      visible: focused && !item.disabled,
      color: vars.focusRing,
      cornerRadius: radius,
      width: vars.focusWidth
    )

    if let childOpen, let children = item.items, !children.isEmpty {
      row
        .floatingPanel(
          isPresented: childOpen,
          side: .trailing,
          align: .start,
          gap: vars.spacing1,
          modal: true
        ) {
          MenuSheet {
            MenuRows(items: children, tint: tint) {
              dismiss()
            }
          }
        }
    } else {
      row
    }
  }

  private func macHighlight(_ state: PressableState) -> Bool {
    theme.usesMacControls && state.enabled
      && (state.hovered || state.pressed || focused || childOpen?.wrappedValue == true)
  }

  private func surface(state: PressableState) -> Color {
    if macHighlight(state) {
      return theme.vars.controlColor(
        .filled, .surface, tint: tint == .neutral ? .primary : tint, state: .normal)
    }
    guard state.enabled, state.hovered || state.pressed else { return .clear }
    return theme.vars.controlColor(.normal, .surface, tint: tint, state: .hovered)
  }

  private func content(state: PressableState) -> Color {
    guard state.enabled else {
      return theme.vars.controlColor(.normal, .content, tint: tint, state: .disabled)
    }
    if macHighlight(state) { return theme.vars.colorOnAccent }
    if let tone = item.tone { return theme.vars.ramp(tone)[600] }
    return theme.vars.colorContent
  }
}
