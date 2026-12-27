/// Linear or circular progress presentation.
public enum MobileProgressStyle: String, CaseIterable, Equatable, Hashable, Sendable {
  case linear
  case circular
}

/// Cross-platform determinate (linear or circular/gauge) and indeterminate progress indicator.
public struct ProgressIndicator {
  let value: Double?
  let total: Double
  let label: String?
  let style: MobileProgressStyle
  let tone: MobileTone

  public init(
    _ label: String? = nil,
    value: Double? = nil,
    total: Double = 1.0,
    style: MobileProgressStyle? = nil,
    tone: MobileTone = .accent
  ) {
    self.label = label
    self.value = value
    self.total = total
    self.style = style ?? (value == nil ? .circular : .linear)
    self.tone = tone
  }
}
