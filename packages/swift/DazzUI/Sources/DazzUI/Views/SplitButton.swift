import SwiftUI

private struct ButtonGroupAxisKey: EnvironmentKey {
  static let defaultValue: Axis? = nil
}

extension EnvironmentValues {
  var buttonGroupAxis: Axis? {
    get { self[ButtonGroupAxisKey.self] }
    set { self[ButtonGroupAxisKey.self] = newValue }
  }
}

/// A run of actions sharing an outer edge. Match the group's size and
/// border recipe to the buttons. Each control keeps its own action.
public struct ButtonGroup<Content: View>: View {
  public var axis: Axis
  public var size: ControlSize
  public var variant: ControlVariant
  public var tint: Tint
  private let content: Content
  @Environment(\.theme) private var theme
  @Environment(\.isEnabled) private var enabled

  public init(
    _ axis: Axis = .horizontal, size: ControlSize = .medium,
    variant: ControlVariant = .recessed, tint: Tint = .primary,
    @ViewBuilder content: () -> Content
  ) {
    self.axis = axis
    self.size = size
    self.variant = variant
    self.tint = tint
    self.content = content()
  }

  public var body: some View {
    let vars = theme.vars
    let radius = vars.metrics(size).radius
    let border = vars.controlColor(variant, .border, tint: tint, state: enabled ? .normal : .disabled)
    JoinedButtons(axis: axis, overlap: vars.spacingPx) { content }
      .environment(\.buttonGroupAxis, axis)
      .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
      .border(border, width: vars.spacingPx, cornerRadius: radius)
      .accessibilityElement(children: .contain)
  }
}

private struct JoinedButtons: Layout {
  let axis: Axis
  let overlap: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
    let seams = CGFloat(max(0, sizes.count - 1)) * overlap
    if axis == .horizontal {
      return CGSize(width: sizes.reduce(0) { $0 + $1.width } - seams, height: sizes.map(\.height).max() ?? 0)
    }
    return CGSize(width: sizes.map(\.width).max() ?? 0, height: sizes.reduce(0) { $0 + $1.height } - seams)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    var origin = bounds.origin
    for view in subviews {
      var size = view.sizeThatFits(.unspecified)
      if axis == .vertical { size.width = bounds.width }
      view.place(at: origin, proposal: ProposedViewSize(size))
      if axis == .horizontal { origin.x += size.width - overlap }
      else { origin.y += size.height - overlap }
    }
  }
}

/// One command and a separate menu trigger. Menu inherits the host's
/// custom or native presentation.
public struct SplitButton<Label: View>: View {
  public var items: [MenuItem]
  public var menuLabel: String
  public var size: ControlSize
  public var variant: ControlVariant
  public var tint: Tint
  public var enabled: Bool
  public var loading: Bool
  public var action: () -> Void
  private let label: () -> Label
  @Environment(\.theme) private var theme

  public init(
    items: [MenuItem], menuLabel: String = "More actions", size: ControlSize = .medium,
    variant: ControlVariant = .filled, tint: Tint = .primary, enabled: Bool = true,
    loading: Bool = false, action: @escaping () -> Void,
    @ViewBuilder label: @escaping () -> Label
  ) {
    self.items = items
    self.menuLabel = menuLabel
    self.size = size
    self.variant = variant
    self.tint = tint
    self.enabled = enabled
    self.loading = loading
    self.action = action
    self.label = label
  }

  public var body: some View {
    let vars = theme.vars
    ButtonGroup(size: size, variant: variant, tint: tint) {
      Button(size: size, variant: variant, tint: tint, enabled: enabled,
             loading: loading, action: action, label: label)
      Menu(items: items) { trigger in
        IconButton(label: menuLabel, size: size, variant: variant, tint: tint,
                   enabled: enabled && !loading && !items.isEmpty, action: trigger.toggle) {
          Icon(.chevronDown12Regular, size: vars.iconSmall)
        }
        .overlay(alignment: .leading) {
          if variant != .normal && variant != .outlined {
            Rectangle().fill(vars.colorBorderStrong)
              .frame(width: vars.spacingPx)
              .padding(.vertical, vars.spacing1)
              .allowsHitTesting(false)
          }
        }
      }
    }
    .joinedGlass(
      radius: vars.metrics(size).radius, variant: variant, tint: tint, enabled: enabled && !loading
    )
    .disabled(!enabled || loading)
  }
}
