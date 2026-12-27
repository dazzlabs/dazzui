#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Text: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    if let style {
      let (fontSize, weight, defaultColor) = mapStyle(style, scheme: context.scheme)
      SwiftArkUI.Text(
        content,
        fontSize: fontSize,
        fontWeight: weight,
        fontColor: tone.map { context.toneColor($0) } ?? defaultColor,
        maxLines: maxLines
      )
    } else {
      SwiftArkUI.Text(
        content,
        fontColor: tone.map { context.toneColor($0) },
        maxLines: maxLines
      )
    }
  }

  private func mapStyle(
    _ style: MobileTextStyle,
    scheme: MobileArkUIColorScheme
  ) -> (Double, SwiftArkUI.FontWeight, UInt32) {
    switch style {
    case .title: return (22, .bold, scheme.fontPrimary)
    case .headline: return (16, .medium, scheme.fontPrimary)
    case .body: return (15, .normal, scheme.fontPrimary)
    case .subheadline: return (14, .normal, scheme.fontSecondary)
    case .caption: return (12, .normal, scheme.fontTertiary)
    }
  }
}
#endif
