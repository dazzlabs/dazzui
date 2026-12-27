#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension ActionMenu: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled && !items.isEmpty
    SwiftArkUI.ActionMenu(
      label: label,
      items: items,
      contextual: contextual,
      enabled: enabled
    ) { index in
      if enabled && items.indices.contains(index) { onSelect(index) }
    }
  }
}
#endif
