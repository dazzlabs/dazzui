#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

private extension MaterialPalette {
  static func system(dark: Bool, variant: ThemeVariant) -> Self? {
    guard let system = ComposeSystemTheme.current,
          let colors = dark ? system.dark : system.light else { return nil }
    let accent = Accent(
      primary: colors[.primary], onPrimary: colors[.onPrimary],
      primaryContainer: colors[.primaryContainer], onPrimaryContainer: colors[.onPrimaryContainer],
      tertiary: colors[.tertiary], onTertiary: colors[.onTertiary],
      tertiaryContainer: colors[.tertiaryContainer], onTertiaryContainer: colors[.onTertiaryContainer],
      error: colors[.error], onError: colors[.onError],
      errorContainer: colors[.errorContainer], onErrorContainer: colors[.onErrorContainer]
    )
    let surfaces = variant == .minimal
      ? (dark ? neutralDark : neutralLight)
      : Surfaces(
        surface: colors[.surface], onSurface: colors[.onSurface],
        onSurfaceVariant: colors[.onSurfaceVariant], surfaceContainerLowest: colors[.surfaceContainerLowest],
        surfaceContainerLow: colors[.surfaceContainerLow], surfaceContainer: colors[.surfaceContainer],
        surfaceContainerHigh: colors[.surfaceContainerHigh], surfaceContainerHighest: colors[.surfaceContainerHighest],
        surfaceVariant: colors[.surfaceVariant], outline: colors[.outline],
        outlineVariant: colors[.outlineVariant], secondary: colors[.secondary],
        onSecondary: colors[.onSecondary], secondaryContainer: colors[.secondaryContainer],
        onSecondaryContainer: colors[.onSecondaryContainer]
      )
    return Self(seed: colors[.primary], accent: accent, surfaces: surfaces)
  }
}

/// Lexically scoped render environment for Compose views.
/// Defaults allow any component to render standalone without a theme wrapper.
struct ComposeRenderContext: Sendable {
  @TaskLocal static var current = ComposeRenderContext.default

  let family: ThemeFamily
  let isDark: Bool
  let variant: ThemeVariant
  let iconPack: MobileIconPack
  let scheme: MaterialPalette.Accent
  let surfaces: MaterialPalette.Surfaces
  var isEnabled: Bool
  var insideScrollable: Bool
  var insideColumn: Bool
  var buttonStyle: MobileButtonStyle?
  var buttonFullWidth: Bool
  var buttonShape: MobileButtonShape

  init(
    family: ThemeFamily = .lime,
    isDark: Bool = false,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor,
    useSystemColors: Bool = false,
    isEnabled: Bool = true,
    insideScrollable: Bool = false,
    insideColumn: Bool = false,
    buttonStyle: MobileButtonStyle? = nil,
    buttonFullWidth: Bool = false,
    buttonShape: MobileButtonShape = .capsule
  ) {
    self.family = family
    self.isDark = isDark
    self.variant = variant
    self.iconPack = iconPack
    let system = useSystemColors ? MaterialPalette.system(dark: isDark, variant: variant) : nil
    let palette = system ?? MaterialPalette.resolve(family, dark: isDark, variant: variant)
    self.scheme = palette.accent
    self.surfaces = palette.surfaces
    self.isEnabled = isEnabled
    self.insideScrollable = insideScrollable
    self.insideColumn = insideColumn
    self.buttonStyle = buttonStyle
    self.buttonFullWidth = buttonFullWidth
    self.buttonShape = buttonShape
  }

  static let `default` = ComposeRenderContext()

  func cardAccent(_ accent: CardAccent) -> UInt32 {
    switch accent {
    case .family(let family):
      return MaterialPalette.resolve(family, dark: isDark, variant: variant).accent.primary
    case .tone(let tone):
      return toneColor(tone)
    }
  }

  func toneColor(_ tone: MobileTone) -> UInt32 {
    switch tone {
    case .neutral: return surfaces.onSurfaceVariant
    case .accent: return scheme.primary
    case .info: return scheme.tertiary
    case .success: return MobileStatusColors(dark: isDark).success.content
    case .warning: return MobileStatusColors(dark: isDark).warning.content
    case .danger: return scheme.error
    }
  }

  func badgeColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    tintedColors(for: tone)
  }

  func tintedColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return (surfaces.surfaceContainer, surfaces.onSurface)
    case .accent: return (scheme.primaryContainer, scheme.onPrimaryContainer)
    case .info: return status.info
    case .success: return status.success
    case .warning: return status.warning
    case .danger: return status.danger
    }
  }

  func solidToneColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    let status = MobileStatusColors(dark: isDark)
    let onStatus: UInt32 = isDark ? surfaces.surface : 0xFFFFFFFF
    switch tone {
    case .neutral: return (surfaces.onSurfaceVariant, surfaces.surface)
    case .accent: return (scheme.primary, scheme.onPrimary)
    case .info: return (scheme.tertiary, scheme.onTertiary)
    case .success: return (status.success.content, onStatus)
    case .warning: return (status.warning.content, onStatus)
    case .danger: return (scheme.error, scheme.onError)
    }
  }

  func badgeColors(
    for tone: MobileTone,
    variant: BadgeVariant
  ) -> (container: UInt32, content: UInt32, border: UInt32?) {
    switch variant {
    case .filled:
      let pair = solidToneColors(for: tone)
      return (pair.container, pair.content, nil)
    case .tinted:
      let pair = tintedColors(for: tone)
      return (pair.container, pair.content, nil)
    case .outlined:
      let ink = toneColor(tone)
      let border = tone == .neutral ? surfaces.outline : ink
      return (0, ink, border)
    }
  }

  func tintedCardColors(for tone: MobileTone) -> (surface: UInt32, hairline: UInt32, ink: UInt32) {
    if tone == .neutral {
      return (surfaces.surfaceContainer, surfaces.outlineVariant, surfaces.onSurfaceVariant)
    }
    let ink = toneColor(tone)
    let rgb = ink & 0x00FF_FFFF
    return ((0x1F << 24) | rgb, (0x40 << 24) | rgb, ink)
  }
}

/// Pushes a modified `ComposeRenderContext` strictly for the emission of `content`.
struct ComposeScoped: ComposeElement {
  private let transform: (inout ComposeRenderContext) -> Void
  private let content: () -> any ComposeElement

  init(
    _ transform: @escaping (inout ComposeRenderContext) -> Void,
    @ComposeBuilder content: @escaping () -> any ComposeElement
  ) {
    self.transform = transform
    self.content = content
  }

  init(
    context: ComposeRenderContext,
    @ComposeBuilder content: @escaping () -> any ComposeElement
  ) {
    self.transform = { $0 = context }
    self.content = content
  }

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    var next = ComposeRenderContext.current
    transform(&next)
    return ComposeRenderContext.$current.withValue(next) {
      content().emit(into: builder)
    }
  }
}

struct ComposeThemeScope<Content: View>: View {
  let family: ThemeFamily
  let isDark: Bool
  let variant: ThemeVariant
  let iconPack: MobileIconPack
  let useSystemColors: Bool
  let content: Content

  var body: some View {
    let inherited = ComposeRenderContext.current
    let next = ComposeRenderContext(
      family: family,
      isDark: isDark,
      variant: variant,
      iconPack: iconPack,
      useSystemColors: useSystemColors,
      isEnabled: inherited.isEnabled,
      insideScrollable: inherited.insideScrollable,
      insideColumn: inherited.insideColumn,
      buttonStyle: inherited.buttonStyle,
      buttonFullWidth: inherited.buttonFullWidth,
      buttonShape: inherited.buttonShape
    )
    let scheme = next.scheme
    let surfaces = next.surfaces
    ComposeScoped(context: next) {
      SwiftCompose.Theme(
        darkTheme: isDark,
        primary: scheme.primary,
        onPrimary: scheme.onPrimary,
        primaryContainer: scheme.primaryContainer,
        onPrimaryContainer: scheme.onPrimaryContainer,
        secondary: surfaces.secondary,
        onSecondary: surfaces.onSecondary,
        secondaryContainer: surfaces.secondaryContainer,
        onSecondaryContainer: surfaces.onSecondaryContainer,
        tertiary: scheme.tertiary,
        onTertiary: scheme.onTertiary,
        tertiaryContainer: scheme.tertiaryContainer,
        onTertiaryContainer: scheme.onTertiaryContainer,
        error: scheme.error,
        onError: scheme.onError,
        errorContainer: scheme.errorContainer,
        onErrorContainer: scheme.onErrorContainer,
        background: surfaces.page(dark: isDark),
        onBackground: surfaces.onSurface,
        surface: surfaces.row(dark: isDark),
        onSurface: surfaces.onSurface,
        surfaceVariant: surfaces.surfaceVariant,
        onSurfaceVariant: surfaces.onSurfaceVariant,
        surfaceContainerLowest: surfaces.surfaceContainerLowest,
        surfaceContainerLow: surfaces.surfaceContainerLow,
        surfaceContainer: surfaces.surfaceContainer,
        surfaceContainerHigh: surfaces.surfaceContainerHigh,
        surfaceContainerHighest: surfaces.surfaceContainerHighest,
        outline: surfaces.outline,
        outlineVariant: surfaces.outlineVariant,
        modifier: .empty.fillMaxSize()
      ) {
        content
      }
    }
  }
}

private struct ComposeDisabledScope<Content: View>: View {
  let disabled: Bool
  let content: Content

  var body: some View {
    ComposeScoped({ $0.isEnabled = $0.isEnabled && !disabled }) {
      content
    }
  }
}

public extension View {
  /// Apply ds colours and icon pack to a Compose subtree.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    isDark: Bool = false,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor
  ) -> some View {
    mobileTheme(family, isDark: isDark, variant: variant, iconPack: iconPack, useSystemColors: false)
  }

  /// Disable interactive controls in this subtree.
  func disabled(_ disabled: Bool) -> some View {
    ComposeDisabledScope(disabled: disabled, content: self)
  }

  /// On Compose, `List` owns its grouped container surface directly.
  func mobileGroupedList() -> some View {
    self
  }
}
#endif
