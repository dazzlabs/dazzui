#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

private struct MobilePaletteKey: EnvironmentKey {
  static let defaultValue: Palette? = nil
}

private struct MobileThemeVariantKey: EnvironmentKey {
  static let defaultValue: ThemeVariant = .tinted
}

private struct MobileIconPackKey: EnvironmentKey {
  static let defaultValue: IconPack = .phosphor
}

private struct MobileInsideListKey: EnvironmentKey {
  static let defaultValue: Bool = false
}

public extension EnvironmentValues {
  /// The palette installed by `mobileTheme`, defaulting to Cobalt in the current appearance.
  var mobilePalette: Palette {
    get {
      self[MobilePaletteKey.self] ?? ThemeFamily.mobileDefault.palette(for: colorScheme, variant: mobileThemeVariant)
    }
    set { self[MobilePaletteKey.self] = newValue }
  }

  /// The orthogonal theme variant installed by `mobileTheme`.
  var mobileThemeVariant: ThemeVariant {
    get { self[MobileThemeVariantKey.self] }
    set { self[MobileThemeVariantKey.self] = newValue }
  }

  /// The active vector icon pack for cross-platform `Icon` views.
  var mobileIconPack: IconPack {
    get { self[MobileIconPackKey.self] }
    set { self[MobileIconPackKey.self] = newValue }
  }
}

extension EnvironmentValues {
  // Without a themed fill, SwiftUI owns both the tint and its foreground.
  var mobileButtonForeground: Color? { self[MobilePaletteKey.self]?.onAccent }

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
  let iconPack: IconPack?

  func body(content: Content) -> some View {
    let resolvedScheme = colorScheme ?? systemColorScheme
    let palette = family.palette(for: resolvedScheme, variant: variant)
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

private struct MobileGroupedListModifier: ViewModifier {
  @Environment(\.mobilePalette) private var palette

  func body(content: Content) -> some View {
    #if os(iOS)
    content
      .listStyle(.insetGrouped)
      .scrollContentBackground(.hidden)
      .scrollDismissesKeyboard(.interactively)
      .mobileScrollEdgeSoft()
      .background(palette.grouped.ignoresSafeArea())
      .environment(\.mobileInsideList, true)
    #else
    content
      .scrollContentBackground(.hidden)
      .background(palette.grouped)
      .environment(\.mobileInsideList, true)
    #endif
  }
}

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
    _ family: ThemeFamily = .mobileDefault,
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
    _ family: ThemeFamily = .mobileDefault,
    mode: AppearanceMode,
    variant: ThemeVariant = .tinted
  ) -> some SwiftUI.View {
    mobileTheme(family, colorScheme: mode.colorScheme, variant: variant)
  }

  /// Cross-platform theme modifier shared across Apple, Compose, and ArkUI.
  func mobileTheme(
    _ family: ThemeFamily = .mobileDefault,
    isDark: Bool,
    variant: ThemeVariant = .tinted,
    iconPack: IconPack = .phosphor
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

  /// Use the themed canvas and card colours with native inset grouped lists.
  func mobileGroupedList() -> some SwiftUI.View {
    modifier(MobileGroupedListModifier())
  }

  /// Paint a screen or scrollable container with the active theme's
  /// `colorSurface`, hiding the system scroll background. Useful inside a
  /// `NavigationStack` or sheet where the container draws its own backdrop.
  func mobileBackground() -> some SwiftUI.View {
    modifier(MobileBackgroundModifier())
  }

  /// Clips a content surface using iOS 26 `ConcentricRectangle` when available,
  /// falling back safely to a continuous `RoundedRectangle` on older platforms.
  @SwiftUI.ViewBuilder
  func mobileConcentricClip(minimumRadius: CGFloat = 20) -> some SwiftUI.View {
    #if os(iOS) && compiler(>=6.2)
    if #available(iOS 26.0, *) {
      self.clipShape(
        ConcentricRectangle(
          corners: .concentric(minimum: .fixed(minimumRadius)),
          isUniform: true
        )
      )
    } else {
      self.clipShape(RoundedRectangle(cornerRadius: minimumRadius, style: .continuous))
    }
    #else
    self.clipShape(RoundedRectangle(cornerRadius: minimumRadius, style: .continuous))
    #endif
  }

  /// Applies iOS 26 soft scroll-edge transitions underneath floating chrome,
  /// degrading cleanly to a no-op on older OS versions and non-iOS platforms.
  @SwiftUI.ViewBuilder
  func mobileScrollEdgeSoft() -> some SwiftUI.View {
    #if os(iOS) && compiler(>=6.2)
    if #available(iOS 26.0, *) {
      self.scrollEdgeEffectStyle(.soft, for: .all)
    } else {
      self
    }
    #else
    self
    #endif
  }
}
#endif
