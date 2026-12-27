#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Banner: View {
  public var body: some View {
    arkUIFeedbackNotice(
      message: message,
      title: title,
      tone: tone,
      icon: icon,
      action: action,
      dismissLabel: dismissLabel,
      onDismiss: onDismiss,
      edgeToEdge: true,
      context: ArkUIRenderContext.current
    )
  }
}
#endif
