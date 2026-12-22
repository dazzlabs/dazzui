import SwiftUI

/// A secondary command has a single identity and action in both presentations.
public struct ToolbarAction: Identifiable {
  public let id: String
  public var label: String
  public var enabled: Bool
  public var action: () -> Void

  public init(_ label: String, id: String? = nil, enabled: Bool = true, action: @escaping () -> Void) {
    self.id = id ?? label
    self.label = label
    self.enabled = enabled
    self.action = action
  }
}

/// Mark each primary control with toolbarControl() so the arrows follow
/// the visible controls, including those inside groups.
public struct Toolbar<Content: View>: View {
  public var axis: Axis
  public var secondary: [ToolbarAction]
  public var overflowLabel: String
  private let content: Content
  @Environment(\.theme) private var theme
  @Environment(\.layoutDirection) private var direction
  @State private var controls: [Namespace.ID] = []
  @State private var active: Namespace.ID?
  @FocusState private var focus: Namespace.ID?

  public init(
    _ axis: Axis = .horizontal,
    secondary: [ToolbarAction] = [],
    overflowLabel: String = "More actions",
    @ViewBuilder content: () -> Content
  ) {
    self.axis = axis
    self.secondary = secondary
    self.overflowLabel = overflowLabel
    self.content = content()
  }

  public var body: some View {
    let layout = toolbarLayout(axis, gap: theme.vars.spacing15)
    layout {
      content.fixedSize()
      if !secondary.isEmpty {
        ViewThatFits(in: axis == .horizontal ? .horizontal : .vertical) {
          layout {
            ForEach(secondary) { item in
              Button(item.label, variant: .plain, tint: .neutral, enabled: item.enabled, action: item.action)
                .toolbarControl(enabled: item.enabled)
            }
          }.fixedSize()
          Menu(items: secondary.map { item in
            MenuItem(id: item.id, label: item.label, disabled: !item.enabled, onSelect: item.action)
          }, side: axis == .horizontal ? .bottom : .trailing) { trigger in
            IconButton(label: overflowLabel, icon: .moreHorizontal20Regular, action: trigger.toggle)
              .toolbarControl()
          }
        }
      }
    }
    .environment(\.commandAxis, axis)
    .environment(\.toolbarFocus, ToolbarFocus(active: active, focus: $focus))
    .onPreferenceChange(ToolbarIDs.self) { ids in
      controls = ids
      if !ids.contains(where: { $0 == active }) { active = ids.first }
    }
    .onChange(of: focus) { next in
      if let next { active = next }
    }
    #if os(macOS)
    .onMoveCommand { move in
      guard let focus, let index = controls.firstIndex(of: focus) else { return }
      let step: Int
      switch (axis, move) {
      case (.horizontal, .left): step = direction == .rightToLeft ? 1 : -1
      case (.horizontal, .right): step = direction == .rightToLeft ? -1 : 1
      case (.vertical, .up): step = -1
      case (.vertical, .down): step = 1
      default: return
      }
      let next = controls[(index + step + controls.count) % controls.count]
      active = next
      self.focus = next
    }
    #endif
    .accessibilityElement(children: .contain)
  }
}

private func toolbarLayout(_ axis: Axis, gap: CGFloat) -> AnyLayout {
  axis == .horizontal ? AnyLayout(HStackLayout(spacing: gap)) : AnyLayout(VStackLayout(spacing: gap))
}

public struct ToolbarGroup<Content: View>: View {
  private let content: Content
  @Environment(\.commandAxis) private var axis
  @Environment(\.theme) private var theme

  public init(@ViewBuilder content: () -> Content) { self.content = content() }

  public var body: some View {
    let layout = toolbarLayout(axis, gap: theme.vars.spacing05)
    layout { content }
      .accessibilityElement(children: .contain)
  }
}

public struct ToolbarSeparator: View {
  @Environment(\.commandAxis) private var axis
  @Environment(\.theme) private var theme

  public init() {}

  public var body: some View {
    let vars = theme.vars
    Rectangle()
      .fill(vars.colorBorderStrong)
      .frame(width: axis == .horizontal ? vars.strokeHairline : vars.iconMedium,
             height: axis == .horizontal ? vars.iconMedium : vars.strokeHairline)
      .accessibilityHidden(true)
  }
}

private struct ToolbarIDs: PreferenceKey {
  static let defaultValue: [Namespace.ID] = []
  static func reduce(value: inout [Namespace.ID], nextValue: () -> [Namespace.ID]) { value += nextValue() }
}

private struct ToolbarFocus {
  let active: Namespace.ID?
  let focus: FocusState<Namespace.ID?>.Binding
}

private struct ToolbarFocusKey: EnvironmentKey {
  static let defaultValue: ToolbarFocus? = nil
}

private struct CommandAxisKey: EnvironmentKey {
  static let defaultValue = Axis.horizontal
}

private extension EnvironmentValues {
  var commandAxis: Axis {
    get { self[CommandAxisKey.self] }
    set { self[CommandAxisKey.self] = newValue }
  }

  var toolbarFocus: ToolbarFocus? {
    get { self[ToolbarFocusKey.self] }
    set { self[ToolbarFocusKey.self] = newValue }
  }
}

private struct ToolbarControl: ViewModifier {
  let enabled: Bool
  @Namespace private var id
  @Environment(\.toolbarFocus) private var toolbar

  func body(content: Content) -> some View {
    if let toolbar {
      content
        .focusable(enabled && toolbar.active == id)
        .focused(toolbar.focus, equals: id)
        .preference(key: ToolbarIDs.self, value: enabled ? [id] : [])
    } else {
      content
    }
  }
}

public extension View {
  /// Apply to each button, toggle or input, in display order.
  func toolbarControl(enabled: Bool = true) -> some View {
    modifier(ToolbarControl(enabled: enabled))
  }
}
