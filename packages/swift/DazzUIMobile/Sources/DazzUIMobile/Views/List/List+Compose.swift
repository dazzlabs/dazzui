#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension List: View {
  public var body: some View {
    ComposeScoped({ $0.insideScrollable = true }) {
      SwiftCompose.LazyColumn(
        scrollKey: scrollKey,
        verticalSpacing: spacing,
        modifier: .empty.fillMaxSize().padding(horizontal: 16, vertical: 12)
      ) {
        content
      }
    }
  }
}
#endif
