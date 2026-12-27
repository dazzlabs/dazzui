#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

public extension SwiftUI.View {
  /// Apply a cross-platform semantic button style using native SwiftUI button styles.
  @SwiftUI.ViewBuilder
  func mobileButtonStyle(_ style: MobileButtonStyle) -> some SwiftUI.View {
    switch style {
    case .filled:
      self.buttonStyle(.borderedProminent)
    case .tonal, .outlined:
      self.buttonStyle(.bordered)
    case .plain:
      self.buttonStyle(.borderless)
    }
  }
}
#endif
