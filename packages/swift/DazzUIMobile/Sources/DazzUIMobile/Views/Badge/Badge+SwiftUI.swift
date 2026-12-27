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

  var body: some SwiftUI.View {
    let bg = containerColor.map { Color(cgColor: mobileCGColor($0)) } ?? palette.fill(for: tone)
    let fg = contentColor.map { Color(cgColor: mobileCGColor($0)) } ?? palette.onFill(for: tone)
    SwiftUI.Text(text)
      .font(.caption.weight(.semibold))
      .foregroundStyle(fg)
      .padding(.horizontal, 9)
      .padding(.vertical, 4)
      .background(bg, in: Capsule())
  }
}
#endif
