#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Card: SwiftUI.View {
  public var body: some SwiftUI.View {
    CardBody(variant: variant, selected: selected, accent: accent, onTap: onTap, content: content)
  }
}

private struct CardBody<Content: SwiftUI.View>: SwiftUI.View {
  let variant: CardVariant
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
    let inner = SwiftUI.VStack(alignment: .leading) {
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
              .foregroundStyle(.tint)
          }
        }
        .frame(height: 16)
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
    case .elevated: return palette.colorSurface
    case .filled: return palette.cardBackground
    case .outlined: return .clear
    }
  }

  @SwiftUI.ViewBuilder
  private func surface(_ inner: some SwiftUI.View) -> some SwiftUI.View {
    if insideList {
      inner
    } else {
      #if os(iOS)
      let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
      inner
        .padding()
        .background(fill, in: shape)
        .overlay {
          if selected {
            shape.strokeBorder(palette.accent, lineWidth: 2)
          } else {
            shape.strokeBorder(palette.colorBorder, lineWidth: 1)
          }
        }
        .shadow(color: .black.opacity(variant == .elevated ? 0.08 : 0), radius: 6, y: 2)
        .contentShape(shape)
      #else
      GroupBox { inner }
      #endif
    }
  }
}
#endif
