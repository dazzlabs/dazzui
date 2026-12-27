#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension TextArea: SwiftUI.View {
  public var body: some SwiftUI.View {
    TextAreaBody(label: label, text: $text, onFocusChange: onFocusChange)
  }
}

private struct TextAreaBody: SwiftUI.View {
  let label: String
  @SwiftUI.Binding var text: String
  let onFocusChange: ((Bool) -> Void)?

  @Environment(\.isEnabled) private var isEnabled
  @FocusState private var focused: Bool
  @SwiftUI.State private var reportedFocus = false
  @ScaledMetric private var editorHeight = 120.0

  var body: some SwiftUI.View {
    SwiftUI.VStack(alignment: .leading, spacing: 4) {
      SwiftUI.Text(label).font(.caption).foregroundStyle(.secondary)
      SwiftUI.TextEditor(text: SwiftUI.Binding(get: { text }, set: { if isEnabled { text = $0 } }))
        .frame(height: editorHeight)
        .accessibilityLabel(label)
        .focused($focused)
        .onChange(of: focused) { newValue in reportFocus(newValue) }
        .onDisappear { reportFocus(false) }
    }
  }

  private func reportFocus(_ value: Bool) {
    guard value != reportedFocus else { return }
    reportedFocus = value
    onFocusChange?(value)
  }
}
#endif
