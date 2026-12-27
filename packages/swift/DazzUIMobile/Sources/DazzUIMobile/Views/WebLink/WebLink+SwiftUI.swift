#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension WebLink: SwiftUI.View {
  public var body: some SwiftUI.View {
    if let link = URL(string: url), link.scheme == "https", let host = link.host, !host.isEmpty {
      if share {
        SwiftUI.ShareLink(item: link) {
          SwiftUI.Text(label)
        }
      } else {
        SwiftUI.Link(label, destination: link)
      }
    } else {
      SwiftUI.Text(label).foregroundStyle(.secondary)
    }
  }
}
#endif
