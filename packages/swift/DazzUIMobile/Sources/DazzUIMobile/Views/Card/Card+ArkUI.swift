#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Card: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    SwiftArkUI.Card(
      variant: mappedVariant,
      onClick: onTap,
      modifier: .empty.widthPercent(100).padding(16)
    ) {
      SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
        if let accent {
          SwiftArkUI.Row(
            space: 6,
            alignItems: .center,
            modifier: .empty.widthPercent(100).height(18)
          ) {
            SwiftArkUI.Divider(
              color: context.cardAccent(accent),
              modifier: .empty.weight(1)
            )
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

  private var mappedVariant: SwiftArkUI.CardVariant {
    switch variant {
    case .elevated: return .elevated
    case .filled: return .filled
    case .outlined: return .outlined
    }
  }
}
#endif
