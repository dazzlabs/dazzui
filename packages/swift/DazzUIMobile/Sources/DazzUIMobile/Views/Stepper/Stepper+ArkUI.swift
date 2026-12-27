#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Stepper: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    let current = min(max(value, bounds.lowerBound), bounds.upperBound)
    SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.Text(title)
      SwiftArkUI.Row(space: 8, alignItems: .center, modifier: .empty.widthPercent(100)) {
        SwiftArkUI.Button("−", buttonStyle: .normal, enabled: enabled && current > bounds.lowerBound) {
          let next = current - 1
          if enabled && bounds.contains(next) && next != value { value = next }
        }
        SwiftArkUI.Button("+", buttonStyle: .normal, enabled: enabled && current < bounds.upperBound) {
          let next = current + 1
          if enabled && bounds.contains(next) && next != value { value = next }
        }
      }
    }
  }
}
#endif
