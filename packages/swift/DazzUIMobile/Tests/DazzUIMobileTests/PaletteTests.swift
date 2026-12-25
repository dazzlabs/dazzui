import XCTest
import SwiftUI
@testable import DazzUIMobile

final class PaletteTests: XCTestCase {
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
        XCTAssertEqual(palette.grouped, palette.colorSurface)
        XCTAssertEqual(palette.cell, palette.colorSurfaceMuted)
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

        for tone in MobileTone.allCases {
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
}
