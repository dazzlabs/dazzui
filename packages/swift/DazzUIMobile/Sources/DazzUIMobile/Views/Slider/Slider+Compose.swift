#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Slider: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    let scale = MobileSliderScale(
      value: value,
      min: bounds.lowerBound,
      max: bounds.upperBound,
      steps: steps,
      enabled: enabled,
      onChange: { value = $0 }
    )
    SwiftCompose.Slider(
      value: scale.value,
      min: scale.lower,
      max: scale.upper,
      steps: max(0, scale.intervals - 1),
      enabled: scale.enabled,
      modifier: .empty.fillMaxWidth(),
      onValueChange: scale.change
    )
  }
}
#endif
