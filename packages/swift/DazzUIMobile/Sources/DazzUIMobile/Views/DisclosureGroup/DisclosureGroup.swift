#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct DisclosureGroup<Content: View> {
  let title: String
  @Binding var isExpanded: Bool
  let content: Content

  public init(
    _ title: String,
    isExpanded: Binding<Bool>,
    @ViewBuilder content: () -> Content
  ) {
    self.title = title
    self._isExpanded = isExpanded
    self.content = content()
  }
}
#else
import SwiftUI
public typealias DisclosureGroup<Label: SwiftUI.View, Content: SwiftUI.View> = SwiftUI.DisclosureGroup<Label, Content>
#endif
