/// Cross-platform multiline text editor with optional focus-change callback.
public struct TextArea {
  let label: String
  @Binding var text: String
  let onFocusChange: ((Bool) -> Void)?

  public init(
    _ label: String,
    text: Binding<String>,
    onFocusChange: ((Bool) -> Void)? = nil
  ) {
    self.label = label
    self._text = text
    self.onFocusChange = onFocusChange
  }
}
