import SwiftUI

#if os(macOS)
  import AppKit
#endif

/// Cross-platform typography helpers for CJK font selection and natural line
/// height measurement.
public enum PlatformTypography {
  /// Default CJK UI font family for the current operating system.
  public static var cjkFamily: String {
    #if os(macOS)
      return "PingFang SC"
    #elseif os(Windows)
      return "Microsoft YaHei UI"
    #else
      return "Noto Sans CJK SC"
    #endif
  }

  /// Resolves a CJK font at the requested point size and weight.
  public static func cjkFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
    #if os(macOS)
      .custom(cjkFamily, fixedSize: size).weight(weight)
    #else
      .custom(cjkFamily, size: size).weight(weight)
    #endif
  }

  /// Natural line height of a named font at `size` (falls back to `size * 1.2`
  /// on platforms without AppKit font metrics).
  public static func naturalLineHeight(fontName: String, size: CGFloat) -> CGFloat {
    #if os(macOS)
      let font = NSFont(name: fontName, size: size) ?? .systemFont(ofSize: size)
      return NSLayoutManager().defaultLineHeight(for: font)
    #else
      return size * 1.2
    #endif
  }

  /// Natural line height of the system font at `size`.
  public static func systemNaturalLineHeight(size: CGFloat) -> CGFloat {
    #if os(macOS)
      let font = NSFont.systemFont(ofSize: size)
      return NSLayoutManager().defaultLineHeight(for: font)
    #else
      return size * 1.2
    #endif
  }
}
