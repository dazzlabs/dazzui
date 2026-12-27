#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension WebLink: View {
  public var body: some View {
    SwiftCompose.WebLink(
      label: label,
      url: url,
      share: share,
      enabled: ComposeRenderContext.current.isEnabled
    )
  }
}
#endif
