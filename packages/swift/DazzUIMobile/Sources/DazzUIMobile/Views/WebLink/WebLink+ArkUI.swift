#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension WebLink: View {
  public var body: some View {
    SwiftArkUI.WebLink(
      label: label,
      url: url,
      share: share,
      enabled: ArkUIRenderContext.current.isEnabled
    )
  }
}
#endif
