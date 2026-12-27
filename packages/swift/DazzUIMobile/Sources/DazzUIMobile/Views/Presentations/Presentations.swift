/// Modal sheet detent preference.
public enum SheetDetent: String, CaseIterable, Equatable, Hashable, Sendable {
  case medium
  case large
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
    return [detent]
  }
  var unique: [SheetDetent] = []
  for candidate in detents where !unique.contains(candidate) {
    unique.append(candidate)
  }
  return unique
}

func resolveMobileSheetInitialDetent(
  detent: SheetDetent,
  detents: [SheetDetent]?
) -> SheetDetent {
  guard let detents, !detents.isEmpty else {
    return detent
  }
  let resolved = resolveMobileSheetDetents(detent: detent, detents: detents)
  return resolved.contains(detent) ? detent : resolved[0]
}
