#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Select: SwiftUI.View {
  public var body: some SwiftUI.View {
    let choice = MobilePickerSelection(count: options.count, selected: selection) { selection = $0 }
    Picker(label, selection: choice.binding) {
      SwiftUI.ForEach(Array(options.enumerated()), id: \.offset) { idx, option in
        SwiftUI.Text(option).tag(Optional(idx))
      }
    }
    .pickerStyle(.menu)
    .disabled(choice.index == nil)
  }
}
#endif
