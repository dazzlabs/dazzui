#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension TextArea: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    SwiftCompose.TextField(
      value: text,
      label: label,
      enabled: enabled,
      minLines: 3,
      maxLines: 6,
      onFocusChange: onFocusChange,
      modifier: .empty.fillMaxWidth(),
      onValueChange: { if enabled { text = $0 } }
    )
  }
}
#endif
