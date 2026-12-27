#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Slider: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    let scale = MobileSliderScale(
      value: value,
      min: bounds.lowerBound,
      max: bounds.upperBound,
      steps: steps,
      enabled: enabled,
      onChange: { value = $0 }
    )
    SwiftArkUI.Slider(
      value: scale.value,
      min: scale.lower,
      max: scale.upper,
      step: scale.step,
      enabled: scale.enabled,
      modifier: .empty.widthPercent(100),
      onChange: scale.change
    )
  }
}
#endif
