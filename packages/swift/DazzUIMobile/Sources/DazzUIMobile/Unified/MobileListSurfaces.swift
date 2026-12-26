/// Retain the canvas hue at each native surface level. Minimal uses
/// achromatic surfaces. Both variants leave the action colours untouched.
private struct SurfaceTint {
  let red: Int
  let green: Int
  let blue: Int

  init(_ canvas: UInt32, variant: ThemeVariant) {
    let value = variant == .tinted ? canvas : 0
    red = Int((value >> 16) & 255)
    green = Int((value >> 8) & 255)
    blue = Int(value & 255)
  }

  /// Centre the sRGB channels on the requested level, limiting their spread
  /// together to preserve the tint of more saturated imported palettes.
  func color(_ level: Int, spread: Int) -> UInt32 {
    let sum = red + green + blue
    let range = max(red, green, blue) - min(red, green, blue)
    func channel(_ value: Int) -> UInt32 {
      let offset = (3 * value - sum) * spread / (3 * max(range, spread))
      return UInt32(clamping: min(255, level + offset))
    }
    return 0xFF00_0000 | (channel(red) << 16) | (channel(green) << 8) | channel(blue)
  }
}

// Levels are the rounded mean sRGB channels of the four presets in each
// CrossSwift gallery. Spreads cap the tint at each role's observed range.
struct MaterialSurfaces {
  let surface, surfaceVariant, lowest, low, container, high, highest, outline, outlineVariant: UInt32

  init(scheme: MobileMaterialColorScheme, dark: Bool, variant: ThemeVariant) {
    let tint = SurfaceTint(scheme.background, variant: variant)
    surface = dark ? tint.color(19, spread: 11) : tint.color(250, spread: 9)
    surfaceVariant = dark ? tint.color(71, spread: 21) : tint.color(226, spread: 31)
    lowest = dark ? tint.color(14, spread: 10) : 0xFFFF_FFFF
    low = dark ? tint.color(27, spread: 13) : tint.color(244, spread: 19)
    container = dark ? tint.color(32, spread: 13) : tint.color(238, spread: 24)
    high = dark ? tint.color(42, spread: 14) : tint.color(232, spread: 24)
    highest = dark ? tint.color(53, spread: 14) : tint.color(227, spread: 23)
    outline = dark ? tint.color(145, spread: 26) : tint.color(119, spread: 24)
    outlineVariant = dark ? surfaceVariant : tint.color(198, spread: 30)
  }
}

struct ArkUISurfaces {
  let page, secondary, tertiary, card, componentSecondary, componentTertiary, divider: UInt32

  init(scheme: MobileArkUIColorScheme, dark: Bool, variant: ThemeVariant) {
    let tint = SurfaceTint(scheme.backgroundPrimary, variant: variant)
    page = dark ? tint.color(15, spread: 9) : tint.color(244, spread: 7)
    secondary = dark ? tint.color(25, spread: 15) : tint.color(235, spread: 12)
    tertiary = dark ? tint.color(36, spread: 20) : tint.color(224, spread: 18)
    card = dark ? tint.color(32, spread: 17) : 0xFFFF_FFFF
    componentSecondary = dark ? tint.color(22, spread: 13) : tint.color(232, spread: 14)
    componentTertiary = dark ? tint.color(48, spread: 24) : tint.color(219, spread: 19)
    divider = dark ? 0x38FF_FFFF : 0x2400_0000 | (scheme.fontPrimary & 0x00FF_FFFF)
  }
}

extension Array where Element == DazzMobileNode {
  /// An existing container owns its surface and swipe rows need their own list host.
  var needsSectionSurface: Bool {
    !isEmpty && !contains { child in
      switch child {
      case .card, .list, .grid, .adaptiveGrid, .section, .pullToRefresh, .swipeRow:
        return true
      default:
        return false
      }
    }
  }

  var onlyListRows: Bool {
    allSatisfy { child in
      if case .listItem = child { return true }
      return false
    }
  }
}
