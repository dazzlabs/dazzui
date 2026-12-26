// Pure-Swift declarative cross-platform semantic UI model for DazzUIMobile.
// Zero SwiftUI or Foundation imports: compiles identically on iOS, macOS,
// Android (aarch64-unknown-linux-android28), and HarmonyOS (aarch64-swift-linux-musl).

#if !canImport(SwiftUI)
public extension ThemeFamily {
  /// The six hand-drawn DazzUI theme families.
  static let drawn: [ThemeFamily] = [
    .lime,
    .cobalt,
    .frost,
    .graphite,
    .ember,
    .nocturne,
  ]

  /// Whether this family is one of the six drawn DazzUI families.
  var isDrawn: Bool {
    switch self {
    case .lime, .cobalt, .frost, .graphite, .ember, .nocturne:
      return true
    default:
      return false
    }
  }
}
#endif

/// Selectable zero-dependency vector icon packs shipped inside DazzUIMobile.
public enum DazzMobileIconPack: String, CaseIterable, Hashable, Sendable, Identifiable {
  case phosphor
  case lucide

  public var id: String { rawValue }

  public var displayName: String {
    switch self {
    case .phosphor: return "Phosphor"
    case .lucide: return "Lucide"
    }
  }
}

/// Platform-neutral semantic vector icon names (zero SF Symbols).
public enum DazzMobileIconName: String, CaseIterable, Hashable, Sendable {
  case grid
  case palette
  case search
  case bell
  case sync
  case sliders
  case check
  case checkCircle
  case info
  case warning
  case danger
  case success
  case close
  case chevronRight
  case chevronLeft
  case calendar
  case checklist
  case list
  case star
  case tag
  case sun
  case moon
  case trash
  case folder
}

/// Pure-Swift normalized vector path command.
public enum DazzMobilePathCommand: Hashable, Sendable {
  case move(Double, Double)
  case line(Double, Double)
  case curve(Double, Double, Double, Double, Double, Double)
  case close
}

/// Pure-Swift vector glyph descriptor shared by SwiftUI, Compose, and ArkUI.
public struct DazzMobileVectorGlyph: Equatable, Hashable, Sendable {
  public let svgPath: String
  public let viewBox: Double
  public let isStroked: Bool
  public let strokeWidth: Double

  public init(
    svgPath: String,
    viewBox: Double = 256,
    isStroked: Bool = false,
    strokeWidth: Double = 0
  ) {
    self.svgPath = svgPath
    self.viewBox = viewBox
    self.isStroked = isStroked
    self.strokeWidth = strokeWidth
  }

  /// Build an SVG path string from normalized path commands.
  public static func fromPathCommands(
    _ commands: [DazzMobilePathCommand],
    viewBox: Double = 256,
    isStroked: Bool = false,
    strokeWidth: Double = 0
  ) -> DazzMobileVectorGlyph {
    var parts: [String] = []
    parts.reserveCapacity(commands.count)
    for cmd in commands {
      switch cmd {
      case .move(let x, let y):
        parts.append("M \(x) \(y)")
      case .line(let x, let y):
        parts.append("L \(x) \(y)")
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        parts.append("C \(c1x) \(c1y) \(c2x) \(c2y) \(x) \(y)")
      case .close:
        parts.append("Z")
      }
    }
    return DazzMobileVectorGlyph(
      svgPath: parts.joined(separator: " "),
      viewBox: viewBox,
      isStroked: isStroked,
      strokeWidth: strokeWidth
    )
  }

  /// Parse the embedded SVG path string (`M`, `L`, `C`, `Z`) into path commands.
  public func parsePathCommands() -> [DazzMobilePathCommand] {
    let tokens = svgPath.split(separator: " ")
    var commands: [DazzMobilePathCommand] = []
    commands.reserveCapacity(tokens.count / 3)
    var index = 0
    func next() -> Double {
      guard index < tokens.count else { return 0 }
      let value = Double(tokens[index]) ?? 0
      index += 1
      return value
    }
    while index < tokens.count {
      let op = tokens[index]
      index += 1
      switch op {
      case "M":
        commands.append(.move(next(), next()))
      case "L":
        commands.append(.line(next(), next()))
      case "C":
        commands.append(.curve(next(), next(), next(), next(), next(), next()))
      case "Z":
        commands.append(.close)
      default:
        break
      }
    }
    return commands
  }

  /// Resolve a semantic icon name in either Phosphor (filled 256x256) or Lucide (stroked 24x24).
  public static func resolve(
    _ name: DazzMobileIconName,
    pack: DazzMobileIconPack = .phosphor
  ) -> DazzMobileVectorGlyph {
    switch pack {
    case .phosphor:
      return DazzMobileVectorGlyph(
        svgPath: phosphorSVGPath(for: name),
        viewBox: 256,
        isStroked: false,
        strokeWidth: 0
      )
    case .lucide:
      return DazzMobileVectorGlyph(
        svgPath: lucideSVGPath(for: name),
        viewBox: 24,
        isStroked: true,
        strokeWidth: 2
      )
    }
  }
}

private func phosphorSVGPath(for name: DazzMobileIconName) -> String {
  switch name {
  case .grid:
    return "M 104 40 L 56 40 C 47.163 40 40 47.163 40 56 L 40 104 C 40 112.837 47.163 120 56 120 L 104 120 C 112.837 120 120 112.837 120 104 L 120 56 C 120 47.163 112.837 40 104 40 Z M 104 104 L 56 104 L 56 56 L 104 56 L 104 104 Z M 200 40 L 152 40 C 143.163 40 136 47.163 136 56 L 136 104 C 136 112.837 143.163 120 152 120 L 200 120 C 208.837 120 216 112.837 216 104 L 216 56 C 216 47.163 208.837 40 200 40 Z M 200 104 L 152 104 L 152 56 L 200 56 L 200 104 Z M 104 136 L 56 136 C 47.163 136 40 143.163 40 152 L 40 200 C 40 208.837 47.163 216 56 216 L 104 216 C 112.837 216 120 208.837 120 200 L 120 152 C 120 143.163 112.837 136 104 136 Z M 104 200 L 56 200 L 56 152 L 104 152 L 104 200 Z M 200 136 L 152 136 C 143.163 136 136 143.163 136 152 L 136 200 C 136 208.837 143.163 216 152 216 L 200 216 C 208.837 216 216 208.837 216 200 L 216 152 C 216 143.163 208.837 136 200 136 Z M 200 200 L 152 200 L 152 152 L 200 152 L 200 200 Z"
  case .palette:
    return "M 200.77 53.89 C 181.407 34.716 155.25 23.972 128 24 L 126.93 24 C 69.911 24.587 23.997 70.978 24 128 C 24 171 50.58 207.06 93.36 222.17 C 103.151 225.622 114.008 224.109 122.483 218.113 C 130.958 212.117 135.997 202.382 136 192 C 136 183.163 143.163 176 152 176 L 198.21 176 C 213.166 176.072 226.152 165.717 229.41 151.12 C 231.198 143.247 232.067 135.193 232 127.12 C 231.794 99.517 220.548 73.146 200.77 53.89 Z M 213.77 147.6 C 212.133 154.871 205.663 160.027 198.21 160 L 152 160 C 134.327 160 120 174.327 120 192 C 119.992 197.186 117.472 202.046 113.238 205.04 C 109.004 208.035 103.582 208.791 98.69 207.07 C 62.49 194.3 40 164 40 128 C 39.997 79.752 78.845 40.499 127.09 40 L 127.99 40 C 176.222 40.187 215.39 79.022 215.99 127.25 C 216.05 134.095 215.318 140.923 213.81 147.6 Z M 140 76 C 140 82.627 134.627 88 128 88 C 121.373 88 116 82.627 116 76 C 116 69.373 121.373 64 128 64 C 134.627 64 140 69.373 140 76 Z M 96 100 C 96 106.627 90.627 112 84 112 C 77.373 112 72 106.627 72 100 C 72 93.373 77.373 88 84 88 C 90.627 88 96 93.373 96 100 Z M 96 156 C 96 162.627 90.627 168 84 168 C 77.373 168 72 162.627 72 156 C 72 149.373 77.373 144 84 144 C 90.627 144 96 149.373 96 156 Z M 184 100 C 184 106.627 178.627 112 172 112 C 165.373 112 160 106.627 160 100 C 160 93.373 165.373 88 172 88 C 178.627 88 184 93.373 184 100 Z"
  case .search:
    return "M 229.66 218.34 L 179.59 168.28 C 209.738 132.086 206.085 78.581 171.297 46.82 C 136.51 15.059 82.894 16.277 49.586 49.586 C 16.277 82.894 15.059 136.51 46.82 171.297 C 78.581 206.085 132.086 209.738 168.28 179.59 L 218.34 229.66 C 221.466 232.786 226.534 232.786 229.66 229.66 C 232.786 226.534 232.786 221.466 229.66 218.34 Z M 40 112 C 40 72.235 72.235 40 112 40 C 151.765 40 184 72.235 184 112 C 184 151.765 151.765 184 112 184 C 72.254 183.956 40.044 151.746 40 112 Z"
  case .bell:
    return "M 221.8 175.94 C 216.25 166.38 208 139.33 208 104 C 208 59.817 172.183 24 128 24 C 83.817 24 48 59.817 48 104 C 48 139.34 39.74 166.38 34.19 175.94 C 31.305 180.887 31.284 186.998 34.135 191.965 C 36.986 196.932 42.273 199.996 48 200 L 88.81 200 C 92.615 218.619 108.996 231.991 128 231.991 C 147.004 231.991 163.385 218.619 167.19 200 L 208 200 C 213.725 199.992 219.009 196.927 221.858 191.961 C 224.706 186.995 224.684 180.885 221.8 175.94 Z M 128 216 C 117.832 215.997 108.769 209.587 105.38 200 L 150.62 200 C 147.231 209.587 138.168 215.997 128 216 Z M 48 184 C 55.7 170.76 64 140.08 64 104 C 64 68.654 92.654 40 128 40 C 163.346 40 192 68.654 192 104 C 192 140.05 200.28 170.73 208 184 Z"
  case .sync:
    return "M 224 48 L 224 96 C 224 100.418 220.418 104 216 104 L 168 104 C 163.582 104 160 100.418 160 96 C 160 91.582 163.582 88 168 88 L 196.69 88 L 182.06 73.37 C 167.192 58.434 147.005 50.008 125.93 49.94 L 125.48 49.94 C 104.582 49.891 84.504 58.071 69.59 72.71 C 66.412 75.676 61.448 75.562 58.409 72.454 C 55.371 69.345 55.371 64.379 58.41 61.27 C 96.027 24.504 156.226 24.857 193.41 62.06 L 208 76.69 L 208 48 C 208 43.582 211.582 40 216 40 C 220.418 40 224 43.582 224 48 Z M 186.41 183.29 C 155.065 213.908 104.923 213.613 73.94 182.63 L 59.31 168 L 88 168 C 92.418 168 96 164.418 96 160 C 96 155.582 92.418 152 88 152 L 40 152 C 35.582 152 32 155.582 32 160 L 32 208 C 32 212.418 35.582 216 40 216 C 44.418 216 48 212.418 48 208 L 48 179.31 L 62.63 193.94 C 80.472 211.872 104.704 221.986 130 222.06 L 130.53 222.06 C 155.611 222.125 179.707 212.306 197.6 194.73 C 200.639 191.621 200.639 186.655 197.601 183.546 C 194.562 180.438 189.598 180.324 186.42 183.29 Z"
  case .sliders:
    return "M 40 88 L 73 88 C 76.625 102.159 89.384 112.063 104 112.063 C 118.616 112.063 131.375 102.159 135 88 L 216 88 C 220.418 88 224 84.418 224 80 C 224 75.582 220.418 72 216 72 L 135 72 C 131.375 57.841 118.616 47.937 104 47.937 C 89.384 47.937 76.625 57.841 73 72 L 40 72 C 35.582 72 32 75.582 32 80 C 32 84.418 35.582 88 40 88 Z M 104 64 C 112.837 64 120 71.163 120 80 C 120 88.837 112.837 96 104 96 C 95.163 96 88 88.837 88 80 C 88 71.163 95.163 64 104 64 Z M 216 168 L 199 168 C 195.375 153.841 182.616 143.937 168 143.937 C 153.384 143.937 140.625 153.841 137 168 L 40 168 C 35.582 168 32 171.582 32 176 C 32 180.418 35.582 184 40 184 L 137 184 C 140.625 198.159 153.384 208.063 168 208.063 C 182.616 208.063 195.375 198.159 199 184 L 216 184 C 220.418 184 224 180.418 224 176 C 224 171.582 220.418 168 216 168 Z M 168 192 C 159.163 192 152 184.837 152 176 C 152 167.163 159.163 160 168 160 C 176.837 160 184 167.163 184 176 C 184 184.837 176.837 192 168 192 Z"
  case .check:
    return "M 229.66 77.66 L 101.66 205.66 C 100.159 207.162 98.123 208.006 96 208.006 C 93.877 208.006 91.841 207.162 90.34 205.66 L 34.34 149.66 C 31.214 146.534 31.214 141.466 34.34 138.34 C 37.466 135.214 42.534 135.214 45.66 138.34 L 96 188.69 L 218.34 66.34 C 221.466 63.214 226.534 63.214 229.66 66.34 C 232.786 69.466 232.786 74.534 229.66 77.66 Z"
  case .checkCircle, .success:
    return "M 173.66 98.34 C 175.162 99.841 176.006 101.877 176.006 104 C 176.006 106.123 175.162 108.159 173.66 109.66 L 117.66 165.66 C 116.159 167.162 114.123 168.006 112 168.006 C 109.877 168.006 107.841 167.162 106.34 165.66 L 82.34 141.66 C 79.214 138.534 79.214 133.466 82.34 130.34 C 85.466 127.214 90.534 127.214 93.66 130.34 L 112 148.69 L 162.34 98.34 C 163.841 96.838 165.877 95.994 168 95.994 C 170.123 95.994 172.159 96.838 173.66 98.34 Z M 232 128 C 232 185.438 185.438 232 128 232 C 70.562 232 24 185.438 24 128 C 24 70.562 70.562 24 128 24 C 185.412 24.061 231.939 70.588 232 128 Z M 216 128 C 216 79.399 176.601 40 128 40 C 79.399 40 40 79.399 40 128 C 40 176.601 79.399 216 128 216 C 176.578 215.945 215.945 176.578 216 128 Z"
  case .info:
    return "M 128 24 C 70.562 24 24 70.562 24 128 C 24 185.438 70.562 232 128 232 C 185.438 232 232 185.438 232 128 C 231.939 70.588 185.412 24.061 128 24 Z M 128 216 C 79.399 216 40 176.601 40 128 C 40 79.399 79.399 40 128 40 C 176.601 40 216 79.399 216 128 C 215.945 176.578 176.578 215.945 128 216 Z M 144 176 C 144 180.418 140.418 184 136 184 C 127.163 184 120 176.837 120 168 L 120 128 C 115.582 128 112 124.418 112 120 C 112 115.582 115.582 112 120 112 C 128.837 112 136 119.163 136 128 L 136 168 C 140.418 168 144 171.582 144 176 Z M 112 84 C 112 77.373 117.373 72 124 72 C 130.627 72 136 77.373 136 84 C 136 90.627 130.627 96 124 96 C 117.373 96 112 90.627 112 84 Z"
  case .warning:
    return "M 236.8 188.09 L 149.35 36.22 C 144.903 28.649 136.78 23.999 128 23.999 C 119.22 23.999 111.097 28.649 106.65 36.22 L 19.2 188.09 C 14.919 195.417 14.919 204.483 19.2 211.81 C 23.592 219.431 31.754 224.091 40.55 224 L 215.45 224 C 224.239 224.084 232.391 219.425 236.78 211.81 C 241.067 204.486 241.075 195.421 236.8 188.09 Z M 222.93 203.8 C 221.378 206.448 218.519 208.053 215.45 208 L 40.55 208 C 37.481 208.053 34.622 206.448 33.07 203.8 C 31.664 201.419 31.664 198.461 33.07 196.08 L 120.52 44.21 C 122.102 41.577 124.949 39.967 128.02 39.967 C 131.091 39.967 133.938 41.577 135.52 44.21 L 222.97 196.08 C 224.364 198.468 224.349 201.426 222.93 203.8 Z M 120 144 L 120 104 C 120 99.582 123.582 96 128 96 C 132.418 96 136 99.582 136 104 L 136 144 C 136 148.418 132.418 152 128 152 C 123.582 152 120 148.418 120 144 Z M 140 180 C 140 186.627 134.627 192 128 192 C 121.373 192 116 186.627 116 180 C 116 173.373 121.373 168 128 168 C 134.627 168 140 173.373 140 180 Z"
  case .danger:
    return "M 165.66 101.66 L 139.31 128 L 165.66 154.34 C 168.786 157.466 168.786 162.534 165.66 165.66 C 162.534 168.786 157.466 168.786 154.34 165.66 L 128 139.31 L 101.66 165.66 C 98.534 168.786 93.466 168.786 90.34 165.66 C 87.214 162.534 87.214 157.466 90.34 154.34 L 116.69 128 L 90.34 101.66 C 87.214 98.534 87.214 93.466 90.34 90.34 C 93.466 87.214 98.534 87.214 101.66 90.34 L 128 116.69 L 154.34 90.34 C 157.466 87.214 162.534 87.214 165.66 90.34 C 168.786 93.466 168.786 98.534 165.66 101.66 Z M 232 128 C 232 185.438 185.438 232 128 232 C 70.562 232 24 185.438 24 128 C 24 70.562 70.562 24 128 24 C 185.412 24.061 231.939 70.588 232 128 Z M 216 128 C 216 79.399 176.601 40 128 40 C 79.399 40 40 79.399 40 128 C 40 176.601 79.399 216 128 216 C 176.578 215.945 215.945 176.578 216 128 Z"
  case .close:
    return "M 205.66 194.34 C 208.786 197.466 208.786 202.534 205.66 205.66 C 202.534 208.786 197.466 208.786 194.34 205.66 L 128 139.31 L 61.66 205.66 C 58.534 208.786 53.466 208.786 50.34 205.66 C 47.214 202.534 47.214 197.466 50.34 194.34 L 116.69 128 L 50.34 61.66 C 47.214 58.534 47.214 53.466 50.34 50.34 C 53.466 47.214 58.534 47.214 61.66 50.34 L 128 116.69 L 194.34 50.34 C 197.466 47.214 202.534 47.214 205.66 50.34 C 208.786 53.466 208.786 58.534 205.66 61.66 L 139.31 128 Z"
  case .chevronRight:
    return "M 181.66 133.66 L 101.66 213.66 C 98.534 216.786 93.466 216.786 90.34 213.66 C 87.214 210.534 87.214 205.466 90.34 202.34 L 164.69 128 L 90.34 53.66 C 87.214 50.534 87.214 45.466 90.34 42.34 C 93.466 39.214 98.534 39.214 101.66 42.34 L 181.66 122.34 C 183.162 123.841 184.006 125.877 184.006 128 C 184.006 130.123 183.162 132.159 181.66 133.66 Z"
  case .chevronLeft:
    return "M 165.66 202.34 C 168.786 205.466 168.786 210.534 165.66 213.66 C 162.534 216.786 157.466 216.786 154.34 213.66 L 74.34 133.66 C 72.838 132.159 71.994 130.123 71.994 128 C 71.994 125.877 72.838 123.841 74.34 122.34 L 154.34 42.34 C 157.466 39.214 162.534 39.214 165.66 42.34 C 168.786 45.466 168.786 50.534 165.66 53.66 L 91.31 128 Z"
  case .calendar:
    return "M 208 32 L 184 32 L 184 24 C 184 19.582 180.418 16 176 16 C 171.582 16 168 19.582 168 24 L 168 32 L 88 32 L 88 24 C 88 19.582 84.418 16 80 16 C 75.582 16 72 19.582 72 24 L 72 32 L 48 32 C 39.163 32 32 39.163 32 48 L 32 208 C 32 216.837 39.163 224 48 224 L 208 224 C 216.837 224 224 216.837 224 208 L 224 48 C 224 39.163 216.837 32 208 32 Z M 72 48 L 72 56 C 72 60.418 75.582 64 80 64 C 84.418 64 88 60.418 88 56 L 88 48 L 168 48 L 168 56 C 168 60.418 171.582 64 176 64 C 180.418 64 184 60.418 184 56 L 184 48 L 208 48 L 208 80 L 48 80 L 48 48 Z M 208 208 L 48 208 L 48 96 L 208 96 L 208 208 Z"
  case .checklist:
    return "M 224 48 L 224 208 C 224 216.837 216.837 224 208 224 L 136 224 C 131.582 224 128 220.418 128 216 C 128 211.582 131.582 208 136 208 L 208 208 L 208 48 L 48 48 L 48 144 C 48 148.418 44.418 152 40 152 C 35.582 152 32 148.418 32 144 L 32 48 C 32 39.163 39.163 32 48 32 L 208 32 C 216.837 32 224 39.163 224 48 Z M 125.66 154.34 C 124.159 152.838 122.123 151.994 120 151.994 C 117.877 151.994 115.841 152.838 114.34 154.34 L 64 204.69 L 45.66 186.34 C 42.534 183.214 37.466 183.214 34.34 186.34 C 31.214 189.466 31.214 194.534 34.34 197.66 L 58.34 221.66 C 59.841 223.162 61.877 224.006 64 224.006 C 66.123 224.006 68.159 223.162 69.66 221.66 L 125.66 165.66 C 127.162 164.159 128.006 162.123 128.006 160 C 128.006 157.877 127.162 155.841 125.66 154.34 Z"
  case .list:
    return "M 80 64 C 80 59.582 83.582 56 88 56 L 216 56 C 220.418 56 224 59.582 224 64 C 224 68.418 220.418 72 216 72 L 88 72 C 83.582 72 80 68.418 80 64 Z M 216 120 L 88 120 C 83.582 120 80 123.582 80 128 C 80 132.418 83.582 136 88 136 L 216 136 C 220.418 136 224 132.418 224 128 C 224 123.582 220.418 120 216 120 Z M 216 184 L 88 184 C 83.582 184 80 187.582 80 192 C 80 196.418 83.582 200 88 200 L 216 200 C 220.418 200 224 196.418 224 192 C 224 187.582 220.418 184 216 184 Z M 44 52 C 37.373 52 32 57.373 32 64 C 32 70.627 37.373 76 44 76 C 50.627 76 56 70.627 56 64 C 56 57.373 50.627 52 44 52 Z M 44 116 C 37.373 116 32 121.373 32 128 C 32 134.627 37.373 140 44 140 C 50.627 140 56 134.627 56 128 C 56 121.373 50.627 116 44 116 Z M 44 180 C 37.373 180 32 185.373 32 192 C 32 198.627 37.373 204 44 204 C 50.627 204 56 198.627 56 192 C 56 185.373 50.627 180 44 180 Z"
  case .star:
    return "M 239.18 97.26 C 237.135 90.973 231.51 86.531 224.92 86 L 165.92 81.24 L 143.14 26.15 C 140.62 20.01 134.641 16.001 128.005 16.001 C 121.369 16.001 115.39 20.01 112.87 26.15 L 90.11 81.23 L 31.08 86 C 24.48 86.558 18.855 91.01 16.819 97.309 C 14.783 103.609 16.737 110.506 21.77 114.78 L 66.71 153.67 L 53.15 211.79 C 51.637 218.234 54.113 224.962 59.439 228.885 C 64.764 232.809 71.933 233.173 77.63 229.81 L 128 198.71 L 178.37 229.81 C 184.067 233.173 191.236 232.809 196.561 228.885 C 201.887 224.962 204.363 218.234 202.85 211.79 L 189.29 153.67 L 234.23 114.78 C 239.257 110.503 241.213 103.575 239.18 97.26 Z M 177.26 142.85 C 173.443 146.153 171.756 151.31 172.9 156.22 L 186.6 215.05 L 136.12 183.86 C 131.14 180.78 124.86 180.78 119.88 183.86 L 69.4 215.05 L 83.1 156.22 C 84.244 151.31 82.557 146.153 78.74 142.85 L 33.41 103.63 L 92.95 98.81 C 97.997 98.404 102.419 95.21 104.35 90.53 L 128 33.36 L 151.65 90.53 C 153.581 95.21 158.003 98.404 163.05 98.81 L 222.59 103.63 Z"
  case .tag:
    return "M 243.31 136 L 144 36.69 C 141.01 33.676 136.936 31.986 132.69 32 L 40 32 C 35.582 32 32 35.582 32 40 L 32 132.69 C 31.986 136.936 33.676 141.01 36.69 144 L 136 243.31 C 139.001 246.311 143.071 247.998 147.315 247.998 C 151.559 247.998 155.629 246.311 158.63 243.31 L 243.31 158.63 C 246.311 155.629 247.998 151.559 247.998 147.315 C 247.998 143.071 246.311 139.001 243.31 136 Z M 147.31 232 L 48 132.69 L 48 48 L 132.69 48 L 232 147.31 Z M 96 84 C 96 90.627 90.627 96 84 96 C 77.373 96 72 90.627 72 84 C 72 77.373 77.373 72 84 72 C 90.627 72 96 77.373 96 84 Z"
  case .sun:
    return "M 120 40 L 120 16 C 120 11.582 123.582 8 128 8 C 132.418 8 136 11.582 136 16 L 136 40 C 136 44.418 132.418 48 128 48 C 123.582 48 120 44.418 120 40 Z M 192 128 C 192 163.346 163.346 192 128 192 C 92.654 192 64 163.346 64 128 C 64 92.654 92.654 64 128 64 C 163.346 64 192 92.654 192 128 Z M 176 128 C 176 101.49 154.51 80 128 80 C 101.49 80 80 101.49 80 128 C 80 154.51 101.49 176 128 176 C 154.51 176 176 154.51 176 128 Z M 48 128 C 48 123.582 44.418 120 40 120 L 16 120 C 11.582 120 8 123.582 8 128 C 8 132.418 11.582 136 16 136 L 40 136 C 44.418 136 48 132.418 48 128 Z M 128 208 C 123.582 208 120 211.582 120 216 L 120 240 C 120 244.418 123.582 248 128 248 C 132.418 248 136 244.418 136 240 L 136 216 C 136 211.582 132.418 208 128 208 Z M 240 120 L 216 120 C 211.582 120 208 123.582 208 128 C 208 132.418 211.582 136 216 136 L 240 136 C 244.418 136 248 132.418 248 128 C 248 123.582 244.418 120 240 120 Z"
  case .moon:
    return "M 233.54 142.23 C 231.449 140.134 228.371 139.365 225.54 140.23 C 194.459 149.626 160.729 141.16 137.769 118.201 C 114.81 95.241 106.344 61.511 115.74 30.43 C 116.612 27.597 115.847 24.515 113.751 22.419 C 111.655 20.323 108.573 19.558 105.74 20.43 C 84.65 26.89 66.135 39.838 52.83 57.43 C 29.097 88.94 25.234 131.166 42.856 166.459 C 60.478 201.752 96.552 224.037 136 224 C 158.563 224.07 180.527 216.734 198.52 203.12 C 216.112 189.815 229.06 171.3 235.52 150.21 C 236.382 147.388 235.621 144.321 233.54 142.23 Z M 188.9 190.34 C 153.866 216.728 104.748 213.289 73.733 182.276 C 42.718 151.263 39.275 102.146 65.66 67.11 C 73.974 56.131 84.723 47.23 97.06 41.11 C 96.357 46.042 96.003 51.018 96 56 C 96.061 113.412 142.588 159.939 200 160 C 204.992 159.998 209.978 159.644 214.92 158.94 C 208.794 171.279 199.887 182.028 188.9 190.34 Z"
  case .trash:
    return "M 216 48 L 176 48 L 176 40 C 176 26.745 165.255 16 152 16 L 104 16 C 90.745 16 80 26.745 80 40 L 80 48 L 40 48 C 35.582 48 32 51.582 32 56 C 32 60.418 35.582 64 40 64 L 48 64 L 48 208 C 48 216.837 55.163 224 64 224 L 192 224 C 200.837 224 208 216.837 208 208 L 208 64 L 216 64 C 220.418 64 224 60.418 224 56 C 224 51.582 220.418 48 216 48 Z M 96 40 C 96 35.582 99.582 32 104 32 L 152 32 C 156.418 32 160 35.582 160 40 L 160 48 L 96 48 Z M 192 208 L 64 208 L 64 64 L 192 64 Z M 112 104 L 112 168 C 112 172.418 108.418 176 104 176 C 99.582 176 96 172.418 96 168 L 96 104 C 96 99.582 99.582 96 104 96 C 108.418 96 112 99.582 112 104 Z M 160 104 L 160 168 C 160 172.418 156.418 176 152 176 C 147.582 176 144 172.418 144 168 L 144 104 C 144 99.582 147.582 96 152 96 C 156.418 96 160 99.582 160 104 Z"
  case .folder:
    return "M 216 72 L 131.31 72 L 104 44.69 C 101.01 41.676 96.936 39.986 92.69 40 L 40 40 C 31.163 40 24 47.163 24 56 L 24 200.62 C 24.011 209.11 30.89 215.989 39.38 216 L 216.89 216 C 225.23 215.989 231.989 209.23 232 200.89 L 232 88 C 232 79.163 224.837 72 216 72 Z M 40 56 L 92.69 56 L 108.69 72 L 40 72 Z M 216 200 L 40 200 L 40 88 L 216 88 Z"
  }
}

private func lucideSVGPath(for name: DazzMobileIconName) -> String {
  switch name {
  case .grid:
    return "M 4 3 L 9 3 C 9.552 3 10 3.448 10 4 L 10 9 C 10 9.552 9.552 10 9 10 L 4 10 C 3.448 10 3 9.552 3 9 L 3 4 C 3 3.448 3.448 3 4 3 Z M 15 3 L 20 3 C 20.552 3 21 3.448 21 4 L 21 9 C 21 9.552 20.552 10 20 10 L 15 10 C 14.448 10 14 9.552 14 9 L 14 4 C 14 3.448 14.448 3 15 3 Z M 15 14 L 20 14 C 20.552 14 21 14.448 21 15 L 21 20 C 21 20.552 20.552 21 20 21 L 15 21 C 14.448 21 14 20.552 14 20 L 14 15 C 14 14.448 14.448 14 15 14 Z M 4 14 L 9 14 C 9.552 14 10 14.448 10 15 L 10 20 C 10 20.552 9.552 21 9 21 L 4 21 C 3.448 21 3 20.552 3 20 L 3 15 C 3 14.448 3.448 14 4 14 Z"
  case .palette:
    return "M 12 22 C 6.477 22 2 17.523 2 12 C 2 6.477 6.477 2 12 2 C 17.523 2 22 6.029 22 11 C 22 13.761 19.761 16 17 16 L 14.75 16 C 14.087 16 13.481 16.375 13.185 16.967 C 12.888 17.56 12.952 18.27 13.35 18.8 L 13.65 19.2 C 14.048 19.73 14.112 20.44 13.815 21.033 C 13.519 21.625 12.913 22 12.25 22 Z M 14 6.5 C 14 6.776 13.776 7 13.5 7 C 13.224 7 13 6.776 13 6.5 C 13 6.224 13.224 6 13.5 6 C 13.776 6 14 6.224 14 6.5 Z M 18 10.5 C 18 10.776 17.776 11 17.5 11 C 17.224 11 17 10.776 17 10.5 C 17 10.224 17.224 10 17.5 10 C 17.776 10 18 10.224 18 10.5 Z M 7 12.5 C 7 12.776 6.776 13 6.5 13 C 6.224 13 6 12.776 6 12.5 C 6 12.224 6.224 12 6.5 12 C 6.776 12 7 12.224 7 12.5 Z M 9 7.5 C 9 7.776 8.776 8 8.5 8 C 8.224 8 8 7.776 8 7.5 C 8 7.224 8.224 7 8.5 7 C 8.776 7 9 7.224 9 7.5 Z"
  case .search:
    return "M 21 21 L 16.66 16.66 M 19 11 C 19 15.418 15.418 19 11 19 C 6.582 19 3 15.418 3 11 C 3 6.582 6.582 3 11 3 C 15.418 3 19 6.582 19 11 Z"
  case .bell:
    return "M 10.268 21 C 10.625 21.619 11.286 22 12 22 C 12.714 22 13.375 21.619 13.732 21 M 3.262 15.326 C 2.995 15.619 2.926 16.041 3.086 16.403 C 3.245 16.766 3.604 17 4 17 L 20 17 C 20.396 17 20.755 16.767 20.915 16.405 C 21.075 16.042 21.006 15.62 20.74 15.327 C 19.41 13.956 18 12.499 18 8 C 18 4.686 15.314 2 12 2 C 8.686 2 6 4.686 6 8 C 6 12.499 4.589 13.956 3.262 15.326"
  case .sync:
    return "M 3 12 C 3 7.029 7.029 3 12 3 C 14.516 3.009 16.931 3.991 18.74 5.74 L 21 8 M 21 3 L 21 8 L 16 8 M 21 12 C 21 16.971 16.971 21 12 21 C 9.484 20.991 7.069 20.009 5.26 18.26 L 3 16 M 8 16 L 3 16 L 3 21"
  case .sliders:
    return "M 10 5 L 3 5 M 12 19 L 3 19 M 14 3 L 14 7 M 16 17 L 16 21 M 21 12 L 12 12 M 21 19 L 16 19 M 21 5 L 14 5 M 8 10 L 8 14 M 8 12 L 3 12"
  case .check:
    return "M 20 6 L 9 17 L 4 12"
  case .checkCircle, .success:
    return "M 22 12 C 22 17.523 17.523 22 12 22 C 6.477 22 2 17.523 2 12 C 2 6.477 6.477 2 12 2 C 17.523 2 22 6.477 22 12 Z M 16 9 L 10.5 14.5 L 8 12"
  case .info:
    return "M 22 12 C 22 17.523 17.523 22 12 22 C 6.477 22 2 17.523 2 12 C 2 6.477 6.477 2 12 2 C 17.523 2 22 6.477 22 12 Z M 12 16 L 12 12 M 12 8 L 12.01 8"
  case .warning:
    return "M 21.73 18 L 13.73 4 C 13.375 3.373 12.71 2.986 11.99 2.986 C 11.27 2.986 10.605 3.373 10.25 4 L 2.25 18 C 1.891 18.622 1.893 19.388 2.254 20.008 C 2.616 20.628 3.282 21.006 4 21 L 20 21 C 20.714 20.999 21.374 20.618 21.731 19.999 C 22.087 19.38 22.087 18.618 21.73 18 M 12 9 L 12 13 M 12 17 L 12.01 17"
  case .danger:
    return "M 22 12 C 22 17.523 17.523 22 12 22 C 6.477 22 2 17.523 2 12 C 2 6.477 6.477 2 12 2 C 17.523 2 22 6.477 22 12 Z M 15 9 L 9 15 M 9 9 L 15 15"
  case .close:
    return "M 18 6 L 6 18 M 6 6 L 18 18"
  case .chevronRight:
    return "M 9 18 L 15 12 L 9 6"
  case .chevronLeft:
    return "M 15 18 L 9 12 L 15 6"
  case .calendar:
    return "M 8 2 L 8 5 M 16 2 L 16 5 M 5 3 L 19 3 C 20.105 3 21 3.895 21 5 L 21 19 C 21 20.105 20.105 21 19 21 L 5 21 C 3.895 21 3 20.105 3 19 L 3 5 C 3 3.895 3.895 3 5 3 Z M 3 9 L 21 9"
  case .checklist:
    return "M 13 5 L 21 5 M 13 12 L 21 12 M 13 19 L 21 19 M 3 17 L 5 19 L 9 15 M 3 7 L 5 9 L 9 5"
  case .list:
    return "M 3 5 L 3.01 5 M 3 12 L 3.01 12 M 3 19 L 3.01 19 M 8 5 L 21 5 M 8 12 L 21 12 M 8 19 L 21 19"
  case .star:
    return "M 11.525 2.295 C 11.614 2.114 11.798 2 12 2 C 12.202 2 12.386 2.114 12.475 2.295 L 14.785 6.974 C 15.093 7.599 15.69 8.033 16.38 8.134 L 21.546 8.89 C 21.746 8.919 21.912 9.059 21.974 9.251 C 22.036 9.442 21.984 9.653 21.84 9.794 L 18.104 13.432 C 17.603 13.919 17.375 14.622 17.493 15.31 L 18.375 20.45 C 18.41 20.65 18.329 20.852 18.165 20.971 C 18.001 21.09 17.783 21.105 17.604 21.01 L 12.986 18.582 C 12.368 18.257 11.631 18.257 11.013 18.582 L 6.396 21.01 C 6.217 21.105 6 21.089 5.836 20.97 C 5.673 20.851 5.591 20.649 5.626 20.45 L 6.507 15.311 C 6.625 14.622 6.397 13.919 5.896 13.432 L 2.16 9.795 C 2.014 9.654 1.962 9.443 2.024 9.25 C 2.087 9.058 2.253 8.917 2.454 8.889 L 7.619 8.134 C 8.31 8.034 8.907 7.6 9.216 6.974 Z"
  case .tag:
    return "M 12.586 2.586 C 12.211 2.211 11.702 2 11.172 2 L 4 2 C 2.895 2 2 2.895 2 4 L 2 11.172 C 2 11.702 2.211 12.211 2.586 12.586 L 11.29 21.29 C 12.236 22.23 13.764 22.23 14.71 21.29 L 21.29 14.71 C 22.23 13.764 22.23 12.236 21.29 11.29 Z M 8 7.5 C 8 7.776 7.776 8 7.5 8 C 7.224 8 7 7.776 7 7.5 C 7 7.224 7.224 7 7.5 7 C 7.776 7 8 7.224 8 7.5 Z"
  case .sun:
    return "M 16 12 C 16 14.209 14.209 16 12 16 C 9.791 16 8 14.209 8 12 C 8 9.791 9.791 8 12 8 C 14.209 8 16 9.791 16 12 Z M 12 2 L 12 4 M 12 20 L 12 22 M 4.93 4.93 L 6.34 6.34 M 17.66 17.66 L 19.07 19.07 M 2 12 L 4 12 M 20 12 L 22 12 M 6.34 17.66 L 4.93 19.07 M 19.07 4.93 L 17.66 6.34"
  case .moon:
    return "M 20.985 12.486 C 20.724 17.323 16.68 21.086 11.837 20.999 C 6.993 20.913 3.087 17.007 3 12.163 C 2.912 7.32 6.675 3.276 11.512 3.014 C 11.917 2.992 12.129 3.474 11.914 3.817 C 10.433 6.186 10.784 9.264 12.759 11.24 C 14.735 13.215 17.813 13.566 20.182 12.085 C 20.526 11.87 21.007 12.081 20.985 12.486"
  case .trash:
    return "M 10 11 L 10 17 M 14 11 L 14 17 M 19 6 L 19 20 C 19 21.105 18.105 22 17 22 L 7 22 C 5.895 22 5 21.105 5 20 L 5 6 M 3 6 L 21 6 M 8 6 L 8 4 C 8 2.895 8.895 2 10 2 L 14 2 C 15.105 2 16 2.895 16 4 L 16 6"
  case .folder:
    return "M 20 20 C 21.105 20 22 19.105 22 18 L 22 8 C 22 6.895 21.105 6 20 6 L 12.1 6 C 11.42 6.007 10.784 5.668 10.41 5.1 L 9.6 3.9 C 9.23 3.338 8.603 3 7.93 3 L 4 3 C 2.895 3 2 3.895 2 5 L 2 18 C 2 19.105 2.895 20 4 20 Z"
  }
}

/// Semantic emphasis roles for unified cross-platform mobile controls.
public enum DazzMobileTone: String, CaseIterable, Equatable, Hashable, Sendable {
  case neutral
  case accent
  case info
  case success
  case warning
  case danger
}

/// Semantic button roles mapped to each platform's native button styles.
public enum DazzMobileButtonRole: String, CaseIterable, Equatable, Hashable, Sendable {
  case filled
  case tonal
  case outlined
  case plain
  case destructive
}

/// Semantic typography roles mapped to Dynamic Type / Material / ArkUI text scales.
public enum DazzMobileTextRole: String, CaseIterable, Equatable, Hashable, Sendable {
  case title
  case headline
  case body
  case subheadline
  case caption
}

/// Resolve swatches in the active renderer so a preview matches the applied theme.
public enum DazzMobileCardAccent {
  case family(ThemeFamily)
  case tone(DazzMobileTone)
}

/// Semantic card elevation / outline variants.
public enum DazzMobileCardVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case elevated
  case filled
  case outlined
}

/// Horizontal alignment inside vertical stacks.
public enum DazzMobileAlignment: String, CaseIterable, Equatable, Hashable, Sendable {
  case leading
  case center
  case trailing
}

/// Linear or circular progress presentation.
public enum DazzMobileProgressStyle: String, CaseIterable, Equatable, Hashable, Sendable {
  case linear
  case circular
}

/// Modal sheet detent preference.
public enum DazzMobileSheetDetent: String, CaseIterable, Equatable, Hashable, Sendable {
  case medium
  case large
}

/// Keyboard return / IME action for single-line text inputs.
public enum DazzMobileSubmitAction: String, CaseIterable, Equatable, Hashable, Sendable {
  case done
  case next
  case search
  case send
}

/// Pure-Swift ISO-8601 (`YYYY-MM-DD`) <-> Unix epoch seconds conversion with zero Foundation dependency.
public enum DazzMobileDateCodec {
  /// Default fallback date (`2026-06-15`) in Unix epoch seconds (UTC midnight).
  public static let defaultEpochSeconds: Double = Double(daysFromCivil(year: 2026, month: 6, day: 15)) * 86_400.0

  /// Parse an ISO `YYYY-MM-DD` date string into UTC midnight Unix epoch seconds.
  public static func epochSeconds(fromISODate isoDate: String) -> Double {
    let parts = isoDate.split(separator: "-")
    guard parts.count == 3,
      let year = Int(parts[0]),
      let month = Int(parts[1]),
      let day = Int(parts[2]),
      (1...12).contains(month),
      (1...31).contains(day)
    else {
      return defaultEpochSeconds
    }
    return Double(daysFromCivil(year: year, month: month, day: day)) * 86_400.0
  }

  /// Format Unix epoch seconds into a UTC ISO `YYYY-MM-DD` string.
  public static func isoDate(fromEpochSeconds epochSeconds: Double) -> String {
    let wholeDays: Int
    if epochSeconds >= 0 {
      wholeDays = Int(epochSeconds / 86_400.0)
    } else {
      let truncated = Int(epochSeconds / 86_400.0)
      wholeDays = (Double(truncated) * 86_400.0 == epochSeconds) ? truncated : truncated - 1
    }
    let (year, month, day) = civilFromDays(wholeDays)
    return "\(pad4(year))-\(pad2(month))-\(pad2(day))"
  }

  private static func daysFromCivil(year: Int, month: Int, day: Int) -> Int {
    let y = year - (month <= 2 ? 1 : 0)
    let era = (y >= 0 ? y : y - 399) / 400
    let yoe = y - era * 400
    let doy = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146_097 + doe - 719_468
  }

  private static func civilFromDays(_ daysSinceEpoch: Int) -> (year: Int, month: Int, day: Int) {
    let z = daysSinceEpoch + 719_468
    let era = (z >= 0 ? z : z - 146_096) / 146_097
    let doe = z - era * 146_097
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365
    let y = yoe + era * 400
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    let mp = (5 * doy + 2) / 153
    let d = doy - (153 * mp + 2) / 5 + 1
    let m = mp + (mp < 10 ? 3 : -9)
    return (y + (m <= 2 ? 1 : 0), m, d)
  }

  private static func pad2(_ value: Int) -> String {
    value < 10 ? "0\(value)" : "\(value)"
  }

  private static func pad4(_ value: Int) -> String {
    if value >= 1000 { return "\(value)" }
    if value >= 100 { return "0\(value)" }
    if value >= 10 { return "00\(value)" }
    return "000\(max(0, value))"
  }
}

/// A single tab destination inside ``DazzMobileTabs``.
public struct DazzMobileTab {
  public let id: String
  public let title: String
  public let icon: DazzMobileIconName
  public let root: [DazzMobileNode]
  /// A detail screen whose onBack action clears the destination in the owning model.
  public let destination: DazzMobileNode?

  /// Native single-screen hosts render the visible page. SwiftUI retains the root below it.
  public var content: [DazzMobileNode] { destination.map { [$0] } ?? root }

  public init(
    id: String,
    title: String,
    icon: DazzMobileIconName,
    destination: DazzMobileNode? = nil,
    @DazzMobileBuilder content: () -> [DazzMobileNode]
  ) {
    self.id = id
    self.title = title
    self.icon = icon
    self.destination = destination
    self.root = content()
  }
}

/// Declarative cross-platform semantic UI tree rendered natively by SwiftUI,
/// Jetpack Compose Material 3 (`SwiftCompose`), and HarmonyOS ArkUI (`SwiftArkUI`).
public indirect enum DazzMobileNode {
  case themeScope(
    family: ThemeFamily,
    dark: Bool,
    variant: ThemeVariant,
    iconPack: DazzMobileIconPack,
    children: [DazzMobileNode]
  )
  case screen(
    title: String,
    showBack: Bool,
    onBack: (() -> Void)?,
    largeTitle: Bool,
    toastMessage: String?,
    toastRevision: Int,
    children: [DazzMobileNode]
  )
  case tabs(selectedIndex: Int, onSelect: (Int) -> Void, tabs: [DazzMobileTab])
  case list(spacing: Double, scrollKey: String? = nil, children: [DazzMobileNode])
  case section(header: String?, footer: String?, children: [DazzMobileNode])
  case listItem(
    title: String,
    subtitle: String?,
    leadingIcon: DazzMobileIconName?,
    trailingText: String?,
    trailingBadge: String?,
    onTap: (() -> Void)?
  )
  case column(spacing: Double, alignment: DazzMobileAlignment, children: [DazzMobileNode])
  case row(spacing: Double, children: [DazzMobileNode])
  case flow(horizontalSpacing: Double, verticalSpacing: Double, children: [DazzMobileNode])
  case spacer(width: Double?, height: Double?)
  case text(
    text: String,
    role: DazzMobileTextRole,
    tone: DazzMobileTone?,
    maxLines: Int?
  )
  case card(
    variant: DazzMobileCardVariant,
    selected: Bool,
    accent: DazzMobileCardAccent?,
    onTap: (() -> Void)?,
    children: [DazzMobileNode]
  )
  case divider
  case button(
    label: String,
    role: DazzMobileButtonRole,
    enabled: Bool,
    onTap: () -> Void
  )
  case actionMenu(label: String, items: [String], contextual: Bool, enabled: Bool, onSelect: (Int) -> Void)
  case infoPopover(label: String, message: String, enabled: Bool)
  case webLink(label: String, url: String, share: Bool, enabled: Bool)
  case stepper(label: String, value: Int, range: ClosedRange<Int>, enabled: Bool, onChange: (Int) -> Void)
  case colorPicker(label: String, color: UInt32, enabled: Bool, onChange: (UInt32) -> Void)
  case disclosure(label: String, expanded: Bool, enabled: Bool, onChange: (Bool) -> Void, children: [DazzMobileNode])
  case toggleSwitch(
    label: String,
    isOn: Bool,
    enabled: Bool,
    onChange: (Bool) -> Void
  )
  case checkbox(
    label: String,
    isChecked: Bool,
    enabled: Bool,
    onChange: (Bool) -> Void
  )
  case slider(
    label: String?,
    value: Double,
    min: Double,
    max: Double,
    steps: Int,
    enabled: Bool,
    onChange: (Double) -> Void
  )
  case textEditor(
    label: String,
    value: String,
    enabled: Bool,
    onFocusChange: ((Bool) -> Void)?,
    onChange: (String) -> Void
  )
  case textField(
    label: String?,
    value: String,
    placeholder: String,
    isSecure: Bool,
    errorText: String?,
    supportingText: String?,
    enabled: Bool,
    submitAction: DazzMobileSubmitAction,
    onChange: (String) -> Void,
    onSubmit: (() -> Void)?
  )
  case searchField(
    query: String,
    placeholder: String,
    enabled: Bool,
    onQueryChange: (String) -> Void,
    onSubmit: ((String) -> Void)?
  )
  case segmented(
    options: [String],
    selectedIndex: Int,
    onSelect: (Int) -> Void
  )
  case chip(
    label: String,
    selected: Bool,
    enabled: Bool,
    icon: DazzMobileIconName?,
    onTap: () -> Void
  )
  case badge(
    text: String,
    tone: DazzMobileTone,
    containerColor: UInt32?,
    contentColor: UInt32?
  )
  case progress(
    value: Double?,
    total: Double,
    label: String?,
    style: DazzMobileProgressStyle,
    tone: DazzMobileTone
  )
  case radioGroup(
    label: String?,
    options: [String],
    selectedIndex: Int,
    enabled: Bool,
    onSelect: (Int) -> Void
  )
  case select(
    label: String,
    options: [String],
    selectedIndex: Int,
    enabled: Bool,
    isExpanded: Bool,
    onExpandedChange: ((Bool) -> Void)?,
    onSelect: (Int) -> Void
  )
  case datePicker(
    label: String,
    isoDate: String,
    compact: Bool = false,
    enabled: Bool,
    onChange: (String) -> Void
  )
  case pullToRefresh(
    isRefreshing: Bool,
    onRefresh: () -> Void,
    children: [DazzMobileNode]
  )
  case swipeRow(
    startLabel: String?,
    endLabel: String?,
    onStart: (() -> Void)?,
    onEnd: (() -> Void)?,
    children: [DazzMobileNode]
  )
  case grid(
    columns: Int,
    spacing: Double,
    children: [DazzMobileNode]
  )
  case adaptiveGrid(
    minColumnWidth: Double,
    spacing: Double,
    children: [DazzMobileNode]
  )
  case sheet(
    isPresented: Bool,
    presentationToken: Int,
    title: String?,
    detent: DazzMobileSheetDetent,
    onDismiss: () -> Void,
    children: [DazzMobileNode]
  )
  case alert(
    isPresented: Bool,
    presentationToken: Int,
    title: String,
    message: String,
    confirmLabel: String,
    dismissLabel: String?,
    isDestructive: Bool,
    onConfirm: () -> Void,
    onDismiss: () -> Void
  )
  case actionSheet(
    isPresented: Bool,
    presentationToken: Int,
    title: String?,
    message: String,
    items: [String],
    destructiveIndex: Int,
    cancelLabel: String,
    onSelect: (Int) -> Void,
    onDismiss: () -> Void
  )
  case icon(
    name: DazzMobileIconName,
    size: Double,
    tone: DazzMobileTone?,
    description: String?
  )
  case group([DazzMobileNode])
}

public extension DazzMobileNode {
  /// Whether this node is a modal presentation overlay (sheet, alert, or action sheet).
  var isModalPresentation: Bool {
    switch self {
    case .sheet, .alert, .actionSheet:
      return true
    default:
      return false
    }
  }

  /// Flatten all descendant nodes (depth-first, pre-order) for inspection and tests.
  func flattenedNodes() -> [DazzMobileNode] {
    var result: [DazzMobileNode] = [self]
    switch self {
    case .themeScope(_, _, _, _, let children),
      .screen(_, _, _, _, _, _, let children),
      .list(_, _, let children),
      .section(_, _, let children),
      .column(_, _, let children),
      .row(_, let children),
      .flow(_, _, let children),
      .card(_, _, _, _, let children),
      .grid(_, _, let children),
      .adaptiveGrid(_, _, let children),
      .pullToRefresh(_, _, let children),
      .swipeRow(_, _, _, _, let children),
      .disclosure(_, _, _, _, let children),
      .sheet(_, _, _, _, _, let children),
      .group(let children):
      for child in children {
        result.append(contentsOf: child.flattenedNodes())
      }
    case .tabs(_, _, let tabs):
      for tab in tabs {
        for child in tab.content {
          result.append(contentsOf: child.flattenedNodes())
        }
      }
    default:
      break
    }
    return result
  }
}

/// Result builder for composing ``DazzMobileNode`` trees declaratively.
@resultBuilder
public enum DazzMobileBuilder {
  public static func buildExpression(_ expression: DazzMobileNode) -> [DazzMobileNode] {
    [expression]
  }

  public static func buildExpression(_ expression: [DazzMobileNode]) -> [DazzMobileNode] {
    expression
  }

  public static func buildBlock(_ components: [DazzMobileNode]...) -> [DazzMobileNode] {
    components.flatMap { $0 }
  }

  public static func buildOptional(_ component: [DazzMobileNode]?) -> [DazzMobileNode] {
    component ?? []
  }

  public static func buildEither(first component: [DazzMobileNode]) -> [DazzMobileNode] {
    component
  }

  public static func buildEither(second component: [DazzMobileNode]) -> [DazzMobileNode] {
    component
  }

  public static func buildArray(_ components: [[DazzMobileNode]]) -> [DazzMobileNode] {
    components.flatMap { $0 }
  }
}

/// Result builder for composing ``DazzMobileTab`` lists inside ``DazzMobileTabs``.
@resultBuilder
public enum DazzMobileTabBuilder {
  public static func buildExpression(_ expression: DazzMobileTab) -> [DazzMobileTab] {
    [expression]
  }

  public static func buildBlock(_ components: [DazzMobileTab]...) -> [DazzMobileTab] {
    components.flatMap { $0 }
  }

  public static func buildOptional(_ component: [DazzMobileTab]?) -> [DazzMobileTab] {
    component ?? []
  }

  public static func buildEither(first component: [DazzMobileTab]) -> [DazzMobileTab] {
    component
  }

  public static func buildEither(second component: [DazzMobileTab]) -> [DazzMobileTab] {
    component
  }

  public static func buildArray(_ components: [[DazzMobileTab]]) -> [DazzMobileTab] {
    components.flatMap { $0 }
  }
}

// MARK: - Declarative DSL Constructors

/// Install a `ds`-generated theme family, appearance, variant, and icon pack on a subtree.
public func DazzMobileThemeScope(
  family: ThemeFamily,
  dark: Bool,
  variant: ThemeVariant = .tinted,
  iconPack: DazzMobileIconPack = .phosphor,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .themeScope(
    family: family,
    dark: dark,
    variant: variant,
    iconPack: iconPack,
    children: content()
  )
}

public func DazzMobileScreen(
  title: String,
  showBack: Bool = false,
  onBack: (() -> Void)? = nil,
  largeTitle: Bool = true,
  toastMessage: String? = nil,
  toastRevision: Int = 0,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .screen(
    title: title,
    showBack: showBack,
    onBack: onBack,
    largeTitle: largeTitle,
    toastMessage: toastMessage,
    toastRevision: toastRevision,
    children: content()
  )
}

public func DazzMobileNavigationPage(
  title: String,
  showBack: Bool = false,
  onBack: (() -> Void)? = nil,
  largeTitle: Bool = true,
  toastMessage: String? = nil,
  toastRevision: Int = 0,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .screen(
    title: title,
    showBack: showBack,
    onBack: onBack,
    largeTitle: largeTitle,
    toastMessage: toastMessage,
    toastRevision: toastRevision,
    children: content()
  )
}

public func DazzMobileTabs(
  selectedIndex: Int,
  onSelect: @escaping (Int) -> Void,
  @DazzMobileTabBuilder tabs: () -> [DazzMobileTab]
) -> DazzMobileNode {
  .tabs(selectedIndex: selectedIndex, onSelect: onSelect, tabs: tabs())
}

/// Give each restorable page a stable scrollKey unique within the session.
public func DazzMobileList(
  spacing: Double = 12,
  scrollKey: String? = nil,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .list(spacing: spacing, scrollKey: scrollKey, children: content())
}

public func DazzMobileSection(
  header: String? = nil,
  footer: String? = nil,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .section(header: header, footer: footer, children: content())
}

public func DazzMobileListItem(
  title: String,
  subtitle: String? = nil,
  leadingIcon: DazzMobileIconName? = nil,
  trailingText: String? = nil,
  trailingBadge: String? = nil,
  onTap: (() -> Void)? = nil
) -> DazzMobileNode {
  .listItem(
    title: title,
    subtitle: subtitle,
    leadingIcon: leadingIcon,
    trailingText: trailingText,
    trailingBadge: trailingBadge,
    onTap: onTap
  )
}

public func DazzMobileColumn(
  spacing: Double = 8,
  alignment: DazzMobileAlignment = .leading,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .column(spacing: spacing, alignment: alignment, children: content())
}

public func DazzMobileRow(
  spacing: Double = 8,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .row(spacing: spacing, children: content())
}

/// Places children in source order, wrapping onto a new line when space runs out.
public func DazzMobileFlow(
  horizontalSpacing: Double = 8,
  verticalSpacing: Double = 8,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .flow(horizontalSpacing: max(0, horizontalSpacing),
        verticalSpacing: max(0, verticalSpacing), children: content())
}

public func DazzMobileSpacer(
  width: Double? = nil,
  height: Double? = nil
) -> DazzMobileNode {
  .spacer(width: width, height: height)
}

public func DazzMobileText(
  _ text: String,
  role: DazzMobileTextRole = .body,
  tone: DazzMobileTone? = nil,
  maxLines: Int? = nil
) -> DazzMobileNode {
  .text(text: text, role: role, tone: tone, maxLines: maxLines)
}

public func DazzMobileCard(
  variant: DazzMobileCardVariant = .outlined,
  selected: Bool = false,
  accent: DazzMobileCardAccent? = nil,
  onTap: (() -> Void)? = nil,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .card(
    variant: variant,
    selected: selected,
    accent: accent,
    onTap: onTap,
    children: content()
  )
}

public func DazzMobileDivider() -> DazzMobileNode {
  .divider
}

public func DazzMobileButton(
  _ label: String,
  role: DazzMobileButtonRole = .filled,
  enabled: Bool = true,
  onTap: @escaping () -> Void
) -> DazzMobileNode {
  .button(label: label, role: role, enabled: enabled, onTap: onTap)
}

public func DazzMobileActionMenu(
  _ label: String, items: [String], contextual: Bool = false, enabled: Bool = true,
  onSelect: @escaping (Int) -> Void
) -> DazzMobileNode {
  .actionMenu(label: label, items: items, contextual: contextual, enabled: enabled && !items.isEmpty) { index in
    if enabled && items.indices.contains(index) { onSelect(index) }
  }
}

public func DazzMobileInfoPopover(
  _ label: String, message: String, enabled: Bool = true
) -> DazzMobileNode {
  .infoPopover(label: label, message: message, enabled: enabled)
}

/// Open an HTTPS URL or offer it to the system share sheet.
public func DazzMobileWebLink(
  _ label: String, url: String, share: Bool = false, enabled: Bool = true
) -> DazzMobileNode {
  .webLink(label: label, url: url, share: share, enabled: enabled)
}

public func DazzMobileStepper(
  _ label: String, value: Int, in range: ClosedRange<Int>, enabled: Bool = true,
  onChange: @escaping (Int) -> Void
) -> DazzMobileNode {
  let current = min(max(value, range.lowerBound), range.upperBound)
  return .stepper(label: label, value: current, range: range, enabled: enabled) { next in
    if enabled && next != current && range.contains(next) { onChange(next) }
  }
}

/// Opaque sRGB, stored as 0xFFRRGGBB.
public func DazzMobileColorPicker(
  _ label: String, color: UInt32, enabled: Bool = true, onChange: @escaping (UInt32) -> Void
) -> DazzMobileNode {
  let opaque = color | 0xFF000000
  return .colorPicker(label: label, color: opaque, enabled: enabled) { next in
    let rgb = next | 0xFF000000
    if enabled && rgb != opaque { onChange(rgb) }
  }
}

public func DazzMobileDisclosure(
  _ label: String, expanded: Bool, enabled: Bool = true, onChange: @escaping (Bool) -> Void,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .disclosure(label: label, expanded: expanded, enabled: enabled, onChange: { next in
    if enabled && next != expanded { onChange(next) }
  }, children: content())
}

public func DazzMobileSwitch(
  _ label: String,
  isOn: Bool,
  enabled: Bool = true,
  onChange: @escaping (Bool) -> Void
) -> DazzMobileNode {
  .toggleSwitch(label: label, isOn: isOn, enabled: enabled, onChange: onChange)
}

public func DazzMobileCheckbox(
  _ label: String,
  isChecked: Bool,
  enabled: Bool = true,
  onChange: @escaping (Bool) -> Void
) -> DazzMobileNode {
  .checkbox(label: label, isChecked: isChecked, enabled: enabled, onChange: onChange)
}

public func DazzMobileSlider(
  _ label: String? = nil,
  value: Double,
  min: Double = 0,
  max: Double = 1,
  steps: Int = 0,
  enabled: Bool = true,
  onChange: @escaping (Double) -> Void
) -> DazzMobileNode {
  .slider(
    label: label,
    value: value,
    min: min,
    max: max,
    steps: steps,
    enabled: enabled,
    onChange: onChange
  )
}

public func DazzMobileSlider(
  value: Double,
  range: ClosedRange<Double>,
  label: String? = nil,
  steps: Int = 0,
  enabled: Bool = true,
  onChange: @escaping (Double) -> Void
) -> DazzMobileNode {
  .slider(
    label: label,
    value: value,
    min: range.lowerBound,
    max: range.upperBound,
    steps: steps,
    enabled: enabled,
    onChange: onChange
  )
}

/// A native multiline editor. Return inserts a newline and focus changes are separate events.
public func DazzMobileTextEditor(
  _ label: String,
  value: String,
  enabled: Bool = true,
  onFocusChange: ((Bool) -> Void)? = nil,
  onChange: @escaping (String) -> Void
) -> DazzMobileNode {
  .textEditor(label: label, value: value, enabled: enabled,
              onFocusChange: onFocusChange, onChange: onChange)
}

public func DazzMobileTextField(
  _ label: String? = nil,
  value: String,
  placeholder: String = "",
  isSecure: Bool = false,
  errorText: String? = nil,
  supportingText: String? = nil,
  enabled: Bool = true,
  submitAction: DazzMobileSubmitAction = .done,
  onSubmit: (() -> Void)? = nil,
  onChange: @escaping (String) -> Void
) -> DazzMobileNode {
  .textField(
    label: label,
    value: value,
    placeholder: placeholder,
    isSecure: isSecure,
    errorText: errorText,
    supportingText: supportingText,
    enabled: enabled,
    submitAction: submitAction,
    onChange: onChange,
    onSubmit: onSubmit
  )
}

public func DazzMobileTextInput(
  _ label: String? = nil,
  value: String,
  placeholder: String = "",
  isSecure: Bool = false,
  errorText: String? = nil,
  supportingText: String? = nil,
  enabled: Bool = true,
  submitAction: DazzMobileSubmitAction = .done,
  onSubmit: (() -> Void)? = nil,
  onChange: @escaping (String) -> Void
) -> DazzMobileNode {
  .textField(
    label: label,
    value: value,
    placeholder: placeholder,
    isSecure: isSecure,
    errorText: errorText,
    supportingText: supportingText,
    enabled: enabled,
    submitAction: submitAction,
    onChange: onChange,
    onSubmit: onSubmit
  )
}

public func DazzMobileSearchField(
  query: String,
  placeholder: String = "Search",
  enabled: Bool = true,
  onQueryChange: @escaping (String) -> Void,
  onSubmit: ((String) -> Void)? = nil
) -> DazzMobileNode {
  .searchField(
    query: query,
    placeholder: placeholder,
    enabled: enabled,
    onQueryChange: onQueryChange,
    onSubmit: onSubmit
  )
}

public func DazzMobileSegmented(
  options: [String],
  selectedIndex: Int,
  onSelect: @escaping (Int) -> Void
) -> DazzMobileNode {
  .segmented(options: options, selectedIndex: selectedIndex, onSelect: onSelect)
}

public func DazzMobileChip(
  _ label: String,
  selected: Bool,
  enabled: Bool = true,
  icon: DazzMobileIconName? = nil,
  onTap: @escaping () -> Void
) -> DazzMobileNode {
  .chip(label: label, selected: selected, enabled: enabled, icon: icon, onTap: onTap)
}

public func DazzMobileBadge(
  _ text: String,
  tone: DazzMobileTone = .accent,
  containerColor: UInt32? = nil,
  contentColor: UInt32? = nil
) -> DazzMobileNode {
  .badge(
    text: text,
    tone: tone,
    containerColor: containerColor,
    contentColor: contentColor
  )
}

public func DazzMobileProgress(
  value: Double? = nil,
  total: Double = 1.0,
  label: String? = nil,
  style: DazzMobileProgressStyle? = nil,
  tone: DazzMobileTone = .accent
) -> DazzMobileNode {
  let resolvedStyle = style ?? (value == nil ? .circular : .linear)
  return .progress(value: value, total: total, label: label, style: resolvedStyle, tone: tone)
}

public func DazzMobileRadioGroup(
  _ label: String? = nil,
  options: [String],
  selectedIndex: Int,
  enabled: Bool = true,
  onSelect: @escaping (Int) -> Void
) -> DazzMobileNode {
  .radioGroup(
    label: label,
    options: options,
    selectedIndex: selectedIndex,
    enabled: enabled,
    onSelect: onSelect
  )
}

public func DazzMobileSelect(
  label: String,
  options: [String],
  selectedIndex: Int,
  enabled: Bool = true,
  isExpanded: Bool = false,
  onExpandedChange: ((Bool) -> Void)? = nil,
  onSelect: @escaping (Int) -> Void
) -> DazzMobileNode {
  .select(
    label: label,
    options: options,
    selectedIndex: selectedIndex,
    enabled: enabled,
    isExpanded: isExpanded,
    onExpandedChange: onExpandedChange,
    onSelect: onSelect
  )
}

/// In compact mode, open the system picker from a labelled date instead of embedding it.
public func DazzMobileDatePicker(
  label: String,
  isoDate: String,
  compact: Bool = false,
  enabled: Bool = true,
  onChange: @escaping (String) -> Void
) -> DazzMobileNode {
  .datePicker(label: label, isoDate: isoDate, compact: compact, enabled: enabled, onChange: onChange)
}

public func DazzMobilePullToRefresh(
  isRefreshing: Bool,
  onRefresh: @escaping () -> Void,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .pullToRefresh(isRefreshing: isRefreshing, onRefresh: onRefresh, children: content())
}

public func DazzMobileSwipeRow(
  startLabel: String? = nil,
  endLabel: String? = nil,
  onStart: (() -> Void)? = nil,
  onEnd: (() -> Void)? = nil,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .swipeRow(
    startLabel: startLabel,
    endLabel: endLabel,
    onStart: onStart,
    onEnd: onEnd,
    children: content()
  )
}

public func DazzMobileGrid(
  columns: Int = 2,
  spacing: Double = 12,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .grid(columns: columns, spacing: spacing, children: content())
}

public func DazzMobileAdaptiveGrid(
  minColumnWidth: Double = 160,
  spacing: Double = 12,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .adaptiveGrid(minColumnWidth: minColumnWidth, spacing: spacing, children: content())
}

public func DazzMobileSheet(
  isPresented: Bool,
  presentationToken: Int = 0,
  title: String? = nil,
  detent: DazzMobileSheetDetent = .medium,
  onDismiss: @escaping () -> Void,
  @DazzMobileBuilder content: () -> [DazzMobileNode]
) -> DazzMobileNode {
  .sheet(
    isPresented: isPresented,
    presentationToken: presentationToken,
    title: title,
    detent: detent,
    onDismiss: onDismiss,
    children: content()
  )
}

public func DazzMobileAlert(
  isPresented: Bool,
  presentationToken: Int = 0,
  title: String,
  message: String,
  confirmLabel: String = "OK",
  dismissLabel: String? = nil,
  isDestructive: Bool = false,
  onConfirm: @escaping () -> Void,
  onDismiss: @escaping () -> Void
) -> DazzMobileNode {
  .alert(
    isPresented: isPresented,
    presentationToken: presentationToken,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    dismissLabel: dismissLabel,
    isDestructive: isDestructive,
    onConfirm: onConfirm,
    onDismiss: onDismiss
  )
}

public func DazzMobileActionSheet(
  isPresented: Bool,
  presentationToken: Int = 0,
  title: String? = nil,
  message: String = "",
  items: [String],
  destructiveIndex: Int = -1,
  cancelLabel: String = "Cancel",
  onSelect: @escaping (Int) -> Void,
  onDismiss: @escaping () -> Void
) -> DazzMobileNode {
  .actionSheet(
    isPresented: isPresented,
    presentationToken: presentationToken,
    title: title,
    message: message,
    items: items,
    destructiveIndex: destructiveIndex,
    cancelLabel: cancelLabel,
    onSelect: onSelect,
    onDismiss: onDismiss
  )
}

public func DazzMobileIcon(
  _ name: DazzMobileIconName,
  size: Double = 20,
  tone: DazzMobileTone? = nil,
  description: String? = nil
) -> DazzMobileNode {
  .icon(name: name, size: size, tone: tone, description: description)
}

/// Resolve selections at render time without mutating the caller's model.
struct MobilePickerSelection {
  let index: Int?
  let select: (Int) -> Void

  init(count: Int, selected: Int, enabled: Bool = true, onSelect: @escaping (Int) -> Void) {
    let current = count > 0 ? min(max(0, selected), count - 1) : nil
    index = current
    select = { next in
      guard enabled, next >= 0, next < count, next != current else { return }
      onSelect(next)
    }
  }
}

/// The DSL counts intervals. Compose counts positions between the endpoints.
struct MobileSliderScale {
  let lower: Double
  let upper: Double
  let intervals: Int
  let value: Double
  let enabled: Bool
  let change: (Double) -> Void

  var step: Double { (upper - lower) / Double(intervals > 0 ? intervals : 100) }

  init(value: Double, min lower: Double, max upper: Double, steps: Int, enabled: Bool,
       onChange: @escaping (Double) -> Void) {
    self.lower = lower
    self.upper = upper > lower ? upper : lower + 1
    self.enabled = enabled && upper > lower
    intervals = max(0, steps)
    let current = min(max(value, lower), self.upper)
    self.value = current
    change = { next in
      guard enabled, upper > lower, next.isFinite else { return }
      var result = min(max(next, lower), upper)
      if steps > 0 {
        let step = (upper - lower) / Double(steps)
        result = min(upper, lower + ((result - lower) / step).rounded() * step)
      }
      if result != current { onChange(result) }
    }
  }
}
