#if os(macOS)
import AppKit
import SwiftUI

/// A single column with the same selection and scrolling model as GridList.
public struct ListView<Item: Identifiable, Content: View>: View {
  private let list: GridList<Item, Content>

  public init(
    _ items: [Item], itemHeight: CGFloat = 32, multiple: Bool = false,
    selection: Binding<Set<Item.ID>>? = nil, section: ((Item) -> String)? = nil,
    empty: String? = nil, loading: String? = nil, followTail: Bool = false,
    tint: Tint = .primary, @ViewBuilder content: @escaping (Item) -> Content
  ) {
    list = GridList(
      items, columns: 1, itemHeight: itemHeight, multiple: multiple,
      selection: selection, section: section, empty: empty, loading: loading,
      followTail: followTail, tint: tint, content: content)
  }

  public var body: some View { list }
}

private struct ListSection: Identifiable {
  let title: String?
  let range: Range<Int>
  var id: Int { range.lowerBound }
}

/// Consecutive items with the same section title share a pinned heading.
/// Supply a bounded height. Only the visible item views need to be built.
public struct GridList<Item: Identifiable, Content: View>: View {
  private let items: [Item]
  private let columns: Int
  private let itemHeight: CGFloat
  private let multiple: Bool
  private let selection: Binding<Set<Item.ID>>?
  private let groups: [ListSection]
  private let status: String?
  private let followTail: Bool
  private let tint: Tint
  private let content: (Item) -> Content

  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool
  @State private var own: Set<Item.ID> = []
  @State private var active: Item.ID?
  @State private var anchor: Item.ID?

  public init(
    _ items: [Item], columns: Int, itemHeight: CGFloat = 32, multiple: Bool = false,
    selection: Binding<Set<Item.ID>>? = nil, section: ((Item) -> String)? = nil,
    empty: String? = nil, loading: String? = nil, followTail: Bool = false,
    tint: Tint = .primary, @ViewBuilder content: @escaping (Item) -> Content
  ) {
    self.items = items
    self.columns = max(columns, 1)
    self.itemHeight = max(itemHeight, 1)
    self.multiple = multiple
    self.selection = selection
    self.status = loading ?? (items.isEmpty ? empty : nil)
    self.followTail = followTail
    self.tint = tint
    self.content = content
    var result: [ListSection] = []
    var start = 0
    while start < items.count {
      let title = section?(items[start])
      var end = start + 1
      if let section {
        while end < items.count && section(items[end]) == title { end += 1 }
      } else { end = items.count }
      result.append(ListSection(title: title, range: start..<end))
      start = end
    }
    self.groups = result
  }

  private var selected: Set<Item.ID> { selection?.wrappedValue ?? own }
  private var current: Int { items.firstIndex { $0.id == active } ?? 0 }

  private func choose(_ index: Int, toggle: Bool = false) {
    let flags = NSApp.currentEvent?.modifierFlags ?? []
    let id = items[index].id
    var next = multiple && (toggle || flags.contains(.command)) ? selected : []
    if multiple && flags.contains(.shift) {
      let start = items.firstIndex { $0.id == anchor } ?? current
      anchor = items[start].id
      next.formUnion(items[min(start, index)...max(start, index)].map(\.id))
    } else {
      anchor = id
      if !next.insert(id).inserted { next.remove(id) }
    }
    if let selection { selection.wrappedValue = next } else { own = next }
    active = id
    focused = true
  }

  private func move(_ direction: MoveCommandDirection, proxy: ScrollViewProxy) {
    let start = current
    guard let group = groups.firstIndex(where: { $0.range.contains(start) }) else { return }
    let range = groups[group].range
    let column = (start - range.lowerBound) % columns
    var next = start
    switch direction {
    case .left: next = max(0, start - 1)
    case .right: next = min(items.count - 1, start + 1)
    case .up:
      if range.contains(start - columns) { next = start - columns }
      else if group > 0 {
        let previous = groups[group - 1].range
        let lastRow = previous.lowerBound + (previous.count - 1) / columns * columns
        next = min(previous.upperBound - 1, lastRow + column)
      }
    case .down:
      if range.contains(start - column + columns) { next = min(range.upperBound - 1, start + columns) }
      else if group + 1 < groups.count {
        let following = groups[group + 1].range
        next = min(following.upperBound - 1, following.lowerBound + column)
      }
    default: return
    }
    if multiple && NSApp.currentEvent?.modifierFlags.contains(.shift) == true { choose(next) }
    active = items[next].id
    proxy.scrollTo(items[next].id)
  }

  private enum Target { case tail }

  public var body: some View {
    let vars = theme.vars
    ScrollViewReader { proxy in
      ScrollView {
        VStack(spacing: 0) {
          LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(minimum: 0), spacing: 0), count: columns),
            spacing: 0, pinnedViews: [.sectionHeaders]
          ) {
            ForEach(groups) { group in
              Section {
                ForEach(group.range, id: \.self) { index in
                  let item = items[index]
                  ListCell(
                    height: itemHeight, selected: selected.contains(item.id),
                    active: focused && item.id == active, tint: tint,
                    action: { choose(index) }, content: { content(item) }
                  )
                  .id(item.id)
                }
              } header: {
                if let title = group.title {
                  Text(title)
                    .font(vars.labelTiny.font)
                    .foregroundStyle(vars.colorContentMuted)
                    .padding(.horizontal, vars.spacing3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 28)
                    .background(vars.colorSurfaceChrome)
                    .accessibilityAddTraits(.isHeader)
                }
              }
            }
          }
          if let status {
            Text(status)
              .font(vars.bodyMedium.font)
              .foregroundStyle(vars.colorContentSubtle)
              .frame(height: itemHeight)
          }
          Color.clear.frame(height: 0).id(Target.tail)
        }
      }
      .focusable()
      .focused($focused)
      .onMoveCommand { move($0, proxy: proxy) }
      .listActivation { if !items.isEmpty { choose(current, toggle: true) } }
      .onAppear { if followTail { proxy.scrollTo(Target.tail, anchor: .bottom) } }
      .onChange(of: items.count) { _ in
        if followTail { proxy.scrollTo(Target.tail, anchor: .bottom) }
      }
    }
    .padding(vars.strokeHairline)
    .clipShape(RoundedRectangle(cornerRadius: vars.radiusLarge))
    .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.radiusLarge)
  }
}

private struct ListCell<Content: View>: View {
  let height: CGFloat
  let selected: Bool
  let active: Bool
  let tint: Tint
  let action: () -> Void
  let content: () -> Content

  @State private var hovered = false
  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars
    let fill = selected ? vars.controlColor(.tinted, .surface, tint: tint, state: .normal)
      : hovered ? vars.controlColor(.normal, .surface, tint: tint, state: .hovered) : Color.clear
    let shape = RoundedRectangle(cornerRadius: vars.radiusSmall)
    content()
      .lineLimit(1)
      .font(vars.bodyMedium.font)
      .foregroundStyle(selected ? vars.controlColor(.tinted, .content, tint: tint, state: .normal) : vars.colorContent)
      .padding(.horizontal, vars.spacing3)
      .frame(maxWidth: .infinity, alignment: .leading)
      .frame(height: height)
      .background(fill, in: shape)
      .clipShape(shape)
      .overlay { if active { shape.strokeBorder(vars.focusRing, lineWidth: vars.focusWidth) } }
      .contentShape(Rectangle())
      .onHover { hovered = $0 }
      .onTapGesture(perform: action)
      .accessibilityAddTraits(selected ? [.isSelected, .isButton] : [.isButton])
      .accessibilityAction { action() }
  }
}

private extension View {
  @ViewBuilder func listActivation(_ action: @escaping () -> Void) -> some View {
    if #available(macOS 14, *) {
      onKeyPress(keys: [.space, .return]) { _ in action(); return .handled }
    } else { self }
  }
}
#endif
