#if os(macOS)
import AppKit
import SwiftUI

public struct DataGridColumn<Row>: Identifiable {
  public let id: String
  let title: String
  let width: CGFloat
  let minimum: CGFloat
  let align: TableCellAlignment
  let before: ((Row, Row) -> Bool)?
  let cell: (Row) -> AnyView

  /// Omit the comparator for a column that cannot be sorted.
  public init<Cell: View>(
    _ title: String, id: String, width: CGFloat, minWidth: CGFloat = 56,
    align: TableCellAlignment = .start, before: ((Row, Row) -> Bool)? = nil,
    @ViewBuilder cell: @escaping (Row) -> Cell
  ) {
    self.title = title
    self.id = id
    self.width = width
    minimum = minWidth
    self.align = align
    self.before = before
    self.cell = { AnyView(cell($0)) }
  }
}

public struct DataGridSort: Equatable {
  public let column: String
  public let descending: Bool

  public init(column: String, descending: Bool = false) {
    self.column = column
    self.descending = descending
  }
}

/// Supply a bounded frame. The lazy stack shares one horizontal scroll
/// position with the header and instantiates cells only near the viewport.
public struct DataGrid<Row: Identifiable>: View {
  private enum Target { case header }
  private let rows: [Row]
  private let columns: [DataGridColumn<Row>]
  private let selection: Binding<Set<Row.ID>>?
  private let sort: Binding<DataGridSort?>?
  private let rowHeight: CGFloat
  private let stickyHeader: Bool
  private let tint: Tint
  private let onColumnResize: ((String, CGFloat) -> Void)?

  @Environment(\.theme) private var theme
  @State private var ownSelection: Set<Row.ID> = []
  @State private var ownOrder: DataGridSort?
  @State private var widths: [String: CGFloat] = [:]
  @State private var initialWidth: CGFloat?
  @State private var hovered: Row.ID?
  @State private var anchor: Row.ID?
  @State private var active: Row.ID?
  @FocusState private var focused: Bool

  public init(
    _ rows: [Row], columns: [DataGridColumn<Row>],
    selection: Binding<Set<Row.ID>>? = nil, sort: Binding<DataGridSort?>? = nil,
    rowHeight: CGFloat = 32, stickyHeader: Bool = true, tint: Tint = .primary,
    onColumnResize: ((String, CGFloat) -> Void)? = nil
  ) {
    self.rows = rows
    self.columns = columns
    self.selection = selection
    self.sort = sort
    self.rowHeight = max(1, rowHeight)
    self.stickyHeader = stickyHeader
    self.tint = tint
    self.onColumnResize = onColumnResize
  }

  private var selected: Set<Row.ID> { selection?.wrappedValue ?? ownSelection }
  private var order: DataGridSort? { if let sort { return sort.wrappedValue }; return ownOrder }

  private var data: [Row] {
    guard let order, let before = columns.first(where: { $0.id == order.column })?.before else {
      return rows
    }
    return rows.sorted { order.descending ? before($1, $0) : before($0, $1) }
  }

  private func width(_ column: DataGridColumn<Row>) -> CGFloat {
    max(column.minimum, widths[column.id] ?? column.width)
  }

  private func cycle(_ id: String) {
    let next: DataGridSort? = order?.column != id ? DataGridSort(column: id)
      : order?.descending == true ? nil : DataGridSort(column: id, descending: true)
    if let sort { sort.wrappedValue = next } else { ownOrder = next }
  }

  private func set(_ ids: Set<Row.ID>) {
    if let selection { selection.wrappedValue = ids } else { ownSelection = ids }
  }

  private func pick(_ id: Row.ID, in items: [Row], toggle: Bool = false) {
    let flags = NSApp.currentEvent?.modifierFlags ?? []
    var next = toggle || flags.contains(.command) ? selected : []
    if flags.contains(.shift),
      let first = items.firstIndex(where: { $0.id == (anchor ?? active ?? items.first?.id) }),
      let last = items.firstIndex(where: { $0.id == id })
    {
      anchor = items[first].id
      next.formUnion(items[min(first, last)...max(first, last)].map(\.id))
    } else {
      anchor = id
      if !next.insert(id).inserted { next.remove(id) }
    }
    set(next)
    active = id
    focused = true
  }

  public var body: some View {
    let vars = theme.vars
    let items = data
    let current = active ?? items.first?.id
    let minimum = columns.reduce(vars.spacing10) { $0 + width($1) }
    GeometryReader { bounds in
      ScrollViewReader { proxy in
        ScrollView([.horizontal, .vertical]) {
          LazyVStack(spacing: 0, pinnedViews: stickyHeader ? [.sectionHeaders] : []) {
            Section {
              ForEach(items) { row in
                line(row, in: items, focused: focused && active == row.id)
              }
            } header: {
              header.id(Target.header)
            }
          }
          .frame(width: max(minimum, bounds.size.width))
        }
        .focusable()
        .focused($focused)
        .onChange(of: order) { _ in
          proxy.scrollTo(Target.header, anchor: .topLeading)
        }
        .onMoveCommand { direction in
          guard direction == .up || direction == .down, !items.isEmpty else { return }
          let from = items.firstIndex { $0.id == current } ?? 0
          let index = min(items.count - 1, max(0, from + (direction == .up ? -1 : 1)))
          let id = items[index].id
          if NSApp.currentEvent?.modifierFlags.contains(.shift) == true { pick(id, in: items) }
          active = id
          proxy.scrollTo(id)
        }
        .onKeyPressIfAvailable { if let current { pick(current, in: items, toggle: true) } }
      }
    }
    .padding(vars.strokeHairline)
    .clipShape(RoundedRectangle(cornerRadius: vars.radiusLarge))
    .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.radiusLarge)
  }

  private var header: some View {
    let vars = theme.vars
    let ids = selected
    let count = ids.isEmpty ? 0 : rows.lazy.filter { ids.contains($0.id) }.count
    let all = count > 0 && count == rows.count
    return HStack(spacing: 0) {
      Checkbox(checked: all, indeterminate: count > 0 && !all, onCheckedChange: { _ in
        set(all ? [] : Set(rows.map(\.id)))
      }, tint: tint, enabled: !rows.isEmpty) { EmptyView() }
        .accessibilityLabel("Select all rows")
        .frame(width: vars.spacing10)
      ForEach(columns) { column in
        let sorted = order?.column == column.id
        let mark = sorted ? (order?.descending == true ? " ↓" : " ↑") : ""
        let heading = Text(column.title + mark)
          .lineLimit(1)
          .padding(.horizontal, vars.spacing3)
          .frame(width: width(column), alignment: column.align == .end ? .trailing : .leading)
          .contentShape(Rectangle())
        Group {
          if column.before != nil {
            SwiftUI.Button(action: { cycle(column.id) }) { heading }.buttonStyle(.plain)
          } else { heading }
        }
        .foregroundStyle(sorted ? vars.colorContent : vars.colorContentSubtle)
        .overlay(alignment: .trailing) {
          Rectangle().fill(vars.colorBorderMuted)
            .frame(width: vars.strokeHairline, height: vars.spacing5)
            .frame(width: vars.spacing2)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
              .onChanged { event in
                let start = initialWidth ?? width(column)
                initialWidth = start
                let next = max(column.minimum, (start + event.translation.width).rounded())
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

  private func line(_ row: Row, in items: [Row], focused: Bool) -> some View {
    let vars = theme.vars
    let chosen = selected.contains(row.id)
    return HStack(spacing: 0) {
      Checkbox(checked: chosen, onCheckedChange: { _ in
        pick(row.id, in: items, toggle: true)
      }, tint: tint) { EmptyView() }
        .accessibilityLabel("Select row")
        .frame(width: vars.spacing10)
      HStack(spacing: 0) {
        ForEach(columns) { column in
          column.cell(row)
            .lineLimit(1)
            .padding(.horizontal, vars.spacing3)
            .frame(width: width(column), alignment: column.align == .end ? .trailing : .leading)
            .clipped()
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      .contentShape(Rectangle())
      .onTapGesture { pick(row.id, in: items) }
    }
    .font(vars.bodyMedium.font)
    .foregroundStyle(vars.colorContent)
    .frame(height: rowHeight)
    .onHover { inside in
      if inside { hovered = row.id } else if hovered == row.id { hovered = nil }
    }
    .background(hovered == row.id ? vars.controlColor(.normal, .surface, tint: tint, state: .hovered)
      : chosen ? vars.ramp(tint)[600].opacity(vars.washSurface) : Color.clear)
    .rule(vars.colorBorder, edge: .bottom, width: vars.strokeHairline)
    .overlay { if focused { Rectangle().strokeBorder(vars.focusRing, lineWidth: vars.focusWidth) } }
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(chosen ? [.isSelected] : [])
  }
}

private extension View {
  @ViewBuilder func onKeyPressIfAvailable(_ toggle: @escaping () -> Void) -> some View {
    if #available(macOS 14, *) {
      onKeyPress(keys: [.space, .return]) { _ in toggle(); return .handled }
    } else { self }
  }
}
#endif
