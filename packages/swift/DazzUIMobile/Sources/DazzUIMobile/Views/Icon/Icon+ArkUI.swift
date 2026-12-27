#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

func arkUIVectorIcon(
  _ glyph: VectorGlyph,
  size: Double,
  tone: Tone?,
  description: String?,
  context: ArkUIRenderContext,
  tint: UInt32? = nil
) -> SwiftArkUI.VectorIcon {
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

func arkUIVectorIcon(
  _ name: IconName,
  size: Double,
  tone: Tone?,
  description: String?,
  context: ArkUIRenderContext,
  tint: UInt32? = nil
) -> SwiftArkUI.VectorIcon {
  arkUIVectorIcon(
    VectorGlyph.resolve(name, pack: context.iconPack),
    size: size,
    tone: tone,
    description: description,
    context: context,
    tint: tint
  )
}

extension Icon: View {
  public var body: some View {
    arkUIVectorIcon(
      resolvedGlyph(pack: ArkUIRenderContext.current.iconPack),
      size: size,
      tone: tone,
      description: description,
      context: ArkUIRenderContext.current
    )
  }
}
#endif
