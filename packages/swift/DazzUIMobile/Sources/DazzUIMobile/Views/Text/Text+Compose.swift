#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Text: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    if let style {
      let (fontSize, weight, defaultColor) = mapStyle(style, scheme: context.surfaces)
      SwiftCompose.Text(
        content,
        fontSize: fontSize,
        fontWeight: weight,
        color: tone.map { context.toneColor($0) } ?? defaultColor,
        maxLines: maxLines
      )
    } else {
      SwiftCompose.Text(
        content,
        color: tone.map { context.toneColor($0) },
        maxLines: maxLines
      )
    }
  }

  private func mapStyle(
    _ style: MobileTextStyle,
    scheme: MaterialPalette.Surfaces
  ) -> (Double, SwiftCompose.FontWeight, UInt32) {
    switch style {
    case .title: return (22, .semiBold, scheme.onSurface)
    case .headline: return (16, .semiBold, scheme.onSurface)
    case .body: return (15, .normal, scheme.onSurface)
    case .subheadline: return (14, .normal, scheme.onSurfaceVariant)
    case .caption: return (12, .medium, scheme.onSurfaceVariant)
    }
  }
}
#endif
