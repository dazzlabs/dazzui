#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

func composeVectorIcon(
  _ glyph: VectorGlyph,
  size: Double,
  tone: Tone?,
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
  _ name: IconName,
  size: Double,
  tone: Tone?,
  description: String?,
  context: ComposeRenderContext,
  tint: UInt32? = nil
) -> SwiftCompose.VectorIcon {
  composeVectorIcon(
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
