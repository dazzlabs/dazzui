#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Badge: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let defaults = context.badgeColors(for: tone, variant: variant)
    let bg = containerColor ?? defaults.container
    let fg = contentColor ?? defaults.content
    let modifier = pillModifier(background: bg, border: defaults.border)

    if let icon {
      SwiftArkUI.Row(
        space: 4,
        alignItems: .center,
        modifier: modifier
      ) {
        arkUIVectorIcon(
          icon,
          size: 12,
          tone: nil,
          description: nil,
          context: context,
          tint: fg
        )
        SwiftArkUI.Text(
          text,
          fontSize: 12,
          fontWeight: .medium,
          fontColor: fg,
          maxLines: 1
        )
      }
    } else {
      SwiftArkUI.Text(
        text,
        fontSize: 12,
        fontWeight: .medium,
        fontColor: fg,
        maxLines: 1,
        modifier: modifier
      )
    }
  }

  private func pillModifier(background bg: UInt32, border: UInt32?) -> ArkUIModifier {
    var modifier = ArkUIModifier.empty
    if variant != .outlined || containerColor != nil {
      modifier = modifier.backgroundColor(bg)
    }
    if let border {
      modifier = modifier.border(width: 1, color: border)
    }
    return modifier.borderRadius(999).padding(horizontal: 10, vertical: 4)
  }
}
#endif
