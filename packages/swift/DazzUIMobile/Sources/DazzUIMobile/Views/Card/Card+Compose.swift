#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Card: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    SwiftCompose.Card(
      variant: mappedVariant,
      onClick: onTap,
      modifier: .empty.fillMaxWidth()
    ) {
      SwiftCompose.Column(
        verticalSpacing: 8,
        modifier: .empty.fillMaxWidth().padding(16)
      ) {
        if let accent {
          SwiftCompose.Row(
            horizontalSpacing: 6,
            verticalAlignment: .centerVertically,
            modifier: .empty.fillMaxWidth().height(18)
          ) {
            SwiftCompose.HorizontalDivider(
              color: context.cardAccent(accent),
              modifier: .empty.weight(1)
            )
            if selected {
              composeVectorIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
            }
          }
        } else if selected {
          composeVectorIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
        }
        content
      }
    }
  }

  private var mappedVariant: SwiftCompose.CardVariant {
    switch variant {
    case .elevated: return .elevated
    case .filled: return .filled
    case .outlined: return .outlined
    }
  }
}
#endif
