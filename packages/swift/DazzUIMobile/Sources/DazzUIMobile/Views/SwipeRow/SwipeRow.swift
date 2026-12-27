/// Cross-platform list row wrapper with leading/trailing swipe actions.
public struct SwipeRow<Content: View> {
  let startLabel: String?
  let endLabel: String?
  let onStart: (() -> Void)?
  let onEnd: (() -> Void)?
  let content: Content

  public init(
    startLabel: String? = nil,
    endLabel: String? = nil,
    onStart: (() -> Void)? = nil,
    onEnd: (() -> Void)? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.startLabel = startLabel
    self.endLabel = endLabel
    self.onStart = onStart
    self.onEnd = onEnd
    self.content = content()
  }
}
