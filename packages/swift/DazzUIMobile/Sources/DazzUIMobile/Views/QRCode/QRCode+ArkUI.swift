#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension QRCode: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let side = safeSize
    let radius = cornerRadius
    let background: UInt32 = vectorGlyph == nil ? context.scheme.compBackgroundSecondary : 0xFFFF_FFFF
    SwiftArkUI.Stack(
      alignContent: .center,
      modifier: .empty
        .width(side)
        .height(side)
        .backgroundColor(background)
        .borderRadius(radius)
        .border(width: 1, color: context.divider)
    ) {
      if let glyph = vectorGlyph {
        SwiftArkUI.VectorIcon(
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
