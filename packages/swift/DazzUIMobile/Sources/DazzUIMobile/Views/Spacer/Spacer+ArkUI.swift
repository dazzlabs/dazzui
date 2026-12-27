#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Spacer: View {
  public var body: some View {
    SwiftArkUI.Blank()
  }
}
#endif
