import SwiftUI

/// The appearance mode an app lets a user choose: following the OS, light, or dark.
public enum AppearanceMode: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
  case system
  case light
  case dark

  public var id: String { rawValue }

  /// The `ColorScheme` override passed to SwiftUI, or `nil` to follow the OS.
  public var colorScheme: ColorScheme? {
    switch self {
    case .system: return nil
    case .light: return .light
    case .dark: return .dark
    }
  }
}

private struct MobilePaletteKey: EnvironmentKey {
  static let defaultValue = Palette.limeLight
}

private struct MobileThemeVariantKey: EnvironmentKey {
  static let defaultValue: ThemeVariant = .tinted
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
}

private struct MobileThemeModifier: ViewModifier {
  @Environment(\.colorScheme) private var systemColorScheme
  let family: ThemeFamily
  let colorScheme: ColorScheme?
  let variant: ThemeVariant

  func body(content: Content) -> some View {
    let palette = family.palette(
      for: colorScheme ?? systemColorScheme,
      variant: variant
    )
    content
      .environment(\.mobilePalette, palette)
      .environment(\.mobileThemeVariant, variant)
      .tint(palette.accent)
      .preferredColorScheme(colorScheme)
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
      .background {
        if variant == .tinted {
          palette.grouped.ignoresSafeArea()
        }
      }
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

public extension View {
  /// Apply ds colours to native controls. By default appearance follows the OS.
  /// Install at a scene's root so sheets and navigation inherit the theme.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    colorScheme: ColorScheme? = nil,
    variant: ThemeVariant = .tinted
  ) -> some View {
    modifier(
      MobileThemeModifier(
        family: family,
        colorScheme: colorScheme,
        variant: variant
      )
    )
  }

  /// Apply ds colours to native controls using an ``AppearanceMode``.
  /// Install at a scene's root so sheets and navigation inherit the theme.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    mode: AppearanceMode,
    variant: ThemeVariant = .tinted
  ) -> some View {
    mobileTheme(family, colorScheme: mode.colorScheme, variant: variant)
  }

  #if os(iOS)
  /// Tint only the list canvas. SwiftUI owns row backgrounds, separators and materials.
  func mobileGroupedList() -> some View {
    modifier(MobileGroupedListModifier())
  }
  #endif

  /// Paint a screen or scrollable container with the active theme's
  /// `colorSurface`, hiding the system scroll background. Useful inside a
  /// `NavigationStack` or sheet where the container draws its own backdrop.
  func mobileBackground() -> some View {
    modifier(MobileBackgroundModifier())
  }
}
