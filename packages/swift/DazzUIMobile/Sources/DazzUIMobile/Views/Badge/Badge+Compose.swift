#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Badge: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let defaults = context.badgeColors(for: tone, variant: variant)
    let bg = containerColor ?? defaults.container
    let fg = contentColor ?? defaults.content

    if icon == nil && variant != .outlined {
      SwiftCompose.Badge(
        text: text,
        containerColor: bg,
        contentColor: fg
      )
    } else {
      SwiftCompose.Row(
        horizontalSpacing: 4,
        verticalAlignment: .centerVertically,
        modifier: pillModifier(background: bg, border: defaults.border)
      ) {
        if let icon {
          composeVectorIcon(
            icon,
            size: 12,
            tone: nil,
            description: nil,
            context: context,
            tint: fg
          )
        }
        SwiftCompose.Text(
          text,
          fontSize: 12,
          fontWeight: .medium,
          color: fg,
          maxLines: 1
        )
      }
    }
  }

  private func pillModifier(background bg: UInt32, border: UInt32?) -> ComposeModifier {
    var modifier = ComposeModifier.empty.clipRounded(999)
    if variant != .outlined || containerColor != nil {
      modifier = modifier.background(bg)
    }
    if let border {
      modifier = modifier.border(width: 1, color: border, cornerRadius: 999)
    }
    return modifier.padding(horizontal: 9, vertical: 4)
  }
}
#endif
