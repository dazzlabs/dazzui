/// Native list row with optional subtitle, leading icon, trailing text/badge, and tap action.
public struct ListRow {
  let title: String
  let subtitle: String?
  let leadingIcon: MobileIconName?
  let trailingText: String?
  let trailingBadge: String?
  let onTap: (() -> Void)?

  public init(
    title: String,
    subtitle: String? = nil,
    leadingIcon: MobileIconName? = nil,
    trailingText: String? = nil,
    trailingBadge: String? = nil,
    onTap: (() -> Void)? = nil
  ) {
    self.title = title
    self.subtitle = subtitle
    self.leadingIcon = leadingIcon
    self.trailingText = trailingText
    self.trailingBadge = trailingBadge
    self.onTap = onTap
  }
}
