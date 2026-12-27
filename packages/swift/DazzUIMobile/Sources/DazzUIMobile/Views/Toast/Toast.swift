/// Standalone transient feedback toast with semantic tone, optional icon,
/// action button, and dismiss callback.
public struct Toast {
  let message: String
  let tone: MobileTone
  let icon: MobileIconName?
  let action: MobileFeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?

  public init(
    _ message: String,
    tone: MobileTone = .neutral,
    icon: MobileIconName? = nil,
    action: MobileFeedbackAction? = nil,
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
