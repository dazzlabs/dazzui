#if os(macOS)
import FluentIcons
import SwiftUI

public enum TreeDropPosition: Sendable { case before, inside, after }

/// Selection and checkmarks are independent. Bind enabled leaf IDs for
/// checks. A folder reflects the state of its loaded descendants.
public struct TreeInteractions {
  let multiple: Bool
  let selection: Binding<Set<String>>?
  let checked: Binding<Set<String>>?
  let rename: ((String, String) -> Void)?
  let move: ((String, String, TreeDropPosition) -> Void)?

  public init(
    multiple: Bool = false, selection: Binding<Set<String>>? = nil,
    checked: Binding<Set<String>>? = nil, onRename: ((String, String) -> Void)? = nil,
    onMove: ((String, String, TreeDropPosition) -> Void)? = nil
  ) {
    self.multiple = multiple
    self.selection = selection
    self.checked = checked
    rename = onRename
    move = onMove
  }
}

public struct TreeDataGridColumn: Identifiable {
  public let id: String
  let title: String
  let width: CGFloat
  let align: TableCellAlignment
  let before: ((TreeNode, TreeNode) -> Bool)?
  let cell: (TreeNode) -> String

  /// The first column always shows the node label and disclosure.
  public init(
    _ title: String, id: String, width: CGFloat, align: TableCellAlignment = .start,
    before: ((TreeNode, TreeNode) -> Bool)? = nil,
    cell: @escaping (TreeNode) -> String = { $0.label }
  ) {
    self.id = id
    self.title = title
    self.width = width
    self.align = align
    self.before = before
    self.cell = cell
  }
}

/// Pass a bounded frame. Expansion, sorting and keyboard traversal all use
/// Tree's flat visible-row ordering. The lazy stack instantiates only nearby cells.
public struct TreeDataGrid: View {
  private var input = WindowInput()
  let items: [TreeNode]
  let columns: [TreeDataGridColumn]
  let interactions: TreeInteractions
  let size: TreeSize
  let tint: Tint
  let onExpandedChange: (([String]) -> Void)?
  let onColumnResize: ((String, CGFloat) -> Void)?

  @State private var expanded: [String]
  @State private var ownSelection: Set<String> = []
  @State private var active: String?
  @State private var anchor: String?
  @State private var editID: String?
  @State private var draft = ""
  @State private var sortID: String?
  @State private var descending = false
  @State private var widths: [String: CGFloat] = [:]
  @State private var initialWidth: CGFloat?
  @State private var cache = TreeDataGridCache()
  @State private var dragScope = UUID().uuidString + ":"
  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool
  @FocusState private var editing: Bool

  public init(
    items: [TreeNode], columns: [TreeDataGridColumn], interactions: TreeInteractions = .init(),
    initiallyExpanded: [String] = [], size: TreeSize = .medium, tint: Tint = .primary,
    onExpandedChange: (([String]) -> Void)? = nil,
    onColumnResize: ((String, CGFloat) -> Void)? = nil
  ) {
    self.items = items
    self.columns = columns
    self.interactions = interactions
    _expanded = State(initialValue: initiallyExpanded)
    self.size = size
    self.tint = tint
    self.onExpandedChange = onExpandedChange
    self.onColumnResize = onColumnResize
  }

  private var height: CGFloat { size == .small ? theme.vars.spacing6 : theme.vars.spacing7 }
  private var selected: Set<String> { interactions.selection?.wrappedValue ?? ownSelection }

  private func width(_ column: TreeDataGridColumn) -> CGFloat {
    max(64, widths[column.id] ?? column.width)
  }

  private var rows: TreeRows {
    cache.rows(
      for: items,
      sortID: sortID,
      descending: descending,
      columns: columns,
      expanded: expanded
    )
  }

  private func toggle(_ id: String) {
    if let i = expanded.firstIndex(of: id) { expanded.remove(at: i) }
    else { expanded.append(id) }
    onExpandedChange?(expanded)
  }

  private func choose(_ row: TreeRow, in rows: TreeRows, toggle: Bool = false) {
    guard row.node.enabled else { return }
    let flags = input.modifiers
    var ids = interactions.multiple && (toggle || flags.contains(.meta)) ? selected : []
    if interactions.multiple, flags.contains(.shift),
       let start = rows.firstIndex(where: { $0.id == anchor }),
       let end = rows.firstIndex(where: { $0.id == row.id }) {
      for i in min(start, end)...max(start, end) where rows[i].node.enabled {
        ids.insert(rows[i].id)
      }
    } else {
      anchor = row.id
      if !ids.insert(row.id).inserted { ids.remove(row.id) }
    }
    if let selection = interactions.selection { selection.wrappedValue = ids }
    else { ownSelection = ids }
    active = row.id
    focused = true
  }

  private func move(_ direction: MoveCommandDirection, in rows: TreeRows, proxy: ScrollViewProxy) {
    guard !rows.isEmpty else { return }
    let index = rows.firstIndex { $0.id == active } ?? 0
    let row = rows[index]
    var next = index
    switch direction {
    case .right:
      if row.node.isBranch && !row.open && row.node.enabled { toggle(row.id) }
      else if row.open && index + 1 < rows.count && rows[index + 1].level > row.level { next += 1 }
    case .left:
      if row.open { toggle(row.id) }
      else if row.level > 1 {
        while next > 0 && rows[next].level >= row.level { next -= 1 }
      }
    case .up, .down:
      let step = direction == .up ? -1 : 1
      repeat { next += step } while rows.indices.contains(next) && !rows[next].node.enabled
    default: return
    }
    guard rows.indices.contains(next) else { return }
    active = rows[next].id
    proxy.scrollTo(rows[next].id)
  }

  public var body: some View {
    let vars = theme.vars
    let visible = rows
    let leafCounts = interactions.checked.map { cache.leafCounts(for: items, checked: $0.wrappedValue) }
    let grid = !columns.isEmpty
    let radius = grid ? vars.radiusLarge : 0
    let minWidth = columns.reduce(CGFloat.zero) { $0 + width($1) }
    GeometryReader { bounds in
      ScrollViewReader { proxy in
        ScrollView([.vertical, .horizontal]) {
          LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
            Section {
              ForEach(visible) { row in
                line(row, in: visible, leafCounts: leafCounts)
              }
            } header: {
              if grid { header }
            }
          }
          .frame(width: max(minWidth, bounds.size.width))
        }
        .focusable()
        .focused($focused)
        .onMoveCommand { move($0, in: visible, proxy: proxy) }
        .treeKeys { command in
          guard let row = visible.first(where: { $0.id == active }) ?? visible.first else { return }
          switch command {
          case .rename: beginEdit(row.node)
          case .space:
            if interactions.checked != nil { check(row.node) }
            else { choose(row, in: visible, toggle: true) }
          case .enter:
            choose(row, in: visible)
            if row.node.enabled && row.node.isBranch { toggle(row.id) }
          }
        }
      }
    }
    .padding(grid ? vars.strokeHairline : 0)
    .clipShape(RoundedRectangle(cornerRadius: radius))
    .border(grid ? vars.colorBorder : Color.clear, width: vars.strokeHairline, cornerRadius: radius)
  }

  private var header: some View {
    let vars = theme.vars
    return HStack(spacing: 0) {
      ForEach(columns) { column in
        let sorted = sortID == column.id
        let title = column.title + (sorted ? (descending ? " ↓" : " ↑") : "")
        SwiftUI.Button {
          if !sorted { sortID = column.id; descending = false }
          else if !descending { descending = true }
          else { sortID = nil }
        } label: {
          Text(title)
            .lineLimit(1)
            .foregroundStyle(sorted ? vars.colorContent : vars.colorContentSubtle)
            .padding(.horizontal, vars.spacing3)
            .frame(width: width(column), alignment: column.align == .end ? .trailing : .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(column.before != nil)
        .overlay(alignment: .trailing) {
          Rectangle().fill(vars.colorBorderMuted)
            .frame(width: vars.strokeHairline, height: vars.spacing5)
            .frame(width: vars.spacing2)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
              .onChanged { value in
                let start = initialWidth ?? width(column)
                initialWidth = start
                let next = max(64, (start + value.translation.width).rounded())
                widths[column.id] = next
                onColumnResize?(column.id, next)
              }
              .onEnded { _ in initialWidth = nil })
        }
      }
    }
    .font(vars.labelTiny.font)
    .frame(maxWidth: .infinity, alignment: .leading)
    .frame(height: vars.spacing8)
    .background(vars.colorSurfaceChrome)
    .rule(vars.colorBorder, edge: .bottom, width: vars.strokeHairline)
  }

  private func leaves(_ node: TreeNode) -> [String] {
    guard node.enabled && !node.loading else { return [] }
    guard let children = node.children, !children.isEmpty else { return [node.id] }
    return children.flatMap(leaves)
  }

  private func check(_ node: TreeNode) {
    guard let binding = interactions.checked else { return }
    let ids = Set(leaves(node))
    let old = binding.wrappedValue
    binding.wrappedValue = ids.isSubset(of: old) ? old.subtracting(ids) : old.union(ids)
  }

  private func beginEdit(_ node: TreeNode) {
    guard interactions.rename != nil && node.enabled else { return }
    editID = node.id
    draft = node.label
  }

  private func line(
    _ row: TreeRow,
    in rows: TreeRows,
    leafCounts: [String: TreeLeafCount]?
  ) -> some View {
    let chosen = selected.contains(row.id)
    let isEditing = editID == row.id
    let count = leafCounts.map { $0[row.id] ?? TreeLeafCount(total: 0, checked: 0) }
    return TreeDataGridRowView(
      row: row,
      columns: columns,
      widths: widths,
      height: height,
      size: size,
      tint: tint,
      chosen: chosen,
      isFocusedActive: focused && editID == nil && row.id == active,
      leafCount: count,
      isEditing: isEditing,
      draft: $draft,
      editingFocus: $editing,
      canMove: interactions.move != nil && row.node.enabled && editID == nil,
      dragPayload: dragScope + row.id,
      onToggle: {
        if row.node.enabled && row.node.isBranch { toggle(row.id) }
      },
      onCheck: { check(row.node) },
      onBeginEdit: { beginEdit(row.node) },
      onCommitEdit: {
        let trimmed = draft.trimmedWhitespace
        if !trimmed.isEmpty && trimmed != row.node.label {
          interactions.rename?(row.id, trimmed)
        }
        editID = nil
      },
      onCancelEdit: { editID = nil },
      onTap: {
        choose(row, in: rows)
        if row.node.enabled && row.node.isBranch && !interactions.multiple { toggle(row.id) }
      },
      onDrop: { payload, y in
        guard payload.hasPrefix(dragScope) else { return false }
        let id = String(payload.dropFirst(dragScope.count))
        guard let source = rows.firstIndex(where: { $0.id == id }),
          let target = rows.firstIndex(where: { $0.id == row.id }), source != target
        else { return false }
        if source < target && rows[(source + 1)...target].allSatisfy({ $0.level > rows[source].level }) {
          return false
        }
        let inside = row.node.isBranch && y > height / 4 && y < height * 0.75
        interactions.move?(id, row.id, inside ? .inside : y < height / 2 ? .before : .after)
        return true
      }
    )
  }
}

private struct TreeLeafCount {
  let total: Int
  let checked: Int
}

/// Caches sorted tree items, flattened `TreeRows`, and bottom-up O(N)
/// descendant leaf counts so hover and partial updates stay O(1) per row.
private final class TreeDataGridCache {
  private let rowsCache = TreeRowsCache()
  private var sortSource: [TreeNode]?
  private var cachedSortID: String?
  private var cachedDescending = false
  private var sortedItems: [TreeNode] = []

  private var leafSource: [TreeNode]?
  private var cachedChecked: Set<String>?
  private var cachedLeafCounts: [String: TreeLeafCount] = [:]

  private static func sameStorage(_ a: [TreeNode]?, _ b: [TreeNode]) -> Bool {
    guard let a, a.count == b.count else { return false }
    return a.withUnsafeBufferPointer { orig in
      b.withUnsafeBufferPointer { orig.baseAddress == $0.baseAddress }
    }
  }

  func rows(
    for items: [TreeNode],
    sortID: String?,
    descending: Bool,
    columns: [TreeDataGridColumn],
    expanded: [String]
  ) -> TreeRows {
    guard let sortID, let before = columns.first(where: { $0.id == sortID })?.before else {
      sortSource = nil
      cachedSortID = nil
      sortedItems = []
      return rowsCache.rows(for: items, expanded: expanded)
    }
    if !Self.sameStorage(sortSource, items)
      || cachedSortID != sortID
      || cachedDescending != descending
    {
      func sorted(_ nodes: [TreeNode]) -> [TreeNode] {
        nodes.sorted { descending ? before($1, $0) : before($0, $1) }.map { node in
          var copy = node
          if let children = node.children { copy.children = sorted(children) }
          return copy
        }
      }
      sortSource = items
      cachedSortID = sortID
      cachedDescending = descending
      sortedItems = sorted(items)
    }
    return rowsCache.rows(for: sortedItems, expanded: expanded)
  }

  func leafCounts(for items: [TreeNode], checked: Set<String>) -> [String: TreeLeafCount] {
    if Self.sameStorage(leafSource, items), cachedChecked == checked {
      return cachedLeafCounts
    }
    var counts: [String: TreeLeafCount] = [:]
    counts.reserveCapacity(items.count)
    @discardableResult
    func visit(_ node: TreeNode) -> TreeLeafCount {
      guard node.enabled && !node.loading else {
        let zero = TreeLeafCount(total: 0, checked: 0)
        counts[node.id] = zero
        return zero
      }
      guard let children = node.children, !children.isEmpty else {
        let leaf = TreeLeafCount(total: 1, checked: checked.contains(node.id) ? 1 : 0)
        counts[node.id] = leaf
        return leaf
      }
      var total = 0
      var marked = 0
      for child in children {
        let c = visit(child)
        total += c.total
        marked += c.checked
      }
      let branch = TreeLeafCount(total: total, checked: marked)
      counts[node.id] = branch
      return branch
    }
    for node in items { _ = visit(node) }
    leafSource = items
    cachedChecked = checked
    cachedLeafCounts = counts
    return counts
  }
}

/// Isolated row view so hovering a row never invalidates `TreeDataGrid.body`.
private struct TreeDataGridRowView: View {
  let row: TreeRow
  let columns: [TreeDataGridColumn]
  let widths: [String: CGFloat]
  let height: CGFloat
  let size: TreeSize
  let tint: Tint
  let chosen: Bool
  let isFocusedActive: Bool
  let leafCount: TreeLeafCount?
  let isEditing: Bool
  @Binding var draft: String
  var editingFocus: FocusState<Bool>.Binding
  let canMove: Bool
  let dragPayload: String
  let onToggle: () -> Void
  let onCheck: () -> Void
  let onBeginEdit: () -> Void
  let onCommitEdit: () -> Void
  let onCancelEdit: () -> Void
  let onTap: () -> Void
  let onDrop: (String, CGFloat) -> Bool

  @State private var hovered = false
  @Environment(\.theme) private var theme

  private func width(_ column: TreeDataGridColumn) -> CGFloat {
    max(64, widths[column.id] ?? column.width)
  }

  private var nameCell: some View {
    let node = row.node
    let vars = theme.vars
    return HStack(spacing: vars.spacing1) {
      Icon(.chevronRight12Regular, size: vars.iconSmall)
        .rotationEffect(.degrees(row.open ? 90 : 0))
        .foregroundStyle(vars.colorContentFaint)
        .opacity(node.isBranch ? 1 : 0)
        .frame(width: vars.spacing4)
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
      if let icon = node.iconView { icon }
      else if let icon = node.icon { Icon(icon, size: vars.iconMedium) }
      if let leafCount {
        Checkbox(
          checked: leafCount.checked > 0 && leafCount.checked == leafCount.total,
          indeterminate: leafCount.checked > 0 && leafCount.checked < leafCount.total,
          onCheckedChange: { _ in onCheck() }, size: .small, tint: tint, enabled: leafCount.total > 0
        ) { EmptyView() }
        .accessibilityLabel(node.label)
      }
      if isEditing {
        SwiftUI.TextField("Rename", text: $draft)
          .textFieldStyle(.plain)
          .padding(.horizontal, vars.spacing1)
          .border(vars.focusRing, width: vars.strokeHairline, cornerRadius: vars.radiusTiny)
          .focused(editingFocus)
          .onAppear { editingFocus.wrappedValue = true }
          .onSubmit(onCommitEdit)
          .onExitCommand(perform: onCancelEdit)
          .onChange(of: editingFocus.wrappedValue) { if !$0 { onCancelEdit() } }
      } else {
        Group {
          if let view = node.labelView { view } else { Text(node.label) }
        }
        .onTapGesture(count: 2, perform: onBeginEdit)
      }
      Spacer(minLength: 0)
      if row.open && node.loading { Text("Loading…").foregroundStyle(vars.colorContentFaint) }
      if columns.isEmpty {
        if let meta = node.metaView { meta }
        else if let meta = node.meta { Text(meta).font(vars.captionSmall.font).foregroundStyle(vars.colorContentFaint) }
      }
    }
    .padding(.leading, vars.spacing1 + CGFloat(row.level - 1) * vars.spacing4)
    .padding(.trailing, vars.spacing2)
    .frame(width: columns.first.map(width), alignment: .leading)
    .clipped()
  }

  var body: some View {
    let vars = theme.vars
    let shape = RoundedRectangle(cornerRadius: vars.radiusSmall)
    let over = row.node.enabled && hovered
    let normal = over ? vars.colorContent : row.node.enabled ? vars.colorContentNav : vars.colorContentFaint
    let surface = over ? vars.controlColor(.normal, .surface, tint: tint, state: .hovered) : Color.clear
    HStack(spacing: 0) {
      nameCell
      ForEach(columns.dropFirst()) { column in
        Text(column.cell(row.node))
          .padding(.horizontal, vars.spacing3)
          .frame(width: width(column), alignment: column.align == .end ? .trailing : .leading)
          .clipped()
      }
    }
    .lineLimit(1)
    .font(.system(size: size == .small ? vars.labelTiny.size : vars.labelMedium.size,
      weight: chosen ? vars.labelMedium.weight : .medium))
    .foregroundStyle(chosen ? vars.controlColor(.tinted, .content, tint: tint, state: .normal) : normal)
    .frame(maxWidth: .infinity, alignment: .leading)
    .frame(height: height)
    .onHover { hovered = $0 }
    .background(chosen ? vars.controlColor(.tinted, .surface, tint: tint, state: .normal) : surface, in: shape)
    .overlay { if isFocusedActive { shape.strokeBorder(vars.focusRing, lineWidth: vars.focusWidth) } }
    .contentShape(Rectangle())
    .onTapGesture(perform: onTap)
    .accessibilityAddTraits(chosen ? [.isSelected] : [])
    .treeDrag(canMove, payload: dragPayload, drop: onDrop)
  }
}

private enum TreeCommand { case rename, enter, space }

private extension View {
  @ViewBuilder func treeDrag(_ enabled: Bool, payload: String, drop: @escaping (String, CGFloat) -> Bool) -> some View {
    if enabled {
      draggable(payload)
        .dropDestination(for: String.self) { values, point in
          guard let value = values.first else { return false }
          return drop(value, point.y)
        }
    } else { self }
  }

  @ViewBuilder func treeKeys(_ command: @escaping (TreeCommand) -> Void) -> some View {
    if #available(macOS 14, *) {
      onKeyPress { press in
        switch press.key {
        case .space: command(.space)
        case .return: command(.enter)
        case KeyEquivalent("\u{f705}"): command(.rename)
        default: return .ignored
        }
        return .handled
      }
    } else { self }
  }
}
#endif
