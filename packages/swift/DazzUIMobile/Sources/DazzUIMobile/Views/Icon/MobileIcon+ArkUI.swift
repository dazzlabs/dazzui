#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

func arkUIVectorIcon(
  _ name: MobileIconName,
  size: Double,
  tone: MobileTone?,
  description: String?,
  context: ArkUIRenderContext,
  tint: UInt32? = nil
) -> SwiftArkUI.VectorIcon {
  let glyph = MobileVectorGlyph.resolve(name, pack: context.iconPack)
  let explicitColor = tint ?? tone.map { context.toneColor($0) }
  if glyph.isStroked {
    let scaledStroke = glyph.viewBox > 0 ? max(glyph.strokeWidth * (size / glyph.viewBox), 1.5) : 2.0
    return SwiftArkUI.VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: nil,
      fillCurrentContent: false,
      strokeColor: explicitColor,
      strokeCurrentContent: explicitColor == nil,
      strokeWidth: scaledStroke,
      contentDescription: description
    )
  } else {
    return SwiftArkUI.VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: explicitColor,
      fillCurrentContent: explicitColor == nil,
      strokeColor: nil,
      strokeCurrentContent: false,
      strokeWidth: 0,
      contentDescription: description
    )
  }
}

extension MobileIcon: View {
  public var body: some View {
    arkUIVectorIcon(
      name,
      size: size,
      tone: tone,
      description: description,
      context: ArkUIRenderContext.current
    )
  }
}
#endif
