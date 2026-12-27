#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

/// Lexically scoped render environment for Compose views.
/// Defaults allow any component to render standalone without a theme wrapper.
struct ComposeRenderContext: Sendable {
  @TaskLocal static var current = ComposeRenderContext.default

  let family: ThemeFamily
  let isDark: Bool
  let variant: ThemeVariant
  let iconPack: MobileIconPack
  let scheme: MobileMaterialColorScheme
  let surfaces: MaterialSurfaces
  var isEnabled: Bool
  var insideScrollable: Bool
  var insideColumn: Bool
  var buttonStyle: MobileButtonStyle?

  init(
    family: ThemeFamily = .lime,
    isDark: Bool = false,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor,
    isEnabled: Bool = true,
    insideScrollable: Bool = false,
    insideColumn: Bool = false,
    buttonStyle: MobileButtonStyle? = nil
  ) {
    self.family = family
    self.isDark = isDark
    self.variant = variant
    self.iconPack = iconPack
    self.scheme = family.materialColorScheme(isDark: isDark, variant: variant)
    self.surfaces = MaterialSurfaces(scheme: scheme, dark: isDark, variant: variant)
    self.isEnabled = isEnabled
    self.insideScrollable = insideScrollable
    self.insideColumn = insideColumn
    self.buttonStyle = buttonStyle
  }

  static let `default` = ComposeRenderContext()

  func cardAccent(_ accent: CardAccent) -> UInt32 {
    switch accent {
    case .family(let family):
      return family.materialColorScheme(isDark: isDark, variant: variant).primary
    case .tone(let tone):
      return toneColor(tone)
    }
  }

  func toneColor(_ tone: MobileTone) -> UInt32 {
    switch tone {
    case .neutral: return scheme.onSurfaceVariant
    case .accent: return scheme.primary
    case .info: return scheme.tertiary
    case .success: return scheme.primary
    case .warning: return scheme.tertiary
    case .danger: return scheme.error
    }
  }

  func badgeColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    switch tone {
    case .neutral: return (scheme.secondaryContainer, scheme.onSecondaryContainer)
    case .accent: return (scheme.primary, scheme.onPrimary)
    case .info: return (scheme.tertiaryContainer, scheme.onTertiaryContainer)
    case .success: return (scheme.primaryContainer, scheme.onPrimaryContainer)
    case .warning: return (scheme.tertiary, scheme.onTertiary)
    case .danger: return (scheme.error, scheme.onError)
    }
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

private struct ComposeThemeScope<Content: View>: View {
  let family: ThemeFamily
  let isDark: Bool
  let variant: ThemeVariant
  let iconPack: MobileIconPack
  let content: Content

  var body: some View {
    let inherited = ComposeRenderContext.current
    let next = ComposeRenderContext(
      family: family,
      isDark: isDark,
      variant: variant,
      iconPack: iconPack,
      isEnabled: inherited.isEnabled,
      insideScrollable: inherited.insideScrollable,
      insideColumn: inherited.insideColumn,
      buttonStyle: inherited.buttonStyle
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
        secondary: scheme.secondary,
        onSecondary: scheme.onSecondary,
        secondaryContainer: scheme.secondaryContainer,
        onSecondaryContainer: scheme.onSecondaryContainer,
        tertiary: scheme.tertiary,
        onTertiary: scheme.onTertiary,
        tertiaryContainer: scheme.tertiaryContainer,
        onTertiaryContainer: scheme.onTertiaryContainer,
        error: scheme.error,
        onError: scheme.onError,
        errorContainer: scheme.errorContainer,
        onErrorContainer: scheme.onErrorContainer,
        background: surfaces.surface,
        onBackground: scheme.onBackground,
        surface: surfaces.surface,
        onSurface: scheme.onSurface,
        surfaceVariant: surfaces.surfaceVariant,
        onSurfaceVariant: scheme.onSurfaceVariant,
        surfaceContainerLowest: surfaces.lowest,
        surfaceContainerLow: surfaces.low,
        surfaceContainer: surfaces.container,
        surfaceContainerHigh: surfaces.high,
        surfaceContainerHighest: surfaces.highest,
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
    ComposeThemeScope(
      family: family,
      isDark: isDark,
      variant: variant,
      iconPack: iconPack,
      content: self
    )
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
