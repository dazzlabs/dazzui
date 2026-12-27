#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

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

public extension IconName {
  /// Native tab bars require an Image. Resolve the selected vector pack at
  /// display scale using CoreGraphics (zero UIKit and zero nested ImageRenderer),
  /// then leave selection colors and placement to SwiftUI.
  @MainActor
  func tabImage(pack: IconPack, scale: CGFloat) -> Image? {
    #if canImport(CoreGraphics)
    let size: CGFloat = 24
    let safeScale = max(scale, 1)
    let pixelSize = max(1, Int((size * safeScale).rounded()))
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
    ctx.scaleBy(x: safeScale, y: -safeScale)

    let glyph = VectorGlyph.resolve(self, pack: pack)
    let viewBox = CGFloat(glyph.viewBox)
    guard viewBox > 0 else { return nil }
    let factor = size / viewBox
    let path = CGMutablePath()
    for command in glyph.parsePathCommands() {
      switch command {
      case .move(let x, let y):
        path.move(to: CGPoint(x: CGFloat(x) * factor, y: CGFloat(y) * factor))
      case .line(let x, let y):
        path.addLine(to: CGPoint(x: CGFloat(x) * factor, y: CGFloat(y) * factor))
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        path.addCurve(
          to: CGPoint(x: CGFloat(x) * factor, y: CGFloat(y) * factor),
          control1: CGPoint(x: CGFloat(c1x) * factor, y: CGFloat(c1y) * factor),
          control2: CGPoint(x: CGFloat(c2x) * factor, y: CGFloat(c2y) * factor)
        )
      case .close:
        path.closeSubpath()
      }
    }

    ctx.addPath(path)
    if glyph.isStroked {
      let strokeWidth = CGFloat(glyph.strokeWidth) * factor
      ctx.setStrokeColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
      ctx.setLineWidth(strokeWidth)
      ctx.setLineCap(.round)
      ctx.setLineJoin(.round)
      ctx.strokePath()
    } else {
      ctx.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
      ctx.fillPath()
    }

    return ctx.makeImage().map {
      Image(decorative: $0, scale: safeScale).renderingMode(.template)
    }
    #else
    return nil
    #endif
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
