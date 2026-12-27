#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension TextArea: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    SwiftArkUI.Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.Text(label)
      SwiftArkUI.TextArea(
        text: text,
        enabled: enabled,
        maxLines: 6,
        onFocusChange: onFocusChange,
        modifier: .empty.widthPercent(100).height(120),
        onChange: { if enabled { text = $0 } }
      )
    }
  }
}
#endif
