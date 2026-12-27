/// Visual fill style for ``Badge``.
public enum BadgeVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case filled
  case tinted
  case outlined
}

/// Compact semantic status pill badge with optional leading icon and fill variant.
public struct Badge {
  let text: String
  let tone: Tone
  let icon: IconName?
  let variant: BadgeVariant
  let containerColor: UInt32?
  let contentColor: UInt32?

  public init(
    _ text: String,
    tone: Tone = .accent,
    icon: IconName? = nil,
    variant: BadgeVariant = .tinted,
    containerColor: UInt32? = nil,
    contentColor: UInt32? = nil
  ) {
    self.text = text
    self.tone = tone
    self.icon = icon
    self.variant = variant
    self.containerColor = containerColor
    self.contentColor = contentColor
  }
}
