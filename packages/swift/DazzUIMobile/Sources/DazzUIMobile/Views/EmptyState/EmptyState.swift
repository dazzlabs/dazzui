/// Placeholder view for empty lists, paused states, or unavailable content.
public struct EmptyState {
  let title: String
  let description: String?
  let iconName: IconName?
  let customIcon: FeedbackViewPayload?
  let primaryAction: FeedbackAction?
  let secondaryAction: FeedbackAction?

  public init(
    title: String,
    description: String? = nil,
    icon: IconName? = nil,
    primaryAction: FeedbackAction? = nil,
    secondaryAction: FeedbackAction? = nil
  ) {
    self.title = title
    self.description = description
    self.iconName = icon
    self.customIcon = nil
    self.primaryAction = primaryAction
    self.secondaryAction = secondaryAction
  }

  public init<IconContent: View>(
    title: String,
    description: String? = nil,
    primaryAction: FeedbackAction? = nil,
    secondaryAction: FeedbackAction? = nil,
    @ViewBuilder icon: () -> IconContent
  ) {
    self.title = title
    self.description = description
    self.iconName = nil
    self.customIcon = eraseFeedbackView(icon())
    self.primaryAction = primaryAction
    self.secondaryAction = secondaryAction
  }
}
