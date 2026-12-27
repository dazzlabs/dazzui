#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Toggle {
  let title: String
  @Binding var isOn: Bool

  public init(_ title: String, isOn: Binding<Bool>) {
    self.title = title
    self._isOn = isOn
  }
}
#else
import SwiftUI
public typealias Toggle<Label: SwiftUI.View> = SwiftUI.Toggle<Label>
#endif
