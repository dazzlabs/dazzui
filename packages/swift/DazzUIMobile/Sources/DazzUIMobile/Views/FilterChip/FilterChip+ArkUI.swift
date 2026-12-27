#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension FilterChip: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    SwiftArkUI.Chip(label: label, activated: isSelected, enabled: enabled, onClick: action)
  }
}
#endif
