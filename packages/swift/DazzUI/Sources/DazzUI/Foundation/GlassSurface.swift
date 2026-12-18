import SwiftUI

#if os(macOS)
  /// A material layer only. The enclosing control keeps its original hit
  /// area, keyboard handling and accessibility semantics.
  @available(macOS 26.0, *)
  struct ControlGlass: View {
    let radius: CGFloat
    let tint: Color?
    let interactive: Bool
    var material: Glass = .regular

    @Environment(\.isEnabled) private var enabled
    @Environment(\.reduceControlMotion) private var reduceMotion

    var body: some View {
      Color.clear
        .glassEffect(
          material.tint(tint).interactive(interactive && enabled && !reduceMotion),
          in: RoundedRectangle(cornerRadius: radius, style: .circular)
        )
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
  }
#endif

// The glass layer ignores hits. Drive its lift from the same button style that
// handles keyboard and pointer activation, without introducing another gesture.
private struct GlassPress: ViewModifier {
  let pressed: Bool
  @Environment(\.onControlGlass) private var onControlGlass
  @Environment(\.isGlassActive) private var glass
  @Environment(\.isEnabled) private var enabled
  @Environment(\.reduceControlMotion) private var reduceMotion
  @Environment(\.theme) private var theme

  func body(content: Content) -> some View {
    #if os(macOS)
      if #available(macOS 26.0, *) {
        let animate = (glass || onControlGlass) && enabled && !reduceMotion
        let lift = pressed && animate
        // Reach full size during a short click. Let the release settle more slowly.
        let duration = theme.vars.motionDuration
        let motion: Animation = lift
          ? .easeOut(duration: duration / 3)
          : .spring(response: duration, dampingFraction: 0.72)
        content.animation(animate ? motion : nil) { view in
          view.scaleEffect(lift ? 1.06 : 1)
        }
      } else {
        content
      }
    #else
      content
    #endif
  }
}

private struct SharedGlassKey: EnvironmentKey {
  static let defaultValue = false
}

extension EnvironmentValues {
  var reduceControlMotion: Bool {
    accessibilityReduceMotion || accessibilityDisplayPreferences.reduceMotion
  }

  var sharedControlGlass: Bool {
    get { self[SharedGlassKey.self] }
    set { self[SharedGlassKey.self] = newValue }
  }
}

struct GlassMemberPressed: PreferenceKey {
  static let defaultValue = false
  static func reduce(value: inout Bool, nextValue: () -> Bool) {
    value = nextValue() || value
  }
}

#if os(macOS)
/// Joined actions move together so the divider stays attached to both halves.
private struct JoinedGlass: ViewModifier {
  let radius: CGFloat
  let variant: ControlVariant
  let tint: Tint
  let enabled: Bool
  @Environment(\.isGlassActive) private var glass
  @Environment(\.theme) private var theme
  @Environment(\.isEnabled) private var isEnabled
  @State private var pressed = false

  func body(content: Content) -> some View {
    let active = glass && enabled && isEnabled
    content
      .environment(\.sharedControlGlass, active)
      .background {
        if #available(macOS 26.0, *), active {
          let surface = theme.vars.controlColor(variant, .surface, tint: tint, state: .normal)
          ControlGlass(radius: radius, tint: variant.glassTint(surface), interactive: true)
        }
      }
      .onPreferenceChange(GlassMemberPressed.self) { pressed = $0 }
      .glassPress(active && pressed)
  }
}

private extension ControlVariant {
  func glassTint(_ surface: Color) -> Color? {
    switch self {
    case .filled, .tinted: return surface
    case .recessed: return surface.opacity(0.5)
    case .normal, .outlined, .plain: return nil
    }
  }
}
#endif

extension View {
  func glassPress(_ pressed: Bool) -> some View {
    modifier(GlassPress(pressed: pressed))
  }

  @ViewBuilder
  func joinedGlass(radius: CGFloat, variant: ControlVariant, tint: Tint, enabled: Bool) -> some View {
    #if os(macOS)
      modifier(JoinedGlass(radius: radius, variant: variant, tint: tint, enabled: enabled))
    #else
      self
    #endif
  }

  // A transparent resting surface reveals the group's one continuous material.
  @ViewBuilder
  func glassMember(_ state: PressableState, selected: Bool = false) -> some View {
    #if os(macOS)
      opacity(selected || !state.enabled ? 1 : state.pressed ? 0.6 : state.hovered ? 0.3 : 0)
        .preference(key: GlassMemberPressed.self, value: state.enabled && state.pressed)
    #else
      self
    #endif
  }
}

/// Only the face changes material. Pressable still owns hit testing and
/// focus, and the label, loading indicator and outline stay above the glass.
struct ButtonSurface<Standard: View>: View {
  let variant: ControlVariant
  let surface: Color
  let radius: CGFloat
  let state: PressableState
  @ViewBuilder let standard: () -> Standard

  @Environment(\.isGlassActive) private var glass
  @Environment(\.buttonGroupAxis) private var groupAxis
  @Environment(\.sharedControlGlass) private var shared
  @Environment(\.inInputGroup) private var inInputGroup
  @Environment(\.onControlGlass) private var onControlGlass

  var body: some View {
    #if os(macOS)
      // Joined controls share a single outer edge. Plain actions only
      // acquire a background while the pointer is over them.
      if onControlGlass && variant == .plain && groupAxis == nil && state.enabled {
        ControlSurfaceHighlight(state: state, radius: radius)
      } else if shared && groupAxis != nil {
        surface.glassMember(state)
      } else if #available(macOS 26.0, *), glass, groupAxis == nil, !inInputGroup,
        variant != .plain || state.hovered || state.pressed
      {
        ControlGlass(radius: radius, tint: variant.glassTint(surface), interactive: state.enabled)
      } else {
        standard()
      }
    #else
      standard()
    #endif
  }
}
