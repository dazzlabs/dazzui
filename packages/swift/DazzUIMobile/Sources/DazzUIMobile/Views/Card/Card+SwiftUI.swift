#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Card: SwiftUI.View {
  public var body: some SwiftUI.View {
    CardBody(selected: selected, accent: accent, onTap: onTap, content: content)
  }
}

private struct CardBody<Content: SwiftUI.View>: SwiftUI.View {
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
            Circle().fill(accentColor(accent)).frame(width: 10, height: 10)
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
      SwiftUI.Button(action: onTap) {
        if insideList {
          inner
        } else {
          GroupBox { inner }
        }
      }
      .buttonStyle(.plain)
    } else if insideList {
      inner
    } else {
      GroupBox { inner }
    }
  }

  private func accentColor(_ accent: CardAccent) -> Color {
    switch accent {
    case .family(let family):
      return family.palette(for: colorScheme, variant: themeVariant).accent
    case .tone(let tone):
      return palette.ink(for: tone)
    }
  }
}
#endif
