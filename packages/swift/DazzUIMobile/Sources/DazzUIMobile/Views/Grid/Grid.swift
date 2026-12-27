/// Fixed-column responsive grid container.
public struct ColumnGrid<Content: View> {
  public let columns: Int
  public let spacing: Double
  let content: Content

  public init(
    columns: Int = 2,
    spacing: Double = 12,
    @ViewBuilder content: () -> Content
  ) {
    self.columns = max(1, columns)
    self.spacing = spacing
    self.content = content()
  }
}

/// Adaptive-column grid container sized by a minimum column width.
public struct AdaptiveGrid<Content: View> {
  public let minColumnWidth: Double
  public let spacing: Double
  let content: Content

  public init(
    minColumnWidth: Double = 160,
    spacing: Double = 12,
    @ViewBuilder content: () -> Content
  ) {
    self.minColumnWidth = max(44, minColumnWidth)
    self.spacing = spacing
    self.content = content()
  }
}
