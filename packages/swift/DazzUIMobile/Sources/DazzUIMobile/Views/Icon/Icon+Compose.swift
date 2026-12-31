#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
#if canImport(Foundation)
import Foundation
#endif

internal enum ComposeTemplateIconCache {
  private struct CacheKey: Hashable {
    let glyph: VectorGlyph
    let pointSizeMilli: Int
  }

  private static let maxEntries = 512
  #if canImport(Foundation)
  private static let lock = NSLock()
  #endif
  private static var cache: [CacheKey: SwiftCompose.VectorIcon] = [:]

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

  static func icon(for glyph: VectorGlyph, pointSize: Double, scale: Double) -> SwiftCompose.VectorIcon? {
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

    let rendered: SwiftCompose.VectorIcon
    if glyph.isStroked {
      rendered = SwiftCompose.VectorIcon(
        svgPath: glyph.svgPath,
        viewBox: glyph.viewBox,
        size: pointSize,
        fillColor: nil,
        fillCurrentContent: false,
        strokeColor: nil,
        strokeCurrentContent: true,
        strokeWidth: glyph.strokeWidth,
        contentDescription: nil
      )
    } else {
      rendered = SwiftCompose.VectorIcon(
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
  /// Build a cached, template-tinted native Compose `VectorIcon` inheriting
  /// `LocalContentColor` (Compose's native equivalent of a template image).
  func templateImage(
    pointSize: Double = 24,
    scale: Double = 1
  ) -> SwiftCompose.VectorIcon? {
    ComposeTemplateIconCache.icon(for: self, pointSize: pointSize, scale: scale)
  }
}

public extension IconName {
  /// Build a cached, template-tinted native Compose `VectorIcon` at the
  /// requested point size.
  func templateImage(
    pack: IconPack = .phosphor,
    pointSize: Double = 24,
    scale: Double = 1
  ) -> SwiftCompose.VectorIcon? {
    VectorGlyph.resolve(self, pack: pack).templateImage(pointSize: pointSize, scale: scale)
  }

  /// Native tab-sized (24 dp) template icon for Compose navigation bars.
  func tabImage(pack: IconPack, scale: Double = 1) -> SwiftCompose.VectorIcon? {
    templateImage(pack: pack, pointSize: 24, scale: scale)
  }
}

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
