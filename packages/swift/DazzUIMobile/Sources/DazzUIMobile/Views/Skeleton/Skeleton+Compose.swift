#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Skeleton: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let fill = context.surfaces.surfaceContainerHighest
    let radius = resolvedCornerRadius

    SwiftCompose.Column(verticalSpacing: spacing, modifier: .empty.fillMaxWidth()) {
      SwiftCompose.ComposeGroup(
        lines.map { fraction in
          SwiftCompose.Spacer(
            modifier: .empty
              .fillMaxWidth(fraction)
              .height(lineHeight)
              .clipRounded(radius)
              .background(fill)
          )
        }
      )
    }
  }
}
#endif
