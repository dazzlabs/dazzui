#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
/// Grouped section container with optional header and footer labels.
public struct Section<Content: View> {
  let header: String?
  let footer: String?
  let content: Content

  public init(
    _ header: String? = nil,
    footer: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.header = header
    self.footer = footer
    self.content = content()
  }

  public init(
    header: String,
    footer: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.header = header
    self.footer = footer
    self.content = content()
  }
}
#else
import SwiftUI
public typealias Section<Parent: SwiftUI.View, Content: SwiftUI.View, Footer: SwiftUI.View> =
  SwiftUI.Section<Parent, Content, Footer>

public extension SwiftUI.Section
where Parent == SwiftUI.Text, Content: SwiftUI.View, Footer == SwiftUI.Text {
  init(
    _ header: String,
    footer: String,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(
      content: content,
      header: { SwiftUI.Text(header) },
      footer: { SwiftUI.Text(footer) }
    )
  }

  init(
    header: String,
    footer: String,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(
      content: content,
      header: { SwiftUI.Text(header) },
      footer: { SwiftUI.Text(footer) }
    )
  }
}

public extension SwiftUI.Section
where Parent == SwiftUI.Text, Content: SwiftUI.View, Footer == SwiftUI.EmptyView {
  init(
    header: String,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(
      content: content,
      header: { SwiftUI.Text(header) },
      footer: { SwiftUI.EmptyView() }
    )
  }
}

public extension SwiftUI.Section
where Parent == SwiftUI.EmptyView, Content: SwiftUI.View, Footer == SwiftUI.Text {
  init(
    footer: String,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(
      content: content,
      header: { SwiftUI.EmptyView() },
      footer: { SwiftUI.Text(footer) }
    )
  }
}
#endif
