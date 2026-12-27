/// Opaque sRGB color picker (`0xFFRRGGBB`).
/// Uses the native system color picker on Apple platforms and RGB channel sliders on Compose and ArkUI.
public struct MobileColorPicker {
  let title: String
  @Binding var selection: UInt32

  public init(_ title: String, selection: Binding<UInt32>) {
    self.title = title
    self._selection = selection
  }

  static func normalizedOpaque(_ color: UInt32) -> UInt32 {
    color | 0xFF00_0000
  }

  static func hexLabel(for color: UInt32) -> String {
    let rgb = color & 0x00FF_FFFF
    let raw = String(rgb, radix: 16, uppercase: true)
    let padded = String(repeating: "0", count: max(0, 6 - raw.count)) + raw
    return "#\(padded)"
  }

  static func isLight(_ color: UInt32) -> Bool {
    let red = Int((color >> 16) & 255)
    let green = Int((color >> 8) & 255)
    let blue = Int(color & 255)
    return red * 299 + green * 587 + blue * 114 >= 128_000
  }
}
