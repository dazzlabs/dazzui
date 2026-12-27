/// Semantic typography roles mapped to Dynamic Type, Material 3, and ArkUI scales.
public enum MobileTextStyle: String, CaseIterable, Equatable, Hashable, Sendable {
  case title
  case headline
  case body
  case subheadline
  case caption
}

#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Text {
  let content: String
  var style: MobileTextStyle?
  var tone: MobileTone?
  var maxLines: Int?

  public init(_ content: String) {
    self.content = content
    self.style = nil
    self.tone = nil
    self.maxLines = nil
  }

  public func mobileStyle(_ style: MobileTextStyle) -> Text {
    var copy = self
    copy.style = style
    return copy
  }

  public func mobileTone(_ tone: MobileTone?) -> Text {
    var copy = self
    copy.tone = tone
    return copy
  }

  public func lineLimit(_ limit: Int?) -> Text {
    var copy = self
    copy.maxLines = limit
    return copy
  }
}
#else
import SwiftUI
public typealias Text = SwiftUI.Text
#endif
