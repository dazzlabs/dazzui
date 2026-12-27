#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Card: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let indicatorModifier: ArkUIModifier = padding == .none
      ? .empty.widthPercent(100).padding(horizontal: 16, vertical: 12)
      : .empty.widthPercent(100).height(18)
    let checkTone: MobileTone = variant == .tinted ? tint : .accent
    SwiftArkUI.Card(
      variant: mappedVariant,
      onClick: onTap,
      modifier: cardModifier(context: context)
    ) {
      SwiftArkUI.Column(space: padding == .none ? 0 : 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
        if let accent {
          SwiftArkUI.Row(
            space: 6,
            alignItems: .center,
            modifier: indicatorModifier
          ) {
            if case .family(let family) = accent {
              let colors = family.arkUIColorScheme(isDark: context.isDark, variant: context.variant)
              swatch(colors.brand)
              swatch(colors.fontOnPrimary)
              swatch(colors.backgroundPrimary)
              SwiftArkUI.Row(modifier: .empty.weight(1)) {}
            } else {
              SwiftArkUI.Divider(
                color: context.cardAccent(accent),
                modifier: .empty.weight(1)
              )
            }
            if selected {
              arkUIVectorIcon(.check, size: 18, tone: checkTone, description: "Selected", context: context)
            }
          }
        } else if selected {
          arkUIVectorIcon(.check, size: 18, tone: checkTone, description: "Selected", context: context)
        }
        content
      }
    }
  }

  private func cardModifier(context: ArkUIRenderContext) -> ArkUIModifier {
    var modifier = ArkUIModifier.empty.widthPercent(100)
    if padding == .default {
      modifier = modifier.padding(16)
    }
    let tinted = variant == .tinted ? context.tintedCardColors(for: tint) : nil
    let borderColor = selected
      ? (tinted?.ink ?? context.scheme.brand)
      : (tinted?.hairline ?? context.divider)
    return modifier
      .backgroundColor(tinted?.surface ?? fill(context.scheme))
      .border(width: selected ? 2 : 1, color: borderColor)
  }

  private func swatch(_ color: UInt32) -> SwiftArkUI.Row {
    SwiftArkUI.Row(
      modifier: .empty.width(16).height(16).backgroundColor(color)
        .border(width: 1, color: ArkUIRenderContext.current.divider).borderRadius(8)
    ) {}
  }

  private func fill(_ scheme: MobileArkUIColorScheme) -> UInt32 {
    switch variant {
    case .elevated: return scheme.backgroundPrimary
    case .filled: return scheme.compBackgroundTertiary
    case .outlined, .tinted: return 0
    }
  }

  private var mappedVariant: SwiftArkUI.CardVariant {
    switch variant {
    case .elevated: return .elevated
    case .filled: return .filled
    case .outlined, .tinted: return .outlined
    }
  }
}
#endif
