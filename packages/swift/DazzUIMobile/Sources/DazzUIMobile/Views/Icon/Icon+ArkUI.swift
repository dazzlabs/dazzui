#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
#if canImport(Foundation)
import Foundation
#endif

internal enum ArkUITemplateIconCache {
  private struct CacheKey: Hashable {
    let glyph: VectorGlyph
    let pointSizeMilli: Int
  }

  private static let maxEntries = 512
  #if canImport(Foundation)
  private static let lock = NSLock()
  #endif
  private static var cache: [CacheKey: SwiftArkUI.VectorIcon] = [:]

  static func clear() {
    #if canImport(Foundation)
    lock.lock()
    defer { lock.unlock() }
    #endif
    cache.removeAll()
  }

  static var cachedCount: Int {
    #if canImport(Foundation)
    lock.lock()
    defer { lock.unlock() }
    #endif
    return cache.count
  }

  static func icon(for glyph: VectorGlyph, pointSize: Double, scale: Double) -> SwiftArkUI.VectorIcon? {
    guard pointSize.isFinite, pointSize > 0, scale.isFinite, glyph.viewBox > 0, !glyph.svgPath.isEmpty else {
      return nil
    }
    let key = CacheKey(glyph: glyph, pointSizeMilli: Int((pointSize * 1000).rounded()))
    #if canImport(Foundation)
    lock.lock()
    if let existing = cache[key] {
      lock.unlock()
      return existing
    }
    lock.unlock()
    #else
    if let existing = cache[key] {
      return existing
    }
    #endif

    let rendered: SwiftArkUI.VectorIcon
    if glyph.isStroked {
      let scaledStroke = glyph.viewBox > 0 ? max(glyph.strokeWidth * (pointSize / glyph.viewBox), 1.5) : 2.0
      rendered = SwiftArkUI.VectorIcon(
        svgPath: glyph.svgPath,
        viewBox: glyph.viewBox,
        size: pointSize,
        fillColor: nil,
        fillCurrentContent: false,
        strokeColor: nil,
        strokeCurrentContent: true,
        strokeWidth: scaledStroke,
        contentDescription: nil
      )
    } else {
      rendered = SwiftArkUI.VectorIcon(
        svgPath: glyph.svgPath,
        viewBox: glyph.viewBox,
        size: pointSize,
        fillColor: nil,
        fillCurrentContent: true,
        strokeColor: nil,
        strokeCurrentContent: false,
        strokeWidth: 0,
        contentDescription: nil
      )
    }

    #if canImport(Foundation)
    lock.lock()
    if cache.count >= maxEntries {
      cache.removeAll(keepingCapacity: true)
    }
    cache[key] = rendered
    lock.unlock()
    #else
    if cache.count >= maxEntries {
      cache.removeAll(keepingCapacity: true)
    }
    cache[key] = rendered
    #endif
    return rendered
  }
}

public extension VectorGlyph {
  /// Build a cached, template-tinted native ArkUI `VectorIcon` inheriting
  /// ambient content color (ArkUI's native equivalent of a template image).
  func templateImage(
    pointSize: Double = 24,
    scale: Double = 1
  ) -> SwiftArkUI.VectorIcon? {
    ArkUITemplateIconCache.icon(for: self, pointSize: pointSize, scale: scale)
  }
}

public extension IconName {
  /// Build a cached, template-tinted native ArkUI `VectorIcon` at the
  /// requested point size.
  func templateImage(
    pack: IconPack = .phosphor,
    pointSize: Double = 24,
    scale: Double = 1
  ) -> SwiftArkUI.VectorIcon? {
    VectorGlyph.resolve(self, pack: pack).templateImage(pointSize: pointSize, scale: scale)
  }

  /// Native tab-sized (24 vp) template icon for ArkUI tab bars.
  func tabImage(pack: IconPack, scale: Double = 1) -> SwiftArkUI.VectorIcon? {
    templateImage(pack: pack, pointSize: 24, scale: scale)
  }
}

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
