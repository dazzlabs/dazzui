#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Button: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let enabled = context.isEnabled
    let variant = composeVariant(for: context.buttonStyle ?? .filled)
    if role == .destructive {
      SwiftCompose.Button(variant: .outlined, enabled: enabled, onClick: action) {
        if let title {
          SwiftCompose.Text(title, color: enabled ? context.scheme.error : nil)
        } else {
          label
        }
      }
    } else if let title {
      SwiftCompose.Button(title, variant: variant, enabled: enabled, onClick: action)
    } else {
      SwiftCompose.Button(variant: variant, enabled: enabled, onClick: action) {
        label
      }
    }
  }

  private func composeVariant(for style: MobileButtonStyle) -> SwiftCompose.ButtonVariant {
    switch style {
    case .filled: return .filled
    case .tonal: return .tonal
    case .outlined: return .outlined
    case .plain: return .text
    }
  }
}

private struct ComposeButtonStyleScope<Content: View>: View {
  let style: MobileButtonStyle
  let content: Content

  var body: some View {
    ComposeScoped({ $0.buttonStyle = style }) {
      content
    }
  }
}

public extension View {
  /// Apply a cross-platform semantic button style on Compose.
  func mobileButtonStyle(_ style: MobileButtonStyle) -> some View {
    ComposeButtonStyleScope(style: style, content: self)
  }
}
#endif
