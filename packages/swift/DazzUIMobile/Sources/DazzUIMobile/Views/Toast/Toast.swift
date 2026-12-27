/// Standalone transient feedback toast with semantic tone, optional icon,
/// action button, and dismiss callback.
public struct Toast {
  let message: String
  let tone: Tone
  let icon: IconName?
  let action: FeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?

  public init(
    _ message: String,
    tone: Tone = .neutral,
    icon: IconName? = nil,
    action: FeedbackAction? = nil,
    dismissLabel: String = "Dismiss",
    onDismiss: (() -> Void)? = nil
  ) {
    self.message = message
    self.tone = tone
    self.icon = icon
    self.action = action
    self.dismissLabel = dismissLabel
    self.onDismiss = onDismiss
  }
}
