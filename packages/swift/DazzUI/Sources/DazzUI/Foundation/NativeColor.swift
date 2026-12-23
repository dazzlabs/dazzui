import NativeAPI
import SwiftUI

typealias NativeColor = NativeAPI.Color

/// Both palette files and the picker require full RGB or RGBA. NativeAPI also
/// accepts shorthand and returns transparent on failure, so validate first.
func parseRGBHex(_ text: String, allowAlpha: Bool = true) -> NativeColor? {
  let digits = text.dropFirst(text.first == "#" ? 1 : 0)
  guard digits.utf8.count == 6 || (allowAlpha && digits.utf8.count == 8),
    digits.allSatisfy({ $0.isASCII && $0.isHexDigit })
  else { return nil }
  return .fromHex(text)
}

extension SwiftUI.Color {
  /// Packed AARRGGBB as emitted by the theme generator.
  public init(argb: UInt32) {
    self.init(native: NativeColor(
      r: UInt8(truncatingIfNeeded: argb >> 16),
      g: UInt8(truncatingIfNeeded: argb >> 8),
      b: UInt8(truncatingIfNeeded: argb),
      a: UInt8(truncatingIfNeeded: argb >> 24)))
  }

  init(native: NativeColor) {
    self.init(.sRGB, red: Double(native.r) / 255, green: Double(native.g) / 255,
              blue: Double(native.b) / 255, opacity: Double(native.a) / 255)
    ColorMathCache.shared.store(native, for: self)
  }

  var srgbBytes: NativeColor { srgbBytes(in: nil) }

  func srgbBytes(in scheme: ColorScheme?) -> NativeColor {
    if let native = ColorMathCache.shared.nativeColor(for: self) { return native }
    func byte(_ value: CGFloat) -> UInt8 {
      UInt8((min(1, max(0, value)) * 255).rounded())
    }
    let c = resolvedComponents(in: scheme)
    return .init(r: byte(c.r), g: byte(c.g), b: byte(c.b), a: byte(c.a))
  }
}
