#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Button: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let enabled = context.isEnabled
    let style = context.buttonStyle ?? .filled
    let variant = composeVariant(for: style)
    let modifier = buttonModifier(
      fullWidth: context.buttonFullWidth,
      shape: context.buttonShape
    )
    if role == .destructive {
      SwiftCompose.Button(
        variant: .outlined,
        enabled: enabled,
        onClick: action,
        modifier: modifier
      ) {
        if let title {
          SwiftCompose.Text(title, color: enabled ? context.scheme.error : nil)
        } else {
          label
        }
      }
    } else if let title {
      SwiftCompose.Button(
        title,
        variant: variant,
        enabled: enabled,
        modifier: modifier,
        onClick: action
      )
    } else {
      SwiftCompose.Button(
        variant: variant,
        enabled: enabled,
        onClick: action,
        modifier: modifier
      ) {
        label
      }
    }
  }

  private func buttonModifier(
    fullWidth: Bool,
    shape: MobileButtonShape
  ) -> ComposeModifier {
    var modifier = ComposeModifier.empty
    if fullWidth {
      modifier = modifier.fillMaxWidth()
    }
    let radius: Double = shape == .capsule ? 999 : 12
    modifier = modifier.clipRounded(radius)
    return modifier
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
  let fullWidth: Bool
  let shape: MobileButtonShape
  let content: Content

  var body: some View {
    ComposeScoped({
      $0.buttonStyle = style
      $0.buttonFullWidth = fullWidth
      $0.buttonShape = shape
    }) {
      content
    }
  }
}

public extension View {
  /// Apply a cross-platform semantic button style, width mode, and corner shape on Compose.
  func mobileButtonStyle(
    _ style: MobileButtonStyle,
    fullWidth: Bool = false,
    shape: MobileButtonShape = .capsule
  ) -> some View {
    ComposeButtonStyleScope(style: style, fullWidth: fullWidth, shape: shape, content: self)
  }
}
#endif
