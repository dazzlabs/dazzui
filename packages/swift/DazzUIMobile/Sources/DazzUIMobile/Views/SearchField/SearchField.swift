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
