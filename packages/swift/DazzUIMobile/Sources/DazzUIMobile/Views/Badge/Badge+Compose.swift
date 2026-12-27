#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Badge: View {
  public var body: some View {
    let defaults = ComposeRenderContext.current.badgeColors(for: tone)
    SwiftCompose.Badge(
      text: text,
      containerColor: containerColor ?? defaults.container,
      contentColor: contentColor ?? defaults.content
    )
  }
}
#endif
