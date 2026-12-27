#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Checkbox: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    SwiftCompose.Row(
      horizontalSpacing: 8,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 2)
    ) {
      SwiftCompose.Checkbox(checked: isChecked, enabled: enabled) { next in
        if enabled && next != isChecked { isChecked = next }
      }
      SwiftCompose.Text(title, modifier: .empty.weight(1))
    }
  }
}
#endif
