#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension InfoPopover: SwiftUI.View {
  public var body: some SwiftUI.View {
    InfoPopoverBody(label: label, message: message)
  }
}

private struct InfoPopoverBody: SwiftUI.View {
  let label: String
  let message: String
  @SwiftUI.State private var presented = false

  var body: some SwiftUI.View {
    SwiftUI.Button(label) { presented.toggle() }
      .popover(isPresented: $presented) {
        let content = SwiftUI.Text(message).padding().frame(maxWidth: 300)
        #if os(iOS)
        if #available(iOS 16.4, *) {
          content.presentationCompactAdaptation(.popover)
        } else {
          content.presentationDetents([.medium])
        }
        #else
        content
        #endif
      }
  }
}
#endif
