#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Toggle: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    let label = ComposeModifier.empty.weight(1)
    let target = enabled ? label.clickable { isOn.toggle() } : label
    SwiftCompose.Row(
      horizontalSpacing: 12,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 4)
    ) {
      SwiftCompose.Text(title, modifier: target.padding(vertical: 12))
      SwiftCompose.Switch(checked: isOn, enabled: enabled) { next in
        if enabled && next != isOn { isOn = next }
      }
    }
  }
}
#endif
