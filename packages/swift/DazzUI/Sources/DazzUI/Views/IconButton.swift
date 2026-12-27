import SwiftUI

/// A square button.
///
/// Colour comes from the shared control state machine, but the default
/// posture — plain variant, neutral tint — carries its own quiet chrome: a
/// subtle-ink glyph that washes grey and darkens to full ink under the
/// pointer. A toolbar row of these has to read as chrome until touched, and
/// the recipes' neutral ramp is too flat a grey for that.
public struct IconButton<Content: View>: View {
  /// Accessible name, also surfaced as the tooltip.
  public var label: String
  public var size: ControlSize
  public var variant: ControlVariant
  public var tint: Tint
  public var enabled: Bool
  /// Which edge of the button the tooltip hangs from. Pass `.bottom` for
  /// buttons sitting in a top toolbar strip so the label never clips at the
  /// window's upper edge.
  public var tooltipSide: TooltipSide
  /// Use the platform's native `.help(_:)` tooltip instead of DazzUI's
  /// `Tooltip` panel.
  public var nativeTooltip: Bool
  /// Optional numeric count badge overlaid at the top-trailing corner.
  public var badgeCount: Int?
  /// Maximum count shown before collapsing to `"<maxCount>+"`.
  public var badgeMaxCount: Int
  /// Tint used by the optional numeric count badge.
  public var badgeTint: Tint
  public var action: () -> Void
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.buttonGroupAxis) private var groupAxis
  @FocusState private var focused: Bool

  public init(
    label: String,
    size: ControlSize = .medium,
    variant: ControlVariant = .plain,
    // Neutral by default: a toolbar of these should read as chrome, not as a
    // row of accented actions. Pass a tint where one button genuinely leads.
    tint: Tint = .neutral,
    enabled: Bool = true,
    tooltipSide: TooltipSide = .top,
    nativeTooltip: Bool = false,
    badgeCount: Int? = nil,
    badgeMaxCount: Int = 99,
    badgeTint: Tint = .primary,
    action: @escaping () -> Void,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.label = label
    self.size = size
    self.variant = variant
    self.tint = tint
    self.enabled = enabled
    self.tooltipSide = tooltipSide
    self.nativeTooltip = nativeTooltip
    self.badgeCount = badgeCount
    self.badgeMaxCount = badgeMaxCount
    self.badgeTint = badgeTint
    self.action = action
    self.content = content
  }

  public var body: some View {
    if nativeTooltip {
      badgedControl(help: enabled ? label : nil)
    } else {
      Tooltip(label, side: tooltipSide, disabled: !enabled, presented: focused) {
        badgedControl(help: nil)
      }
    }
  }

  @ViewBuilder private func badgedControl(help: String?) -> some View {
    let badgeText = badgeCount.flatMap {
      Indicator<EmptyView>.badgeText(for: $0, maxCount: badgeMaxCount)
    }
    let vars = theme.vars
    let control = buttonControl(help: help, badgeValue: badgeText)
    if let badgeCount, badgeText != nil {
      Indicator(
        count: badgeCount,
        maxCount: badgeMaxCount,
        tint: badgeTint,
        alignment: .topTrailing,
        badgeOffset: CGSize(width: vars.spacing15, height: -vars.spacing15)
      ) {
        control
      }
    } else {
      control
    }
  }

  private func buttonControl(help: String?, badgeValue: String?) -> some View {
    let vars = theme.vars
    let metrics = vars.metrics(size)

    let radius = groupAxis == nil ? metrics.radius : 0
    return Pressable(
      action: action,
      enabled: enabled,
      cornerRadius: radius,
      help: help
    ) { state in
      let colors = vars.controlColors(
        variant: variant,
        tint: tint,
        state: state.controlState
      )

      content()
        .environment(\.dazzIconSize, glyphSize)
        .foregroundStyle(foreground(colors: colors, state: state))
        .frame(width: metrics.size, height: metrics.size)
        .frame(maxWidth: groupAxis == .vertical ? .infinity : nil)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
        .background {
          let surface = background(colors: colors, state: state)
          ButtonSurface(variant: variant, surface: surface, radius: radius, state: state) {
            RoundedRectangle(cornerRadius: radius, style: .circular).fill(surface)
          }
        }
        .border(
          colors.border,
          width: vars.spacingPx,
          cornerRadius: radius
        )
        .animation(vars.motion, value: state.controlState)
      .glassPress(state.enabled && state.pressed && groupAxis == nil)
    }
    .accessibilityLabel(label)
    .accessibilityValue(badgeValue ?? "")
    .focused($focused)
    .overlay {
      if groupAxis != nil && focused {
        Rectangle().strokeBorder(vars.focusRing, lineWidth: vars.focusWidth).allowsHitTesting(false)
      }
    }
    .zIndex(groupAxis != nil && focused ? 1 : 0)
    .focusRing(
      visible: groupAxis == nil && focused && enabled,
      color: vars.focusRing,
      cornerRadius: radius,
      width: vars.focusWidth
    )
  }

  private var glyphSize: CGFloat {
    theme.vars.metrics(size).iconSize
  }

  /// Is this the quiet chrome posture the toolbar wants?
  private var chrome: Bool {
    variant == .plain && tint == .neutral
  }

  private func foreground(colors: ControlColors, state: PressableState) -> Color {
    guard chrome, state.enabled else { return colors.content }
    return state.hovered || state.pressed
      ? theme.vars.colorContent
      : theme.vars.colorContentSubtle
  }

  private func background(colors: ControlColors, state: PressableState) -> Color {
    guard chrome, state.enabled else { return colors.surface }
    return state.hovered || state.pressed ? theme.vars.colorSurfaceSubtle : .clear
  }
}

public extension IconButton where Content == Icon {
  /// An icon button drawn from an ``IconGlyph``.
  init(
    label: String,
    icon: IconGlyph,
    size: ControlSize = .medium,
    variant: ControlVariant = .plain,
    tint: Tint = .neutral,
    enabled: Bool = true,
    tooltipSide: TooltipSide = .top,
    nativeTooltip: Bool = false,
    badgeCount: Int? = nil,
    badgeMaxCount: Int = 99,
    badgeTint: Tint = .primary,
    action: @escaping () -> Void
  ) {
    self.init(
      label: label,
      size: size,
      variant: variant,
      tint: tint,
      enabled: enabled,
      tooltipSide: tooltipSide,
      nativeTooltip: nativeTooltip,
      badgeCount: badgeCount,
      badgeMaxCount: badgeMaxCount,
      badgeTint: badgeTint,
      action: action,
      content: { Icon(icon) }
    )
  }

  /// An icon button drawn from a built-in ``SystemIcon``.
  init(
    label: String,
    icon: SystemIcon,
    size: ControlSize = .medium,
    variant: ControlVariant = .plain,
    tint: Tint = .neutral,
    enabled: Bool = true,
    tooltipSide: TooltipSide = .top,
    nativeTooltip: Bool = false,
    badgeCount: Int? = nil,
    badgeMaxCount: Int = 99,
    badgeTint: Tint = .primary,
    action: @escaping () -> Void
  ) {
    self.init(
      label: label,
      icon: .semantic(icon),
      size: size,
      variant: variant,
      tint: tint,
      enabled: enabled,
      tooltipSide: tooltipSide,
      nativeTooltip: nativeTooltip,
      badgeCount: badgeCount,
      badgeMaxCount: badgeMaxCount,
      badgeTint: badgeTint,
      action: action
    )
  }
}
