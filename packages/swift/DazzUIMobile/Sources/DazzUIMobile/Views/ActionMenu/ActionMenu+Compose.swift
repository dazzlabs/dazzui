#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ActionMenu: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled && !items.isEmpty
    SwiftCompose.ActionMenu(
      label: label,
      items: items,
      contextual: contextual,
      enabled: enabled
    ) { index in
      if enabled && items.indices.contains(index) { onSelect(index) }
    }
  }
}
#endif
