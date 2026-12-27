#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI
#endif

/// Standard edge dimensions for ``Avatar``.
public enum AvatarSize: String, CaseIterable, Equatable, Hashable, Sendable {
  case small
  case medium
  case large

  /// Outer edge length in points / dp / vp.
  public var dimension: Double {
    switch self {
    case .small: return 32
    case .medium: return 40
    case .large: return 56
    }
  }

  /// Font size for initials fallback text.
  public var fontSize: Double {
    switch self {
    case .small: return 12
    case .medium: return 15
    case .large: return 20
    }
  }

  /// Edge length for icon fallback glyphs.
  public var iconSize: Double {
    switch self {
    case .small: return 16
    case .medium: return 20
    case .large: return 26
    }
  }

  /// Corner radius used when ``AvatarShape/rounded`` is selected.
  public var roundedCornerRadius: Double {
    switch self {
    case .small: return 8
    case .medium: return 10
    case .large: return 14
    }
  }

  /// Outer diameter for an icon corner badge overlay.
  public var badgeDiameter: Double {
    switch self {
    case .small: return 14
    case .medium: return 18
    case .large: return 22
    }
  }

  /// Outer diameter for a dot-only corner badge overlay.
  public var badgeDotDiameter: Double {
    switch self {
    case .small: return 9
    case .medium: return 11
    case .large: return 13
    }
  }

  /// Glyph size inside an icon corner badge overlay.
  public var badgeIconSize: Double {
    switch self {
    case .small: return 8
    case .medium: return 10
    case .large: return 12
    }
  }

  /// Effective corner radius for the given avatar shape.
  public func cornerRadius(for shape: AvatarShape) -> Double {
    switch shape {
    case .circle: return dimension / 2
    case .rounded: return roundedCornerRadius
    }
  }
}

/// Corner geometry for ``Avatar``.
public enum AvatarShape: String, CaseIterable, Equatable, Hashable, Sendable {
  case circle
  case rounded
}

/// Cross-platform primary or fallback content rendered inside an ``Avatar``.
public enum AvatarContent: Equatable, Hashable, Sendable {
  case initials(String)
  case icon(MobileIconName)
}

/// Optional bottom-trailing status dot or icon badge overlaid on an ``Avatar``.
public struct AvatarBadge: Equatable, Hashable, Sendable {
  public let icon: MobileIconName?
  public let tone: MobileTone
  public let accessibilityLabel: String?

  public init(
    icon: MobileIconName? = nil,
    tone: MobileTone = .success,
    accessibilityLabel: String? = nil
  ) {
    self.icon = icon
    self.tone = tone
    self.accessibilityLabel = accessibilityLabel
  }
}

/// Identity avatar supporting initials, a semantic icon, or (on SwiftUI) an image,
/// with an optional bottom-trailing status or icon corner badge.
public struct Avatar {
  public let name: String
  public let content: AvatarContent
  public let size: AvatarSize
  public let shape: AvatarShape
  public let tone: MobileTone
  public let badge: AvatarBadge?
  #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
  let image: SwiftUI.Image?
  #endif

  public init(
    name: String,
    size: AvatarSize = .medium,
    shape: AvatarShape = .circle,
    tone: MobileTone = .accent,
    badge: AvatarBadge? = nil
  ) {
    self.name = name
    self.content = .initials(Self.initials(of: name))
    self.size = size
    self.shape = shape
    self.tone = tone
    self.badge = badge
    #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
    self.image = nil
    #endif
  }

  public init(
    name: String,
    icon: MobileIconName,
    size: AvatarSize = .medium,
    shape: AvatarShape = .circle,
    tone: MobileTone = .accent,
    badge: AvatarBadge? = nil
  ) {
    self.name = name
    self.content = .icon(icon)
    self.size = size
    self.shape = shape
    self.tone = tone
    self.badge = badge
    #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
    self.image = nil
    #endif
  }

  public init(
    name: String,
    content: AvatarContent,
    size: AvatarSize = .medium,
    shape: AvatarShape = .circle,
    tone: MobileTone = .accent,
    badge: AvatarBadge? = nil
  ) {
    self.name = name
    self.content = content
    self.size = size
    self.shape = shape
    self.tone = tone
    self.badge = badge
    #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
    self.image = nil
    #endif
  }

  #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
  /// Creates an avatar that renders `image` over an initials or icon fallback.
  public init(
    name: String,
    image: SwiftUI.Image?,
    fallbackIcon: MobileIconName? = nil,
    size: AvatarSize = .medium,
    shape: AvatarShape = .circle,
    tone: MobileTone = .accent,
    badge: AvatarBadge? = nil
  ) {
    self.name = name
    self.content = fallbackIcon.map(AvatarContent.icon) ?? .initials(Self.initials(of: name))
    self.size = size
    self.shape = shape
    self.tone = tone
    self.badge = badge
    self.image = image
  }
  #endif

  /// First letter of the first word and, when present, first letter of the last word.
  public static func initials(of name: String) -> String {
    let words = name.split(whereSeparator: \.isWhitespace)
    guard let first = words.first?.first else { return "" }
    let last = words.count > 1 ? words.last?.first : nil
    return String([first, last].compactMap { $0 }).uppercased()
  }
}
