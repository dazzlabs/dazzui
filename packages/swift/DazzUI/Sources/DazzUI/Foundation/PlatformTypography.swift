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

  /// Use the resolved glyph advances (CSS ic and ch). A system ideograph
  /// can be narrower than one em, especially at larger optical sizes.
  package static func readingWidth(_ vars: ThemeVariables, ideographic: Bool) -> CGFloat {
    let count = ideographic ? vars.readingIdeographs : vars.readingZeros
    let sample = String(repeating: ideographic ? "水" : "0", count: max(0, count))
    let width = measure(sample, face: vars.bodyLarge).width
    return width > 0 ? width.rounded(.up) : vars.bodyLarge.size * CGFloat(vars.readingIdeographs)
  }

  /// SwiftUI adds kerning to the font's own pair adjustment, even for
  /// monospacedDigit(). Restore the isolated advances in Arial without
  /// changing the text, inserting separators or splitting the line into views.
  package static func tabularText(_ value: String, face: TypeStyle) -> Text {
    let font = face.font.monospacedDigit()
    guard let family = face.family.first?.lowercased(),
      family == "arial" || family == "arialmt"
    else { return Text(verbatim: value).font(font) }

    // TypeStyle uses Font.custom(name, size:) for a named face. Match that
    // face, even when the system style it replaces was semibold.
    let calibration = face.withWeight(.regular)
    var result = Text(verbatim: "")
    var start = value.startIndex
    for i in value.indices where value[i].isASCII && value[i].isNumber {
      let next = value.index(after: i)
      guard next < value.endIndex, value[next].isASCII, value[next].isNumber else { continue }
      let left = String(value[i])
      let right = String(value[next])
      let isolated = measure(left, face: calibration).width + measure(right, face: calibration).width
      let pair = measure(left + right, face: calibration).width
      guard pair > 0, isolated > 0, abs(isolated - pair) > 0.001 else { continue }
      let prefix = Text(verbatim: String(value[start..<i]))
      let digit = Text(verbatim: left).kerning(isolated - pair)
      result = Text("\(result)\(prefix)\(digit)")
      start = next
    }
    guard start != value.startIndex else { return Text(verbatim: value).font(font) }
    let tail = Text(verbatim: String(value[start...]))
    return Text("\(result)\(tail)").font(font)
  }

  // Only fixed calibration samples are cached. Never retain document text.
  private struct Sample: Hashable {
    let text: String
    let family: String?
    let size: CGFloat
    let semibold: Bool
  }
  private static let samples = LockedBox<[Sample: CGSize]>([:])

  static func measure(_ text: String, face: TypeStyle) -> CGSize {
    let family = face.family.first.flatMap { $0.hasPrefix("-apple-system") ? nil : $0 }
    let key = Sample(
      text: text, family: family, size: face.size, semibold: face.weight == .semibold)
    if let hit = samples.withLock({ $0[key] }) { return hit }
    let size = NativeAPI.View.measureText(
      text,
      options: .init(
        fontFamily: family, fontSize: face.size, fontWeight: key.semibold ? 600 : 400,
        italic: false,
        maxWidth: 0, lineLimit: 1, lineSpacing: 0, tracking: 0, truncationMode: .tail)
    )
    let result = CGSize(width: size.width, height: size.height)
    if result.width > 0 && result.height > 0 {
      samples.withLock { cache in
        if cache.count >= 128 { cache.removeAll(keepingCapacity: true) }
        cache[key] = result
      }
    }
    return result
  }

  private static func lineHeight(family: String?, size: CGFloat) -> CGFloat {
    let face = metrics(family: family, size: size)
    return face.valid ? face.lineHeight.rounded(.up) : size * 1.2
  }
}
