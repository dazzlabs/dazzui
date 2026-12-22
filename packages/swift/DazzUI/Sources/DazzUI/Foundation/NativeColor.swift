import NativeAPI
import SwiftUI

/// Both palette files and the picker require full RGB or RGBA. NativeAPI also
/// accepts shorthand and returns transparent on failure, so validate first.
func parseRGBHex(_ text: String, allowAlpha: Bool = true) -> NativeAPI.Color? {
  let digits = text.dropFirst(text.first == "#" ? 1 : 0)
  guard digits.utf8.count == 6 || (allowAlpha && digits.utf8.count == 8),
    digits.allSatisfy({ $0.isASCII && $0.isHexDigit })
  else { return nil }
  return .fromHex(text)
}

extension SwiftUI.Color {
  var srgbBytes: NativeAPI.Color {
    func byte(_ value: CGFloat) -> UInt8 {
      UInt8((min(1, max(0, value)) * 255).rounded())
    }
    let c = srgbComponents
    return .init(r: byte(c.r), g: byte(c.g), b: byte(c.b), a: byte(c.a))
  }
}
