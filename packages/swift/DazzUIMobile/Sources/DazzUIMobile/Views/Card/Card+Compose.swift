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
            if case .family(let family) = accent {
              let palette = MaterialPalette.resolve(family, dark: context.isDark, variant: context.variant)
              swatch(palette.seed)
              swatch(palette.accent.primary)
              swatch(palette.accent.primaryContainer)
              SwiftCompose.Spacer(modifier: .empty.weight(1))
            } else {
              SwiftCompose.HorizontalDivider(
                color: context.cardAccent(accent),
                modifier: .empty.weight(1)
              )
            }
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

  private func swatch(_ color: UInt32) -> SwiftCompose.Spacer {
    SwiftCompose.Spacer(modifier: .empty.width(16).height(16).clipRounded(8).background(color))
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
