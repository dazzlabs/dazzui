#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Banner: SwiftUI.View {
  public var body: some SwiftUI.View {
    MobileNoticeBody(
      message: message,
      title: title,
      tone: tone,
      icon: icon,
      action: action,
      dismissLabel: dismissLabel,
      onDismiss: onDismiss,
      edgeToEdge: true
    )
  }
}
#endif
