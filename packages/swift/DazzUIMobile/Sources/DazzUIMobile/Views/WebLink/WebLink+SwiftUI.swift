#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension WebLink: SwiftUI.View {
  public var body: some SwiftUI.View {
    if isAvailable {
      SwiftUI.Button(label, action: activate)
        .accessibilityAddTraits(share ? [] : .isLink)
    } else {
      SwiftUI.Text(label).foregroundStyle(.secondary)
    }
  }
}
#endif
