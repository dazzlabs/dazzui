#if canImport(SwiftUI)
import SwiftUI

/// Pure colour roles for drawing a theme-family swatch using native SwiftUI
/// shapes, keeping geometry and control drawing owned by the app and OS.
public struct ThemeSwatchColors: Sendable, Equatable {
  public let canvas: Color
  public let surface: Color
  public let inset: Color
  public let border: Color
  public let content: Color
  public let accent: Color
  public let onAccent: Color

  public init(
    canvas: Color,
    surface: Color,
    inset: Color,
    border: Color,
    content: Color,
    accent: Color,
    onAccent: Color
  ) {
    self.canvas = canvas
    self.surface = surface
    self.inset = inset
    self.border = border
    self.content = content
    self.accent = accent
    self.onAccent = onAccent
  }
}

public extension Palette {
  /// Ramp step used for tinted/plain text on the palette's ground:
  /// shade 700 on light surfaces, shade 300 on dark surfaces.
  private var textShade: Int { isDark ? 300 : 700 }

  /// Foreground colour legible on top of ``accent``.
  var onAccent: Color { colorOnAccent }

  /// Accent ink legible on ``colorSurface``.
  var accentText: Color {
    tintColor("tinted.content.normal.primary") ?? colorPrimary[textShade]
  }

  /// Soft translucent wash of ``accent`` (12% opacity).
  var accentSurface: Color { accent.opacity(0.12) }

  /// Hairline stroke tinted with ``accent`` (25% opacity).
  var accentHairline: Color { accent.opacity(0.25) }

  /// Signature highlight marker colour suitable for active indicators and rules.
  /// Uses ``onAccent`` for light Lime (its acid lime accent marker, matching dark Lime's ``accent``)
  /// and ``accent`` for all other palettes.
  var highlight: Color {
    (!isDark && colorPrimary == Palette.limeLight.colorPrimary) ? onAccent : accent
  }

  /// Subtle top-edge highlight rule derived from ``highlight``.
  var highlightRule: Color {
    (!isDark && colorPrimary == Palette.limeLight.colorPrimary)
      ? onAccent
      : highlight.opacity(isDark ? 0.54 : 0.44)
  }

  /// Semantic danger tint at the palette's active fill shade.
  var danger: Color {
    tintColor("filled.surface.normal.danger") ?? colorDanger[nativeTintShade]
  }

  /// Danger ink legible on ``colorSurface``.
  var dangerText: Color {
    tintColor("tinted.content.normal.danger") ?? colorDanger[textShade]
  }

  /// Soft translucent danger wash (12% opacity).
  var dangerSurface: Color { danger.opacity(0.12) }

  /// Danger banner or outline hairline (25% opacity).
  var dangerHairline: Color { danger.opacity(0.25) }

  /// Semantic warning tint at the palette's active fill shade.
  var warn: Color {
    tintColor("filled.surface.normal.warning") ?? colorWarning[nativeTintShade]
  }

  /// Warning ink legible on ``colorSurface``.
  var warnText: Color {
    tintColor("tinted.content.normal.warning") ?? colorWarning[textShade]
  }

  /// Soft translucent warning wash (12% opacity).
  var warnSurface: Color { warn.opacity(0.12) }

  /// Warning banner or outline hairline (25% opacity).
  var warnHairline: Color { warn.opacity(0.25) }

  /// Semantic success tint at the palette's active fill shade.
  var success: Color {
    tintColor("filled.surface.normal.success") ?? colorSuccess[nativeTintShade]
  }

  /// Success ink legible on ``colorSurface``.
  var successText: Color {
    tintColor("tinted.content.normal.success") ?? colorSuccess[textShade]
  }

  /// Soft translucent success wash (12% opacity).
  var successSurface: Color { success.opacity(0.12) }

  /// Success banner or outline hairline (25% opacity).
  var successHairline: Color { success.opacity(0.25) }

  /// Semantic info tint at the palette's active fill shade.
  var info: Color {
    tintColor("filled.surface.normal.info") ?? colorInfo[nativeTintShade]
  }

  /// Info ink legible on ``colorSurface``.
  var infoText: Color {
    tintColor("tinted.content.normal.info") ?? colorInfo[textShade]
  }

  /// Soft translucent info wash (12% opacity).
  var infoSurface: Color { info.opacity(0.12) }

  /// Info banner or outline hairline (25% opacity).
  var infoHairline: Color { info.opacity(0.25) }

  /// Standard hairline divider colour (`colorBorder`).
  var separator: Color { colorBorder }

  /// Stronger hairline for floating edges and card strokes (`colorBorderStrong`).
  var hairlineStrong: Color { colorBorderStrong }

  /// Translucent chrome surface for floating tab bars and navigation bars.
  var floatingChrome: Color { colorSurfaceChrome }

  // Imported palettes have no tint profile. Their inks are calibrated
  // against paper and need the secondary grade on lifted dark cards.
  var grouped: Color { tintProfile == 0 ? colorSurface : colorCanvas }

  internal var captionInk: Color { tintProfile == 0 ? colorContentSecondary : colorContentMuted }

  /// Grouped rows and filled cards sit on the same lifted surface.
  var cardBackground: Color { colorSurfaceGrouped }
  var cell: Color { cardBackground }

  /// Resolve the solid fill colour for a semantic ``Tone``.
  func fill(for tone: Tone) -> Color {
    switch tone {
    case .neutral: return colorContentSecondary
    case .accent: return accent
    case .info: return info
    case .success: return success
    case .warning: return warn
    case .danger: return danger
    }
  }

  /// Resolve legible ink on top of ``fill(for:)``.
  func onFill(for tone: Tone) -> Color {
    switch tone {
    case .accent: return onAccent
    case .neutral: return colorSurface
    case .warning: return tintColor("filled.content.normal.warning") ?? (isDark ? colorSurface : .white)
    case .info, .success, .danger: return isDark ? colorSurface : .white
    }
  }

  /// Resolve legible semantic text colour on ``colorSurface``.
  func ink(for tone: Tone) -> Color {
    switch tone {
    case .neutral: return colorContentSecondary
    case .accent: return accentText
    case .info: return infoText
    case .success: return successText
    case .warning: return warnText
    case .danger: return dangerText
    }
  }

  /// Resolve soft semantic wash background for badges, banners, and tinted cards.
  func surface(for tone: Tone) -> Color {
    switch tone {
    case .neutral: return colorSurfaceInset
    case .accent: return accentSurface
    case .info: return infoSurface
    case .success: return successSurface
    case .warning: return warnSurface
    case .danger: return dangerSurface
    }
  }

  /// Resolve semantic hairline stroke for badges, banners, and outlined cards.
  func hairline(for tone: Tone) -> Color {
    switch tone {
    case .neutral: return separator
    case .accent: return accentHairline
    case .info: return infoHairline
    case .success: return successHairline
    case .warning: return warnHairline
    case .danger: return dangerHairline
    }
  }

  /// Swatch colour roles derived from this palette.
  var swatchColors: ThemeSwatchColors {
    ThemeSwatchColors(
      canvas: grouped,
      surface: colorSurface,
      inset: colorSurfaceInset,
      border: colorBorderStrong,
      content: colorContent,
      accent: accent,
      onAccent: colorOnAccent
    )
  }
}

public extension ThemeFamily {
  /// Resolve the palette for an ``AppearanceMode``, falling back to
  /// `systemColorScheme` when `mode` is `.system`.
  func palette(
    for mode: AppearanceMode,
    systemColorScheme: ColorScheme,
    variant: ThemeVariant = .tinted
  ) -> Palette {
    palette(for: mode.colorScheme ?? systemColorScheme, variant: variant)
  }

  /// Swatch colour roles for this family under the given colour scheme.
  func swatchColors(
    for colorScheme: ColorScheme,
    variant: ThemeVariant = .tinted
  ) -> ThemeSwatchColors {
    palette(for: colorScheme, variant: variant).swatchColors
  }

  /// Swatch colour roles for this family under an ``AppearanceMode``.
  func swatchColors(
    for mode: AppearanceMode,
    systemColorScheme: ColorScheme,
    variant: ThemeVariant = .tinted
  ) -> ThemeSwatchColors {
    swatchColors(for: mode.colorScheme ?? systemColorScheme, variant: variant)
  }
}
#endif
