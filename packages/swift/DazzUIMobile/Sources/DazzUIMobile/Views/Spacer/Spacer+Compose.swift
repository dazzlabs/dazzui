#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Spacer: View {
  public var body: some View {
    SwiftCompose.Spacer(modifier: .empty.weight(1))
  }
}
#endif
