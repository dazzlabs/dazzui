import FluentIcons
import SwiftUI

public struct ActivityBarItem: Identifiable {
  public let id: String
  public var label: String
  public var icon: FluentIcon
  public var unread: Int
  public var enabled: Bool
  public init(_ id: String, label: String, icon: FluentIcon, unread: Int = 0, enabled: Bool = true)
  {
    self.id = id
    self.label = label
    self.icon = icon
    self.unread = unread
    self.enabled = enabled
  }
}

/// The two groups form one keyboard sequence. Item IDs must be unique across both.
public struct ActivityBar: View {
  @Environment(\.theme) private var theme
  @Binding private var selection: String
  @FocusState private var focused: String?
  private let items: [ActivityBarItem]
  private let bottom: [ActivityBarItem]

  public init(selection: Binding<String>, items: [ActivityBarItem], bottom: [ActivityBarItem] = [])
  {
    _selection = selection
    self.items = items
    self.bottom = bottom
  }

  public var body: some View {
    let v = theme.vars
    TooltipProvider {
      VStack(spacing: 0) {
        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 0) { ForEach(items) { item in button(item) } }
        }
        ForEach(bottom) { item in button(item) }
      }
      .padding(.vertical, v.spacing1)
      .frame(width: v.frameSidebarIconWidth)
      .background(v.colorSurfaceColumn)
      .rule(v.colorBorder, edge: .trailing, width: v.strokeHairline)
    }
  }

  private func button(_ item: ActivityBarItem) -> some View {
    let v = theme.vars
    let active = selection == item.id
    return IconButton(
      label: item.label, icon: item.icon, size: .large, tint: active ? .primary : .neutral,
      enabled: item.enabled, tooltipSide: .right
    ) {
      selection = item.id
    }
    .focused($focused, equals: item.id)
    .accessibilityAddTraits(active ? .isSelected : [])
    .accessibilityValue(item.unread > 0 ? "\(item.unread) unread" : "")
    .frame(width: v.frameSidebarIconWidth, height: v.spacing4 * 2 + v.spacing2)
    .overlay(alignment: .leading) {
      if active {
        Capsule().fill(v.controlColor(.filled, .surface, tint: .primary, state: .normal))
          .frame(width: v.spacing05, height: v.spacing3 * 2)
      }
    }
    .overlay(alignment: .bottomTrailing) {
      if item.unread > 0 {
        Badge(size: .small, variant: .filled) {
          Text(item.unread > 99 ? "99+" : String(item.unread))
        }
        .scaleEffect(0.75, anchor: .bottomTrailing)
        .padding(.trailing, v.spacing1)
        .accessibilityHidden(true).allowsHitTesting(false)
      }
    }
    #if os(macOS)
      .onMoveCommand { direction in
        guard direction == .up || direction == .down else { return }
        let targets = (items + bottom).filter(\.enabled)
        guard let index = targets.firstIndex(where: { $0.id == item.id }) else { return }
        let next = targets[(index + (direction == .down ? 1 : -1) + targets.count) % targets.count]
        selection = next.id
        focused = next.id
      }
    #endif
  }
}
