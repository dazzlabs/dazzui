#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension TextInput: SwiftUI.View {
  public var body: some SwiftUI.View {
    TextInputBody(
      label: label,
      text: $text,
      placeholder: placeholder,
      isSecure: isSecure,
      errorText: errorText,
      supportingText: supportingText,
      submitAction: submitAction,
      onSubmit: onSubmit
    )
  }
}

private struct TextInputBody: SwiftUI.View {
  let label: String?
  @SwiftUI.Binding var text: String
  let placeholder: String
  let isSecure: Bool
  let errorText: String?
  let supportingText: String?
  let submitAction: MobileSubmitAction
  let onSubmit: (() -> Void)?

  @Environment(\.mobilePalette) private var palette
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    SwiftUI.VStack(alignment: .leading, spacing: 4) {
      if let label {
        SwiftUI.Text(label)
          .font(.caption.weight(.medium))
          .foregroundStyle(palette.colorContentSecondary)
      }
      let guardedText = SwiftUI.Binding(get: { text }, set: { if isEnabled { text = $0 } })
      if isSecure {
        SwiftUI.SecureField(placeholder, text: guardedText)
          .textFieldStyle(.roundedBorder)
          .submitLabel(mappedSubmitLabel)
          .onSubmit { if isEnabled { onSubmit?() } }
      } else {
        SwiftUI.TextField(placeholder, text: guardedText)
          .textFieldStyle(.roundedBorder)
          .submitLabel(mappedSubmitLabel)
          .onSubmit { if isEnabled { onSubmit?() } }
      }
      if let errorText, !errorText.isEmpty {
        SwiftUI.Text(errorText)
          .font(.caption)
          .foregroundStyle(palette.dangerText)
      } else if let supportingText, !supportingText.isEmpty {
        SwiftUI.Text(supportingText)
          .font(.caption)
          .foregroundStyle(palette.colorContentSecondary)
      }
    }
  }

  private var mappedSubmitLabel: SubmitLabel {
    switch submitAction {
    case .done: return .done
    case .next: return .next
    case .search: return .search
    case .send: return .send
    }
  }
}
#endif
