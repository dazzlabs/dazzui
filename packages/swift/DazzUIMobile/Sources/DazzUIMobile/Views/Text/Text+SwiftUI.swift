#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

private struct MobileTextStyleModifier: ViewModifier {
  @Environment(\.mobilePalette) private var palette
  let style: TextStyle

  func body(content: Content) -> some SwiftUI.View {
    content
      .font(font)
      .foregroundStyle(defaultColor)
  }

  private var font: Font {
    switch style {
    case .title: return .title2.weight(.semibold)
    case .headline: return .headline
    case .body: return .body
    case .subheadline: return .subheadline
    case .caption: return .caption
    }
  }

  private var defaultColor: Color {
    switch style {
    case .title, .headline, .body:
      return palette.colorContent
    case .subheadline:
      return palette.colorContentSecondary
    case .caption:
      return palette.captionInk
    }
  }
}

private struct MobileToneModifier: ViewModifier {
  @Environment(\.mobilePalette) private var palette
  let tone: Tone?

  func body(content: Content) -> some SwiftUI.View {
    if let tone {
      content.foregroundStyle(palette.ink(for: tone))
    } else {
      content
    }
  }
}

public extension SwiftUI.View {
  /// Apply a cross-platform semantic typography role.
  func mobileStyle(_ style: TextStyle) -> some SwiftUI.View {
    modifier(MobileTextStyleModifier(style: style))
  }

  /// Apply a cross-platform semantic foreground tone.
  func mobileTone(_ tone: Tone?) -> some SwiftUI.View {
    modifier(MobileToneModifier(tone: tone))
  }
}
#endif
