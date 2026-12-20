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
///
/// Mac tracks animate the thumb along the logical inline axis. The newer
/// family uses a wider, pill-shaped thumb; Sequoia keeps the circle.
public struct Switch: View {
  public var checked: Bool
  public var onCheckedChange: ((Bool) -> Void)?
  public var size: SwitchSize
  /// Which colour ramp the filled track is drawn from.
  public var tint: Tint
  public var enabled: Bool

  @Environment(\.theme) private var theme
  @Environment(\.reduceControlMotion) private var reduceMotion
  @Environment(\.isGlassActive) private var glass
  @FocusState private var focused: Bool

  public init(
    checked: Bool,
    onCheckedChange: ((Bool) -> Void)? = nil,
    size: SwitchSize = .medium,
    tint: Tint = .primary,
    enabled: Bool = true
  ) {
    self.checked = checked
    self.onCheckedChange = onCheckedChange
    self.size = size
    self.tint = tint
    self.enabled = enabled
  }

  public var body: some View {
    let vars = theme.vars

    Pressable(
      action: { onCheckedChange?(!checked) },
      enabled: enabled,
      cornerRadius: vars.radiusFull
    ) { state in
      let pressed = (glass ? !reduceMotion : theme.usesMacControls) && state.pressed
      let knobWidth = thumbWidth + (pressed ? vars.spacing05 : 0)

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
    .accessibilityAddTraits(checked ? [.isSelected] : [])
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
      .tokenShadow(theme.usesMacControls ? theme.vars.shadowXs : [])
  }

  /// A toggle has no hover or press colour — the state it shows is the state
  /// it is in — so it reads the resting `filled` surface directly rather than
  /// going through the shared state machine.
  private var trackColor: Color {
    guard checked else { return theme.vars.colorSurfaceSunken }
    return theme.vars.controlColor(.filled, .surface, tint: tint, state: .normal)
  }

  /// Faint ink while off — a grey thumb in a grey groove, deliberately
  /// low-contrast, "off" — and once the track fills, the filled track's
  /// *content*, the way a filled button's label is: white on Cobalt Light's blue,
  /// acid green on Bright's ink navy. A white thumb in the off groove reads
  /// nearly as loud as the on state, and a surface role on the on thumb would
  /// be white on every theme — and darker than the track on a dark canvas.
  private var thumbColor: Color {
    if theme.usesMacControls { return theme.vars.colorOnAccent }
    guard checked else { return theme.vars.colorContentFaint }
    return theme.vars.controlColor(.filled, .content, tint: tint, state: .normal)
  }

  private var wideThumb: Bool { theme.name?.family == .macos27 }

  private var inset: CGFloat {
    wideThumb ? theme.vars.spacing15 / 4 : theme.vars.spacing05
  }

  private var thumbWidth: CGFloat {
    wideThumb ? height + theme.vars.spacing1 : thumb
  }

  private var width: CGFloat {
    switch size {
    case .small: return theme.vars.switchSmallWidth
    case .medium: return wideThumb ? theme.vars.spacing9 : theme.vars.switchMediumWidth
    case .large: return theme.vars.switchLargeWidth
    }
  }

  private var height: CGFloat {
    if wideThumb {
      switch size {
      case .small: return theme.vars.spacing35
      case .medium: return theme.vars.spacing4
      case .large: return theme.vars.spacing5
      }
    }
    switch size {
    case .small: return theme.vars.switchSmallHeight
    case .medium: return theme.vars.switchMediumHeight
    case .large: return theme.vars.switchLargeHeight
    }
  }

  private var thumb: CGFloat {
    if wideThumb { return height - 2 * inset }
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
