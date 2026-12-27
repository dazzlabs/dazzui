/// Places children in source order, wrapping onto a new line when space runs out.
public struct Flow<Content: View> {
  public let horizontalSpacing: Double
  public let verticalSpacing: Double
  let content: Content

  public init(
    horizontalSpacing: Double = 8,
    verticalSpacing: Double = 8,
    @ViewBuilder content: () -> Content
  ) {
    self.horizontalSpacing = max(0, horizontalSpacing)
    self.verticalSpacing = max(0, verticalSpacing)
    self.content = content()
  }
}
