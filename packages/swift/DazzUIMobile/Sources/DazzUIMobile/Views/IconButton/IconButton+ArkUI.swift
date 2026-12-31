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
        resolvedGlyph(pack: context.iconPack),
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
    let activeVariant = effectiveVariant
    let resolvedTone = effectiveTone
    switch activeVariant {
    case .circular:
      if resolvedTone == .neutral {
        return (
          .normal,
          base
            .backgroundColor(context.scheme.compBackgroundSecondary)
            .border(width: 1, color: context.divider)
            .borderRadius(radius),
          enabled ? context.scheme.iconPrimary : nil
        )
      }
      let solid = context.solidToneColors(for: resolvedTone)
      return (
        .emphasized,
        base.backgroundColor(solid.container).borderRadius(radius),
        enabled ? solid.content : nil
      )
    case .tinted:
      let tinted = context.tintedColors(for: resolvedTone)
      return (
        .normal,
        base.backgroundColor(tinted.container).borderRadius(radius),
        enabled ? tinted.content : nil
      )
    case .borderless:
      let tint: UInt32? = enabled
        ? (resolvedTone == .neutral ? context.scheme.iconPrimary : context.toneColor(resolvedTone))
        : nil
      return (.textual, base, tint)
    }
  }
}
#endif
