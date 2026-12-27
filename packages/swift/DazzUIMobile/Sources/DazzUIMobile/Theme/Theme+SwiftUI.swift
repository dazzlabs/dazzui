#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

private struct MobilePaletteKey: EnvironmentKey {
  static let defaultValue = Palette.limeLight
}

private struct MobileThemeVariantKey: EnvironmentKey {
  static let defaultValue: ThemeVariant = .tinted
}

private struct MobileIconPackKey: EnvironmentKey {
  static let defaultValue: MobileIconPack = .phosphor
}

private struct MobileInsideListKey: EnvironmentKey {
  static let defaultValue: Bool = false
}

public extension EnvironmentValues {
  /// The ds palette installed by `mobileTheme`. Controls remain system views.
  var mobilePalette: Palette {
    get { self[MobilePaletteKey.self] }
    set { self[MobilePaletteKey.self] = newValue }
  }

  /// The orthogonal theme variant installed by `mobileTheme`.
  var mobileThemeVariant: ThemeVariant {
    get { self[MobileThemeVariantKey.self] }
    set { self[MobileThemeVariantKey.self] = newValue }
  }

  /// The active vector icon pack for cross-platform `MobileIcon` views.
  var mobileIconPack: MobileIconPack {
    get { self[MobileIconPackKey.self] }
    set { self[MobileIconPackKey.self] = newValue }
  }
}

extension EnvironmentValues {
  var mobileInsideList: Bool {
    get { self[MobileInsideListKey.self] }
    set { self[MobileInsideListKey.self] = newValue }
  }
}

private struct MobileThemeModifier: ViewModifier {
  @Environment(\.colorScheme) private var systemColorScheme
  let family: ThemeFamily
  let colorScheme: ColorScheme?
  let variant: ThemeVariant
  let iconPack: MobileIconPack?

  func body(content: Content) -> some View {
    let resolvedScheme = colorScheme ?? systemColorScheme
    let palette = family.palette(
      for: resolvedScheme,
      variant: variant
    )
    let themed = content
      .environment(\.mobilePalette, palette)
      .environment(\.mobileThemeVariant, variant)
      .tint(palette.accent)
      .preferredColorScheme(colorScheme)
    if let iconPack {
      themed
        .environment(\.mobileIconPack, iconPack)
        .environment(\.colorScheme, resolvedScheme)
    } else {
      themed
    }
  }
}

#if os(iOS)
private struct MobileGroupedListModifier: ViewModifier {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileThemeVariant) private var variant

  func body(content: Content) -> some View {
    content
      .listStyle(.insetGrouped)
      .scrollContentBackground(variant == .tinted ? .hidden : .automatic)
      .scrollDismissesKeyboard(.interactively)
      .background {
        if variant == .tinted {
          palette.grouped.ignoresSafeArea()
        }
      }
      .environment(\.mobileInsideList, true)
  }
}
#endif

private struct MobileBackgroundModifier: ViewModifier {
  @Environment(\.mobilePalette) private var palette

  func body(content: Content) -> some View {
    content
      .background(palette.colorSurface.ignoresSafeArea())
      .scrollContentBackground(.hidden)
  }
}

public extension SwiftUI.View {
  /// Apply ds colours to native controls. By default appearance follows the OS.
  /// Install at a scene's root so sheets and navigation inherit the theme.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    colorScheme: ColorScheme? = nil,
    variant: ThemeVariant = .tinted
  ) -> some SwiftUI.View {
    modifier(
      MobileThemeModifier(
        family: family,
        colorScheme: colorScheme,
        variant: variant,
        iconPack: nil
      )
    )
  }

  /// Apply ds colours to native controls using an ``AppearanceMode``.
  /// Install at a scene's root so sheets and navigation inherit the theme.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    mode: AppearanceMode,
    variant: ThemeVariant = .tinted
  ) -> some SwiftUI.View {
    mobileTheme(family, colorScheme: mode.colorScheme, variant: variant)
  }

  /// Cross-platform theme modifier shared across Apple, Compose, and ArkUI.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    isDark: Bool,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor
  ) -> some SwiftUI.View {
    modifier(
      MobileThemeModifier(
        family: family,
        colorScheme: isDark ? .dark : .light,
        variant: variant,
        iconPack: iconPack
      )
    )
  }

  /// Tint only the list canvas on iOS while SwiftUI owns row backgrounds and separators.
  func mobileGroupedList() -> some SwiftUI.View {
    #if os(iOS)
    modifier(MobileGroupedListModifier())
    #else
    environment(\.mobileInsideList, true)
    #endif
  }

  /// Paint a screen or scrollable container with the active theme's
  /// `colorSurface`, hiding the system scroll background. Useful inside a
  /// `NavigationStack` or sheet where the container draws its own backdrop.
  func mobileBackground() -> some SwiftUI.View {
    modifier(MobileBackgroundModifier())
  }
}
#endif
