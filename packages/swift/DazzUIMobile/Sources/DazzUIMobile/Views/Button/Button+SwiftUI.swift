#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

private struct MobileFilledButtonModifier: ViewModifier {
  @Environment(\.mobileButtonForeground) private var foreground

  func body(content: Content) -> some SwiftUI.View {
    let button = content.buttonStyle(.borderedProminent)
    if let foreground {
      button.foregroundStyle(foreground)
    } else {
      button
    }
  }
}

public extension SwiftUI.View {
  /// Apply a cross-platform semantic button style using native SwiftUI button styles.
  @SwiftUI.ViewBuilder
  func mobileButtonStyle(_ style: MobileButtonStyle) -> some SwiftUI.View {
    switch style {
    case .filled:
      self.modifier(MobileFilledButtonModifier())
    case .tonal, .outlined:
      self.buttonStyle(.bordered)
    case .plain:
      self.buttonStyle(.borderless)
    }
  }
}
#endif
