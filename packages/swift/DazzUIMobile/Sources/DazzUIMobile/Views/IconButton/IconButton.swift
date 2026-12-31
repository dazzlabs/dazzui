/// Visual container style for ``IconButton``.
public enum IconButtonVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case circular
  case borderless
  case tinted
}

/// Icon-only button displaying a semantic ``IconName`` or custom ``VectorGlyph``
/// with optional active/selected tinting and unread count badge indicator.
public struct IconButton {
  public let icon: IconName?
  public let glyph: VectorGlyph?
  public let accessibilityLabel: String
  public let variant: IconButtonVariant
  public let tone: Tone
  public let isSelected: Bool
  public let activeTone: Tone?
  public let size: Double
  public let iconSize: Double
  public let badgeCount: Int?
  public let badgeTone: Tone
  public let action: () -> Void

  public init(
    _ icon: IconName,
    accessibilityLabel: String,
    variant: IconButtonVariant = .borderless,
    tone: Tone = .neutral,
    isSelected: Bool = false,
    activeTone: Tone? = nil,
    size: Double = 40,
    iconSize: Double = 20,
    badgeCount: Int? = nil,
    badgeTone: Tone = .danger,
    action: @escaping () -> Void
  ) {
    self.icon = icon
    self.glyph = nil
    self.accessibilityLabel = accessibilityLabel
    self.variant = variant
    self.tone = tone
    self.isSelected = isSelected
    self.activeTone = activeTone
    self.size = size
    self.iconSize = iconSize
    self.badgeCount = badgeCount
    self.badgeTone = badgeTone
    self.action = action
  }

  public init(
    glyph: VectorGlyph,
    accessibilityLabel: String,
    variant: IconButtonVariant = .borderless,
    tone: Tone = .neutral,
    isSelected: Bool = false,
    activeTone: Tone? = nil,
    size: Double = 40,
    iconSize: Double = 20,
    badgeCount: Int? = nil,
    badgeTone: Tone = .danger,
    action: @escaping () -> Void
  ) {
    self.icon = nil
    self.glyph = glyph
    self.accessibilityLabel = accessibilityLabel
    self.variant = variant
    self.tone = tone
    self.isSelected = isSelected
    self.activeTone = activeTone
    self.size = size
    self.iconSize = iconSize
    self.badgeCount = badgeCount
    self.badgeTone = badgeTone
    self.action = action
  }

  /// Effective semantic tone, switching to `activeTone ?? (tone == .neutral ? .accent : tone)` when `isSelected` is `true`.
  public var effectiveTone: Tone {
    guard isSelected else { return tone }
    return activeTone ?? (tone == .neutral ? .accent : tone)
  }

  /// Effective container variant, elevating `.borderless` to `.tinted` when `isSelected` is `true`.
  public var effectiveVariant: IconButtonVariant {
    if isSelected && variant == .borderless {
      return .tinted
    }
    return variant
  }

  func resolvedGlyph(pack: IconPack) -> VectorGlyph {
    if let glyph { return glyph }
    if let icon { return VectorGlyph.resolve(icon, pack: pack) }
    return VectorGlyph(svgPath: "")
  }

  /// Formats an unread count badge label, returning `nil` when `count` is absent or `<= 0`.
  public static func formattedBadgeCount(_ count: Int?) -> String? {
    guard let count, count > 0 else { return nil }
    return count > 99 ? "99+" : "\(count)"
  }
}
