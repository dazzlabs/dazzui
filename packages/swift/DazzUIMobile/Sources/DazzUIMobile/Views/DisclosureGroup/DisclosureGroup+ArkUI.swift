#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension DisclosureGroup: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.Button(
        isExpanded ? "\(title) ▴" : "\(title) ▾",
        buttonStyle: .textual,
        enabled: enabled
      ) {
        if enabled { isExpanded.toggle() }
      }
      if isExpanded {
        content
      }
    }
  }
}
#endif
