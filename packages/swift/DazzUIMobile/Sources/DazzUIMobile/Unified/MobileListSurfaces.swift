/// Keep a distinct canvas behind grouped rows even when a palette uses
/// the same paper for both roles. Preserve the theme's undertone within
/// each platform's light and dark surface range.
struct MobileListSurfaces {
  let page: UInt32
  let card: UInt32

  init(material: MobileMaterialColorScheme, dark: Bool) {
    page = Self.tone(material.background, within: dark ? 8...18 : 232...241)
    card = Self.tone(material.surfaceContainerHighest, within: dark ? 34...46 : 250...255)
  }

  init(ark: MobileArkUIColorScheme, dark: Bool) {
    page = Self.tone(ark.backgroundPrimary, within: dark ? 0...13 : 232...242)
    card = Self.tone(ark.compBackgroundPrimary, within: dark ? 30...40 : 250...255)
  }

  /// Change lightness by shifting the channels together. Reduce chroma
  /// only where a channel would leave the permitted range.
  private static func tone(_ color: UInt32, within range: ClosedRange<Int>) -> UInt32 {
    let r = Int((color >> 16) & 255)
    let g = Int((color >> 8) & 255)
    let b = Int(color & 255)
    let middle = (max(r, g, b) + min(r, g, b)) / 2
    let target = min(range.upperBound, max(range.lowerBound, middle))
    func channel(_ value: Int) -> UInt32 {
      UInt32(min(range.upperBound, max(range.lowerBound, value + target - middle)))
    }
    return 0xFF00_0000 | (channel(r) << 16) | (channel(g) << 8) | channel(b)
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
