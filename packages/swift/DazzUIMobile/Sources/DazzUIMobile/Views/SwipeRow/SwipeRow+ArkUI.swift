#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension SwipeRow: View {
  public var body: some View {
    let scheme = ArkUIRenderContext.current.scheme
    SwiftArkUI.SwipeRow(
      startLabel: startLabel,
      endLabel: endLabel,
      startColor: scheme.brand,
      endColor: scheme.alert,
      onStartAction: onStart,
      onEndAction: onEnd
    ) {
      content
    }
  }
}
#endif
