#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

private struct MobileFilledButtonModifier: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.mobileButtonForeground) private var foreground

  func body(content: Content) -> some SwiftUI.View {
    let button = content.buttonStyle(.borderedProminent)
    if isEnabled, let foreground {
      button.foregroundStyle(foreground)
    } else {
      button
    }
  }
}

private struct MobileOutlinedButtonStyle: SwiftUI.ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.mobilePalette) private var palette

  func makeBody(configuration: Configuration) -> some SwiftUI.View {
    let tint = configuration.role == .destructive ? Color.red : palette.accent
    let ink = isEnabled ? tint : Color.secondary.opacity(0.5)
    configuration.label
      .padding(.horizontal, 16)
      .padding(.vertical, 8)
      .foregroundStyle(ink)
      .background(ink.opacity(configuration.isPressed ? 0.12 : 0), in: Capsule())
      .overlay(Capsule().strokeBorder(ink.opacity(0.6)))
      .contentShape(Capsule())
  }
}

public extension SwiftUI.View {
  /// Apply a cross-platform semantic button style using native SwiftUI button styles.
  @SwiftUI.ViewBuilder
  func mobileButtonStyle(_ style: MobileButtonStyle) -> some SwiftUI.View {
    switch style {
    case .filled:
      self.modifier(MobileFilledButtonModifier())
    case .tonal:
      self.buttonStyle(.bordered)
    case .outlined:
      self.buttonStyle(MobileOutlinedButtonStyle())
    case .plain:
      self.buttonStyle(.borderless)
    }
  }
}
#endif
