#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension IconButton: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let (arkStyle, modifier, iconTint) = resolveStyle(context: context, enabled: enabled)

    let button = SwiftArkUI.IconButton(
      buttonStyle: arkStyle,
      enabled: enabled,
      onClick: action,
      modifier: enabled ? modifier : modifier.opacity(0.4)
    ) {
      arkUIVectorIcon(
        icon,
        size: iconSize,
        tone: nil,
        description: accessibilityLabel,
        context: context,
        tint: iconTint
      )
    }

    if let count = badgeCount, count > 0 {
      let badgeColors = context.solidToneColors(for: badgeTone)
      SwiftArkUI.Badge(
        count: count,
        maxCount: 99,
        badgeColor: badgeColors.container,
        textColor: badgeColors.content,
        position: .rightTop
      ) {
        button
      }
    } else {
      button
    }
  }

  private func resolveStyle(
    context: ArkUIRenderContext,
    enabled: Bool
  ) -> (SwiftArkUI.ButtonStyle, ArkUIModifier, UInt32?) {
    let radius = size / 2
    let base = ArkUIModifier.empty.width(size).height(size)
    switch variant {
    case .circular:
      if tone == .neutral {
        return (
          .normal,
          base
            .backgroundColor(context.scheme.compBackgroundSecondary)
            .border(width: 1, color: context.divider)
            .borderRadius(radius),
          enabled ? context.scheme.iconPrimary : nil
        )
      }
      let solid = context.solidToneColors(for: tone)
      return (
        .emphasized,
        base.backgroundColor(solid.container).borderRadius(radius),
        enabled ? solid.content : nil
      )
    case .tinted:
      let tinted = context.tintedColors(for: tone)
      return (
        .normal,
        base.backgroundColor(tinted.container).borderRadius(radius),
        enabled ? tinted.content : nil
      )
    case .borderless:
      let tint: UInt32? = enabled
        ? (tone == .neutral ? context.scheme.iconPrimary : context.toneColor(tone))
        : nil
      return (.textual, base, tint)
    }
  }
}
#endif
