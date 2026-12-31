#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Toast: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let base = context.surfaces.surfaceContainerHighest
    let fill = tone == .neutral ? base : feedbackComposite(context.surface(for: tone), over: base)
    let hairline = tone == .neutral ? context.surfaces.outlineVariant : context.hairline(for: tone)
    let ink = tone == .neutral ? context.surfaces.onSurface : context.ink(for: tone)
    let actionColor = action?.role == .destructive ? context.ink(for: .danger) : ink

    SwiftCompose.Row(
      horizontalSpacing: 10,
      verticalAlignment: .centerVertically,
      modifier: .empty
        .clipRounded(14)
        .background(fill)
        .border(width: 1, color: hairline, cornerRadius: 14)
        .padding(horizontal: 14, vertical: 10)
    ) {
      if let icon {
        composeVectorIcon(icon, size: 17, tone: nil, description: nil, context: context, tint: ink)
      }
      SwiftCompose.Text(message, fontSize: 14, fontWeight: .medium, color: ink)
      if let action {
        SwiftCompose.Button(variant: .text, enabled: context.isEnabled, onClick: action.action) {
          SwiftCompose.Text(
            action.title,
            fontSize: 14,
            fontWeight: .semiBold,
            color: context.isEnabled ? actionColor : nil
          )
        }
      }
      if let onDismiss {
        SwiftCompose.IconButton(variant: .standard, enabled: context.isEnabled, onClick: onDismiss) {
          composeVectorIcon(
            .close,
            size: 14,
            tone: nil,
            description: dismissLabel,
            context: context,
            tint: context.isEnabled ? ink : nil
          )
        }
      }
    }
  }
}

func composeNavigationContent(
  toastMessage: String?,
  toastTone: Tone,
  toastIcon: IconName?,
  content: @escaping () -> any ComposeElement
) -> any ComposeElement {
  guard let toastMessage, !toastMessage.isEmpty, toastTone != .neutral || toastIcon != nil else {
    return content()
  }
  return SwiftCompose.Box(contentAlignment: .bottomCenter, modifier: .empty.fillMaxSize()) {
    content()
    SwiftCompose.Box(modifier: .empty.padding(horizontal: 16, vertical: 16)) {
      Toast(toastMessage, tone: toastTone, icon: toastIcon)
    }
  }
}

private struct ComposeToastHost<Base: View>: View {
  let base: Base
  let message: String?
  let tone: Tone
  let icon: IconName?
  let action: FeedbackAction?
  let onDismiss: (() -> Void)?

  var body: some View {
    if let message, !message.isEmpty {
      SwiftCompose.Box(contentAlignment: .bottomCenter, modifier: .empty.fillMaxSize()) {
        base
        SwiftCompose.Box(modifier: .empty.padding(horizontal: 16, vertical: 16)) {
          Toast(message, tone: tone, icon: icon, action: action, onDismiss: onDismiss)
        }
      }
    } else {
      base
    }
  }
}

public extension View {
  /// Overlay a standalone transient ``Toast`` at the bottom of this view when `message` is non-empty.
  func mobileToast(
    message: String?,
    tone: Tone = .neutral,
    icon: IconName? = nil,
    revision: Int = 0,
    duration: Double = 2.0,
    action: FeedbackAction? = nil,
    onDismiss: (() -> Void)? = nil
  ) -> some View {
    _ = (revision, duration)
    return ComposeToastHost(
      base: self,
      message: message,
      tone: tone,
      icon: icon,
      action: action,
      onDismiss: onDismiss
    )
  }

  /// Overlay a standalone transient ``Toast`` bound to an optional message string.
  func mobileToast(
    message: Binding<String?>,
    tone: Tone = .neutral,
    icon: IconName? = nil,
    duration: Double = 2.0,
    action: FeedbackAction? = nil
  ) -> some View {
    mobileToast(
      message: message.wrappedValue,
      tone: tone,
      icon: icon,
      duration: duration,
      action: action,
      onDismiss: { message.wrappedValue = nil }
    )
  }
}
#endif
