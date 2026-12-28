import XCTest
import SwiftUI
@testable import DazzUIMobile

final class PaletteTests: XCTestCase {
  @MainActor
  func testTabTemplatesAndNativeControlSizing() async throws {
    for pack in IconPack.allCases {
      let template = try XCTUnwrap(IconName.grid.tabImage(pack: pack, scale: 2))
      XCTAssertEqual(ImageRenderer(content: template).cgImage?.width, 24)
    }
    var reference: CGSize?
    for family in ThemeFamily.drawn {
      for variant in ThemeVariant.allCases {
        let controls = VStack {
          Toggle("Sync", isOn: .constant(true))
          Button("Save") {}.buttonStyle(.borderedProminent)
        }
        let image = try XCTUnwrap(ImageRenderer(content:
          controls.mobileTheme(family, mode: .light, variant: variant)).cgImage)
        let size = CGSize(width: image.width, height: image.height)
        if let reference { XCTAssertEqual(size, reference) }
        reference = size
      }
    }
  }

  func testEveryFamilyHasLightAndDarkPalettes() {
    for family in ThemeFamily.allCases {
      let light = family.palette(for: .light)
      let dark = family.palette(for: .dark)
      XCTAssertNotEqual(light.colorSurface, dark.colorSurface, family.rawValue)
      XCTAssertNotEqual(light.colorContent, dark.colorContent, family.rawValue)
      XCTAssertFalse(light.isDark, family.rawValue)
      XCTAssertTrue(dark.isDark, family.rawValue)
      for palette in [light, dark] {
        for ramp in [palette.colorPrimary, palette.colorNeutral, palette.colorInfo,
                     palette.colorSuccess, palette.colorWarning, palette.colorDanger] {
          XCTAssertEqual(Set(ramp.shades.keys), Set([50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950]))
        }
        XCTAssertNotNil(palette.colorPrimary.shades[palette.nativeTintShade])
        XCTAssertNotEqual(palette.accent, .clear)
      }
    }
  }

  func testDefaultPaletteTracksAppearanceUntilOverridden() {
    var environment = EnvironmentValues()
    environment.colorScheme = .light
    XCTAssertNil(environment.mobileButtonForeground)
    XCTAssertEqual(environment.mobilePalette, .cobaltLight)
    environment.colorScheme = .dark
    XCTAssertEqual(environment.mobilePalette, .cobaltDark)

    environment.mobilePalette = .limeDark
    environment.colorScheme = .light
    XCTAssertEqual(environment.mobilePalette, .limeDark)
    XCTAssertEqual(environment.mobileButtonForeground, Palette.limeDark.onAccent)
  }

  func testGroupedRolesAcrossAppleAndHarmony() {
    for dark in [false, true] {
      let appearance: ColorScheme = dark ? .dark : .light
      for variant in ThemeVariant.allCases {
        for family in ThemeFamily.allCases {
          let apple = family.palette(for: appearance, variant: variant)
          let ark = family.arkUIColorScheme(isDark: dark, variant: variant)
          let card = apple.colorSurfaceGrouped
          let page = family.isDrawn ? apple.colorCanvas : apple.colorSurface
          XCTAssertNotEqual(page, card)
          XCTAssertEqual(apple.grouped, page)
          XCTAssertEqual(apple.swatchColors.canvas, page)
          XCTAssertEqual(apple.cardBackground, card)
          XCTAssertEqual(Color(argb: ark.backgroundPrimary), page)
          XCTAssertEqual(Color(argb: ark.compBackgroundTertiary), card)
          XCTAssertEqual(Color(argb: ark.backgroundFourth), apple.colorSurfaceOverlay)
          XCTAssertEqual(apple.cell, card)
          XCTAssertEqual(Color(argb: ark.fontPrimary), apple.colorContent)
          XCTAssertEqual(Color(argb: ark.fontTertiary), apple.captionInk)
          XCTAssertEqual(Color(argb: ark.iconSubEmphasize), apple.accentText)
          XCTAssertEqual(Color(argb: ark.brand), apple.accent)
          XCTAssertEqual(Color(argb: ark.fontOnPrimary), apple.onAccent)
          XCTAssertEqual(Color(argb: ark.compDivider), apple.separator)
          XCTAssertEqual(family.swatchColors(for: appearance, variant: variant), apple.swatchColors)
        }
      }
    }
  }

  func testLimeUsesInkAndAcidInBothVariants() {
    XCTAssertEqual(Palette.limeLight.colorSurface, Color(argb: 0xFFFB_FAF8))
    XCTAssertEqual(Palette.limeDark.colorSurface, Color(argb: 0xFF0F_141A))
    for variant in ThemeVariant.allCases {
      let light = ThemeFamily.lime.swatchColors(for: .light, variant: variant)
      let dark = ThemeFamily.lime.swatchColors(for: .dark, variant: variant)
      XCTAssertEqual(light.accent, Color(argb: 0xFF11_1C2E))
      XCTAssertEqual(light.onAccent, Color(argb: 0xFFD6_FF3F))
      XCTAssertEqual(dark.accent, light.onAccent)
      XCTAssertEqual(dark.onAccent, light.accent)
    }
  }

  func testNativeTextAndDividerContrast() {
    func luminance(_ c: UInt32) -> Double {
      func linear(_ shift: Int) -> Double {
        let v = Double((c >> shift) & 255) / 255
        return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
      }
      return linear(16) * 0.2126 + linear(8) * 0.7152 + linear(0) * 0.0722
    }
    func over(_ overlay: UInt32, _ background: UInt32) -> UInt32 {
      let alpha = overlay >> 24
      return [16, 8, 0].reduce(UInt32(0xFF00_0000)) { result, shift in
        let fg = (overlay >> shift) & 255
        let bg = (background >> shift) & 255
        let channel = (fg * alpha + bg * (255 - alpha) + 127) / 255
        return result | (channel << shift)
      }
    }
    func check(_ bg: UInt32, _ fg: UInt32, _ name: String, minimum: Double = 4.5) {
      let a = luminance(bg) + 0.05
      let b = luminance(fg) + 0.05
      XCTAssertGreaterThanOrEqual(max(a, b) / min(a, b), minimum, "\(name) \(String(bg, radix: 16)) \(String(fg, radix: 16))")
    }
    for dark in [false, true] {
      let status = MobileStatusColors(dark: dark)
      for pair in [status.info, status.success, status.warning, status.danger] {
        check(pair.container, pair.content, "Badge")
      }
      for family in ThemeFamily.allCases {
        for variant in ThemeVariant.allCases {
          let h = family.arkUIColorScheme(isDark: dark, variant: variant)
          for background in [h.compBackgroundTertiary, h.backgroundPrimary] {
            check(background, over(h.fontSecondary, background), family.rawValue)
            check(background, over(h.fontTertiary, background), family.rawValue)
            check(background, h.fontEmphasize, family.rawValue)
            check(background, h.fontPrimary, family.rawValue)
          }
          guard family.isDrawn else { continue }
          let palette = MaterialPalette.resolve(family, dark: dark, variant: variant)
          let m = palette.surfaces
          let ink = palette.accent
          check(m.secondaryContainer, m.onSecondaryContainer, family.rawValue)
          check(ink.primary, ink.onPrimary, family.rawValue)
          check(ink.primaryContainer, ink.onPrimaryContainer, family.rawValue)
          check(ink.errorContainer, ink.onErrorContainer, family.rawValue)
          check(ink.tertiaryContainer, ink.onTertiaryContainer, family.rawValue)
          for background in [m.page(dark: dark), m.row(dark: dark), m.surfaceContainerHighest] {
            check(background, m.onSurface, family.rawValue)
            check(background, m.onSurfaceVariant, family.rawValue)
            check(background, ink.primary, family.rawValue)
          }
          check(h.brand, h.fontOnPrimary, family.rawValue)
          check(h.compBackgroundTertiary, h.brand, family.rawValue)
          for background in [h.compBackgroundTertiary, h.backgroundPrimary] {
            // The border is translucent. Compare the rendered colour,
            // since different ARGB values can still draw identical pixels.
            XCTAssertNotEqual(over(h.compDivider, background), background, family.rawValue)
            check(background, h.iconSubEmphasize, family.rawValue)
            let soft = over(h.compEmphasizeSecondary, background)
            check(soft, h.brand, family.rawValue, minimum: 3)
          }
        }
      }
    }
  }

  func testAndroidUsesTheSameSeedInBothVariants() {
    for family in ThemeFamily.drawn {
      for dark in [false, true] {
        let tinted = MaterialPalette.resolve(family, dark: dark, variant: .tinted)
        let minimal = MaterialPalette.resolve(family, dark: dark, variant: .minimal)
        let seed = family.materialColorScheme(isDark: family == .lime).primary
        XCTAssertEqual(tinted.seed, seed)
        XCTAssertEqual(minimal.seed, seed)
        XCTAssertEqual(tinted.accent, minimal.accent)
        XCTAssertNotEqual(tinted.surfaces, minimal.surfaces)
      }
    }
  }

  func testAndroidManualFamiliesUseSpritzPhoneRoles() {
    // Standard contrast, Material 2025. Similar seeds can share a neutral role.
    let expected: [(ThemeFamily, UInt32, UInt32, UInt32, UInt32)] = [
      // Family, light primary and page, dark primary and page.
      (.lime, 0xFF5E5F53, 0xFFF6F3EE, 0xFFC7C8B8, 0xFF0E0E0D),
      (.cobalt, 0xFF5D5E67, 0xFFF0EDEF, 0xFFC5C6D0, 0xFF0E0E0F),
      (.frost, 0xFF56605F, 0xFFEEEEED, 0xFFBEC9C7, 0xFF0E0E0E),
      (.graphite, 0xFF5E5E67, 0xFFF0EDEF, 0xFFC7C5D0, 0xFF0E0E0F),
      (.ember, 0xFF6B5B55, 0xFFF5ECEA, 0xFFD8C2BB, 0xFF100E0D),
      (.nocturne, 0xFF605D66, 0xFFF1EDEF, 0xFFC9C5D0, 0xFF0E0E0F),
    ]
    XCTAssertEqual(expected.map { $0.0 }, ThemeFamily.drawn)
    for (family, lightPrimary, lightPage, darkPrimary, darkPage) in expected {
      let light = MaterialPalette.resolve(family, dark: false, variant: .tinted)
      let dark = MaterialPalette.resolve(family, dark: true, variant: .tinted)
      XCTAssertEqual(light.accent.primary, lightPrimary, family.rawValue)
      XCTAssertEqual(light.surfaces.page(dark: false), lightPage, family.rawValue)
      XCTAssertEqual(dark.accent.primary, darkPrimary, family.rawValue)
      XCTAssertEqual(dark.surfaces.page(dark: true), darkPage, family.rawValue)
    }
  }

  func testLightLimeRowsStayNeutralNearWhite() {
    let surfaces = MaterialPalette.resolve(.lime, dark: false, variant: .tinted).surfaces
    // The neutral palette interpolates yellow at tone 99 between tones 98 and 100.
    XCTAssertEqual(surfaces.row(dark: false), 0xFFFEFCFB)
    XCTAssertEqual(surfaces.page(dark: false), 0xFFF6F3EE)
    XCTAssertEqual(surfaces.navigationBar(dark: false), 0xFFF0EEE8)
  }

  func testLimeChangesItsAccentRampInDarkMode() {
    XCTAssertNotEqual(Palette.limeLight.colorPrimary, Palette.limeDark.colorPrimary)
  }

  func testARGBPreservesAlphaAndChannelOrder() {
    XCTAssertEqual(Color(argb: 0x80402010), Color(.sRGB,
      red: 64.0 / 255, green: 32.0 / 255, blue: 16.0 / 255, opacity: 128.0 / 255))
  }

  func testAppearanceModeMappingAndCodable() throws {
    XCTAssertEqual(AppearanceMode.allCases, [.system, .light, .dark])
    XCTAssertNil(AppearanceMode.system.colorScheme)
    XCTAssertEqual(AppearanceMode.light.colorScheme, .light)
    XCTAssertEqual(AppearanceMode.dark.colorScheme, .dark)

    for mode in AppearanceMode.allCases {
      XCTAssertEqual(mode.id, mode.rawValue)
      let data = try JSONEncoder().encode(mode)
      let decoded = try JSONDecoder().decode(AppearanceMode.self, from: data)
      XCTAssertEqual(decoded, mode)
    }
  }

  func testThemeFamilyPaletteResolvesAppearanceMode() {
    for family in ThemeFamily.drawn {
      let light = family.palette(for: .light)
      let dark = family.palette(for: .dark)
      XCTAssertEqual(
        family.palette(for: .system, systemColorScheme: .light).colorSurface,
        light.colorSurface
      )
      XCTAssertEqual(
        family.palette(for: .system, systemColorScheme: .dark).colorSurface,
        dark.colorSurface
      )
      XCTAssertEqual(
        family.palette(for: .light, systemColorScheme: .dark).colorSurface,
        light.colorSurface
      )
      XCTAssertEqual(
        family.palette(for: .dark, systemColorScheme: .light).colorSurface,
        dark.colorSurface
      )
    }
  }

  func testDerivedSemanticColorsAcrossAllFamilies() {
    for family in ThemeFamily.allCases {
      for scheme in [ColorScheme.light, ColorScheme.dark] {
        let palette = family.palette(for: scheme)
        let adjusted = family.isDrawn
        let textShade = scheme == .dark ? 300 : adjusted ? 800 : 700
        let fillShade = adjusted ? (scheme == .dark ? 500 : 700) : palette.nativeTintShade
        let warningShade = adjusted ? (scheme == .dark ? 500 : 600) : palette.nativeTintShade
        let accentShade = scheme == .dark ? 300 : (family == .cobalt || family == .nocturne ? 800 : 700)
        if adjusted && scheme == .light {
          XCTAssertEqual(palette.onFill(for: .warning), Colors.ink[600])
        }

        XCTAssertEqual(palette.onAccent, palette.colorOnAccent)
        XCTAssertEqual(palette.accentText, palette.colorPrimary[accentShade])
        XCTAssertEqual(palette.accentSurface, palette.accent.opacity(0.12))
        XCTAssertEqual(palette.accentHairline, palette.accent.opacity(0.25))

        XCTAssertEqual(palette.danger, palette.colorDanger[fillShade])
        XCTAssertEqual(palette.dangerText, palette.colorDanger[textShade])
        XCTAssertEqual(palette.dangerSurface, palette.danger.opacity(0.12))
        XCTAssertEqual(palette.dangerHairline, palette.danger.opacity(0.25))

        XCTAssertEqual(palette.warn, palette.colorWarning[warningShade])
        XCTAssertEqual(palette.warnText, palette.colorWarning[textShade])
        XCTAssertEqual(palette.warnSurface, palette.warn.opacity(0.12))
        XCTAssertEqual(palette.warnHairline, palette.warn.opacity(0.25))

        XCTAssertEqual(palette.success, palette.colorSuccess[fillShade])
        XCTAssertEqual(palette.successText, palette.colorSuccess[textShade])
        XCTAssertEqual(palette.successSurface, palette.success.opacity(0.12))

        XCTAssertEqual(palette.info, palette.colorInfo[fillShade])
        XCTAssertEqual(palette.infoText, palette.colorInfo[textShade])
        XCTAssertEqual(palette.infoSurface, palette.info.opacity(0.12))

        XCTAssertEqual(palette.separator, palette.colorBorder)
        XCTAssertEqual(palette.hairlineStrong, palette.colorBorderStrong)
        XCTAssertEqual(palette.cell, palette.colorSurfaceGrouped)
      }
    }
  }

  func testSwatchColorsAndMetadata() {
    XCTAssertEqual(
      ThemeFamily.drawn,
      [.lime, .cobalt, .frost, .graphite, .ember, .nocturne]
    )
    for family in ThemeFamily.allCases {
      XCTAssertFalse(family.displayName.isEmpty, family.rawValue)
      XCTAssertEqual(family.isDrawn, ThemeFamily.drawn.contains(family))

      let lightSwatch = family.swatchColors(for: .light)
      let darkSwatch = family.swatchColors(for: .dark)
      XCTAssertNotEqual(lightSwatch, darkSwatch, family.rawValue)
      XCTAssertEqual(lightSwatch.accent, family.palette(for: .light, variant: .tinted).accent)
      XCTAssertEqual(
        family.swatchColors(for: .system, systemColorScheme: .dark),
        darkSwatch
      )
      XCTAssertEqual(
        family.swatchColors(for: .light, systemColorScheme: .dark),
        lightSwatch
      )
    }
  }

  func testMobileThemeViewModifierOverloadsCompile() {
    let defaultThemed = Text("Hello").mobileTheme(.cobalt)
    let schemeThemed = Text("Hello").mobileTheme(.cobalt, colorScheme: .dark)
    let modeThemed = Text("Hello").mobileTheme(.cobalt, mode: .system)
    let minimalSchemeThemed = Text("Hello").mobileTheme(
      .cobalt,
      colorScheme: .dark,
      variant: .minimal
    )
    let minimalModeThemed = Text("Hello").mobileTheme(
      .cobalt,
      mode: .system,
      variant: .minimal
    )
    XCTAssertNotNil(defaultThemed)
    XCTAssertNotNil(schemeThemed)
    XCTAssertNotNil(modeThemed)
    XCTAssertNotNil(minimalSchemeThemed)
    XCTAssertNotNil(minimalModeThemed)
  }

  func testMinimalVariantOverridesNeutralsAndPreservesAccent() {
    XCTAssertEqual(ThemeVariant.allCases, [.tinted, .minimal])
    for family in ThemeFamily.drawn {
      for scheme in [ColorScheme.light, ColorScheme.dark] {
        let tinted = family.palette(for: scheme, variant: .tinted)
        let minimal = family.palette(for: scheme, variant: .minimal)
        XCTAssertEqual(minimal, tinted.withVariant(.minimal))
        XCTAssertEqual(tinted.withVariant(.tinted), tinted)
        XCTAssertEqual(minimal.accent, tinted.accent, "\(family.rawValue) \(scheme)")
        XCTAssertEqual(minimal.colorPrimary, tinted.colorPrimary, "\(family.rawValue) \(scheme)")
        XCTAssertEqual(minimal.colorDanger, tinted.colorDanger, "\(family.rawValue) \(scheme)")
        let expectedSurface = scheme == .dark
          ? Color(argb: 0xFF09_090B)
          : Color(argb: 0xFFFF_FFFF)
        XCTAssertEqual(minimal.colorSurface, expectedSurface, "\(family.rawValue) \(scheme)")
      }
    }
    XCTAssertNotEqual(
      ThemeFamily.ember.palette(for: .light, variant: .tinted).colorSurface,
      ThemeFamily.ember.palette(for: .light, variant: .minimal).colorSurface
    )
  }

  func testMobileToneResolutionAcrossAllFamilies() {
    for family in ThemeFamily.drawn {
      for scheme in [ColorScheme.light, ColorScheme.dark] {
        let palette = family.palette(for: scheme)
        XCTAssertEqual(palette.successHairline, palette.success.opacity(0.25))
        XCTAssertEqual(palette.infoHairline, palette.info.opacity(0.25))
        XCTAssertEqual(palette.floatingChrome, palette.colorSurfaceChrome)

        for tone in Tone.allCases {
          XCTAssertNotEqual(palette.fill(for: tone), .clear)
          XCTAssertNotEqual(palette.onFill(for: tone), .clear)
          XCTAssertNotEqual(palette.ink(for: tone), .clear)
          XCTAssertNotEqual(palette.surface(for: tone), .clear)
          XCTAssertNotEqual(palette.hairline(for: tone), .clear)
        }
      }
    }
  }

  func testPaletteIsPointerSizedEquatableWithCopyOnWriteIsolation() {
    XCTAssertEqual(MemoryLayout<Palette>.size, MemoryLayout<AnyObject>.size)
    let original = Palette.cobaltLight
    XCTAssertEqual(original, Palette.cobaltLight)
    XCTAssertNotEqual(original, Palette.cobaltDark)

    var copy = original
    XCTAssertEqual(copy, original)
    copy.colorSurface = .red
    XCTAssertNotEqual(copy, original)
    XCTAssertEqual(original, Palette.cobaltLight)
  }

  func testMaterialColorSchemesCoverAllFamiliesAppearancesAndVariants() {
    XCTAssertEqual(ThemeFamily.allCases.count, 30)

    for family in ThemeFamily.allCases {
      let lightTinted = family.materialColorScheme(for: .light, variant: .tinted)
      let darkTinted = family.materialColorScheme(for: .dark, variant: .tinted)
      let lightMinimal = family.materialColorScheme(for: .light, variant: .minimal)
      let darkMinimal = family.materialColorScheme(for: .dark, variant: .minimal)

      XCTAssertEqual(lightTinted, family.materialColorScheme(isDark: false, variant: .tinted))
      XCTAssertEqual(darkTinted, family.materialColorScheme(isDark: true, variant: .tinted))
      XCTAssertEqual(lightMinimal, family.materialColorScheme(isDark: false, variant: .minimal))
      XCTAssertEqual(darkMinimal, family.materialColorScheme(isDark: true, variant: .minimal))
      XCTAssertEqual(lightTinted, family.materialColorScheme(for: .light))
      XCTAssertEqual(darkTinted, family.materialColorScheme(isDark: true))

      XCTAssertNotEqual(lightTinted.surface, darkTinted.surface, family.rawValue)
      XCTAssertNotEqual(lightTinted.onSurface, darkTinted.onSurface, family.rawValue)
      XCTAssertNotEqual(lightMinimal.surface, darkMinimal.surface, family.rawValue)

      // Minimal keeps family accents while replacing neutral surfaces and ink.
      XCTAssertEqual(lightMinimal.primary, lightTinted.primary, family.rawValue)
      XCTAssertEqual(lightMinimal.onPrimary, lightTinted.onPrimary, family.rawValue)
      XCTAssertEqual(lightMinimal.surfaceTint, lightTinted.primary, family.rawValue)
      XCTAssertEqual(darkMinimal.primary, darkTinted.primary, family.rawValue)
      XCTAssertEqual(darkMinimal.onPrimary, darkTinted.onPrimary, family.rawValue)
      XCTAssertEqual(darkMinimal.surfaceTint, darkTinted.primary, family.rawValue)

      XCTAssertEqual(lightMinimal.surface, 0xFFFF_FFFF, family.rawValue)
      XCTAssertEqual(lightMinimal.background, 0xFFF4_F4F5, family.rawValue)
      XCTAssertEqual(lightMinimal.onSurface, 0xFF09_090B, family.rawValue)
      XCTAssertEqual(darkMinimal.surface, 0xFF09_090B, family.rawValue)
      XCTAssertEqual(darkMinimal.background, 0xFF05_0507, family.rawValue)
      XCTAssertEqual(darkMinimal.onSurface, 0xFFFA_FAFA, family.rawValue)

      for scheme in [lightTinted, darkTinted, lightMinimal, darkMinimal] {
        XCTAssertEqual(scheme.surfaceTint, scheme.primary, family.rawValue)
        XCTAssertEqual(scheme.onSecondary, scheme.surface, family.rawValue)
        XCTAssertEqual(scheme.inverseSurface, scheme.onSurface, family.rawValue)
        XCTAssertEqual(scheme.inverseOnSurface, scheme.surface, family.rawValue)
        XCTAssertEqual(scheme.scrim, 0xFF00_0000, family.rawValue)
        XCTAssertEqual(scheme.primary >> 24, 0xFF, family.rawValue)
        XCTAssertEqual(scheme.surface >> 24, 0xFF, family.rawValue)
      }
    }

    XCTAssertNotEqual(
      ThemeFamily.ember.materialColorScheme(for: .light, variant: .tinted).surface,
      ThemeFamily.ember.materialColorScheme(for: .light, variant: .minimal).surface
    )
    XCTAssertNotEqual(
      ThemeFamily.cobalt.materialColorScheme(for: .dark, variant: .tinted).surface,
      ThemeFamily.cobalt.materialColorScheme(for: .dark, variant: .minimal).surface
    )
  }

  func testArkUIColorSchemesCoverAllFamiliesAppearancesAndVariants() {
    XCTAssertEqual(ThemeFamily.allCases.count, 30)

    for family in ThemeFamily.allCases {
      let lightTinted = family.arkUIColorScheme(for: .light, variant: .tinted)
      let darkTinted = family.arkUIColorScheme(for: .dark, variant: .tinted)
      let lightMinimal = family.arkUIColorScheme(for: .light, variant: .minimal)
      let darkMinimal = family.arkUIColorScheme(for: .dark, variant: .minimal)

      XCTAssertEqual(lightTinted, family.arkUIColorScheme(isDark: false, variant: .tinted))
      XCTAssertEqual(darkTinted, family.arkUIColorScheme(isDark: true, variant: .tinted))
      XCTAssertEqual(lightMinimal, family.arkUIColorScheme(isDark: false, variant: .minimal))
      XCTAssertEqual(darkMinimal, family.arkUIColorScheme(isDark: true, variant: .minimal))
      XCTAssertEqual(lightTinted, family.arkUIColorScheme(for: .light))
      XCTAssertEqual(darkTinted, family.arkUIColorScheme(isDark: true))

      XCTAssertNotEqual(lightTinted.backgroundPrimary, darkTinted.backgroundPrimary, family.rawValue)
      XCTAssertNotEqual(lightTinted.fontPrimary, darkTinted.fontPrimary, family.rawValue)
      XCTAssertNotEqual(lightMinimal.backgroundPrimary, darkMinimal.backgroundPrimary, family.rawValue)

      // Minimal keeps family brand, emphasis and status fills while neutralizing backgrounds/ink.
      XCTAssertEqual(lightMinimal.brand, lightTinted.brand, family.rawValue)
      XCTAssertEqual(lightMinimal.warning, lightTinted.warning, family.rawValue)
      XCTAssertEqual(lightMinimal.alert, lightTinted.alert, family.rawValue)
      XCTAssertEqual(lightMinimal.confirm, lightTinted.confirm, family.rawValue)
      XCTAssertEqual(lightMinimal.fontOnPrimary, lightTinted.fontOnPrimary, family.rawValue)
      XCTAssertEqual(darkMinimal.brand, darkTinted.brand, family.rawValue)
      XCTAssertEqual(darkMinimal.warning, darkTinted.warning, family.rawValue)
      XCTAssertEqual(darkMinimal.alert, darkTinted.alert, family.rawValue)
      XCTAssertEqual(darkMinimal.confirm, darkTinted.confirm, family.rawValue)
      XCTAssertEqual(darkMinimal.fontOnPrimary, darkTinted.fontOnPrimary, family.rawValue)

      XCTAssertEqual(lightMinimal.backgroundPrimary, family.isDrawn ? 0xFFF4_F4F5 : 0xFFFF_FFFF, family.rawValue)
      XCTAssertEqual(lightMinimal.backgroundSecondary, 0xFFFA_FAFA, family.rawValue)
      XCTAssertEqual(lightMinimal.fontPrimary, 0xFF09_090B, family.rawValue)
      XCTAssertEqual(darkMinimal.backgroundPrimary, family.isDrawn ? 0xFF05_0507 : 0xFF09_090B, family.rawValue)
      XCTAssertEqual(darkMinimal.backgroundSecondary, 0xFF0C_0C0F, family.rawValue)
      XCTAssertEqual(darkMinimal.fontPrimary, 0xFFFA_FAFA, family.rawValue)

      for scheme in [lightTinted, darkTinted, lightMinimal, darkMinimal] {
        XCTAssertEqual(scheme.backgroundEmphasize, scheme.brand, family.rawValue)
        XCTAssertEqual(scheme.compBackgroundEmphasize, scheme.brand, family.rawValue)
        XCTAssertEqual(scheme.compBackgroundFocus, scheme.brand, family.rawValue)
        XCTAssertEqual(scheme.compBackgroundPrimaryContr, scheme.fontOnPrimary, family.rawValue)
        XCTAssertEqual(scheme.compCommonContraryColor, scheme.fontOnPrimary, family.rawValue)
        XCTAssertEqual(scheme.compFocusedPrimary, scheme.fontOnPrimary, family.rawValue)
        XCTAssertEqual(scheme.compFocusedSecondary, scheme.fontOnPrimary, family.rawValue)
        XCTAssertEqual(scheme.compFocusedTertiary, scheme.fontOnPrimary, family.rawValue)
        XCTAssertEqual(scheme.compBackgroundPrimaryTran >> 24, 0x00, family.rawValue)
        XCTAssertEqual(scheme.brand >> 24, 0xFF, family.rawValue)
        XCTAssertLessThan(scheme.compEmphasizeSecondary >> 24, 0xFF, family.rawValue)
      }
    }

    XCTAssertNotEqual(
      ThemeFamily.ember.arkUIColorScheme(for: .light, variant: .tinted).backgroundPrimary,
      ThemeFamily.ember.arkUIColorScheme(for: .light, variant: .minimal).backgroundPrimary
    )
    XCTAssertNotEqual(
      ThemeFamily.cobalt.arkUIColorScheme(for: .dark, variant: .tinted).backgroundPrimary,
      ThemeFamily.cobalt.arkUIColorScheme(for: .dark, variant: .minimal).backgroundPrimary
    )
  }
}
