#if os(macOS)
  import SwiftUI
  import FluentIcons

  public struct DescriptionItem: Hashable {
    public var label: String
    public var value: String
    public var mono: Bool
    public var copyable: Bool
    public init(_ label: String, _ value: String, mono: Bool = false, copyable: Bool = false) {
      self.label = label
      self.value = value
      self.mono = mono
      self.copyable = copyable
    }
  }

  public struct DescriptionList: View {
    public var items: [DescriptionItem]
    public var columns: Int
    public var vertical: Bool
    public var bordered: Bool
    private let pasteboard: NSPasteboard
    @Environment(\.theme) private var theme
    @State private var copied: UUID?
    @State private var selected: DescriptionItem?

    public init(
      items: [DescriptionItem], columns: Int = 1, vertical: Bool = false, bordered: Bool = false,
      pasteboard: NSPasteboard = .general
    ) {
      self.items = items
      self.columns = columns
      self.vertical = vertical
      self.bordered = bordered
      self.pasteboard = pasteboard
    }

    public var body: some View {
      let v = theme.vars
      let tracks = Array(
        repeating: GridItem(.flexible(minimum: 0), spacing: v.spacing3, alignment: .leading),
        count: min(max(1, columns), max(1, items.count)))
      LazyVGrid(columns: tracks, alignment: .leading, spacing: v.spacing2) {
        ForEach(items.indices, id: \.self) { i in
          let item = items[i]
          let tick = selected == item
          let layout =
            vertical
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: v.spacing05))
            : AnyLayout(HStackLayout(spacing: v.spacing2))
          layout {
            Text(item.label).foregroundStyle(v.colorContentSecondary)
              .frame(width: vertical ? nil : v.spacing10 * 2, alignment: .leading)
            HStack(spacing: v.spacing1) {
              Text(item.value).font(
                item.mono ? v.codeFont(size: v.bodySmall.size) : .system(size: v.bodySmall.size)
              )
              .textSelection(.enabled)
              if item.copyable {
                IconButton(
                  label: tick ? "Copied" : "Copy " + item.label,
                  icon: tick ? .checkmark16Regular : .copy16Regular, size: .small
                ) {
                  pasteboard.clearContents()
                  if pasteboard.setString(item.value, forType: .string) {
                    selected = item
                    copied = UUID()
                  }
                }
              }
            }.frame(minHeight: v.spacing6, alignment: .leading)
          }.accessibilityElement(children: .contain)
        }
      }.font(.system(size: v.bodySmall.size))
        .padding(bordered ? v.spacing3 : 0)
        .border(
          v.colorBorder, width: bordered ? v.strokeHairline : 0,
          cornerRadius: v.controlContainerRadius
        )
        .task(id: copied) {
          guard copied != nil else { return }
          try? await Task.sleep(for: .seconds(1.6))
          if !Task.isCancelled { selected = nil }
        }
    }
  }
#endif
