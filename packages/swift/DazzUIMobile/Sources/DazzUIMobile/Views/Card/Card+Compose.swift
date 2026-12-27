#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Card: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let indicatorModifier: ComposeModifier = padding == .none
      ? .empty.fillMaxWidth().padding(horizontal: 16, vertical: 12)
      : .empty.fillMaxWidth().height(18)
    let checkTone: MobileTone = variant == .tinted ? tint : .accent
    SwiftCompose.Card(
      variant: mappedVariant,
      onClick: onTap,
      modifier: .empty.fillMaxWidth()
    ) {
      SwiftCompose.Column(
        verticalSpacing: padding == .none ? 0 : 8,
        modifier: columnModifier(context: context)
      ) {
        if let accent {
          SwiftCompose.Row(
            horizontalSpacing: 6,
            verticalAlignment: .centerVertically,
            modifier: indicatorModifier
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
              composeVectorIcon(.check, size: 18, tone: checkTone, description: "Selected", context: context)
            }
          }
        } else if selected {
          composeVectorIcon(.check, size: 18, tone: checkTone, description: "Selected", context: context)
        }
        content
      }
    }
  }

  private func columnModifier(context: ComposeRenderContext) -> ComposeModifier {
    var modifier = ComposeModifier.empty.fillMaxWidth()
    if variant == .tinted {
      let tinted = context.tintedCardColors(for: tint)
      modifier = modifier
        .clipRounded(12)
        .background(tinted.surface)
        .border(width: selected ? 2 : 1, color: selected ? tinted.ink : tinted.hairline, cornerRadius: 12)
    }
    if padding == .default {
      modifier = modifier.padding(16)
    }
    return modifier
  }

  private func swatch(_ color: UInt32) -> SwiftCompose.Spacer {
    SwiftCompose.Spacer(modifier: .empty.width(16).height(16).clipRounded(8).background(color))
  }

  private var mappedVariant: SwiftCompose.CardVariant {
    switch variant {
    case .elevated: return .elevated
    case .filled: return .filled
    case .outlined, .tinted: return .outlined
    }
  }
}
#endif
