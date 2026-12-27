#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Toggle: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    SwiftCompose.Row(
      horizontalSpacing: 12,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 4)
    ) {
      SwiftCompose.Text(title, modifier: .empty.weight(1))
      SwiftCompose.Switch(checked: isOn, enabled: enabled) { next in
        if enabled && next != isOn { isOn = next }
      }
    }
  }
}
#endif
