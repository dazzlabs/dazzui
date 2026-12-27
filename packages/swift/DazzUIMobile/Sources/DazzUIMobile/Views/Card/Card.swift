/// Resolve card accent swatches in the active platform theme.
public enum CardAccent: Equatable, Hashable, Sendable {
  case family(ThemeFamily)
  case tone(MobileTone)
}

/// Semantic card elevation / outline variants.
public enum CardVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case elevated
  case filled
  case outlined
}

/// Native surface container card with optional selection and accent indicators.
public struct Card<Content: View> {
  let variant: CardVariant
  let selected: Bool
  let accent: CardAccent?
  let onTap: (() -> Void)?
  let content: Content

  public init(
    variant: CardVariant = .outlined,
    selected: Bool = false,
    accent: CardAccent? = nil,
    onTap: (() -> Void)? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.variant = variant
    self.selected = selected
    self.accent = accent
    self.onTap = onTap
    self.content = content()
  }
}
