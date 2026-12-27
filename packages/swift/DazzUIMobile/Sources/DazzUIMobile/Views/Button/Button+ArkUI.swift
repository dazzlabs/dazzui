#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Button: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let style = context.buttonStyle ?? .filled
    if let title {
      let destructive = role == .destructive
      let border = destructive ? context.scheme.alert : context.divider
      SwiftArkUI.Button(
        title,
        buttonStyle: destructive ? .textual : arkButtonStyle(for: style),
        fontColor: destructive ? context.scheme.alert : nil,
        enabled: enabled,
        modifier: style == .outlined ? .empty.border(width: 1, color: border).borderRadius(999) : .empty,
        onClick: action
      )
    } else {
      SwiftArkUI.Row(
        space: 6,
        alignItems: .center,
        modifier: customLabelModifier(style: style, enabled: enabled, context: context)
      ) {
        label
      }
    }
  }

  private func arkButtonStyle(for style: MobileButtonStyle) -> SwiftArkUI.ButtonStyle {
    switch style {
    case .filled: return .emphasized
    case .tonal: return .normal
    case .outlined, .plain: return .textual
    }
  }

  private func customLabelModifier(
    style: MobileButtonStyle,
    enabled: Bool,
    context: ArkUIRenderContext
  ) -> ArkUIModifier {
    var modifier = ArkUIModifier.empty
    if role == .destructive && style == .filled {
      modifier = modifier
        .backgroundColor(context.scheme.alert)
        .borderRadius(999)
        .padding(horizontal: 16, vertical: 10)
    } else {
      switch style {
      case .filled:
        modifier = modifier
          .backgroundColor(context.scheme.brand)
          .borderRadius(999)
          .padding(horizontal: 16, vertical: 10)
      case .tonal:
        modifier = modifier
          .backgroundColor(context.scheme.compBackgroundSecondary)
          .borderRadius(999)
          .padding(horizontal: 16, vertical: 10)
      case .outlined:
        modifier = modifier
          .border(width: 1, color: role == .destructive ? context.scheme.alert : context.divider)
          .borderRadius(999)
          .padding(horizontal: 16, vertical: 10)
      case .plain:
        modifier = modifier
          .padding(horizontal: 8, vertical: 6)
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
  let style: MobileButtonStyle
  let content: Content

  var body: some View {
    ArkUIScoped({ $0.buttonStyle = style }) {
      content
    }
  }
}

public extension View {
  /// Apply a cross-platform semantic button style on ArkUI.
  func mobileButtonStyle(_ style: MobileButtonStyle) -> some View {
    ArkUIButtonStyleScope(style: style, content: self)
  }
}
#endif
