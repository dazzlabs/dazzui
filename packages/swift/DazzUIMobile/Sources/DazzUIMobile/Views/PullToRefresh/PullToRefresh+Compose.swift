#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension PullToRefresh: View {
  public var body: some View {
    SwiftCompose.PullToRefreshBox(
      isRefreshing: isRefreshing,
      onRefresh: onRefresh,
      modifier: .empty.fillMaxSize()
    ) {
      content
    }
  }
}
#endif
