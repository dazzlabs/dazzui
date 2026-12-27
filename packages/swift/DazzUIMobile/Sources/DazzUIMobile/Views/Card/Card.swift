/// Resolve card accent swatches in the active platform theme.
public enum CardAccent: Equatable, Hashable, Sendable {
  case family(ThemeFamily)
  case tone(MobileTone)
}

/// Interior padding posture for ``Card``.
public enum CardPadding: String, CaseIterable, Equatable, Hashable, Sendable {
  /// Standard platform card padding.
  case `default`
  /// Zero interior padding for edge-to-edge banners or grouped divider rows.
  case none
}

/// Semantic card elevation / outline variants.
public enum CardVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case elevated
  case filled
  case outlined
  case tinted
}

/// Native surface container card with optional selection, tint, padding, and accent indicators.
public struct Card<Content: View> {
  let variant: CardVariant
  let tint: MobileTone
  let padding: CardPadding
  let selected: Bool
  let accent: CardAccent?
  let onTap: (() -> Void)?
  let content: Content

  public init(
    variant: CardVariant = .outlined,
    tint: MobileTone = .accent,
    padding: CardPadding = .default,
    selected: Bool = false,
    accent: CardAccent? = nil,
    onTap: (() -> Void)? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.variant = variant
    self.tint = tint
    self.padding = padding
    self.selected = selected
    self.accent = accent
    self.onTap = onTap
    self.content = content()
  }
}
