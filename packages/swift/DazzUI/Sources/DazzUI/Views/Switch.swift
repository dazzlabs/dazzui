import SwiftUI

/// A switch carries its own three sizes: it is a proportion — track,
/// padding and thumb — rather than a control that has to line up with a
/// button's height.
public enum SwitchSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large
}

/// A switch: the track carries the state, the thumb slides to the side that
/// says which.
public struct Switch: View {
  public var checked: Bool
  public var onCheckedChange: ((Bool) -> Void)?
  public var size: SwitchSize
  /// Which colour ramp the filled track is drawn from.
  public var tint: Tint
  public var enabled: Bool
  /// Optional accessible name announced by assistive technologies.
  public var accessibilityLabel: String?
  /// Accessible value text announced when `checked` is `true` (defaults to `"On"`).
  public var accessibilityOnValue: String
  /// Accessible value text announced when `checked` is `false` (defaults to `"Off"`).
  public var accessibilityOffValue: String

  @Environment(\.theme) private var theme
  @Environment(\.reduceControlMotion) private var reduceMotion
  @Environment(\.isGlassActive) private var glass
  @FocusState private var focused: Bool

  public init(
    checked: Bool,
    onCheckedChange: ((Bool) -> Void)? = nil,
    size: SwitchSize = .medium,
    tint: Tint = .primary,
    enabled: Bool = true,
    accessibilityLabel: String? = nil,
    accessibilityOnValue: String = "On",
    accessibilityOffValue: String = "Off"
  ) {
    self.checked = checked
    self.onCheckedChange = onCheckedChange
    self.size = size
    self.tint = tint
    self.enabled = enabled
    self.accessibilityLabel = accessibilityLabel
    self.accessibilityOnValue = accessibilityOnValue
    self.accessibilityOffValue = accessibilityOffValue
  }

  public var body: some View {
    let vars = theme.vars

    Pressable(
      action: { onCheckedChange?(!checked) },
      enabled: enabled,
      cornerRadius: vars.radiusFull
    ) { state in
      let pressed = glass && !reduceMotion && state.pressed
      let knobWidth = thumb + (pressed ? vars.spacing05 : 0)

      knob(pressed: pressed)
        .frame(width: knobWidth, height: thumb)
        .frame(maxWidth: .infinity, alignment: checked ? .trailing : .leading)
        .padding(inset)
        .frame(width: width, height: height)
        .background(trackColor)
        .clipShape(RoundedRectangle(cornerRadius: vars.radiusFull, style: .circular))
        .opacity(state.enabled ? 1 : Self.disabledOpacity)
        .animation(reduceMotion ? nil : vars.motion, value: checked)
        .animation(reduceMotion ? nil : vars.motion, value: pressed)
    }
    .focused($focused)
    .focusRing(
      visible: focused && enabled,
      color: vars.focusRing,
      cornerRadius: vars.radiusFull,
      width: vars.focusWidth
    )
    .modifier(
      SwitchAccessibilityModifier(
        label: accessibilityLabel,
        value: Self.resolvedAccessibilityValue(
          checked: checked,
          onValue: accessibilityOnValue,
          offValue: accessibilityOffValue
        ),
        checked: checked,
        enabled: enabled,
        onToggle: { onCheckedChange?(!checked) }
      )
    )
  }

  internal static func resolvedAccessibilityValue(
    checked: Bool,
    onValue: String,
    offValue: String
  ) -> String {
    checked ? onValue : offValue
  }

  @ViewBuilder
  private func knob(pressed: Bool) -> some View {
    #if os(macOS)
      if #available(macOS 26.0, *), glass && enabled {
        // Let the colored track show through the knob, especially on press.
        ControlGlass(
          radius: theme.vars.radiusFull,
          tint: thumbColor.opacity(pressed ? 0.25 : 0.55),
          interactive: true,
          material: .clear
        )
      } else {
        standardKnob
      }
    #else
      standardKnob
    #endif
  }

  private var standardKnob: some View {
    RoundedRectangle(cornerRadius: theme.vars.radiusFull, style: .circular)
      .fill(thumbColor)
  }

  /// A toggle has no hover or press colour — the state it shows is the state
  /// it is in — so it reads the resting `filled` surface directly rather than
  /// going through the shared state machine.
  private var trackColor: Color {
    guard checked else { return theme.vars.colorSurfaceSunken }
    return theme.vars.controlColor(.filled, .surface, tint: tint, state: .normal)
  }

  /// Muted ink over the groove, filled label ink over the active track.
  private var thumbColor: Color {
    guard checked else { return theme.vars.colorContentMuted }
    return theme.vars.controlColor(.filled, .content, tint: tint, state: .normal)
  }

  private var inset: CGFloat { theme.vars.spacing05 }

  private var width: CGFloat {
    switch size {
    case .small: return theme.vars.switchSmallWidth
    case .medium: return theme.vars.switchMediumWidth
    case .large: return theme.vars.switchLargeWidth
    }
  }

  private var height: CGFloat {
    switch size {
    case .small: return theme.vars.switchSmallHeight
    case .medium: return theme.vars.switchMediumHeight
    case .large: return theme.vars.switchLargeHeight
    }
  }

  private var thumb: CGFloat {
    switch size {
    case .small: return theme.vars.switchSmallThumb
    case .medium: return theme.vars.switchMediumThumb
    case .large: return theme.vars.switchLargeThumb
    }
  }

  /// `:disabled { opacity: 0.6 }` — the stylesheet states the number outright,
  /// so there is no token to read it from.
  private static var disabledOpacity: CGFloat { 0.6 }
}

private struct SwitchAccessibilityModifier: ViewModifier {
  let label: String?
  let value: String
  let checked: Bool
  let enabled: Bool
  let onToggle: () -> Void

  @ViewBuilder
  func body(content: Content) -> some View {
    let base = content
      .accessibilityElement(children: .ignore)
      .accessibilityValue(value)
      .accessibilityAction {
        if enabled {
          onToggle()
        }
      }
    let labeled = Group {
      if let label, !label.isEmpty {
        base.accessibilityLabel(label)
      } else {
        base
      }
    }
    #if os(macOS)
      if #available(macOS 14.0, *) {
        labeled.accessibilityAddTraits(checked ? [.isToggle, .isSelected] : .isToggle)
      } else {
        labeled.accessibilityAddTraits(checked ? [.isButton, .isSelected] : .isButton)
      }
    #elseif os(iOS)
      if #available(iOS 17.0, *) {
        labeled.accessibilityAddTraits(checked ? [.isToggle, .isSelected] : .isToggle)
      } else {
        labeled.accessibilityAddTraits(checked ? [.isButton, .isSelected] : .isButton)
      }
    #else
      labeled.accessibilityAddTraits(checked ? [.isToggle, .isSelected] : .isToggle)
    #endif
  }
}
