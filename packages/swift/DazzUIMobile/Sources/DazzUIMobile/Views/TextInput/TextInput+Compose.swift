#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension TextInput: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    let hasError = errorText != nil && !(errorText?.isEmpty ?? true)
    SwiftCompose.OutlinedTextField(
      value: text,
      label: label,
      placeholder: placeholder.isEmpty ? nil : placeholder,
      supportingText: supportingText,
      errorText: errorText,
      isError: hasError,
      isSecure: isSecure,
      enabled: enabled,
      singleLine: true,
      imeAction: mappedImeAction,
      onSubmit: enabled ? onSubmit.map { handler in { _ in handler() } } : nil,
      modifier: .empty.fillMaxWidth(),
      onValueChange: { if enabled { text = $0 } }
    )
  }

  private var mappedImeAction: SwiftCompose.ImeAction {
    switch submitAction {
    case .done: return .done
    case .next: return .next
    case .search: return .search
    case .send: return .send
    }
  }
}
#endif
