#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension InfoPopover: View {
  public var body: some View {
    SwiftArkUI.InfoPopover(
      label: label,
      message: message,
      enabled: ArkUIRenderContext.current.isEnabled
    )
  }
}
#endif
