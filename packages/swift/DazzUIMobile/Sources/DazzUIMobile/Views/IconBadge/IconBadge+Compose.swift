#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension IconBadge: View {
  public var body: some View {
    let context = ComposeRenderContext.current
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

    SwiftCompose.Box(
      contentAlignment: .center,
      modifier: .empty
        .width(size)
        .height(size)
        .clipRounded(cornerRadius)
        .background(bg)
    ) {
      composeVectorIcon(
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
