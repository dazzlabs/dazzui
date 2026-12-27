/// Semantic emphasis colour role resolved against the active theme.
public enum MobileTone: String, CaseIterable, Hashable, Sendable {
  case neutral
  case accent
  case info
  case success
  case warning
  case danger
}

public extension ThemeFamily {
  /// The six drawn DazzUI theme families.
  static let drawn: [ThemeFamily] = [
    .lime,
    .cobalt,
    .frost,
    .graphite,
    .ember,
    .nocturne,
  ]

  /// Whether this family is one of the six drawn DazzUI families.
  var isDrawn: Bool {
    switch self {
    case .lime, .cobalt, .frost, .graphite, .ember, .nocturne:
      return true
    default:
      return false
    }
  }
}
