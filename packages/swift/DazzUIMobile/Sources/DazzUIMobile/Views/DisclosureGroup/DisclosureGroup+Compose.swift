#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension DisclosureGroup: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let row = ComposeModifier.empty.fillMaxWidth()
    let header = context.isEnabled ? row.clickable { isExpanded.toggle() } : row
    SwiftCompose.Column(verticalSpacing: 8, modifier: .empty.fillMaxWidth()) {
      SwiftCompose.Row(
        verticalAlignment: .centerVertically,
        modifier: header.padding(vertical: 12)
      ) {
        SwiftCompose.Text(title, modifier: .empty.weight(1))
        composeVectorIcon(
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
