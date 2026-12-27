#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Divider: View {
  public var body: some View {
    SwiftArkUI.Divider()
  }
}
#endif
