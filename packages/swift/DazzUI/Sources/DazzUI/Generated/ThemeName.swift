import SwiftUI

// Design tokens generated from Terrazzo
// DO NOT EDIT - This file is auto-generated

/// Every theme the token graph carries, named as `data-theme` names it.
public enum ThemeName: String, CaseIterable, Sendable {
  case brightLight = "bright-light"
  case brightDark = "bright-dark"
  case cobaltLight = "cobalt-light"
  case cobaltDark = "cobalt-dark"
  case frostLight = "frost-light"
  case frostDark = "frost-dark"
  case graphiteLight = "graphite-light"
  case graphiteDark = "graphite-dark"
  case emberLight = "ember-light"
  case emberDark = "ember-dark"
  case nocturneLight = "nocturne-light"
  case nocturneDark = "nocturne-dark"
  case omarchyTokyoNightLight = "omarchy-tokyo-night-light"
  case omarchyTokyoNightDark = "omarchy-tokyo-night-dark"
  case omarchyAndurilBluechipLight = "omarchy-anduril-bluechip-light"
  case omarchyAndurilBluechipDark = "omarchy-anduril-bluechip-dark"
  case omarchyCatppuccinLight = "omarchy-catppuccin-light"
  case omarchyCatppuccinDark = "omarchy-catppuccin-dark"
  case omarchyCatppuccinLatteLight = "omarchy-catppuccin-latte-light"
  case omarchyCatppuccinLatteDark = "omarchy-catppuccin-latte-dark"
  case omarchyEtherealLight = "omarchy-ethereal-light"
  case omarchyEtherealDark = "omarchy-ethereal-dark"
  case omarchyEverforestLight = "omarchy-everforest-light"
  case omarchyEverforestDark = "omarchy-everforest-dark"
  case omarchyFlexokiLightLight = "omarchy-flexoki-light-light"
  case omarchyFlexokiLightDark = "omarchy-flexoki-light-dark"
  case omarchyGruvboxLight = "omarchy-gruvbox-light"
  case omarchyGruvboxDark = "omarchy-gruvbox-dark"
  case omarchyHackermanLight = "omarchy-hackerman-light"
  case omarchyHackermanDark = "omarchy-hackerman-dark"
  case omarchyJadeHorseLight = "omarchy-jade-horse-light"
  case omarchyJadeHorseDark = "omarchy-jade-horse-dark"
  case omarchyKanagawaLight = "omarchy-kanagawa-light"
  case omarchyKanagawaDark = "omarchy-kanagawa-dark"
  case omarchyLastHorizonLight = "omarchy-last-horizon-light"
  case omarchyLastHorizonDark = "omarchy-last-horizon-dark"
  case omarchyLumonLight = "omarchy-lumon-light"
  case omarchyLumonDark = "omarchy-lumon-dark"
  case omarchyLupineLight = "omarchy-lupine-light"
  case omarchyLupineDark = "omarchy-lupine-dark"
  case omarchyMatteBlackLight = "omarchy-matte-black-light"
  case omarchyMatteBlackDark = "omarchy-matte-black-dark"
  case omarchyMiasmaLight = "omarchy-miasma-light"
  case omarchyMiasmaDark = "omarchy-miasma-dark"
  case omarchyNordLight = "omarchy-nord-light"
  case omarchyNordDark = "omarchy-nord-dark"
  case omarchyRetro82Light = "omarchy-retro-82-light"
  case omarchyRetro82Dark = "omarchy-retro-82-dark"
  case omarchyRistrettoLight = "omarchy-ristretto-light"
  case omarchyRistrettoDark = "omarchy-ristretto-dark"
  case omarchyRosePineLight = "omarchy-rose-pine-light"
  case omarchyRosePineDark = "omarchy-rose-pine-dark"
  case omarchySolitudeLight = "omarchy-solitude-light"
  case omarchySolitudeDark = "omarchy-solitude-dark"
  case omarchyStarshipLight = "omarchy-starship-light"
  case omarchyStarshipDark = "omarchy-starship-dark"
  case omarchyVantablackLight = "omarchy-vantablack-light"
  case omarchyVantablackDark = "omarchy-vantablack-dark"
  case omarchyWhiteLight = "omarchy-white-light"
  case omarchyWhiteDark = "omarchy-white-dark"

  public var variables: ThemeVariables {
    switch self {
    case .brightLight: return .brightLight
    case .brightDark: return .brightDark
    case .cobaltLight: return .cobaltLight
    case .cobaltDark: return .cobaltDark
    case .frostLight: return .frostLight
    case .frostDark: return .frostDark
    case .graphiteLight: return .graphiteLight
    case .graphiteDark: return .graphiteDark
    case .emberLight: return .emberLight
    case .emberDark: return .emberDark
    case .nocturneLight: return .nocturneLight
    case .nocturneDark: return .nocturneDark
    case .omarchyTokyoNightLight: return .omarchyTokyoNightLight
    case .omarchyTokyoNightDark: return .omarchyTokyoNightDark
    case .omarchyAndurilBluechipLight: return .omarchyAndurilBluechipLight
    case .omarchyAndurilBluechipDark: return .omarchyAndurilBluechipDark
    case .omarchyCatppuccinLight: return .omarchyCatppuccinLight
    case .omarchyCatppuccinDark: return .omarchyCatppuccinDark
    case .omarchyCatppuccinLatteLight: return .omarchyCatppuccinLatteLight
    case .omarchyCatppuccinLatteDark: return .omarchyCatppuccinLatteDark
    case .omarchyEtherealLight: return .omarchyEtherealLight
    case .omarchyEtherealDark: return .omarchyEtherealDark
    case .omarchyEverforestLight: return .omarchyEverforestLight
    case .omarchyEverforestDark: return .omarchyEverforestDark
    case .omarchyFlexokiLightLight: return .omarchyFlexokiLightLight
    case .omarchyFlexokiLightDark: return .omarchyFlexokiLightDark
    case .omarchyGruvboxLight: return .omarchyGruvboxLight
    case .omarchyGruvboxDark: return .omarchyGruvboxDark
    case .omarchyHackermanLight: return .omarchyHackermanLight
    case .omarchyHackermanDark: return .omarchyHackermanDark
    case .omarchyJadeHorseLight: return .omarchyJadeHorseLight
    case .omarchyJadeHorseDark: return .omarchyJadeHorseDark
    case .omarchyKanagawaLight: return .omarchyKanagawaLight
    case .omarchyKanagawaDark: return .omarchyKanagawaDark
    case .omarchyLastHorizonLight: return .omarchyLastHorizonLight
    case .omarchyLastHorizonDark: return .omarchyLastHorizonDark
    case .omarchyLumonLight: return .omarchyLumonLight
    case .omarchyLumonDark: return .omarchyLumonDark
    case .omarchyLupineLight: return .omarchyLupineLight
    case .omarchyLupineDark: return .omarchyLupineDark
    case .omarchyMatteBlackLight: return .omarchyMatteBlackLight
    case .omarchyMatteBlackDark: return .omarchyMatteBlackDark
    case .omarchyMiasmaLight: return .omarchyMiasmaLight
    case .omarchyMiasmaDark: return .omarchyMiasmaDark
    case .omarchyNordLight: return .omarchyNordLight
    case .omarchyNordDark: return .omarchyNordDark
    case .omarchyRetro82Light: return .omarchyRetro82Light
    case .omarchyRetro82Dark: return .omarchyRetro82Dark
    case .omarchyRistrettoLight: return .omarchyRistrettoLight
    case .omarchyRistrettoDark: return .omarchyRistrettoDark
    case .omarchyRosePineLight: return .omarchyRosePineLight
    case .omarchyRosePineDark: return .omarchyRosePineDark
    case .omarchySolitudeLight: return .omarchySolitudeLight
    case .omarchySolitudeDark: return .omarchySolitudeDark
    case .omarchyStarshipLight: return .omarchyStarshipLight
    case .omarchyStarshipDark: return .omarchyStarshipDark
    case .omarchyVantablackLight: return .omarchyVantablackLight
    case .omarchyVantablackDark: return .omarchyVantablackDark
    case .omarchyWhiteLight: return .omarchyWhiteLight
    case .omarchyWhiteDark: return .omarchyWhiteDark
    }
  }

  /// A theme's half is in its name, as it is in the stylesheet.
  public var colorScheme: ColorScheme {
    rawValue.hasSuffix("-dark") ? .dark : .light
  }
}
