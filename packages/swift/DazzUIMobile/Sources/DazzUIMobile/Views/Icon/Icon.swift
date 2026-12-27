#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

/// Draws a glyph at a given size, inheriting the ambient `.foregroundStyle`.
///
/// Built-in semantic icons are referenced through ``SystemIcon`` and resolved
/// from the nearest `.icons(...)` / ``IconProvider`` scope (defaulting to
/// embedded Phosphor Icons regular vector paths with zero external
/// dependencies). Hosts can also pass any SwiftUI `Image`, vector paths, or
/// custom SwiftUI views through ``IconGlyph``.
public struct Icon: View {
  public var glyph: IconGlyph
  /// Explicit edge length; `nil` reads `@Environment(\.iconSize)` (default 16 pt).
  public var size: CGFloat?

  /// Any icon glyph (semantic, image, vector, or custom view).
  public init(_ glyph: IconGlyph, size: CGFloat? = nil) {
    self.glyph = glyph
    self.size = size
  }

  /// A semantic chrome icon resolved from `@Environment(\.iconSet)`.
  public init(_ icon: SystemIcon, size: CGFloat? = nil) {
    self.glyph = .semantic(icon)
    self.size = size
  }

  /// Any other artwork the host wants to draw at icon size, rendered as a
  /// template image so `foregroundStyle` tints it like `currentColor`.
  public init(_ image: Image, size: CGFloat? = nil) {
    self.glyph = .image(image)
    self.size = size
  }

  public var body: some View {
    if let size {
      RenderedIconGlyph(glyph: glyph, size: size)
        .accessibilityHidden(true)
    } else {
      InheritedSizedIcon(glyph: glyph)
        .accessibilityHidden(true)
    }
  }
}

private struct InheritedSizedIcon: View {
  let glyph: IconGlyph

  @Environment(\.iconSize) private var inheritedSize

  var body: some View {
    RenderedIconGlyph(glyph: glyph, size: inheritedSize)
  }
}

private struct RenderedIconGlyph: View {
  let glyph: IconGlyph
  let size: CGFloat

  var body: some View {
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

private struct SemanticIconGlyph: View {
  let system: SystemIcon
  let size: CGFloat

  @Environment(\.iconSet) private var iconSet

  var body: some View {
    let resolved = iconSet.glyph(for: system)
    if case .semantic(let target) = resolved.storage, target == system {
      RenderedIconGlyph(glyph: defaultSystemIconGlyph(system), size: size)
    } else {
      RenderedIconGlyph(glyph: resolved, size: size)
    }
  }
}
#endif
