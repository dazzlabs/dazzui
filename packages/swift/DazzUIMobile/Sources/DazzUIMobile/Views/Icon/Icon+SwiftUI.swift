#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI
#if canImport(CoreGraphics)
import CoreGraphics
#endif
#if canImport(Foundation)
import Foundation
#endif

public extension VectorGlyph {
  /// Convert a `DazzUIMobile` `VectorCommand` array into a cross-platform `VectorGlyph`.
  static func fromVectorCommands(
    _ commands: [VectorCommand],
    viewBox: CGFloat = 256,
    isStroked: Bool = false,
    strokeWidth: CGFloat = 0
  ) -> VectorGlyph {
    let mapped: [PathCommand] = commands.map { cmd in
      switch cmd {
      case .move(let x, let y): return .move(Double(x), Double(y))
      case .line(let x, let y): return .line(Double(x), Double(y))
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        return .curve(Double(c1x), Double(c1y), Double(c2x), Double(c2y), Double(x), Double(y))
      case .close: return .close
      }
    }
    return fromPathCommands(
      mapped,
      viewBox: Double(viewBox),
      isStroked: isStroked,
      strokeWidth: Double(strokeWidth)
    )
  }
}

/// Pure-SwiftUI vector shape rendering ``VectorGlyph`` (zero SF Symbols).
internal struct MobileVectorShape: Shape {
  let glyph: VectorGlyph

  func path(in rect: CGRect) -> Path {
    var path = Path()
    let viewBox = CGFloat(glyph.viewBox)
    guard viewBox > 0, rect.width > 0, rect.height > 0 else { return path }
    let scale = min(rect.width, rect.height) / viewBox
    let ox = rect.minX + (rect.width - viewBox * scale) / 2
    let oy = rect.minY + (rect.height - viewBox * scale) / 2
    @inline(__always) func point(_ x: Double, _ y: Double) -> CGPoint {
      CGPoint(x: ox + CGFloat(x) * scale, y: oy + CGFloat(y) * scale)
    }
    for command in glyph.parsePathCommands() {
      switch command {
      case .move(let x, let y):
        path.move(to: point(x, y))
      case .line(let x, let y):
        path.addLine(to: point(x, y))
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        path.addCurve(
          to: point(x, y),
          control1: point(c1x, c1y),
          control2: point(c2x, c2y)
        )
      case .close:
        path.closeSubpath()
      }
    }
    return path
  }
}

internal struct MobileVectorIconView: SwiftUI.View {
  let glyph: VectorGlyph
  let size: CGFloat

  init(glyph: VectorGlyph, size: CGFloat) {
    self.glyph = glyph
    self.size = size
  }

  init(name: IconName, size: CGFloat, pack: IconPack) {
    self.glyph = VectorGlyph.resolve(name, pack: pack)
    self.size = size
  }

  var body: some SwiftUI.View {
    if glyph.isStroked {
      let scaledStroke = glyph.viewBox > 0
        ? CGFloat(glyph.strokeWidth) * (size / CGFloat(glyph.viewBox))
        : CGFloat(glyph.strokeWidth)
      MobileVectorShape(glyph: glyph)
        .stroke(style: StrokeStyle(lineWidth: scaledStroke, lineCap: .round, lineJoin: .round))
        .frame(width: size, height: size)
    } else {
      MobileVectorShape(glyph: glyph)
        .frame(width: size, height: size)
    }
  }
}

#if canImport(CoreGraphics)
internal enum TemplateImageRasterizer {
  private enum GlyphKey: Hashable {
    case vector(VectorGlyph)
    case commands(viewBoxMilli: Int, isStroked: Bool, lineWidthMilli: Int, commands: [VectorCommand])
  }

  private struct CacheKey: Hashable {
    let glyph: GlyphKey
    let pointSizeMilli: Int
    let scaleMilli: Int
  }

  private static let maxEntries = 512
  #if canImport(Foundation)
  private static let lock = NSLock()
  #endif
  private static var cache: [CacheKey: CGImage] = [:]

  static func clearCache() {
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

  private static func milli(_ value: CGFloat) -> Int {
    Int((value * 1000).rounded())
  }

  static func cgImage(
    for glyph: VectorGlyph,
    pointSize: CGFloat,
    scale: CGFloat
  ) -> CGImage? {
    guard pointSize.isFinite, pointSize > 0, scale.isFinite, glyph.viewBox > 0 else {
      return nil
    }
    let safeScale = max(scale, 1)
    let key = CacheKey(
      glyph: .vector(glyph),
      pointSizeMilli: milli(pointSize),
      scaleMilli: milli(safeScale)
    )
    return lookupOrRasterize(key: key) {
      let commands = glyph.parsePathCommands()
      guard !commands.isEmpty else { return nil }
      return rasterize(
        viewBox: CGFloat(glyph.viewBox),
        isStroked: glyph.isStroked,
        strokeWidth: CGFloat(glyph.strokeWidth),
        pointSize: pointSize,
        scale: safeScale
      ) { path, factor, offsetX, offsetY in
        for command in commands {
          switch command {
          case .move(let x, let y):
            path.move(to: CGPoint(x: offsetX + CGFloat(x) * factor, y: offsetY + CGFloat(y) * factor))
          case .line(let x, let y):
            path.addLine(to: CGPoint(x: offsetX + CGFloat(x) * factor, y: offsetY + CGFloat(y) * factor))
          case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
            path.addCurve(
              to: CGPoint(x: offsetX + CGFloat(x) * factor, y: offsetY + CGFloat(y) * factor),
              control1: CGPoint(x: offsetX + CGFloat(c1x) * factor, y: offsetY + CGFloat(c1y) * factor),
              control2: CGPoint(x: offsetX + CGFloat(c2x) * factor, y: offsetY + CGFloat(c2y) * factor)
            )
          case .close:
            path.closeSubpath()
          }
        }
      }
    }
  }

  static func cgImage(
    viewBox: CGFloat,
    isStroked: Bool,
    lineWidth: CGFloat,
    commands: [VectorCommand],
    pointSize: CGFloat,
    scale: CGFloat
  ) -> CGImage? {
    guard pointSize.isFinite, pointSize > 0, scale.isFinite, viewBox > 0, !commands.isEmpty else {
      return nil
    }
    let safeScale = max(scale, 1)
    let key = CacheKey(
      glyph: .commands(
        viewBoxMilli: milli(viewBox),
        isStroked: isStroked,
        lineWidthMilli: milli(lineWidth),
        commands: commands
      ),
      pointSizeMilli: milli(pointSize),
      scaleMilli: milli(safeScale)
    )
    return lookupOrRasterize(key: key) {
      rasterize(
        viewBox: viewBox,
        isStroked: isStroked,
        strokeWidth: lineWidth,
        pointSize: pointSize,
        scale: safeScale
      ) { path, factor, offsetX, offsetY in
        for command in commands {
          switch command {
          case .move(let x, let y):
            path.move(to: CGPoint(x: offsetX + x * factor, y: offsetY + y * factor))
          case .line(let x, let y):
            path.addLine(to: CGPoint(x: offsetX + x * factor, y: offsetY + y * factor))
          case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
            path.addCurve(
              to: CGPoint(x: offsetX + x * factor, y: offsetY + y * factor),
              control1: CGPoint(x: offsetX + c1x * factor, y: offsetY + c1y * factor),
              control2: CGPoint(x: offsetX + c2x * factor, y: offsetY + c2y * factor)
            )
          case .close:
            path.closeSubpath()
          }
        }
      }
    }
  }

  private static func lookupOrRasterize(
    key: CacheKey,
    render: () -> CGImage?
  ) -> CGImage? {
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

    guard let rendered = render() else { return nil }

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

  private static func rasterize(
    viewBox: CGFloat,
    isStroked: Bool,
    strokeWidth: CGFloat,
    pointSize: CGFloat,
    scale: CGFloat,
    buildPath: (CGMutablePath, CGFloat, CGFloat, CGFloat) -> Void
  ) -> CGImage? {
    let pixelSize = max(1, Int((pointSize * scale).rounded()))
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
    guard let ctx = CGContext(
      data: nil,
      width: pixelSize,
      height: pixelSize,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: colorSpace,
      bitmapInfo: bitmapInfo
    ) else {
      return nil
    }

    // Flip Y so vector coordinates match SwiftUI top-left origin.
    ctx.translateBy(x: 0, y: CGFloat(pixelSize))
    ctx.scaleBy(x: scale, y: -scale)

    let canvasPoints = CGFloat(pixelSize) / scale
    let factor = pointSize / viewBox
    let offset = (canvasPoints - pointSize) / 2
    let path = CGMutablePath()
    buildPath(path, factor, offset, offset)

    ctx.addPath(path)
    if isStroked {
      ctx.setStrokeColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
      ctx.setLineWidth(strokeWidth * factor)
      ctx.setLineCap(.round)
      ctx.setLineJoin(.round)
      ctx.strokePath()
    } else {
      ctx.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
      ctx.fillPath()
    }

    return ctx.makeImage()
  }
}
#endif

public extension VectorGlyph {
  /// Render this vector glyph into a cached, template-mode SwiftUI `Image`
  /// using pure CoreGraphics (zero `UIKit` dependency, zero nested `ImageRenderer`).
  func templateImage(pointSize: CGFloat = 24, scale: CGFloat = 2) -> SwiftUI.Image? {
    #if canImport(CoreGraphics)
    guard let cgImage = templateCGImage(pointSize: pointSize, scale: scale) else {
      return nil
    }
    return SwiftUI.Image(decorative: cgImage, scale: max(scale, 1)).renderingMode(.template)
    #else
    return nil
    #endif
  }

  #if canImport(CoreGraphics)
  internal func templateCGImage(pointSize: CGFloat = 24, scale: CGFloat = 2) -> CGImage? {
    TemplateImageRasterizer.cgImage(for: self, pointSize: pointSize, scale: scale)
  }
  #endif
}

public extension IconGlyph {
  /// Render this glyph into a cached, template-mode SwiftUI `Image` using pure
  /// CoreGraphics (zero `UIKit` dependency).
  ///
  /// - `.vector` and `.stroke` rasterize via CoreGraphics and reuse the template cache.
  /// - `.semantic` resolves through `iconSet` (defaulting to ``IconSet/default``).
  /// - `.image` returns the wrapped image in `.template` rendering mode.
  /// - `.view` (arbitrary SwiftUI views) returns `nil`.
  func templateImage(
    pointSize: CGFloat = 24,
    scale: CGFloat = 2,
    iconSet: IconSet = .default
  ) -> SwiftUI.Image? {
    switch storage {
    case .semantic(let system):
      let resolved = iconSet.glyph(for: system)
      if case .semantic(let target) = resolved.storage, target == system {
        return defaultSystemIconGlyph(system).templateImage(
          pointSize: pointSize,
          scale: scale,
          iconSet: iconSet
        )
      }
      return resolved.templateImage(pointSize: pointSize, scale: scale, iconSet: iconSet)
    case .image(let image):
      guard pointSize.isFinite, pointSize > 0, scale.isFinite else { return nil }
      return image.renderingMode(.template)
    case .vector, .stroke:
      #if canImport(CoreGraphics)
      guard let cgImage = templateCGImage(pointSize: pointSize, scale: scale, iconSet: iconSet) else {
        return nil
      }
      return SwiftUI.Image(decorative: cgImage, scale: max(scale, 1)).renderingMode(.template)
      #else
      return nil
      #endif
    case .custom:
      return nil
    }
  }

  #if canImport(CoreGraphics)
  internal func templateCGImage(
    pointSize: CGFloat = 24,
    scale: CGFloat = 2,
    iconSet: IconSet = .default
  ) -> CGImage? {
    switch storage {
    case .semantic(let system):
      let resolved = iconSet.glyph(for: system)
      if case .semantic(let target) = resolved.storage, target == system {
        return defaultSystemIconGlyph(system).templateCGImage(
          pointSize: pointSize,
          scale: scale,
          iconSet: iconSet
        )
      }
      return resolved.templateCGImage(pointSize: pointSize, scale: scale, iconSet: iconSet)
    case .vector(let viewBox, let commands):
      return TemplateImageRasterizer.cgImage(
        viewBox: viewBox,
        isStroked: false,
        lineWidth: 0,
        commands: commands,
        pointSize: pointSize,
        scale: scale
      )
    case .stroke(let viewBox, let lineWidth, let commands):
      return TemplateImageRasterizer.cgImage(
        viewBox: viewBox,
        isStroked: true,
        lineWidth: lineWidth,
        commands: commands,
        pointSize: pointSize,
        scale: scale
      )
    case .image, .custom:
      return nil
    }
  }
  #endif
}

public extension IconName {
  /// Render this semantic icon into a cached, template-mode SwiftUI `Image`
  /// at the requested point size and display scale (zero `UIKit` dependency).
  func templateImage(
    pack: IconPack = .phosphor,
    pointSize: CGFloat = 24,
    scale: CGFloat = 2
  ) -> SwiftUI.Image? {
    VectorGlyph.resolve(self, pack: pack).templateImage(pointSize: pointSize, scale: scale)
  }

  /// Native tab bars require an Image. Resolve the selected vector pack at
  /// display scale using pure CoreGraphics (zero UIKit and zero nested ImageRenderer),
  /// then leave selection colors and placement to SwiftUI.
  func tabImage(pack: IconPack, scale: CGFloat) -> SwiftUI.Image? {
    templateImage(pack: pack, pointSize: 24, scale: scale)
  }
}

extension Icon: SwiftUI.View {
  public var body: some SwiftUI.View {
    if let chromeGlyph {
      ChromeIconBody(glyph: chromeGlyph, size: usesInheritedChromeSize ? nil : CGFloat(size))
    } else {
      VectorIconBody(name: name, glyph: glyph, size: size, tone: tone, description: description)
    }
  }
}

private struct ChromeIconBody: SwiftUI.View {
  let glyph: IconGlyph
  let size: CGFloat?

  var body: some SwiftUI.View {
    if let size {
      RenderedIconGlyph(glyph: glyph, size: size)
        .accessibilityHidden(true)
    } else {
      InheritedSizedIcon(glyph: glyph)
        .accessibilityHidden(true)
    }
  }
}

private struct InheritedSizedIcon: SwiftUI.View {
  let glyph: IconGlyph

  @Environment(\.iconSize) private var inheritedSize

  var body: some SwiftUI.View {
    RenderedIconGlyph(glyph: glyph, size: inheritedSize)
  }
}

private struct RenderedIconGlyph: SwiftUI.View {
  let glyph: IconGlyph
  let size: CGFloat

  var body: some SwiftUI.View {
    switch glyph.storage {
    case .semantic(let system):
      SemanticIconGlyph(system: system, size: size)
    case .image(let image):
      image
        .resizable()
        .renderingMode(.template)
        .scaledToFit()
        .frame(width: size, height: size)
    case .vector(let viewBox, let commands):
      VectorGlyphShape(viewBox: viewBox, commands: commands)
        .frame(width: size, height: size)
    case .stroke(let viewBox, let lineWidth, let commands):
      let scaledLineWidth = viewBox > 0 ? lineWidth * (size / viewBox) : lineWidth
      VectorGlyphShape(viewBox: viewBox, commands: commands)
        .stroke(style: StrokeStyle(lineWidth: scaledLineWidth, lineCap: .round, lineJoin: .round))
        .frame(width: size, height: size)
    case .custom(_, let builder):
      builder()
        .environment(\.iconSize, size)
        .frame(width: size, height: size)
    }
  }
}

private struct SemanticIconGlyph: SwiftUI.View {
  let system: SystemIcon
  let size: CGFloat

  @Environment(\.iconSet) private var iconSet

  var body: some SwiftUI.View {
    let resolved = iconSet.glyph(for: system)
    if case .semantic(let target) = resolved.storage, target == system {
      RenderedIconGlyph(glyph: defaultSystemIconGlyph(system), size: size)
    } else {
      RenderedIconGlyph(glyph: resolved, size: size)
    }
  }
}

private struct VectorIconBody: SwiftUI.View {
  let name: IconName?
  let glyph: VectorGlyph?
  let size: Double
  let tone: Tone?
  let description: String?

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack

  var body: some SwiftUI.View {
    let resolved = glyph ?? name.map { VectorGlyph.resolve($0, pack: iconPack) }
      ?? VectorGlyph(svgPath: "")
    let icon = MobileVectorIconView(glyph: resolved, size: CGFloat(size))
      .foregroundStyle(tone.map { palette.ink(for: $0) } ?? palette.colorContent)
    if let label = description ?? name?.rawValue {
      icon.accessibilityLabel(label)
    } else {
      icon.accessibilityHidden(true)
    }
  }
}
#endif
