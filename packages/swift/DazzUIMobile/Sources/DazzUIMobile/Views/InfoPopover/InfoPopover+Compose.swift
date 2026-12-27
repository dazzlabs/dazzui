#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension InfoPopover: View {
  public var body: some View {
    SwiftCompose.InfoPopover(
      label: label,
      message: message,
      enabled: ComposeRenderContext.current.isEnabled
    )
  }
}
#endif
