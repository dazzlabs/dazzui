#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension IconBadge: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let defaults: (container: UInt32, content: UInt32) = {
      switch variant {
      case .filled:
        return context.solidToneColors(for: tone)
      case .tinted:
        return context.tintedColors(for: tone)
      }
    }()
    let bg = backgroundARGB ?? defaults.container
    let fg = foregroundARGB ?? defaults.content

    SwiftArkUI.Stack(
      alignContent: .center,
      modifier: .empty
        .width(size)
        .height(size)
        .backgroundColor(bg)
        .borderRadius(cornerRadius)
    ) {
      arkUIVectorIcon(
        resolvedGlyph(pack: context.iconPack),
        size: iconSize,
        tone: nil,
        description: accessibilityLabel,
        context: context,
        tint: fg
      )
    }
  }
}
#endif
