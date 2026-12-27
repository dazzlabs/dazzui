/// Full-width semantic notice strip using the active theme's surface, hairline, and ink roles.
public struct Banner {
  let message: String
  let title: String?
  let tone: MobileTone
  let icon: MobileIconName?
  let action: MobileFeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?

  public init(
    _ message: String,
    title: String? = nil,
    tone: MobileTone = .neutral,
    icon: MobileIconName? = nil,
    action: MobileFeedbackAction? = nil,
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
