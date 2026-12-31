#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Button: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let style = context.buttonStyle ?? .filled
    let fullWidth = context.buttonFullWidth
    let shape = context.buttonShape
    let radius: Double = shape == .capsule ? 999 : 12
    if let title {
      let destructive = role == .destructive
      let border = destructive ? context.scheme.alert : context.divider
      SwiftArkUI.Button(
        title,
        type: shape == .capsule ? .capsule : .normal,
        buttonStyle: destructive ? .textual : arkButtonStyle(for: style),
        fontColor: destructive ? context.scheme.alert : nil,
        enabled: enabled,
        modifier: titleModifier(
          style: style,
          fullWidth: fullWidth,
          shape: shape,
          radius: radius,
          border: border
        ),
        onClick: action
      )
    } else {
      SwiftArkUI.Row(
        space: 6,
        alignItems: .center,
        modifier: customLabelModifier(
          style: style,
          fullWidth: fullWidth,
          radius: radius,
          enabled: enabled,
          context: context
        )
      ) {
        label
      }
    }
  }

  private func titleModifier(
    style: ButtonStyle,
    fullWidth: Bool,
    shape: ButtonShape,
    radius: Double,
    border: UInt32
  ) -> ArkUIModifier {
    var modifier = ArkUIModifier.empty
    if fullWidth {
      modifier = modifier.widthPercent(100)
    }
    if style == .outlined {
      modifier = modifier.border(width: 1, color: border).borderRadius(radius)
    } else if shape == .rounded {
      modifier = modifier.borderRadius(radius)
    }
    return modifier
  }

  private func arkButtonStyle(for style: ButtonStyle) -> SwiftArkUI.ButtonStyle {
    switch style {
    case .filled, .glassProminent: return .emphasized
    case .tonal, .glass: return .normal
    case .outlined, .plain: return .textual
    }
  }

  private func customLabelModifier(
    style: ButtonStyle,
    fullWidth: Bool,
    radius: Double,
    enabled: Bool,
    context: ArkUIRenderContext
  ) -> ArkUIModifier {
    var modifier = ArkUIModifier.empty
    if fullWidth {
      modifier = modifier.widthPercent(100)
    }
    if role == .destructive && (style == .filled || style == .glassProminent) {
      modifier = modifier
        .backgroundColor(context.scheme.alert)
        .borderRadius(radius)
        .padding(horizontal: 16, vertical: fullWidth ? 13 : 10)
    } else {
      switch style {
      case .filled, .glassProminent:
        modifier = modifier
          .backgroundColor(context.scheme.brand)
          .borderRadius(radius)
          .padding(horizontal: 16, vertical: fullWidth ? 13 : 10)
      case .tonal, .glass:
        modifier = modifier
          .backgroundColor(context.scheme.compBackgroundSecondary)
          .borderRadius(radius)
          .padding(horizontal: 16, vertical: fullWidth ? 13 : 10)
      case .outlined:
        modifier = modifier
          .border(width: 1, color: role == .destructive ? context.scheme.alert : context.divider)
          .borderRadius(radius)
          .padding(horizontal: 16, vertical: fullWidth ? 13 : 10)
      case .plain:
        modifier = modifier
          .padding(horizontal: 8, vertical: fullWidth ? 10 : 6)
      }
    }
    if enabled {
      modifier = modifier.onClick(action)
    } else {
      modifier = modifier.opacity(0.4)
    }
    return modifier
  }
}

private struct ArkUIButtonStyleScope<Content: View>: View {
  let style: ButtonStyle
  let fullWidth: Bool
  let shape: ButtonShape
  let content: Content

  var body: some View {
    ArkUIScoped({
      $0.buttonStyle = style
      $0.buttonFullWidth = fullWidth
      $0.buttonShape = shape
    }) {
      content
    }
  }
}

public extension View {
  /// Apply a cross-platform semantic button style, width mode, and corner shape on ArkUI.
  func mobileButtonStyle(
    _ style: ButtonStyle,
    fullWidth: Bool = false,
    shape: ButtonShape = .capsule
  ) -> some View {
    ArkUIButtonStyleScope(style: style, fullWidth: fullWidth, shape: shape, content: self)
  }
}
#endif
