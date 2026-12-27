#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension PullToRefresh: SwiftUI.View {
  public var body: some SwiftUI.View {
    content.refreshable {
      onRefresh()
    }
  }
}
#endif
