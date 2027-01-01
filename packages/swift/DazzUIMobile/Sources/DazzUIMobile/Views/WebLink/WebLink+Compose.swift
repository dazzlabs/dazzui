#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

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
