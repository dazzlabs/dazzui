#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension SearchField: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    SwiftCompose.SearchBar(
      query: query,
      placeholder: placeholder,
      enabled: enabled,
      onQueryChange: { if enabled { query = $0 } },
      modifier: .empty.fillMaxWidth(),
      onSearch: enabled ? onSubmit : nil
    )
  }
}
#endif
