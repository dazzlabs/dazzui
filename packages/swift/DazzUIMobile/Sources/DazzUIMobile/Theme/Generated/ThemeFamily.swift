#if canImport(SwiftUI)
import SwiftUI
#endif

// Design tokens generated from Terrazzo
// DO NOT EDIT - This file is auto-generated

/// Orthogonal theme variant carried alongside every theme family and appearance.
public enum ThemeVariant: String, CaseIterable, Sendable, Identifiable, Hashable {
  case tinted
  case minimal

  public var id: String { rawValue }

  public var displayName: String {
    switch self {
    case .tinted: return "Tinted"
    case .minimal: return "Minimal"
    }
  }
}

public enum ThemeFamily: String, CaseIterable, Sendable, Identifiable {
  case lime
  case cobalt
  case frost
  case graphite
  case ember
  case nocturne
  case omarchyTokyoNight
  case omarchyAndurilBluechip
  case omarchyCatppuccin
  case omarchyCatppuccinLatte
  case omarchyEthereal
  case omarchyEverforest
  case omarchyFlexokiLight
  case omarchyGruvbox
  case omarchyHackerman
  case omarchyJadeHorse
  case omarchyKanagawa
  case omarchyLastHorizon
  case omarchyLumon
  case omarchyLupine
  case omarchyMatteBlack
  case omarchyMiasma
  case omarchyNord
  case omarchyRetro82
  case omarchyRistretto
  case omarchyRosePine
  case omarchySolitude
  case omarchyStarship
  case omarchyVantablack
  case omarchyWhite

  /// Fallback family when the host supplies no dynamic colours.
  #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
  public static let mobileDefault: ThemeFamily = .lime
  #else
  public static let mobileDefault: ThemeFamily = .cobalt
  #endif

  public var id: String { rawValue }

  public var displayName: String {
    switch self {
    case .lime: return "Lime"
    case .cobalt: return "Cobalt"
    case .frost: return "Frost"
    case .graphite: return "Graphite"
    case .ember: return "Ember"
    case .nocturne: return "Nocturne"
    case .omarchyTokyoNight: return "Tokyo Night"
    case .omarchyAndurilBluechip: return "Anduril Bluechip"
    case .omarchyCatppuccin: return "Catppuccin"
    case .omarchyCatppuccinLatte: return "Catppuccin Latte"
    case .omarchyEthereal: return "Ethereal"
    case .omarchyEverforest: return "Everforest"
    case .omarchyFlexokiLight: return "Flexoki Light"
    case .omarchyGruvbox: return "Gruvbox"
    case .omarchyHackerman: return "Hackerman"
    case .omarchyJadeHorse: return "Jade Horse"
    case .omarchyKanagawa: return "Kanagawa"
    case .omarchyLastHorizon: return "Last Horizon"
    case .omarchyLumon: return "Lumon"
    case .omarchyLupine: return "Lupine"
    case .omarchyMatteBlack: return "Matte Black"
    case .omarchyMiasma: return "Miasma"
    case .omarchyNord: return "Nord"
    case .omarchyRetro82: return "Retro 82"
    case .omarchyRistretto: return "Ristretto"
    case .omarchyRosePine: return "Rosé Pine"
    case .omarchySolitude: return "Solitude"
    case .omarchyStarship: return "Starship"
    case .omarchyVantablack: return "Vantablack"
    case .omarchyWhite: return "White"
    }
  }

#if canImport(SwiftUI)
  public func palette(
    for colorScheme: ColorScheme,
    variant: ThemeVariant = .tinted
  ) -> Palette {
    let base: Palette
    switch self {
    case .lime: base = colorScheme == .dark ? .limeDark : .limeLight
    case .cobalt: base = colorScheme == .dark ? .cobaltDark : .cobaltLight
    case .frost: base = colorScheme == .dark ? .frostDark : .frostLight
    case .graphite: base = colorScheme == .dark ? .graphiteDark : .graphiteLight
    case .ember: base = colorScheme == .dark ? .emberDark : .emberLight
    case .nocturne: base = colorScheme == .dark ? .nocturneDark : .nocturneLight
    case .omarchyTokyoNight: base = colorScheme == .dark ? .omarchyTokyoNightDark : .omarchyTokyoNightLight
    case .omarchyAndurilBluechip: base = colorScheme == .dark ? .omarchyAndurilBluechipDark : .omarchyAndurilBluechipLight
    case .omarchyCatppuccin: base = colorScheme == .dark ? .omarchyCatppuccinDark : .omarchyCatppuccinLight
    case .omarchyCatppuccinLatte: base = colorScheme == .dark ? .omarchyCatppuccinLatteDark : .omarchyCatppuccinLatteLight
    case .omarchyEthereal: base = colorScheme == .dark ? .omarchyEtherealDark : .omarchyEtherealLight
    case .omarchyEverforest: base = colorScheme == .dark ? .omarchyEverforestDark : .omarchyEverforestLight
    case .omarchyFlexokiLight: base = colorScheme == .dark ? .omarchyFlexokiLightDark : .omarchyFlexokiLightLight
    case .omarchyGruvbox: base = colorScheme == .dark ? .omarchyGruvboxDark : .omarchyGruvboxLight
    case .omarchyHackerman: base = colorScheme == .dark ? .omarchyHackermanDark : .omarchyHackermanLight
    case .omarchyJadeHorse: base = colorScheme == .dark ? .omarchyJadeHorseDark : .omarchyJadeHorseLight
    case .omarchyKanagawa: base = colorScheme == .dark ? .omarchyKanagawaDark : .omarchyKanagawaLight
    case .omarchyLastHorizon: base = colorScheme == .dark ? .omarchyLastHorizonDark : .omarchyLastHorizonLight
    case .omarchyLumon: base = colorScheme == .dark ? .omarchyLumonDark : .omarchyLumonLight
    case .omarchyLupine: base = colorScheme == .dark ? .omarchyLupineDark : .omarchyLupineLight
    case .omarchyMatteBlack: base = colorScheme == .dark ? .omarchyMatteBlackDark : .omarchyMatteBlackLight
    case .omarchyMiasma: base = colorScheme == .dark ? .omarchyMiasmaDark : .omarchyMiasmaLight
    case .omarchyNord: base = colorScheme == .dark ? .omarchyNordDark : .omarchyNordLight
    case .omarchyRetro82: base = colorScheme == .dark ? .omarchyRetro82Dark : .omarchyRetro82Light
    case .omarchyRistretto: base = colorScheme == .dark ? .omarchyRistrettoDark : .omarchyRistrettoLight
    case .omarchyRosePine: base = colorScheme == .dark ? .omarchyRosePineDark : .omarchyRosePineLight
    case .omarchySolitude: base = colorScheme == .dark ? .omarchySolitudeDark : .omarchySolitudeLight
    case .omarchyStarship: base = colorScheme == .dark ? .omarchyStarshipDark : .omarchyStarshipLight
    case .omarchyVantablack: base = colorScheme == .dark ? .omarchyVantablackDark : .omarchyVantablackLight
    case .omarchyWhite: base = colorScheme == .dark ? .omarchyWhiteDark : .omarchyWhiteLight
    }
    return base.withVariant(variant, colorScheme: colorScheme)
  }
#endif
}
