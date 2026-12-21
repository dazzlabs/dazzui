import SwiftUI

// Design tokens generated from Terrazzo
// DO NOT EDIT - This file is auto-generated
public enum ThemeFamily: String, CaseIterable, Sendable, Identifiable {
  case bright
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

  public var id: String { rawValue }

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

  public func palette(for colorScheme: ColorScheme) -> Palette {
    switch self {
    case .bright: return colorScheme == .dark ? .brightDark : .brightLight
    case .cobalt: return colorScheme == .dark ? .cobaltDark : .cobaltLight
    case .frost: return colorScheme == .dark ? .frostDark : .frostLight
    case .graphite: return colorScheme == .dark ? .graphiteDark : .graphiteLight
    case .ember: return colorScheme == .dark ? .emberDark : .emberLight
    case .nocturne: return colorScheme == .dark ? .nocturneDark : .nocturneLight
    case .omarchyTokyoNight: return colorScheme == .dark ? .omarchyTokyoNightDark : .omarchyTokyoNightLight
    case .omarchyAndurilBluechip: return colorScheme == .dark ? .omarchyAndurilBluechipDark : .omarchyAndurilBluechipLight
    case .omarchyCatppuccin: return colorScheme == .dark ? .omarchyCatppuccinDark : .omarchyCatppuccinLight
    case .omarchyCatppuccinLatte: return colorScheme == .dark ? .omarchyCatppuccinLatteDark : .omarchyCatppuccinLatteLight
    case .omarchyEthereal: return colorScheme == .dark ? .omarchyEtherealDark : .omarchyEtherealLight
    case .omarchyEverforest: return colorScheme == .dark ? .omarchyEverforestDark : .omarchyEverforestLight
    case .omarchyFlexokiLight: return colorScheme == .dark ? .omarchyFlexokiLightDark : .omarchyFlexokiLightLight
    case .omarchyGruvbox: return colorScheme == .dark ? .omarchyGruvboxDark : .omarchyGruvboxLight
    case .omarchyHackerman: return colorScheme == .dark ? .omarchyHackermanDark : .omarchyHackermanLight
    case .omarchyJadeHorse: return colorScheme == .dark ? .omarchyJadeHorseDark : .omarchyJadeHorseLight
    case .omarchyKanagawa: return colorScheme == .dark ? .omarchyKanagawaDark : .omarchyKanagawaLight
    case .omarchyLastHorizon: return colorScheme == .dark ? .omarchyLastHorizonDark : .omarchyLastHorizonLight
    case .omarchyLumon: return colorScheme == .dark ? .omarchyLumonDark : .omarchyLumonLight
    case .omarchyLupine: return colorScheme == .dark ? .omarchyLupineDark : .omarchyLupineLight
    case .omarchyMatteBlack: return colorScheme == .dark ? .omarchyMatteBlackDark : .omarchyMatteBlackLight
    case .omarchyMiasma: return colorScheme == .dark ? .omarchyMiasmaDark : .omarchyMiasmaLight
    case .omarchyNord: return colorScheme == .dark ? .omarchyNordDark : .omarchyNordLight
    case .omarchyRetro82: return colorScheme == .dark ? .omarchyRetro82Dark : .omarchyRetro82Light
    case .omarchyRistretto: return colorScheme == .dark ? .omarchyRistrettoDark : .omarchyRistrettoLight
    case .omarchyRosePine: return colorScheme == .dark ? .omarchyRosePineDark : .omarchyRosePineLight
    case .omarchySolitude: return colorScheme == .dark ? .omarchySolitudeDark : .omarchySolitudeLight
    case .omarchyStarship: return colorScheme == .dark ? .omarchyStarshipDark : .omarchyStarshipLight
    case .omarchyVantablack: return colorScheme == .dark ? .omarchyVantablackDark : .omarchyVantablackLight
    case .omarchyWhite: return colorScheme == .dark ? .omarchyWhiteDark : .omarchyWhiteLight
    }
  }
}
