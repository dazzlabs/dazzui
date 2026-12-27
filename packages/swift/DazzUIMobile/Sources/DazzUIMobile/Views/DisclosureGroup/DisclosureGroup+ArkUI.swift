#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension DisclosureGroup: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let row = ArkUIModifier.empty.widthPercent(100)
    let header = context.isEnabled ? row.onClick { isExpanded.toggle() } : row
    SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.Row(
        alignItems: .center,
        modifier: header.padding(vertical: 12)
      ) {
        SwiftArkUI.Text(title, modifier: .empty.weight(1))
        arkUIVectorIcon(
          isExpanded ? .chevronUp : .chevronDown,
          size: 18, tone: nil, description: isExpanded ? "Collapse" : "Expand", context: context
        )
      }
      if isExpanded {
        content
      }
    }
  }
}
#endif
