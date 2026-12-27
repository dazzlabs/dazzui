#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension SwipeRow: SwiftUI.View {
  public var body: some SwiftUI.View {
    SwipeRowBody(
      startLabel: startLabel,
      endLabel: endLabel,
      onStart: onStart,
      onEnd: onEnd,
      content: content
    )
  }
}

private struct SwipeRowBody<Content: SwiftUI.View>: SwiftUI.View {
  let startLabel: String?
  let endLabel: String?
  let onStart: (() -> Void)?
  let onEnd: (() -> Void)?
  let content: Content
  @Environment(\.mobilePalette) private var palette

  var body: some SwiftUI.View {
    content
      .swipeActions(edge: .leading, allowsFullSwipe: true) {
        if startLabel != nil || onStart != nil {
          SwiftUI.Button(startLabel ?? "Action") {
            onStart?()
          }
          .tint(palette.accent)
        }
      }
      .swipeActions(edge: .trailing, allowsFullSwipe: true) {
        if endLabel != nil || onEnd != nil {
          SwiftUI.Button(endLabel ?? "Delete", role: .destructive) {
            onEnd?()
          }
          .tint(palette.danger)
        }
      }
  }
}
#endif
