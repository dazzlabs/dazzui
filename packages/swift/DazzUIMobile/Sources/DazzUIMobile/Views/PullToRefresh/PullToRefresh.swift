/// Cross-platform pull-to-refresh container.
public struct PullToRefresh<Content: View> {
  let isRefreshing: Bool
  let onRefresh: () -> Void
  let content: Content

  public init(
    isRefreshing: Bool,
    onRefresh: @escaping () -> Void,
    @ViewBuilder content: () -> Content
  ) {
    self.isRefreshing = isRefreshing
    self.onRefresh = onRefresh
    self.content = content()
  }
}
