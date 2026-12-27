#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Toggle: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    SwiftArkUI.Row(
      space: 12,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      SwiftArkUI.Text(title, modifier: .empty.weight(1))
      SwiftArkUI.Toggle(isOn: isOn, type: .switch, enabled: enabled) { next in
        if enabled && next != isOn { isOn = next }
      }
    }
  }
}
#endif
