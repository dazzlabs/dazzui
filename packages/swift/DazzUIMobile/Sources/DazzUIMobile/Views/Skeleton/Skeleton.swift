/// Cross-platform loading placeholder bars that pulse subtly when motion is
/// enabled and render statically when Reduce Motion is active.
public struct Skeleton {
  public let lines: [Double]
  public let lineHeight: Double
  public let spacing: Double
  public let cornerRadius: Double?
  public let animated: Bool

  /// Multi-line placeholder with fractional widths clamped to `0.05...1.0`.
  public init(
    lines: [Double] = [0.94, 0.78, 0.52],
    lineHeight: Double = 14,
    spacing: Double = 9,
    cornerRadius: Double? = nil,
    animated: Bool = true
  ) {
    self.lines = Self.normalizedLines(lines)
    self.lineHeight = max(4, lineHeight.isFinite ? lineHeight : 14)
    self.spacing = max(0, spacing.isFinite ? spacing : 9)
    self.cornerRadius = cornerRadius.map { max(0, $0.isFinite ? $0 : 0) }
    self.animated = animated
  }

  /// Convenience initializer creating `lineCount` balanced placeholder lines.
  public init(
    lineCount: Int,
    lineHeight: Double = 14,
    spacing: Double = 9,
    cornerRadius: Double? = nil,
    animated: Bool = true
  ) {
    let presets: [Double] = [0.94, 0.78, 0.52]
    let count = max(1, lineCount)
    let generated = (0..<count).map { idx in
      if idx < presets.count { return presets[idx] }
      return idx == count - 1 ? 0.62 : 0.88
    }
    self.init(
      lines: generated,
      lineHeight: lineHeight,
      spacing: spacing,
      cornerRadius: cornerRadius,
      animated: animated
    )
  }

  /// Resolved corner radius, defaulting to a full pill (`lineHeight / 2`).
  public var resolvedCornerRadius: Double {
    cornerRadius ?? (lineHeight / 2)
  }

  /// Clamps each fractional width into `0.05...1.0`, falling back to three balanced lines when empty.
  public static func normalizedLines(_ lines: [Double]) -> [Double] {
    guard !lines.isEmpty else { return [0.94, 0.78, 0.52] }
    return lines.map { raw in
      guard raw.isFinite else { return 0.75 }
      return min(max(raw, 0.05), 1.0)
    }
  }
}
