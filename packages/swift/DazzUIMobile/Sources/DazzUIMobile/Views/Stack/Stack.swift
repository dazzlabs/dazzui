#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public enum HorizontalAlignment: String, Equatable, Hashable, Sendable {
  case leading
  case center
  case trailing
}

public struct VStack<Content: View> {
  let alignment: HorizontalAlignment
  let spacing: Double?
  let content: Content

  public init(
    alignment: HorizontalAlignment = .center,
    spacing: Double? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.alignment = alignment
    self.spacing = spacing
    self.content = content()
  }
}

public struct HStack<Content: View> {
  let spacing: Double?
  let content: Content

  public init(
    spacing: Double? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.spacing = spacing
    self.content = content()
  }
}
#else
import SwiftUI
public typealias HorizontalAlignment = SwiftUI.HorizontalAlignment
public typealias VStack<Content: SwiftUI.View> = SwiftUI.VStack<Content>
public typealias HStack<Content: SwiftUI.View> = SwiftUI.HStack<Content>
#endif
