/// Placeholder view for empty lists, paused states, or unavailable content.
public struct EmptyState {
  let title: String
  let description: String?
  let iconName: MobileIconName?
  let customIcon: FeedbackViewPayload?
  let primaryAction: MobileFeedbackAction?
  let secondaryAction: MobileFeedbackAction?

  public init(
    title: String,
    description: String? = nil,
    icon: MobileIconName? = nil,
    primaryAction: MobileFeedbackAction? = nil,
    secondaryAction: MobileFeedbackAction? = nil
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
    primaryAction: MobileFeedbackAction? = nil,
    secondaryAction: MobileFeedbackAction? = nil,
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
