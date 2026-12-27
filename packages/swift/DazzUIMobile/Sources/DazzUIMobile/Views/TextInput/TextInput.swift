/// Keyboard return / IME action for single-line text inputs.
public enum MobileSubmitAction: String, CaseIterable, Equatable, Hashable, Sendable {
  case done
  case next
  case search
  case send
}

/// Cross-platform single-line or secure text input with native validation and IME submit support.
public struct TextInput {
  let label: String?
  @Binding var text: String
  let placeholder: String
  let isSecure: Bool
  let errorText: String?
  let supportingText: String?
  let submitAction: MobileSubmitAction
  let onSubmit: (() -> Void)?

  public init(
    _ label: String? = nil,
    text: Binding<String>,
    placeholder: String = "",
    isSecure: Bool = false,
    errorText: String? = nil,
    supportingText: String? = nil,
    submitAction: MobileSubmitAction = .done,
    onSubmit: (() -> Void)? = nil
  ) {
    self.label = label
    self._text = text
    self.placeholder = placeholder
    self.isSecure = isSecure
    self.errorText = errorText
    self.supportingText = supportingText
    self.submitAction = submitAction
    self.onSubmit = onSubmit
  }
}
