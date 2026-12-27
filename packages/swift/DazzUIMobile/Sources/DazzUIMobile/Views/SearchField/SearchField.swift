/// Cross-platform search bar with clear action and optional submit callback.
public struct SearchField {
  @Binding var query: String
  let placeholder: String
  let onSubmit: ((String) -> Void)?

  public init(
    text: Binding<String>,
    placeholder: String = "Search",
    onSubmit: ((String) -> Void)? = nil
  ) {
    self._query = text
    self.placeholder = placeholder
    self.onSubmit = onSubmit
  }
}

/// A list with search in the system navigation drawer on iOS, or a native
/// search control at the top of the scrollable content on Compose and ArkUI.
public struct SearchableList<Content: View> {
  @Binding var query: String
  let placeholder: String
  let spacing: Double
  let scrollKey: String?
  let content: Content

  public init(
    text: Binding<String>,
    placeholder: String = "Search",
    spacing: Double = 12,
    scrollKey: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self._query = text
    self.placeholder = placeholder
    self.spacing = spacing
    self.scrollKey = scrollKey
    self.content = content()
  }
}

#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
extension SearchableList: View {
  public var body: some View {
    List(spacing: spacing, scrollKey: scrollKey) {
      SearchField(text: $query, placeholder: placeholder)
      content
    }
  }
}
#endif
