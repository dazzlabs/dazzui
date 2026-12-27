#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Badge: View {
  public var body: some View {
    let defaults = ArkUIRenderContext.current.badgeColors(for: tone)
    SwiftArkUI.Text(
      text,
      fontSize: 12,
      fontWeight: .medium,
      fontColor: contentColor ?? defaults.content,
      modifier: .empty
        .backgroundColor(containerColor ?? defaults.container)
        .borderRadius(999)
        .padding(horizontal: 10, vertical: 4)
    )
  }
}
#endif
