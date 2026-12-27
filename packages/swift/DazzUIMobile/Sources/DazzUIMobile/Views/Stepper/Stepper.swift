#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Stepper {
  let title: String
  @Binding var value: Int
  let bounds: ClosedRange<Int>

  public init(_ title: String, value: Binding<Int>, in bounds: ClosedRange<Int>) {
    self.title = title
    self._value = value
    self.bounds = bounds
  }
}
#else
import SwiftUI
public typealias Stepper<Label: SwiftUI.View> = SwiftUI.Stepper<Label>
#endif
