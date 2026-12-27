#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension DisclosureGroup: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    SwiftCompose.Column(verticalSpacing: 8, modifier: .empty.fillMaxWidth()) {
      SwiftCompose.Button(
        isExpanded ? "\(title) ▴" : "\(title) ▾",
        variant: .text,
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
