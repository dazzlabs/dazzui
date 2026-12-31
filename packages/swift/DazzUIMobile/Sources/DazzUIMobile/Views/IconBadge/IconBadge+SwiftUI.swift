#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

public extension IconBadge {
  /// SwiftUI convenience initializer with explicit `Color` background and foreground.
  init(
    _ icon: IconName,
    background: SwiftUI.Color,
    foreground: SwiftUI.Color = .white,
    size: CGFloat = 30,
    iconSize: CGFloat? = nil,
    cornerRadius: CGFloat? = nil,
    accessibilityLabel: String? = nil
  ) {
    self.init(
      icon: icon,
      glyph: nil,
      tone: .accent,
      variant: .filled,
      size: Double(size),
      iconSize: iconSize.map(Double.init),
      cornerRadius: cornerRadius.map(Double.init),
      swiftUIBackground: background,
      swiftUIForeground: foreground,
      accessibilityLabel: accessibilityLabel
    )
  }

  /// SwiftUI convenience initializer accepting a custom ``VectorGlyph`` and explicit colors.
  init(
    glyph: VectorGlyph,
    background: SwiftUI.Color,
    foreground: SwiftUI.Color = .white,
    size: CGFloat = 30,
    iconSize: CGFloat? = nil,
    cornerRadius: CGFloat? = nil,
    accessibilityLabel: String? = nil
  ) {
    self.init(
      icon: nil,
      glyph: glyph,
      tone: .accent,
      variant: .filled,
      size: Double(size),
      iconSize: iconSize.map(Double.init),
      cornerRadius: cornerRadius.map(Double.init),
      swiftUIBackground: background,
      swiftUIForeground: foreground,
      accessibilityLabel: accessibilityLabel
    )
  }
}

extension IconBadge: SwiftUI.View {
  public var body: some SwiftUI.View {
    IconBadgeBody(badge: self)
  }
}

private struct IconBadgeBody: SwiftUI.View {
  let badge: IconBadge

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack

  private func argbColor(_ hex: UInt32) -> Color {
    let a = Double((hex >> 24) & 0xFF) / 255.0
    let r = Double((hex >> 16) & 0xFF) / 255.0
    let g = Double((hex >> 8) & 0xFF) / 255.0
    let b = Double(hex & 0xFF) / 255.0
    return Color(.sRGB, red: r, green: g, blue: b, opacity: a)
  }

  private var resolvedColors: (background: Color, foreground: Color) {
    let defaultPair: (Color, Color) = {
      switch badge.variant {
      case .filled:
        return (palette.fill(for: badge.tone), palette.onFill(for: badge.tone))
      case .tinted:
        return (palette.surface(for: badge.tone), palette.ink(for: badge.tone))
      }
    }()
    let bg = badge.swiftUIBackground
      ?? badge.backgroundARGB.map(argbColor)
      ?? defaultPair.0
    let fg = badge.swiftUIForeground
      ?? badge.foregroundARGB.map(argbColor)
      ?? defaultPair.1
    return (bg, fg)
  }

  var body: some SwiftUI.View {
    let colors = resolvedColors
    let shape = RoundedRectangle(cornerRadius: CGFloat(badge.cornerRadius), style: .continuous)
    let view = SwiftUI.ZStack {
      shape
        .fill(colors.background)
        .frame(width: CGFloat(badge.size), height: CGFloat(badge.size))
      MobileVectorIconView(
        glyph: badge.resolvedGlyph(pack: iconPack),
        size: CGFloat(badge.iconSize)
      )
      .foregroundStyle(colors.foreground)
    }

    if let label = badge.accessibilityLabel {
      view
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    } else {
      view.accessibilityHidden(true)
    }
  }
}
#endif
