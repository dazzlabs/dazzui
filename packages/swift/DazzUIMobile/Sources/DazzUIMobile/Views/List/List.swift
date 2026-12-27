#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
/// Scrollable list container with optional stable `scrollKey` for scroll restoration.
public struct List<Content: View> {
  let spacing: Double
  let scrollKey: String?
  let content: Content

  public init(
    spacing: Double = 12,
    scrollKey: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.spacing = spacing
    self.scrollKey = scrollKey
    self.content = content()
  }
}
#else
import SwiftUI
public typealias List<SelectionValue: Hashable, Content: SwiftUI.View> = SwiftUI.List<SelectionValue, Content>

public extension SwiftUI.List where SelectionValue == Never {
  init(
    spacing: Double,
    scrollKey: String? = nil,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(content: content)
  }

  init(
    scrollKey: String?,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(content: content)
  }
}
#endif
