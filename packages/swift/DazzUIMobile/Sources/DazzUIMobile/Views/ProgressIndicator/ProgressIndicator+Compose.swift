#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ProgressIndicator: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let normalized = value.map { total > 0 ? min(max($0 / total, 0), 1) : 0 }
    let tint = context.toneColor(tone)
    let indicator = makeIndicator(normalized: normalized, tint: tint, context: context)
    if let label, !label.isEmpty {
      if hasCustomCircularRing {
        SwiftCompose.Column(
          verticalSpacing: 8,
          horizontalAlignment: .centerHorizontally,
          modifier: .empty.fillMaxWidth()
        ) {
          indicator
          SwiftCompose.Text(label, color: context.surfaces.onSurfaceVariant)
        }
      } else if style == .circular {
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

  private func makeIndicator(
    normalized: Double?,
    tint: UInt32,
    context: ComposeRenderContext
  ) -> any ComposeElement {
    if style == .linear {
      return SwiftCompose.LinearProgressIndicator(
        progress: normalized,
        color: tint,
        modifier: .empty.fillMaxWidth()
      )
    }
    if hasCustomCircularRing {
      let ringSize = resolvedDiameter
      let stroke = resolvedLineWidth
      let trackColor = context.tintedCardColors(for: tone).hairline
      let ring = SwiftCompose.CircularProgressIndicator(
        progress: normalized,
        color: tint,
        trackColor: trackColor,
        strokeWidth: stroke,
        modifier: .empty.width(ringSize).height(ringSize)
      )
      if let centerContent {
        return SwiftCompose.Box(
          contentAlignment: .center,
          modifier: .empty.width(ringSize).height(ringSize)
        ) {
          ring
          centerContent
        }
      }
      return ring
    }
    return SwiftCompose.CircularProgressIndicator(
      progress: normalized,
      color: tint
    )
  }
}
#endif
