#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

func composeVectorIcon(
  _ glyph: MobileVectorGlyph,
  size: Double,
  tone: MobileTone?,
  description: String?,
  context: ComposeRenderContext,
  tint: UInt32? = nil
) -> SwiftCompose.VectorIcon {
  let explicitColor = tint ?? tone.map { context.toneColor($0) }
  if glyph.isStroked {
    return SwiftCompose.VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: nil,
      fillCurrentContent: false,
      strokeColor: explicitColor,
      strokeCurrentContent: explicitColor == nil,
      strokeWidth: glyph.strokeWidth,
      contentDescription: description
    )
  } else {
    return SwiftCompose.VectorIcon(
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

func composeVectorIcon(
  _ name: MobileIconName,
  size: Double,
  tone: MobileTone?,
  description: String?,
  context: ComposeRenderContext,
  tint: UInt32? = nil
) -> SwiftCompose.VectorIcon {
  composeVectorIcon(
    MobileVectorGlyph.resolve(name, pack: context.iconPack),
    size: size,
    tone: tone,
    description: description,
    context: context,
    tint: tint
  )
}

extension MobileIcon: View {
  public var body: some View {
    composeVectorIcon(
      resolvedGlyph(pack: ComposeRenderContext.current.iconPack),
      size: size,
      tone: tone,
      description: description,
      context: ComposeRenderContext.current
    )
  }
}
#endif
