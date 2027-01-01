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

  /// Extracts normalized sRGB RGBA components in `0...1` for the active
  /// system appearance.
  public var srgbComponents: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
    srgbComponents(in: nil)
  }

  /// Extracts normalized sRGB RGBA components in `0...1`, resolving dynamic
  /// colours against `scheme` when provided (or the current system appearance
  /// when `nil`).
  public func srgbComponents(
    in scheme: ColorScheme? = nil
  ) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
    if let native = ColorMathCache.shared.nativeColor(for: self) {
      return (
        CGFloat(native.r) / 255,
        CGFloat(native.g) / 255,
        CGFloat(native.b) / 255,
        CGFloat(native.a) / 255
      )
    }
    return resolvedComponents(in: scheme)
  }

  var srgbBytes: NativeColor { srgbBytes(in: nil) }

  func srgbBytes(in scheme: ColorScheme?) -> NativeColor {
    if let native = ColorMathCache.shared.nativeColor(for: self) { return native }
    func byte(_ value: CGFloat) -> UInt8 {
      UInt8((min(1, max(0, value)) * 255).rounded())
    }
    let c = srgbComponents(in: scheme)
    return .init(r: byte(c.r), g: byte(c.g), b: byte(c.b), a: byte(c.a))
  }
}
