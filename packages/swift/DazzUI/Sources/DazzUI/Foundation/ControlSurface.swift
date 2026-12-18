import SwiftUI

private struct OnControlGlassKey: EnvironmentKey {
  static let defaultValue = false
}

extension EnvironmentValues {
  /// Inner controls use standard faces but still respond to a glass press.
  var onControlGlass: Bool {
    get { self[OnControlGlassKey.self] }
    set { self[OnControlGlassKey.self] = newValue }
  }
}

extension View {
  /// Draw a single material behind a custom control or toolbar. The caller
  /// owns padding, hit testing and focus. Inner controls highlight and lift
  /// individually without adding more glass.
  /// Supply a translucent glass tint for actions with a semantic accent.
  public func controlSurface(
    cornerRadius: CGFloat, standardBackground: Color, glassTint: Color? = nil
  ) -> some View {
    modifier(ControlSurface(radius: cornerRadius, fallback: standardBackground, tint: glassTint))
  }
}

private struct ControlSurface: ViewModifier {
  let radius: CGFloat
  let fallback: Color
  let tint: Color?
  @Environment(\.isGlassActive) private var glass

  func body(content: Content) -> some View {
    content
      .surfaceMaterial(.standard)
      .environment(\.onControlGlass, glass)
      .background {
        #if os(macOS)
          if #available(macOS 26, *), glass {
            ControlGlass(radius: radius, tint: tint, interactive: false)
          } else {
            standard
          }
        #else
          standard
        #endif
      }
  }

  private var standard: some View {
    RoundedRectangle(cornerRadius: radius, style: .circular)
      .fill(fallback)
      .allowsHitTesting(false)
  }
}

/// Translucent feedback on a single piece of glass, without a second lens.
struct ControlSurfaceHighlight: View {
  let state: PressableState
  let radius: CGFloat
  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars
    let shape = RoundedRectangle(cornerRadius: radius, style: .circular)
    shape.fill(vars.colorSurface.opacity(state.pressed ? 0.85 : state.hovered ? 0.56 : 0))
      .overlay {
        if state.pressed {
          shape.strokeBorder(vars.colorContent.opacity(0.18), lineWidth: vars.spacingPx)
        }
      }
      .allowsHitTesting(false)
  }
}

extension View {
  /// Give a custom Pressable the same feedback as a plain toolbar button.
  /// Pass the menu's open state as selected to keep its trigger highlighted.
  public func controlSurfaceItem(
    _ state: PressableState, selected: Bool = false, cornerRadius: CGFloat,
    standardBackground: Color = .clear
  ) -> some View {
    modifier(
      ControlSurfaceItem(
        state: state, selected: selected, radius: cornerRadius, fallback: standardBackground))
  }
}

private struct ControlSurfaceItem: ViewModifier {
  let state: PressableState
  let selected: Bool
  let radius: CGFloat
  let fallback: Color
  @Environment(\.theme) private var theme
  @Environment(\.onControlGlass) private var onGlass

  func body(content: Content) -> some View {
    content
      .background {
        if onGlass && state.enabled && !selected {
          ControlSurfaceHighlight(state: state, radius: radius)
        } else {
          let fill =
            onGlass && selected
            ? theme.vars.controlColors(variant: .tinted, tint: .primary, state: state.controlState)
              .surface
            : fallback
          RoundedRectangle(cornerRadius: radius, style: .circular).fill(fill)
        }
      }
      .glassPress(onGlass && state.enabled && state.pressed)
  }
}
