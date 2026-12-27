#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ForEach: View {
  public var body: some View {
    SwiftCompose.ComposeGroup(
      data.map { item in
        KeyedComposeElement(key: String(describing: item[keyPath: id]), content: content(item))
      }
    )
  }
}
#endif
