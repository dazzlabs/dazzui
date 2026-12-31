#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Card: SwiftUI.View {
  public var body: some SwiftUI.View {
    CardBody(
      variant: variant,
      tint: tint,
      padding: padding,
      selected: selected,
      accent: accent,
      onTap: onTap,
      content: content
    )
  }
}

private struct CardBody<Content: SwiftUI.View>: SwiftUI.View {
  let variant: CardVariant
  let tint: Tone
  let padding: CardPadding
  let selected: Bool
  let accent: CardAccent?
  let onTap: (() -> Void)?
  let content: Content

  @Environment(\.mobilePalette) private var palette
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.mobileThemeVariant) private var themeVariant
  @Environment(\.mobileIconPack) private var iconPack
  @Environment(\.mobileInsideList) private var insideList

  var body: some SwiftUI.View {
    let inner = SwiftUI.VStack(alignment: .leading, spacing: padding == .none ? 0 : nil) {
      if accent != nil || selected {
        SwiftUI.HStack {
          if let accent {
            if case .family(let family) = accent {
              let colors = family.swatchColors(for: colorScheme, variant: themeVariant)
              swatch(colors.accent)
              swatch(colors.onAccent)
              swatch(colors.canvas)
            } else if case .tone(let tone) = accent {
              Circle().fill(palette.ink(for: tone)).frame(width: 10, height: 10)
            }
          }
          SwiftUI.Spacer()
          if selected {
            MobileVectorIconView(name: .check, size: 16, pack: iconPack)
              .accessibilityLabel("Selected")
              .foregroundStyle(variant == .tinted ? palette.ink(for: tint) : palette.accent)
          }
        }
        .frame(height: 16)
        .padding(.horizontal, padding == .none ? 16 : 0)
        .padding(.top, padding == .none ? 12 : 0)
      }
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)

    if let onTap {
      SwiftUI.Button(action: onTap) { surface(inner) }
        .buttonStyle(.plain)
    } else {
      surface(inner)
    }
  }

  private func swatch(_ color: Color) -> some SwiftUI.View {
    Circle().fill(color)
      .overlay(Circle().strokeBorder(palette.separator, lineWidth: 1))
      .frame(width: 16, height: 16)
  }

  private var fill: Color {
    switch variant {
    case .elevated: return palette.colorSurfaceOverlay
    case .filled: return palette.cardBackground
    case .outlined: return .clear
    case .tinted: return palette.surface(for: tint)
    }
  }

  private var strokeColor: Color {
    if selected {
      return variant == .tinted ? palette.ink(for: tint) : palette.accent
    }
    return variant == .tinted ? palette.hairline(for: tint) : palette.colorBorder
  }

  @SwiftUI.ViewBuilder
  private func surface(_ inner: some SwiftUI.View) -> some SwiftUI.View {
    if insideList && variant != .tinted {
      if padding == .none {
        inner.listRowInsets(EdgeInsets())
      } else {
        inner
      }
    } else {
      #if !os(macOS)
      #if os(iOS) && compiler(>=6.2)
      if #available(iOS 26.0, *) {
        let shape = ConcentricRectangle(
          corners: .concentric(minimum: .fixed(20)),
          isUniform: true
        )
        inner
          .padding(padding == .none ? 0 : 16)
          .background(fill, in: shape)
          .overlay {
            shape.stroke(strokeColor, lineWidth: selected ? 4 : 2)
          }
          .clipShape(shape)
          .shadow(color: .black.opacity(variant == .elevated ? 0.08 : 0), radius: 6, y: 2)
          .contentShape(shape)
      } else {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        inner
          .padding(padding == .none ? 0 : 16)
          .background(fill, in: shape)
          .overlay {
            shape.strokeBorder(strokeColor, lineWidth: selected ? 2 : 1)
          }
          .clipShape(shape)
          .shadow(color: .black.opacity(variant == .elevated ? 0.08 : 0), radius: 6, y: 2)
          .contentShape(shape)
      }
      #else
      let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
      inner
        .padding(padding == .none ? 0 : 16)
        .background(fill, in: shape)
        .overlay {
          shape.strokeBorder(strokeColor, lineWidth: selected ? 2 : 1)
        }
        .clipShape(shape)
        .shadow(color: .black.opacity(variant == .elevated ? 0.08 : 0), radius: 6, y: 2)
        .contentShape(shape)
      #endif
      #else
      if variant == .tinted || padding == .none {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        inner
          .padding(padding == .none ? 0 : 16)
          .background(fill, in: shape)
          .overlay {
            shape.strokeBorder(strokeColor, lineWidth: selected ? 2 : 1)
          }
          .clipShape(shape)
          .contentShape(shape)
      } else {
        GroupBox { inner }
      }
      #endif
    }
  }
}
#endif
