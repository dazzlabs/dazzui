#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension TextInput: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    SwiftArkUI.Column(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let label {
        SwiftArkUI.Text(
          label,
          fontSize: 14,
          fontWeight: .medium,
          fontColor: context.scheme.fontSecondary
        )
      }
      SwiftArkUI.TextInput(
        text: text,
        placeholder: placeholder.isEmpty ? nil : placeholder,
        errorText: errorText,
        supportingText: supportingText,
        isSecure: isSecure,
        enabled: enabled,
        enterKeyType: mappedEnterKeyType,
        onChange: { if enabled { text = $0 } },
        modifier: .empty.widthPercent(100),
        onSubmit: enabled ? onSubmit.map { handler in { _ in handler() } } : nil
      )
    }
  }

  private var mappedEnterKeyType: SwiftArkUI.EnterKeyType {
    switch submitAction {
    case .done: return .done
    case .next: return .next
    case .search: return .search
    case .send: return .send
    }
  }
}
#endif
