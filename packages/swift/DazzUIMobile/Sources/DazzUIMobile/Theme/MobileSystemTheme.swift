#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
#endif

/// System preferences supplied by the host during a render pass.
public enum MobileSystemTheme {
  #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
  public static var isDark: Bool? { ComposeSystemTheme.current?.isDark }
  public static var supportsDynamicColor: Bool { ComposeSystemTheme.current?.light != nil }
  #else
  public static var isDark: Bool? { nil }
  public static var supportsDynamicColor: Bool { false }
  #endif
}

public extension View {
  /// Request Android's system colours, using the supplied family when unavailable.
  /// Explicit light and dark appearances remain independent of the colour source.
  func mobileTheme(
    _ family: ThemeFamily,
    isDark: Bool,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor,
    useSystemColors: Bool
  ) -> some View {
    #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
    ComposeThemeScope(
      family: family, isDark: isDark, variant: variant, iconPack: iconPack,
      useSystemColors: useSystemColors, content: self
    )
    #else
    mobileTheme(family, isDark: isDark, variant: variant, iconPack: iconPack)
    #endif
  }
}
