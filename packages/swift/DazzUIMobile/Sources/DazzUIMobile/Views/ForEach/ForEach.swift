#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct ForEach<Data: RandomAccessCollection, ID: Hashable, Content: View> {
  let data: Data
  let id: KeyPath<Data.Element, ID>
  let content: (Data.Element) -> Content

  public init(
    _ data: Data,
    id: KeyPath<Data.Element, ID>,
    @ViewBuilder content: @escaping (Data.Element) -> Content
  ) {
    self.data = data
    self.id = id
    self.content = content
  }

  public init(
    _ data: Data,
    @ViewBuilder content: @escaping (Data.Element) -> Content
  ) where Data.Element: Identifiable, ID == Data.Element.ID {
    self.data = data
    self.id = \.id
    self.content = content
  }
}
#elseif os(iOS) || os(macOS)
import SwiftUI
public typealias ForEach<Data: RandomAccessCollection, ID: Hashable, Content> = SwiftUI.ForEach<Data, ID, Content>
#else
import SwiftUI
public typealias ForEach<Data: RandomAccessCollection, ID: Hashable, Content: SwiftUI.View> = SwiftUI.ForEach<Data, ID, Content>
#endif
