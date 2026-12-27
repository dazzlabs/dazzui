#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension PullToRefresh: View {
  public var body: some View {
    SwiftArkUI.Refresh(isRefreshing: isRefreshing, onRefresh: onRefresh) {
      content
    }
  }
}
#endif
