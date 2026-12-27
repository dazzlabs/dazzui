#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ProgressIndicator: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let normalized = value.map { total > 0 ? min(max($0 / total, 0), 1) : 0 }
    let tint = context.toneColor(tone)
    let indicator: any ComposeElement = style == .linear
      ? SwiftCompose.LinearProgressIndicator(
          progress: normalized,
          color: tint,
          modifier: .empty.fillMaxWidth()
        )
      : SwiftCompose.CircularProgressIndicator(
          progress: normalized,
          color: tint
        )
    if let label, !label.isEmpty {
      if style == .circular {
        SwiftCompose.Row(
          horizontalSpacing: 10,
          verticalAlignment: .centerVertically,
          modifier: .empty.fillMaxWidth()
        ) {
          indicator
          SwiftCompose.Text(label, color: context.surfaces.onSurfaceVariant)
        }
      } else {
        SwiftCompose.Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
          SwiftCompose.Text(label, color: context.surfaces.onSurfaceVariant)
          indicator
        }
      }
    } else {
      indicator
    }
  }
}
#endif
