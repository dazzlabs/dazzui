#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Group: View {
  public var body: some View {
    content
  }
}
#endif
