#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Checkbox: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    SwiftArkUI.Row(
      space: 10,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      SwiftArkUI.Checkbox(selected: isChecked, enabled: enabled) { next in
        if enabled && next != isChecked { isChecked = next }
      }
      SwiftArkUI.Text(title, modifier: .empty.weight(1))
    }
  }
}
#endif
