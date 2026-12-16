import SwiftUI
import FluentIcons

public struct CommandItem: Identifiable {
  public var id: String
  public var label: String
  public var group: String?
  public var detail: String?
  public var icon: FluentIcon?
  public var shortcut: String?
  public var items: [CommandItem]?
  public var onSelect: (() -> Void)?

  public init(id: String, label: String, group: String? = nil, detail: String? = nil,
              icon: FluentIcon? = nil, shortcut: String? = nil, items: [CommandItem]? = nil,
              onSelect: (() -> Void)? = nil) {
    self.id = id
    self.label = label
    self.group = group
    self.detail = detail
    self.icon = icon
    self.shortcut = shortcut
    self.items = items
    self.onSelect = onSelect
  }
}

/// Present inside windowDialog. Supply a custom filter or return true for
/// every item when the host already filtered asynchronous results.
public struct CommandPalette: View {
  public var items: [CommandItem]
  public var placeholder: String
  public var loading: Bool
  public var empty: String
  public var footer: String?
  public var filter: ((CommandItem, String) -> Bool)?
  public var onQueryChange: ((String) -> Void)?
  @Environment(\.closeOverlay) private var close
  @Environment(\.theme) private var theme
  @State private var query = ""
  @State private var path: [String] = []
  @State private var highlight: String?
  @State private var listHeight: CGFloat?

  public init(items: [CommandItem], placeholder: String = "Search commands…",
              loading: Bool = false, empty: String = "No commands found", footer: String? = nil,
              filter: ((CommandItem, String) -> Bool)? = nil,
              onQueryChange: ((String) -> Void)? = nil) {
    self.items = items
    self.placeholder = placeholder
    self.loading = loading
    self.empty = empty
    self.footer = footer
    self.filter = filter
    self.onQueryChange = onQueryChange
  }

  private var level: (String, [CommandItem]) {
    var title = placeholder
    var entries = items
    for id in path {
      guard let parent = entries.first(where: { $0.id == id }), let children = parent.items else { break }
      title = parent.label
      entries = children
    }
    return (title, entries)
  }

  private var rows: [CommandItem] {
    guard !loading else { return [] }
    let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
    let matches = level.1.filter { item in
      if search.isEmpty { return true }
      if let filter { return filter(item, search) }
      return [item.label, item.detail, item.group].contains { $0?.localizedCaseInsensitiveContains(search) == true }
    }
    var seen: Set<String> = []
    let order = matches.map { $0.group ?? "" }.filter { seen.insert($0).inserted }
    let grouped = Dictionary(grouping: matches) { $0.group ?? "" }
    return order.flatMap { grouped[$0] ?? [] }
  }

  public var body: some View {
    let vars = theme.vars
    let results = rows
    let active = results.first { $0.id == highlight } ?? results.first
    Dialog(onDismiss: { close?() }) {
      #if os(macOS)
      CommandSearch(query: $query, placeholder: level.0, size: vars.bodyMedium.size,
                    color: vars.colorContent, muted: vars.colorContentMuted) { command in
        switch command {
        case #selector(NSResponder.moveUp(_:)), #selector(NSResponder.moveDown(_:)):
          guard let index = results.firstIndex(where: { $0.id == active?.id }) else { return true }
          let offset = command == #selector(NSResponder.moveUp(_:)) ? -1 : 1
          highlight = results[(index + results.count + offset) % results.count].id
        case #selector(NSResponder.deleteBackward(_:)):
          guard query.isEmpty, !path.isEmpty else { return false }
          highlight = path.removeLast()
        case #selector(NSResponder.insertNewline(_:)):
          if let active { choose(active) }
        case #selector(NSResponder.cancelOperation(_:)):
          close?()
        default: return false
        }
        return true
      }
      .frame(height: vars.bodyMedium.lineHeight)
      .padding(.horizontal, vars.spacing4)
      .padding(.vertical, vars.spacing3)
      .rule(vars.colorBorder, edge: .bottom, width: vars.strokeHairline)
      #else
      SwiftUI.TextField(placeholder, text: $query)
        .onSubmit { if let active { choose(active) } }
        .padding(vars.spacing3)
      #endif
      if results.isEmpty {
        Group {
          if loading { Spinner(size: .small) }
          else { Text(empty).foregroundStyle(vars.colorContentMuted) }
        }
        .padding(vars.spacing5)
      } else {
        ScrollViewReader { proxy in
          ScrollView {
            VStack(spacing: 0) {
              ForEach(Array(results.enumerated()), id: \.element.id) { index, item in
                if let group = item.group, index == 0 || results[index - 1].group != group {
                  caption(group).padding(vars.spacing2)
                }
                row(item, selected: active?.id == item.id).id(item.id)
              }
            }
            .padding(vars.spacing1)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
          }
          .frame(height: min(listHeight ?? vars.spacing20, vars.spacing20 * 4))
          .onChange(of: active?.id) { id in if let id { proxy.scrollTo(id) } }
        }
      }
      if let footer {
        caption(footer)
          .padding(.horizontal, vars.spacing3)
          .padding(.vertical, vars.spacing2)
          .rule(vars.colorBorder, edge: .top, width: vars.strokeHairline)
      }
    }
    .onChange(of: query) { value in
      highlight = nil
      onQueryChange?(value)
    }
  }

  private func caption(_ value: String) -> some View {
    Text(value)
      .font(.system(size: theme.vars.captionSmall.size))
      .foregroundStyle(theme.vars.colorContentMuted)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func row(_ item: CommandItem, selected: Bool) -> some View {
    let vars = theme.vars
    return SwiftUI.Button { choose(item) } label: {
      HStack(spacing: vars.spacing2) {
        if let icon = item.icon { Icon(icon) }
        Text(item.label)
        if let detail = item.detail { caption(detail) }
        Spacer(minLength: 0)
        if let shortcut = item.shortcut { KeyCap(shortcut) }
        if item.items != nil { Text("›") }
      }
      .lineLimit(1)
      .font(.system(size: vars.labelMedium.size))
      .padding(.vertical, vars.menuItemPadding)
      .padding(.horizontal, vars.spacing2)
      .background(selected ? vars.controlColor(.normal, .surface, tint: .neutral, state: .hovered) : .clear,
                  in: RoundedRectangle(cornerRadius: vars.radiusLarge - vars.spacing1))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .onHover { if $0 { highlight = item.id } }
    .accessibilityAddTraits(selected ? .isSelected : [])
  }

  private func choose(_ item: CommandItem) {
    if item.items != nil {
      query = ""
      highlight = nil
      path.append(item.id)
    } else {
      close?()
      item.onSelect?()
    }
  }
}

public extension View {
  func commandPalette(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> CommandPalette) -> some View {
    windowDialog(isPresented: isPresented) {
      VStack(spacing: 0) {
        content()
        Spacer(minLength: 0)
      }
    }
  }
}

#if os(macOS)
/// Route editing commands after the input method has handled marked text.
private struct CommandSearch: NSViewRepresentable {
  @Binding var query: String
  let placeholder: String
  let size: CGFloat
  let color: Color
  let muted: Color
  let command: (Selector) -> Bool

  func makeCoordinator() -> Coordinator { Coordinator(self) }

  func makeNSView(context: Context) -> NSTextField {
    let field = NSTextField()
    field.isBordered = false
    field.drawsBackground = false
    field.focusRingType = .none
    field.usesSingleLineMode = true
    field.delegate = context.coordinator
    DispatchQueue.main.async { [weak field] in
      guard let field else { return }
      field.window?.makeFirstResponder(field)
    }
    return field
  }

  func updateNSView(_ field: NSTextField, context: Context) {
    context.coordinator.owner = self
    if field.stringValue != query { field.stringValue = query }
    field.font = .systemFont(ofSize: size)
    field.textColor = NSColor(color)
    field.setAccessibilityLabel(placeholder)
    field.placeholderAttributedString = NSAttributedString(string: placeholder,
      attributes: [.foregroundColor: NSColor(muted)])
  }

  final class Coordinator: NSObject, NSTextFieldDelegate {
    var owner: CommandSearch
    init(_ owner: CommandSearch) { self.owner = owner }
    func controlTextDidChange(_ notification: Notification) {
      guard let field = notification.object as? NSTextField else { return }
      owner.query = field.stringValue
    }
    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
      !textView.hasMarkedText() && owner.command(commandSelector)
    }
  }
}
#endif
