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
  @Environment(\.mobileInsideList) private var insideList

  var body: some SwiftUI.View {
    SwiftUI.VStack(alignment: .leading, spacing: 4) {
      #if os(iOS)
      if insideList {
        if let label, !label.isEmpty {
          SwiftUI.Text(label).font(.subheadline).foregroundStyle(.secondary)
        }
        // List scrolls the field just above the keyboard. Keep the hint
        // and error in the same slot so validation never moves the caret.
        feedback
        field.textFieldStyle(.plain)
      } else {
        standaloneField
      }
      #else
      standaloneField
      #endif
    }
  }

  @SwiftUI.ViewBuilder
  private var feedback: some SwiftUI.View {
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

  @SwiftUI.ViewBuilder
  private var standaloneField: some SwiftUI.View {
    if let label, !label.isEmpty {
      SwiftUI.Text(label)
        .font(.caption.weight(.medium))
        .foregroundStyle(palette.colorContentSecondary)
    }
    field.textFieldStyle(.roundedBorder)
    feedback
  }

  private var field: some SwiftUI.View {
    let guardedText = SwiftUI.Binding(get: { text }, set: { if isEnabled { text = $0 } })
    return SwiftUI.Group {
      if isSecure {
        SwiftUI.SecureField(placeholder, text: guardedText)
      } else {
        SwiftUI.TextField(placeholder, text: guardedText)
      }
    }
    .accessibilityLabel(label.flatMap { $0.isEmpty ? nil : $0 } ?? placeholder)
    .submitLabel(mappedSubmitLabel)
    .onSubmit { if isEnabled { onSubmit?() } }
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
