#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Card: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    SwiftArkUI.Card(
      variant: mappedVariant,
      onClick: onTap,
      modifier: .empty.widthPercent(100).padding(16)
        .backgroundColor(fill(context.scheme))
        .border(width: selected ? 2 : 1, color: selected ? context.scheme.brand : context.divider)
    ) {
      SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
        if let accent {
          SwiftArkUI.Row(
            space: 6,
            alignItems: .center,
            modifier: .empty.widthPercent(100).height(18)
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
              arkUIVectorIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
            }
          }
        } else if selected {
          arkUIVectorIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
        }
        content
      }
    }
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
    case .outlined: return 0
    }
  }

  private var mappedVariant: SwiftArkUI.CardVariant {
    switch variant {
    case .elevated: return .elevated
    case .filled: return .filled
    case .outlined: return .outlined
    }
  }
}
#endif
