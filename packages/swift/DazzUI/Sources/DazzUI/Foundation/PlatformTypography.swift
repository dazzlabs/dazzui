import NativeAPI
import SwiftUI

/// Font selection and measurement through the host's font services.
public enum PlatformTypography {
  public static var cjkFamily: String {
    let candidates = ["PingFang SC", "Microsoft YaHei UI", "Noto Sans CJK SC"]
    return candidates.first(where: FontManager.shared.hasFamily) ?? "Noto Sans CJK SC"
  }

  public static func cjkFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
    .custom(cjkFamily, fixedSize: size).weight(weight)
  }

  static func metrics(family: String?, size: CGFloat) -> NativeAPI.FontMetrics {
    NativeAPI.View.measureFontMetrics(
      .init(fontFamily: family, fontSize: size, fontWeight: 400, italic: false))
  }

  public static func naturalLineHeight(fontName: String, size: CGFloat) -> CGFloat {
    lineHeight(family: fontName, size: size)
  }

  public static func systemNaturalLineHeight(size: CGFloat) -> CGFloat {
    lineHeight(family: nil, size: size)
  }

  private static func lineHeight(family: String?, size: CGFloat) -> CGFloat {
    let face = metrics(family: family, size: size)
    return face.valid ? face.lineHeight.rounded(.up) : size * 1.2
  }
}
