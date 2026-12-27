#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension SwipeRow: View {
  public var body: some View {
    let scheme = ComposeRenderContext.current.scheme
    SwiftCompose.SwipeToDismissBox(
      enableStart: startLabel != nil || onStart != nil,
      enableEnd: endLabel != nil || onEnd != nil,
      startLabel: startLabel,
      endLabel: endLabel,
      startColor: scheme.primaryContainer,
      endColor: scheme.errorContainer,
      onDismissStart: onStart,
      onDismissEnd: onEnd,
      modifier: .empty.fillMaxWidth()
    ) {
      content
    }
  }
}
#endif
