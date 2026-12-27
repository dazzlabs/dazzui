/// Full-width semantic notice strip using the active theme's surface, hairline, and ink roles.
public struct Banner {
  let message: String
  let title: String?
  let tone: Tone
  let icon: IconName?
  let action: FeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?

  public init(
    _ message: String,
    title: String? = nil,
    tone: Tone = .neutral,
    icon: IconName? = nil,
    action: FeedbackAction? = nil,
    dismissLabel: String = "Dismiss",
    onDismiss: (() -> Void)? = nil
  ) {
    self.message = message
    self.title = title
    self.tone = tone
    self.icon = icon
    self.action = action
    self.dismissLabel = dismissLabel
    self.onDismiss = onDismiss
  }
}
