#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Divider: View {
  public var body: some View {
    SwiftCompose.HorizontalDivider()
  }
}
#endif
