/// Visual container style for ``IconButton``.
public enum IconButtonVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case circular
  case borderless
  case tinted
}

/// Icon-only button displaying a semantic ``MobileIconName`` with an optional
/// unread count badge indicator.
public struct IconButton {
  public let icon: MobileIconName
  public let accessibilityLabel: String
  public let variant: IconButtonVariant
  public let tone: MobileTone
  public let size: Double
  public let iconSize: Double
  public let badgeCount: Int?
  public let badgeTone: MobileTone
  public let action: () -> Void

  public init(
    _ icon: MobileIconName,
    accessibilityLabel: String,
    variant: IconButtonVariant = .borderless,
    tone: MobileTone = .neutral,
    size: Double = 40,
    iconSize: Double = 20,
    badgeCount: Int? = nil,
    badgeTone: MobileTone = .danger,
    action: @escaping () -> Void
  ) {
    self.icon = icon
    self.accessibilityLabel = accessibilityLabel
    self.variant = variant
    self.tone = tone
    self.size = size
    self.iconSize = iconSize
    self.badgeCount = badgeCount
    self.badgeTone = badgeTone
    self.action = action
  }

  /// Formats an unread count badge label, returning `nil` when `count` is absent or `<= 0`.
  public static func formattedBadgeCount(_ count: Int?) -> String? {
    guard let count, count > 0 else { return nil }
    return count > 99 ? "99+" : "\(count)"
  }
}
