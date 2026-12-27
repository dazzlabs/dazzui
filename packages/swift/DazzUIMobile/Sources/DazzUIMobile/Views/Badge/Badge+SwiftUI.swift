#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Badge: SwiftUI.View {
  public var body: some SwiftUI.View {
    BadgeBody(
      text: text,
      tone: tone,
      icon: icon,
      variant: variant,
      containerColor: containerColor,
      contentColor: contentColor
    )
  }
}

private struct BadgeBody: SwiftUI.View {
  let text: String
  let tone: MobileTone
  let icon: MobileIconName?
  let variant: BadgeVariant
  let containerColor: UInt32?
  let contentColor: UInt32?
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack

  private var colors: (background: Color, foreground: Color, border: Color?) {
    switch variant {
    case .filled:
      return (palette.fill(for: tone), palette.onFill(for: tone), nil)
    case .tinted:
      return (palette.surface(for: tone), palette.ink(for: tone), nil)
    case .outlined:
      return (.clear, palette.ink(for: tone), palette.hairline(for: tone))
    }
  }

  var body: some SwiftUI.View {
    let defaults = colors
    let bg = containerColor.map { Color(argb: $0) } ?? defaults.background
    let fg = contentColor.map { Color(argb: $0) } ?? defaults.foreground
    SwiftUI.HStack(spacing: 4) {
      if let icon {
        MobileVectorIconView(name: icon, size: 12, pack: iconPack)
          .frame(width: 12, height: 12)
          .accessibilityHidden(true)
      }
      SwiftUI.Text(text)
        .font(.caption.weight(.semibold))
        .lineLimit(1)
    }
    .foregroundStyle(fg)
    .padding(.horizontal, 9)
    .padding(.vertical, 4)
    .background(bg, in: Capsule())
    .overlay {
      if let border = defaults.border {
        Capsule().strokeBorder(border, lineWidth: 1)
      }
    }
  }
}
#endif
