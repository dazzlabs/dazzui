#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Badge: SwiftUI.View {
  public var body: some SwiftUI.View {
    BadgeBody(
      text: text,
      tone: tone,
      containerColor: containerColor,
      contentColor: contentColor
    )
  }
}

private struct BadgeBody: SwiftUI.View {
  let text: String
  let tone: MobileTone
  let containerColor: UInt32?
  let contentColor: UInt32?
  @Environment(\.mobilePalette) private var palette

  private var colors: (Color, Color) {
    let status = MobileStatusColors(dark: palette.isDark)
    let pair: (container: UInt32, content: UInt32)
    switch tone {
    case .accent: return (palette.accent, palette.onAccent)
    case .neutral: return (palette.colorSurfaceInset, palette.colorContent)
    case .success: pair = status.success
    case .info: pair = status.info
    case .warning: pair = status.warning
    case .danger: pair = status.danger
    }
    return (Color(argb: pair.container), Color(argb: pair.content))
  }

  var body: some SwiftUI.View {
    let (background, foreground) = colors
    let bg = containerColor.map { Color(argb: $0) } ?? background
    let fg = contentColor.map { Color(argb: $0) } ?? foreground
    SwiftUI.Text(text)
      .font(.caption.weight(.semibold))
      .foregroundStyle(fg)
      .padding(.horizontal, 9)
      .padding(.vertical, 4)
      .background(bg, in: Capsule())
  }
}
#endif
