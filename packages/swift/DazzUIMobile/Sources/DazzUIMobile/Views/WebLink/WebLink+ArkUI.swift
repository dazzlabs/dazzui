#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension WebLink: View {
  public var body: some View {
    if isAvailable {
      Button(label, action: activate).mobileButtonStyle(.plain)
    } else {
      Text(label)
    }
  }
}
#endif
