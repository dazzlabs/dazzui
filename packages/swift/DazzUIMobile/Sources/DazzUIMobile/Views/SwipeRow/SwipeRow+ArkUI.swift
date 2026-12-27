#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension SwipeRow: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    SwiftArkUI.SwipeRow(
      startLabel: startLabel,
      endLabel: endLabel,
      startColor: context.accent.action,
      endColor: context.scheme.alert,
      onStartAction: onStart,
      onEndAction: onEnd
    ) {
      content
    }
  }
}
#endif
