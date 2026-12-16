import FluentIcons
import SwiftUI

/// Two densities, both under control height: a tree is a column of names rather
/// than a column of controls, and a row at control height would fit six fewer
/// files on the screen for nothing.
public enum TreeSize: String, CaseIterable, Sendable {
  case small
  case medium
}

/// One entry in a ``Tree``.
public struct TreeNode: Identifiable {
  public let id: String
  public var label: String
  public var icon: FluentIcon?
  /// A trailing aside: a count, a change marker.
  public var meta: String?
  public var labelView: AnyView?
  public var iconView: AnyView?
  public var metaView: AnyView?
  /// Non-nil, empty included, marks the node as a branch. An empty array is how
  /// an empty folder still draws a twisty and still opens, which is the
  /// difference between "nothing in here" and "not a folder".
  public var children: [TreeNode]?
  public var enabled: Bool
  #if os(macOS)
  /// While fetching children, use an empty branch with this flag set.
  public var loading = false
  #endif

  public init(
    id: String,
    label: String,
    icon: FluentIcon? = nil,
    meta: String? = nil,
    children: [TreeNode]? = nil,
    enabled: Bool = true
  ) {
    self.id = id
    self.label = label
    self.icon = icon
    self.meta = meta
    self.children = children
    self.enabled = enabled
  }

  /// Rich slots retain the components supplied by the caller, including
  /// their own colour and geometry. `text` names a non-text label.
  public init<Label: View>(
    id: String,
    label: Label,
    icon: AnyView? = nil,
    meta: AnyView? = nil,
    text: String = "",
    children: [TreeNode]? = nil,
    enabled: Bool = true
  ) {
    self.init(id: id, label: text, children: children, enabled: enabled)
    self.labelView = AnyView(label)
    self.iconView = icon
    self.metaView = meta
  }

  public var isBranch: Bool { children != nil }
}

/// One visible row: a node, and how deep it sits.
struct TreeRow: Identifiable {
  let node: TreeNode
  let level: Int
  let open: Bool

  var id: String { node.id }
}

/// A collapsed tree can use the caller's array directly. ForEach keeps the
/// same row identity when a branch opens and nested rows join the collection.
final class TreeRows: RandomAccessCollection {
  private let roots: [TreeNode]
  private let expanded: [String]
  private let flattened: [TreeRow]?

  init(_ items: [TreeNode], expanded: [String]) {
    self.roots = items
    self.expanded = expanded
    guard !expanded.isEmpty else {
      flattened = nil
      return
    }

    let expandedSet = Set(expanded)
    var rows: [TreeRow] = []
    rows.reserveCapacity(items.count)
    func walk(_ nodes: [TreeNode], level: Int) {
      for node in nodes {
        let open = node.isBranch && expandedSet.contains(node.id)
        rows.append(TreeRow(node: node, level: level, open: open))
        if open, let children = node.children {
          walk(children, level: level + 1)
        }
      }
    }
    walk(items, level: 1)
    flattened = rows
  }

  fileprivate func matches(_ items: [TreeNode], expanded: [String]) -> Bool {
    guard roots.count == items.count else { return false }
    // Holding the old roots makes a change to any node, including a nested
    // rich label with the same ID, copy the outer Array's storage on write.
    let sameRoots = roots.withUnsafeBufferPointer { original in
      items.withUnsafeBufferPointer { original.baseAddress == $0.baseAddress }
    }
    return sameRoots && self.expanded == expanded
  }

  var startIndex: Int { 0 }
  var endIndex: Int { flattened?.count ?? roots.count }

  subscript(index: Int) -> TreeRow {
    if let flattened { return flattened[index] }
    return TreeRow(node: roots[index], level: 1, open: false)
  }
}

/// Viewport and hover changes can reevaluate Tree.body without changing its
/// data. Keep the visible ordering across such updates, while rows still get
/// the current selection, theme, and handlers from the tree.
final class TreeRowsCache {
  private var last: TreeRows?

  func rows(for items: [TreeNode], expanded: [String]) -> TreeRows {
    if let last, last.matches(items, expanded: expanded) { return last }
    let rows = TreeRows(items, expanded: expanded)
    last = rows
    return rows
  }
}

/// A hierarchy the reader walks.
///
/// React's is the one component in that package with no Base UI part under it,
/// because a tree's keyboard is not a list's. SwiftUI hands focus and the arrow
/// keys to the platform, so what is here is the part the design decides — the
/// indent, the twisty's column, the selection's wash and weight.
///
/// A branch and a leaf answer a click differently on purpose. Clicking a folder
/// opens it *and* selects it, because in a file tree those are one gesture;
/// clicking the twisty alone opens it and leaves the selection where it was,
/// which is how a reader looks inside a folder without losing the file they
/// were reading.
public struct Tree: View {
  public var items: [TreeNode]
  public var expanded: [String]?
  public var initiallyExpanded: [String]
  public var selected: String?
  public var size: TreeSize
  /// Which ramp the selected row is washed with. The hover comes off the
  /// `normal` recipe either way — that one reads the theme's surface roles
  /// rather than a ramp, which is what keeps a row's hover neutral while its
  /// selection carries the accent.
  public var tint: Tint
  public var onSelect: ((String) -> Void)?
  public var onToggle: ((String) -> Void)?
  public var onExpandedChange: (([String]) -> Void)?

  #if os(macOS)
  private var interactions: TreeInteractions?

  /// Opt into the interactive scrolling outline without additional columns.
  public init(
    items: [TreeNode], interactions: TreeInteractions,
    initiallyExpanded: [String] = [], size: TreeSize = .medium,
    tint: Tint = .primary, onExpandedChange: (([String]) -> Void)? = nil
  ) {
    self.init(
      items: items, initiallyExpanded: initiallyExpanded, size: size,
      tint: tint, onExpandedChange: onExpandedChange)
    self.interactions = interactions
  }
  #endif

  @State private var ownExpanded: [String]
  @State private var rowCache = TreeRowsCache()

  public init(
    items: [TreeNode],
    expanded: [String]? = nil,
    initiallyExpanded: [String] = [],
    selected: String? = nil,
    size: TreeSize = .medium,
    tint: Tint = .primary,
    onSelect: ((String) -> Void)? = nil,
    onToggle: ((String) -> Void)? = nil,
    onExpandedChange: (([String]) -> Void)? = nil
  ) {
    self.items = items
    self.expanded = expanded
    self.initiallyExpanded = initiallyExpanded
    _ownExpanded = State(initialValue: initiallyExpanded)
    self.selected = selected
    self.size = size
    self.tint = tint
    self.onSelect = onSelect
    self.onToggle = onToggle
    self.onExpandedChange = onExpandedChange
  }

  public var body: some View {
    #if os(macOS)
    if let interactions {
      TreeDataGrid(
        items: items, columns: [], interactions: interactions,
        initiallyExpanded: initiallyExpanded, size: size, tint: tint,
        onExpandedChange: onExpandedChange)
    } else {
      standardTree
    }
    #else
    standardTree
    #endif
  }

  private var standardTree: some View {
    LazyVStack(alignment: .leading, spacing: 0) {
      ForEach(rowCache.rows(for: items, expanded: expanded ?? ownExpanded)) { row in
        #if os(macOS)
        // One child per ID lets the native lazy stack skip a distant range
        // without enumerating the row's conditional content.
        VStack(alignment: .leading, spacing: 0) { makeRow(row) }
        #else
        makeRow(row)
        #endif
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func makeRow(_ row: TreeRow) -> Row {
    Row(
      node: row.node,
      level: row.level,
      open: row.open,
      selected: selected == row.id,
      size: size,
      tint: tint,
      onSelect: { onSelect?(row.id) },
      onToggle: { toggle(row.id) }
    )
  }

  private func toggle(_ id: String) {
    var next = expanded ?? ownExpanded
    if let index = next.firstIndex(of: id) { next.remove(at: index) }
    else { next.append(id) }
    if expanded == nil { ownExpanded = next }
    onToggle?(id)
    onExpandedChange?(next)
  }
}

private struct Row: View {
  let node: TreeNode
  let level: Int
  let open: Bool
  let selected: Bool
  let size: TreeSize
  let tint: Tint
  let onSelect: () -> Void
  let onToggle: () -> Void

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars

    Pressable(
      action: {
        onSelect()
        if node.isBranch { onToggle() }
      },
      enabled: node.enabled,
      cornerRadius: vars.radiusSmall
    ) { state in
      HStack(spacing: 0) {
        Twisty(branch: node.isBranch, open: open, enabled: node.enabled, action: onToggle)
        if node.iconView != nil || node.icon != nil {
          Group {
            if let view = node.iconView { view }
            else if let icon = node.icon { Icon(icon, size: vars.iconMedium) }
          }
            .environment(\.dazzIconSize, vars.iconMedium)
            .foregroundStyle(selected ? content(state) : vars.colorContentSubtle)
            .padding(.leading, vars.spacing1)
        }
        Group {
          if let view = node.labelView { view }
          else { Text(node.label) }
        }
          .lineLimit(1)
          .truncationMode(.tail)
          .padding(.leading, vars.spacing1)
          .frame(maxWidth: .infinity, alignment: .leading)
        if node.metaView != nil || node.meta != nil {
          Group {
            if let view = node.metaView { view }
            else if let meta = node.meta { Text(meta) }
          }
            .font(vars.captionSmall.font)
            .foregroundStyle(selected ? content(state) : vars.colorContentFaint)
            .padding(.leading, vars.spacing2)
        }
      }
      .font(face)
      .foregroundStyle(content(state))
      // One step per level, plus the row's own leading inset. The twisty column
      // is inside the indent, which is what keeps the glyphs of one level in a
      // straight line.
      .padding(.leading, vars.spacing1 + CGFloat(level - 1) * vars.spacing4)
      .padding(.trailing, vars.spacing2)
      .frame(height: height)
      .background(surface(state))
      .clipShape(RoundedRectangle(cornerRadius: vars.radiusSmall, style: .circular))
      .animation(vars.motion, value: state.controlState)
    }
    .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
  }

  private var height: CGFloat {
    size == .small ? theme.vars.spacing6 : theme.vars.spacing7
  }

  private var face: Font {
    let vars = theme.vars
    let step = size == .small ? vars.labelTiny.size : vars.labelMedium.size
    // Selection shifts weight as well as colour, the way every selected thing
    // in this system does. On a column of forty rows the weight is doing most
    // of the work — one grade of colour is hardest to find in exactly this
    // shape.
    return .system(
      size: step,
      weight: selected ? vars.labelMedium.weight : .medium
    )
  }

  private func surface(_ state: PressableState) -> Color {
    let vars = theme.vars
    if selected {
      return vars.controlColor(.tinted, .surface, tint: tint, state: .normal)
    }
    guard state.enabled, state.hovered || state.pressed else { return .clear }
    // The neutral control's wash — the card step — which is what a menu item, a
    // table row and a tree row all want. `plain` would come off the tinted ramp
    // and sit heavier than the selection one rung below it.
    return vars.controlColor(.normal, .surface, tint: .neutral, state: .hovered)
  }

  private func content(_ state: PressableState) -> Color {
    let vars = theme.vars
    if selected {
      return vars.controlColor(.tinted, .content, tint: tint, state: .normal)
    }
    if !node.enabled { return vars.colorContentFaint }
    return state.hovered ? vars.colorContent : vars.colorContentNav
  }
}

/// The twisty keeps its column on a leaf as well as a branch, empty.
///
/// Files and folders at one level start at one x, which is what makes a deep
/// tree scannable — a leaf that reclaimed the space would put every filename at
/// a different indent from its siblings.
private struct Twisty: View {
  let branch: Bool
  let open: Bool
  let enabled: Bool
  let action: () -> Void

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars

    Group {
      if branch {
        Icon(.chevronRight12Regular, size: vars.iconSmall)
          .rotationEffect(.degrees(open ? 90 : 0))
          .foregroundStyle(vars.colorContentFaint)
          .animation(vars.motion, value: open)
          .contentShape(Rectangle())
          // The twisty is the one target that opens without selecting, so its
          // click must not reach the row behind it.
          .onTapGesture { if enabled { action() } }
      } else {
        Color.clear
      }
    }
    .frame(width: vars.spacing4, height: vars.spacing4)
  }
}
