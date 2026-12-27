#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension SwipeRow: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    SwiftCompose.SwipeToDismissBox(
      enableStart: startLabel != nil || onStart != nil,
      enableEnd: endLabel != nil || onEnd != nil,
      startLabel: startLabel,
      endLabel: endLabel,
      startColor: context.scheme.primaryContainer,
      endColor: context.scheme.errorContainer,
      onDismissStart: onStart,
      onDismissEnd: onEnd,
      modifier: .empty.fillMaxWidth()
    ) {
      content
    }
  }
}
#endif
