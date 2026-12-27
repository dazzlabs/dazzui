#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Group<Content: View> {
  let content: Content

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }
}
#elseif os(iOS) || os(macOS)
import SwiftUI
public typealias Group<Content> = SwiftUI.Group<Content>
#else
import SwiftUI
public typealias Group<Content: SwiftUI.View> = SwiftUI.Group<Content>
#endif
