/// Shared slider interval and clamping contract across platforms.
/// `steps` counts intervals (Compose counts interior positions as `steps - 1`).
struct MobileSliderScale {
  let lower: Double
  let upper: Double
  let intervals: Int
  let value: Double
  let enabled: Bool
  let change: (Double) -> Void

  var step: Double { (upper - lower) / Double(intervals > 0 ? intervals : 100) }

  init(
    value: Double,
    min lower: Double,
    max upper: Double,
    steps: Int,
    enabled: Bool,
    onChange: @escaping (Double) -> Void
  ) {
    self.lower = lower
    self.upper = upper > lower ? upper : lower + 1
    self.enabled = enabled && upper > lower
    self.intervals = max(0, steps)
    let current = min(max(value, lower), self.upper)
    self.value = current
    self.change = { next in
      guard enabled, upper > lower, next.isFinite else { return }
      var result = min(max(next, lower), upper)
      if steps > 0 {
        let step = (upper - lower) / Double(steps)
        result = min(upper, lower + ((result - lower) / step).rounded() * step)
      }
      if result != current { onChange(result) }
    }
  }
}

#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Slider {
  @Binding var value: Double
  let bounds: ClosedRange<Double>
  let steps: Int

  public init(
    value: Binding<Double>,
    in bounds: ClosedRange<Double> = 0...1
  ) {
    self._value = value
    self.bounds = bounds
    self.steps = 0
  }

  public init(
    value: Binding<Double>,
    in bounds: ClosedRange<Double> = 0...1,
    step: Double
  ) {
    self._value = value
    self.bounds = bounds
    let span = bounds.upperBound - bounds.lowerBound
    if step > 0, span > 0 {
      self.steps = max(1, Int((span / step).rounded()))
    } else {
      self.steps = 0
    }
  }
}
#else
import SwiftUI
public typealias Slider<Label: SwiftUI.View, ValueLabel: SwiftUI.View> = SwiftUI.Slider<Label, ValueLabel>
#endif
