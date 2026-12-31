/// Modal sheet detent preference.
public enum SheetDetent: Equatable, Hashable, Sendable {
  case medium
  case large
  case fraction(Double)

  /// Normalized detent fraction clamped to `0.1...1.0` when `.fraction`, or `nil` for `.medium`/`.large`.
  public var clampedFraction: Double? {
    guard case .fraction(let value) = self else { return nil }
    guard value.isFinite else { return 0.5 }
    return min(max(value, 0.1), 1.0)
  }

  /// Canonical detent value with `.fraction` clamped to `0.1...1.0`.
  public var normalized: SheetDetent {
    guard let clamped = clampedFraction else { return self }
    return .fraction(clamped)
  }

  /// Whether this detent should map to a full-height sheet on platforms with medium/large detents only.
  internal var isLargeEquivalent: Bool {
    switch self {
    case .large:
      return true
    case .medium:
      return false
    case .fraction(let value):
      return (value.isFinite ? min(max(value, 0.1), 1.0) : 0.5) >= 0.75
    }
  }
}

/// Visibility preference for a modal sheet's drag indicator grabber.
public enum SheetDragIndicator: String, CaseIterable, Equatable, Hashable, Sendable {
  case automatic
  case visible
  case hidden
}

/// Standard navigation bar button action for ``mobileSheet``.
public struct SheetAction {
  public let title: String
  public let isEnabled: Bool
  public let action: () -> Void

  public init(
    _ title: String,
    isEnabled: Bool = true,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.isEnabled = isEnabled
    self.action = action
  }
}

func resolveMobileSheetDetents(
  detent: SheetDetent,
  detents: [SheetDetent]?
) -> [SheetDetent] {
  guard let detents, !detents.isEmpty else {
    return [detent.normalized]
  }
  var unique: [SheetDetent] = []
  for candidate in detents.map(\.normalized) where !unique.contains(candidate) {
    unique.append(candidate)
  }
  return unique
}

func resolveMobileSheetInitialDetent(
  detent: SheetDetent,
  detents: [SheetDetent]?
) -> SheetDetent {
  let target = detent.normalized
  guard let detents, !detents.isEmpty else {
    return target
  }
  let resolved = resolveMobileSheetDetents(detent: target, detents: detents)
  return resolved.contains(target) ? target : resolved[0]
}
