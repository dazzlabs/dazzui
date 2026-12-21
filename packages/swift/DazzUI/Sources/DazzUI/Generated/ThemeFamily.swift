import SwiftUI

// Design tokens generated from Terrazzo
// DO NOT EDIT - This file is auto-generated

/// The category a ``ThemeFamily`` belongs to.
public enum ThemeGroup: String, CaseIterable, Sendable, Identifiable, Hashable {
  case drawn = "drawn"
  case omarchy = "omarchy"

  public var id: String { rawValue }

  public var displayName: String {
    switch self {
    case .drawn: return "DazzUI"
    case .omarchy: return "Omarchy"
    }
  }
}

/// Every paired theme family the token graph carries, each with a light and dark half.
public enum ThemeFamily: String, CaseIterable, Sendable, Identifiable, Hashable {
  case bright = "bright"
  case cobalt = "cobalt"
  case frost = "frost"
  case graphite = "graphite"
  case ember = "ember"
  case nocturne = "nocturne"
  case omarchyTokyoNight = "omarchy-tokyo-night"
  case omarchyAndurilBluechip = "omarchy-anduril-bluechip"
  case omarchyCatppuccin = "omarchy-catppuccin"
  case omarchyCatppuccinLatte = "omarchy-catppuccin-latte"
  case omarchyEthereal = "omarchy-ethereal"
  case omarchyEverforest = "omarchy-everforest"
  case omarchyFlexokiLight = "omarchy-flexoki-light"
  case omarchyGruvbox = "omarchy-gruvbox"
  case omarchyHackerman = "omarchy-hackerman"
  case omarchyJadeHorse = "omarchy-jade-horse"
  case omarchyKanagawa = "omarchy-kanagawa"
  case omarchyLastHorizon = "omarchy-last-horizon"
  case omarchyLumon = "omarchy-lumon"
  case omarchyLupine = "omarchy-lupine"
  case omarchyMatteBlack = "omarchy-matte-black"
  case omarchyMiasma = "omarchy-miasma"
  case omarchyNord = "omarchy-nord"
  case omarchyRetro82 = "omarchy-retro-82"
  case omarchyRistretto = "omarchy-ristretto"
  case omarchyRosePine = "omarchy-rose-pine"
  case omarchySolitude = "omarchy-solitude"
  case omarchyStarship = "omarchy-starship"
  case omarchyVantablack = "omarchy-vantablack"
  case omarchyWhite = "omarchy-white"

  public var id: String { rawValue }

  /// The six drawn DazzUI families.
  public static let drawn: [ThemeFamily] = [
    .bright,
    .cobalt,
    .frost,
    .graphite,
    .ember,
    .nocturne,
  ]

  /// The imported families (Omarchy).
  public static let imported: [ThemeFamily] = allCases.filter { !$0.isDrawn }

  private static let drawnFamilies: [ThemeFamily] = [
    .bright,
    .cobalt,
    .frost,
    .graphite,
    .ember,
    .nocturne,
  ]

  private static let omarchyFamilies: [ThemeFamily] = [
    .omarchyTokyoNight,
    .omarchyAndurilBluechip,
    .omarchyCatppuccin,
    .omarchyCatppuccinLatte,
    .omarchyEthereal,
    .omarchyEverforest,
    .omarchyFlexokiLight,
    .omarchyGruvbox,
    .omarchyHackerman,
    .omarchyJadeHorse,
    .omarchyKanagawa,
    .omarchyLastHorizon,
    .omarchyLumon,
    .omarchyLupine,
    .omarchyMatteBlack,
    .omarchyMiasma,
    .omarchyNord,
    .omarchyRetro82,
    .omarchyRistretto,
    .omarchyRosePine,
    .omarchySolitude,
    .omarchyStarship,
    .omarchyVantablack,
    .omarchyWhite,
  ]

  public static func families(in group: ThemeGroup) -> [ThemeFamily] {
    switch group {
    case .drawn: return drawnFamilies
    case .omarchy: return omarchyFamilies
    }
  }

  public var group: ThemeGroup {
    switch self {
    case .bright: return .drawn
    case .cobalt: return .drawn
    case .frost: return .drawn
    case .graphite: return .drawn
    case .ember: return .drawn
    case .nocturne: return .drawn
    case .omarchyTokyoNight: return .omarchy
    case .omarchyAndurilBluechip: return .omarchy
    case .omarchyCatppuccin: return .omarchy
    case .omarchyCatppuccinLatte: return .omarchy
    case .omarchyEthereal: return .omarchy
    case .omarchyEverforest: return .omarchy
    case .omarchyFlexokiLight: return .omarchy
    case .omarchyGruvbox: return .omarchy
    case .omarchyHackerman: return .omarchy
    case .omarchyJadeHorse: return .omarchy
    case .omarchyKanagawa: return .omarchy
    case .omarchyLastHorizon: return .omarchy
    case .omarchyLumon: return .omarchy
    case .omarchyLupine: return .omarchy
    case .omarchyMatteBlack: return .omarchy
    case .omarchyMiasma: return .omarchy
    case .omarchyNord: return .omarchy
    case .omarchyRetro82: return .omarchy
    case .omarchyRistretto: return .omarchy
    case .omarchyRosePine: return .omarchy
    case .omarchySolitude: return .omarchy
    case .omarchyStarship: return .omarchy
    case .omarchyVantablack: return .omarchy
    case .omarchyWhite: return .omarchy
    }
  }

  public var isDrawn: Bool {
    group == .drawn
  }

  public var displayName: String {
    switch self {
    case .bright: return "Bright"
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

  public var light: ThemeName {
    switch self {
    case .bright: return .brightLight
    case .cobalt: return .cobaltLight
    case .frost: return .frostLight
    case .graphite: return .graphiteLight
    case .ember: return .emberLight
    case .nocturne: return .nocturneLight
    case .omarchyTokyoNight: return .omarchyTokyoNightLight
    case .omarchyAndurilBluechip: return .omarchyAndurilBluechipLight
    case .omarchyCatppuccin: return .omarchyCatppuccinLight
    case .omarchyCatppuccinLatte: return .omarchyCatppuccinLatteLight
    case .omarchyEthereal: return .omarchyEtherealLight
    case .omarchyEverforest: return .omarchyEverforestLight
    case .omarchyFlexokiLight: return .omarchyFlexokiLightLight
    case .omarchyGruvbox: return .omarchyGruvboxLight
    case .omarchyHackerman: return .omarchyHackermanLight
    case .omarchyJadeHorse: return .omarchyJadeHorseLight
    case .omarchyKanagawa: return .omarchyKanagawaLight
    case .omarchyLastHorizon: return .omarchyLastHorizonLight
    case .omarchyLumon: return .omarchyLumonLight
    case .omarchyLupine: return .omarchyLupineLight
    case .omarchyMatteBlack: return .omarchyMatteBlackLight
    case .omarchyMiasma: return .omarchyMiasmaLight
    case .omarchyNord: return .omarchyNordLight
    case .omarchyRetro82: return .omarchyRetro82Light
    case .omarchyRistretto: return .omarchyRistrettoLight
    case .omarchyRosePine: return .omarchyRosePineLight
    case .omarchySolitude: return .omarchySolitudeLight
    case .omarchyStarship: return .omarchyStarshipLight
    case .omarchyVantablack: return .omarchyVantablackLight
    case .omarchyWhite: return .omarchyWhiteLight
    }
  }

  public var dark: ThemeName {
    switch self {
    case .bright: return .brightDark
    case .cobalt: return .cobaltDark
    case .frost: return .frostDark
    case .graphite: return .graphiteDark
    case .ember: return .emberDark
    case .nocturne: return .nocturneDark
    case .omarchyTokyoNight: return .omarchyTokyoNightDark
    case .omarchyAndurilBluechip: return .omarchyAndurilBluechipDark
    case .omarchyCatppuccin: return .omarchyCatppuccinDark
    case .omarchyCatppuccinLatte: return .omarchyCatppuccinLatteDark
    case .omarchyEthereal: return .omarchyEtherealDark
    case .omarchyEverforest: return .omarchyEverforestDark
    case .omarchyFlexokiLight: return .omarchyFlexokiLightDark
    case .omarchyGruvbox: return .omarchyGruvboxDark
    case .omarchyHackerman: return .omarchyHackermanDark
    case .omarchyJadeHorse: return .omarchyJadeHorseDark
    case .omarchyKanagawa: return .omarchyKanagawaDark
    case .omarchyLastHorizon: return .omarchyLastHorizonDark
    case .omarchyLumon: return .omarchyLumonDark
    case .omarchyLupine: return .omarchyLupineDark
    case .omarchyMatteBlack: return .omarchyMatteBlackDark
    case .omarchyMiasma: return .omarchyMiasmaDark
    case .omarchyNord: return .omarchyNordDark
    case .omarchyRetro82: return .omarchyRetro82Dark
    case .omarchyRistretto: return .omarchyRistrettoDark
    case .omarchyRosePine: return .omarchyRosePineDark
    case .omarchySolitude: return .omarchySolitudeDark
    case .omarchyStarship: return .omarchyStarshipDark
    case .omarchyVantablack: return .omarchyVantablackDark
    case .omarchyWhite: return .omarchyWhiteDark
    }
  }

  public func themeName(dark: Bool) -> ThemeName {
    dark ? self.dark : self.light
  }

  public func themeName(for colorScheme: ColorScheme) -> ThemeName {
    themeName(dark: colorScheme == .dark)
  }
}

public extension ThemeName {
  /// The ``ThemeFamily`` this palette belongs to.
  var family: ThemeFamily {
    switch self {
    case .brightLight, .brightDark: return .bright
    case .cobaltLight, .cobaltDark: return .cobalt
    case .frostLight, .frostDark: return .frost
    case .graphiteLight, .graphiteDark: return .graphite
    case .emberLight, .emberDark: return .ember
    case .nocturneLight, .nocturneDark: return .nocturne
    case .omarchyTokyoNightLight, .omarchyTokyoNightDark: return .omarchyTokyoNight
    case .omarchyAndurilBluechipLight, .omarchyAndurilBluechipDark: return .omarchyAndurilBluechip
    case .omarchyCatppuccinLight, .omarchyCatppuccinDark: return .omarchyCatppuccin
    case .omarchyCatppuccinLatteLight, .omarchyCatppuccinLatteDark: return .omarchyCatppuccinLatte
    case .omarchyEtherealLight, .omarchyEtherealDark: return .omarchyEthereal
    case .omarchyEverforestLight, .omarchyEverforestDark: return .omarchyEverforest
    case .omarchyFlexokiLightLight, .omarchyFlexokiLightDark: return .omarchyFlexokiLight
    case .omarchyGruvboxLight, .omarchyGruvboxDark: return .omarchyGruvbox
    case .omarchyHackermanLight, .omarchyHackermanDark: return .omarchyHackerman
    case .omarchyJadeHorseLight, .omarchyJadeHorseDark: return .omarchyJadeHorse
    case .omarchyKanagawaLight, .omarchyKanagawaDark: return .omarchyKanagawa
    case .omarchyLastHorizonLight, .omarchyLastHorizonDark: return .omarchyLastHorizon
    case .omarchyLumonLight, .omarchyLumonDark: return .omarchyLumon
    case .omarchyLupineLight, .omarchyLupineDark: return .omarchyLupine
    case .omarchyMatteBlackLight, .omarchyMatteBlackDark: return .omarchyMatteBlack
    case .omarchyMiasmaLight, .omarchyMiasmaDark: return .omarchyMiasma
    case .omarchyNordLight, .omarchyNordDark: return .omarchyNord
    case .omarchyRetro82Light, .omarchyRetro82Dark: return .omarchyRetro82
    case .omarchyRistrettoLight, .omarchyRistrettoDark: return .omarchyRistretto
    case .omarchyRosePineLight, .omarchyRosePineDark: return .omarchyRosePine
    case .omarchySolitudeLight, .omarchySolitudeDark: return .omarchySolitude
    case .omarchyStarshipLight, .omarchyStarshipDark: return .omarchyStarship
    case .omarchyVantablackLight, .omarchyVantablackDark: return .omarchyVantablack
    case .omarchyWhiteLight, .omarchyWhiteDark: return .omarchyWhite
    }
  }
}
