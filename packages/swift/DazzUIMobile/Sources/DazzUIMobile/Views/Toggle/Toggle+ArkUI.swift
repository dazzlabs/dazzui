#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Toggle: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    let label = ArkUIModifier.empty.weight(1)
    let target = enabled ? label.onClick { isOn.toggle() } : label
    SwiftArkUI.Row(
      space: 12,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      SwiftArkUI.Text(title, modifier: target.padding(vertical: 12))
      SwiftArkUI.Toggle(isOn: isOn, type: .switch, enabled: enabled) { next in
        if enabled && next != isOn { isOn = next }
      }
    }
  }
}
#endif
