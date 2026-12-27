#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Toast: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let base = context.scheme.backgroundPrimary
    let fill = tone == .neutral
      ? context.scheme.compBackgroundSecondary
      : feedbackComposite(context.surface(for: tone), over: base)
    let hairline = tone == .neutral ? context.scheme.compDivider : context.hairline(for: tone)
    let ink = tone == .neutral ? context.scheme.fontPrimary : context.ink(for: tone)
    let actionColor = action?.role == .destructive ? context.ink(for: .danger) : ink

    SwiftArkUI.Row(
      space: 10,
      alignItems: .center,
      modifier: .empty
        .backgroundColor(fill)
        .borderRadius(14)
        .border(width: 1, color: hairline)
        .padding(horizontal: 14, vertical: 10)
    ) {
      if let icon {
        arkUIFeedbackIcon(icon, size: 17, color: ink, description: nil, context: context)
      }
      SwiftArkUI.Text(message, fontSize: 14, fontWeight: .medium, fontColor: ink)
      if let action {
        SwiftArkUI.Button(
          action.title,
          buttonStyle: .textual,
          fontColor: context.isEnabled ? actionColor : nil,
          enabled: context.isEnabled,
          onClick: action.action
        )
      }
      if let onDismiss {
        SwiftArkUI.IconButton(buttonStyle: .textual, enabled: context.isEnabled, onClick: onDismiss) {
          arkUIFeedbackIcon(
            .close,
            size: 14,
            color: context.isEnabled ? ink : nil,
            description: dismissLabel,
            context: context
          )
        }
      }
    }
  }
}

func arkUINavigationContent(
  toastMessage: String?,
  toastTone: MobileTone,
  toastIcon: MobileIconName?,
  content: @escaping () -> any ArkUIElement
) -> any ArkUIElement {
  guard let toastMessage, !toastMessage.isEmpty, toastTone != .neutral || toastIcon != nil else {
    return content()
  }
  return SwiftArkUI.Stack(alignContent: .bottom, modifier: .empty.widthPercent(100)) {
    content()
    SwiftArkUI.Row(modifier: .empty.padding(horizontal: 16, vertical: 16)) {
      Toast(toastMessage, tone: toastTone, icon: toastIcon)
    }
  }
}
#endif
