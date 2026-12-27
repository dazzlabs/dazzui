#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension QRCode: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let side = safeSize
    let radius = cornerRadius
    let background: UInt32 = vectorGlyph == nil ? context.surfaces.surfaceContainer : 0xFFFF_FFFF
    SwiftCompose.Box(
      contentAlignment: .center,
      modifier: .empty
        .width(side)
        .height(side)
        .clipRounded(radius)
        .background(background)
        .border(width: 1, color: context.surfaces.outlineVariant, cornerRadius: radius)
    ) {
      if let glyph = vectorGlyph {
        SwiftCompose.VectorIcon(
          svgPath: glyph.svgPath,
          viewBox: glyph.viewBox,
          size: side,
          fillColor: 0xFF00_0000,
          fillCurrentContent: false,
          strokeColor: nil,
          strokeCurrentContent: false,
          strokeWidth: 0,
          contentDescription: resolvedAccessibilityLabel
        )
      }
    }
  }
}
#endif
