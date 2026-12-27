#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Checkbox: SwiftUI.View {
  public var body: some SwiftUI.View {
    SwiftUI.Toggle(title, isOn: $isChecked)
      #if os(macOS)
      .toggleStyle(.checkbox)
      #endif
  }
}
#endif
