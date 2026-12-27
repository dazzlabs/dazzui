#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Text: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    if let style {
      let (role, defaultColor) = mapStyle(style, scheme: context.surfaces)
      SwiftCompose.Text(
        content,
        typography: role,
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
    _ style: TextStyle,
    scheme: MaterialPalette.Surfaces
  ) -> (SwiftCompose.TypographyRole, UInt32) {
    switch style {
    case .title: return (.titleLarge, scheme.onSurface)
    case .headline: return (.titleMedium, scheme.onSurface)
    case .body: return (.bodyLarge, scheme.onSurface)
    case .subheadline: return (.bodyMedium, scheme.onSurfaceVariant)
    case .caption: return (.labelMedium, scheme.onSurfaceVariant)
    }
  }
}
#endif
