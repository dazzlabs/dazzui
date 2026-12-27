/// Android uses the same seed for both appearances. Minimal drops chroma from
/// the neutral and secondary roles while retaining the family's action colours.
struct MaterialPalette: Sendable, Equatable {
  struct Accent: Sendable, Equatable {
    let primary, onPrimary, primaryContainer, onPrimaryContainer: UInt32
    let tertiary, onTertiary, tertiaryContainer, onTertiaryContainer: UInt32
    let error, onError, errorContainer, onErrorContainer: UInt32
  }

  struct Surfaces: Sendable, Hashable {
    let surface, onSurface, onSurfaceVariant: UInt32
    let surfaceContainerLowest, surfaceContainerLow, surfaceContainer: UInt32
    let surfaceContainerHigh, surfaceContainerHighest, surfaceVariant: UInt32
    let outline, outlineVariant: UInt32
    let secondary, onSecondary, secondaryContainer, onSecondaryContainer: UInt32

    // Settings uses a recessed canvas with a lighter surface for grouped rows.
    func page(dark: Bool) -> UInt32 { dark ? surface : surfaceContainer }
    func row(dark: Bool) -> UInt32 { dark ? surfaceContainerHigh : surface }
    func navigationBar(dark: Bool) -> UInt32 { dark ? surfaceContainer : surfaceContainerHigh }
  }

  let seed: UInt32
  let accent: Accent
  let surfaces: Surfaces

  static func resolve(_ family: ThemeFamily, dark: Bool, variant: ThemeVariant) -> Self {
    let palette: Self
    switch family {
    case .lime: palette = dark ? .limeDark : .limeLight
    case .cobalt: palette = dark ? .cobaltDark : .cobaltLight
    case .frost: palette = dark ? .frostDark : .frostLight
    case .graphite: palette = dark ? .graphiteDark : .graphiteLight
    case .ember: palette = dark ? .emberDark : .emberLight
    case .nocturne: palette = dark ? .nocturneDark : .nocturneLight
    default:
      let ds = family.materialColorScheme(isDark: dark, variant: variant)
      let accent = Accent(
        primary: ds.primary, onPrimary: ds.onPrimary,
        primaryContainer: ds.primaryContainer, onPrimaryContainer: ds.onPrimaryContainer,
        tertiary: ds.tertiary, onTertiary: ds.onTertiary,
        tertiaryContainer: ds.tertiaryContainer, onTertiaryContainer: ds.onTertiaryContainer,
        error: ds.error, onError: ds.onError,
        errorContainer: ds.errorContainer, onErrorContainer: ds.onErrorContainer
      )
      return Self(seed: ds.primary, accent: accent, surfaces: dark ? neutralDark : neutralLight)
    }
    if variant == .tinted { return palette }
    return Self(seed: palette.seed, accent: palette.accent, surfaces: dark ? neutralDark : neutralLight)
  }
}
