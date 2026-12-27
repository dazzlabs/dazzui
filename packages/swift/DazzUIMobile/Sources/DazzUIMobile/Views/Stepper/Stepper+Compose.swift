#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Stepper: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    let current = min(max(value, bounds.lowerBound), bounds.upperBound)
    SwiftCompose.Column(verticalSpacing: 8, modifier: .empty.fillMaxWidth()) {
      SwiftCompose.Text(title)
      SwiftCompose.Row(
        horizontalSpacing: 8,
        verticalAlignment: .centerVertically,
        modifier: .empty.fillMaxWidth()
      ) {
        SwiftCompose.Button("−", variant: .outlined, enabled: enabled && current > bounds.lowerBound) {
          let next = current - 1
          if enabled && bounds.contains(next) && next != value { value = next }
        }
        SwiftCompose.Button("+", variant: .outlined, enabled: enabled && current < bounds.upperBound) {
          let next = current + 1
          if enabled && bounds.contains(next) && next != value { value = next }
        }
      }
    }
  }
}
#endif
