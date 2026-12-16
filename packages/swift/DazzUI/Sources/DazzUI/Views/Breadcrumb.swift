import SwiftUI
import FluentIcons

public struct BreadcrumbItem: Identifiable {
  public var id: String
  public var label: String
  public var icon: FluentIcon?

  public init(id: String, label: String, icon: FluentIcon? = nil) {
    self.id = id
    self.label = label
    self.icon = icon
  }
}

/// A path whose middle ancestors move together into a Menu. Supply
/// onPathSubmit to make the unused part of the bar editable.
public struct Breadcrumb: View {
  public var items: [BreadcrumbItem]
  public var path: String?
  public var separator: AnyView?
  public var overflowLabel: String
  public var editLabel: String
  public var onNavigate: (BreadcrumbItem) -> Void
  public var onPathSubmit: ((String) -> Void)?
  @Environment(\.theme) private var theme
  @Environment(\.layoutDirection) private var direction
  @FocusState private var focused: Bool
  @State private var editing = false
  @State private var draft = ""

  public init(
    items: [BreadcrumbItem], path: String? = nil, separator: (any View)? = nil,
    overflowLabel: String = "Parent folders", editLabel: String = "Edit path",
    onNavigate: @escaping (BreadcrumbItem) -> Void, onPathSubmit: ((String) -> Void)? = nil
  ) {
    self.items = items
    self.path = path
    self.separator = separator.map { AnyView($0) }
    self.overflowLabel = overflowLabel
    self.editLabel = editLabel
    self.onNavigate = onNavigate
    self.onPathSubmit = onPathSubmit
  }

  public var body: some View {
    if editing {
      TextField(text: $draft, size: .small, onSubmit: {
        editing = false
        if !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
          onPathSubmit?(draft)
        }
      })
      .accessibilityLabel(editLabel)
      .focused($focused)
      .onAppear { focused = true }
      .onChange(of: focused) { if !$0 { editing = false } }
      #if os(macOS)
      .onExitCommand { editing = false }
      #endif
    } else {
      HStack(spacing: 0) {
        ViewThatFits(in: .horizontal) {
          HStack(spacing: 0) {
            ForEach(items) { item in
              if item.id != items.first?.id { divider }
              segment(item)
            }
          }.fixedSize()
          HStack(spacing: 0) {
            if let first = items.first { segment(first) }
            if items.count > 2 {
              divider
              Menu(items: parents, align: .start) { trigger in
                IconButton(label: overflowLabel, icon: .moreHorizontal20Regular,
                           size: .small, action: trigger.toggle)
              }
              .fixedSize()
            }
            if items.count > 1, let last = items.last {
              divider
              segment(last)
            }
          }
        }
        if onPathSubmit != nil {
          SwiftUI.Button(action: beginEditing) {
            Color.clear.frame(maxWidth: .infinity).contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityLabel(editLabel)
          .layoutPriority(-1)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .frame(height: theme.vars.metrics(.small).size)
      .accessibilityElement(children: .contain)
    }
  }

  private func beginEditing() {
    draft = path ?? items.map(\.label).joined(separator: "/")
    editing = true
  }

  private var parents: [MenuItem] {
    items.dropFirst().dropLast().map { parent in
      MenuItem(id: parent.id, label: parent.label, icon: parent.icon.map { AnyView(Icon($0)) },
               onSelect: { onNavigate(parent) })
    }
  }

  private var divider: some View {
    Group {
      if let separator {
        separator
      } else {
        Icon(direction == .rightToLeft ? .chevronLeft12Regular : .chevronRight12Regular,
             size: theme.vars.iconSmall)
      }
    }
    .foregroundStyle(theme.vars.colorContentFaint)
    .fixedSize()
    .accessibilityHidden(true)
  }

  private func segment(_ item: BreadcrumbItem) -> some View {
    let current = items.last?.id == item.id
    let vars = theme.vars
    let face = vars.metrics(.small).content
    return Button(size: .small, variant: .plain, tint: .neutral,
                  leading: item.icon.map { Icon($0) }, action: { onNavigate(item) }) {
      Text(item.label)
        .font(face.resolvedFont(weight: current ? face.weight : vars.bodyMedium.weight))
        .foregroundStyle(current ? vars.colorContent : vars.colorContentMuted)
        .truncationMode(.tail)
    }
    .accessibilityAddTraits(current ? .isSelected : [])
  }
}
