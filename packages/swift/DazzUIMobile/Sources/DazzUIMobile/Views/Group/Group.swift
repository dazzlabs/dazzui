#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Group<Content: View> {
  let content: Content

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }
}
#else
import SwiftUI
public typealias Group<Content> = SwiftUI.Group<Content>
#endif
