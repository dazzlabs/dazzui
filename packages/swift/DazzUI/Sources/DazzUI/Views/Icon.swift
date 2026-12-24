import SwiftUI

/// Draws a glyph at a given size, inheriting the surrounding text colour.
///
/// Built-in DazzUI chrome icons are referenced semantically through
/// ``SystemIcon`` and resolved from the nearest `.icons(...)` /
/// ``IconProvider`` scope (defaulting to embedded Phosphor Icons regular
/// vector paths with zero external dependencies). Hosts can pass SF Symbols,
/// any SwiftUI `Image`, vector paths, or arbitrary SwiftUI views through
/// ``IconGlyph``.
public struct Icon: View {
  public var glyph: IconGlyph
  /// Explicit edge length; nil follows the enclosing slot or theme.
  public var size: CGFloat?

  /// Any icon glyph (semantic, SF Symbol, image, vector, or custom view).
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

/// Only subscribes to `@Environment(\.theme)` and `@Environment(\.dazzIconSize)`
/// when `Icon` does not specify an explicit `size`.
private struct InheritedSizedIcon: View {
  let glyph: IconGlyph

  @Environment(\.theme) private var theme
  @Environment(\.dazzIconSize) private var inheritedSize

  var body: some View {
    let edge = inheritedSize ?? theme.vars.iconMedium
    RenderedIconGlyph(glyph: glyph, size: edge)
  }
}

private struct RenderedIconGlyph: View {
  let glyph: IconGlyph
  let size: CGFloat

  var body: some View {
    switch glyph.storage {
    case .semantic(let system):
      SemanticIconGlyph(system: system, size: size)
    case .system(let name):
      Image(systemName: name)
        .resizable()
        .renderingMode(.template)
        .scaledToFit()
        .frame(width: size, height: size)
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
        .environment(\.dazzIconSize, size)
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
