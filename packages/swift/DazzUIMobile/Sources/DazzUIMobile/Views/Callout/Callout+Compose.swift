#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

func feedbackWithAlpha(_ argb: UInt32, _ alpha: UInt32) -> UInt32 {
  (argb & 0x00FF_FFFF) | ((alpha & 0xFF) << 24)
}

func feedbackComposite(_ foreground: UInt32, over background: UInt32) -> UInt32 {
  let alpha = Double((foreground >> 24) & 0xFF) / 255.0
  func channel(_ shift: UInt32) -> UInt32 {
    let fg = Double((foreground >> shift) & 0xFF)
    let bg = Double((background >> shift) & 0xFF)
    return UInt32((fg * alpha + bg * (1.0 - alpha)).rounded()) & 0xFF
  }
  return 0xFF00_0000 | (channel(16) << 16) | (channel(8) << 8) | channel(0)
}

extension ComposeRenderContext {
  func surface(for tone: MobileTone) -> UInt32 {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return surfaces.surfaceContainerHighest
    case .accent: return scheme.primaryContainer
    case .info: return status.info.container
    case .success: return status.success.container
    case .warning: return status.warning.container
    case .danger: return status.danger.container
    }
  }

  func hairline(for tone: MobileTone) -> UInt32 {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return surfaces.outlineVariant
    case .accent: return feedbackWithAlpha(scheme.primary, 0x40)
    case .info: return feedbackWithAlpha(status.info.content, 0x40)
    case .success: return feedbackWithAlpha(status.success.content, 0x40)
    case .warning: return feedbackWithAlpha(status.warning.content, 0x40)
    case .danger: return feedbackWithAlpha(status.danger.content, 0x40)
    }
  }

  func ink(for tone: MobileTone) -> UInt32 {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return surfaces.onSurfaceVariant
    case .accent: return scheme.onPrimaryContainer
    case .info: return status.info.content
    case .success: return status.success.content
    case .warning: return status.warning.content
    case .danger: return status.danger.content
    }
  }
}

func composeFeedbackNotice(
  message: String,
  title: String?,
  tone: MobileTone,
  icon: MobileIconName?,
  action: MobileFeedbackAction?,
  dismissLabel: String,
  onDismiss: (() -> Void)?,
  edgeToEdge: Bool,
  context: ComposeRenderContext
) -> any ComposeElement {
  let surface = context.surface(for: tone)
  let hairline = context.hairline(for: tone)
  let ink = context.ink(for: tone)
  let titleColor = tone == .neutral ? context.surfaces.onSurface : ink
  let messageColor = tone == .neutral ? context.surfaces.onSurfaceVariant : ink
  let hasTitle = title.map { !$0.isEmpty } ?? false

  func actionColor(_ action: MobileFeedbackAction) -> UInt32 {
    action.role == .destructive ? context.ink(for: .danger) : ink
  }

  let row = SwiftCompose.Row(
    horizontalSpacing: 10,
    verticalAlignment: hasTitle ? .top : .centerVertically,
    modifier: .empty
      .fillMaxWidth()
      .padding(horizontal: edgeToEdge ? 16 : 14, vertical: 12)
  ) {
    if let icon {
      composeVectorIcon(icon, size: 18, tone: nil, description: nil, context: context, tint: ink)
    }
    SwiftCompose.Column(verticalSpacing: 3, modifier: .empty.weight(1)) {
      if let title, !title.isEmpty {
        SwiftCompose.Text(title, fontSize: 14, fontWeight: .semiBold, color: titleColor)
      }
      SwiftCompose.Text(message, fontSize: 14, color: messageColor)
      if !edgeToEdge, let action {
        SwiftCompose.Button(variant: .text, enabled: context.isEnabled, onClick: action.action) {
          SwiftCompose.Text(
            action.title,
            fontSize: 14,
            fontWeight: .semiBold,
            color: context.isEnabled ? actionColor(action) : nil
          )
        }
      }
    }
    if edgeToEdge, let action {
      SwiftCompose.Button(variant: .text, enabled: context.isEnabled, onClick: action.action) {
        SwiftCompose.Text(
          action.title,
          fontSize: 14,
          fontWeight: .semiBold,
          color: context.isEnabled ? actionColor(action) : nil
        )
      }
    }
    if let onDismiss {
      SwiftCompose.IconButton(variant: .standard, enabled: context.isEnabled, onClick: onDismiss) {
        composeVectorIcon(
          .close,
          size: 16,
          tone: nil,
          description: dismissLabel,
          context: context,
          tint: context.isEnabled ? ink : nil
        )
      }
    }
  }

  if edgeToEdge {
    return SwiftCompose.Column(modifier: .empty.fillMaxWidth().background(surface)) {
      row
      SwiftCompose.HorizontalDivider(color: hairline)
    }
  } else {
    return SwiftCompose.Box(
      modifier: .empty
        .fillMaxWidth()
        .clipRounded(12)
        .background(surface)
        .border(width: 1, color: hairline, cornerRadius: 12)
    ) {
      row
    }
  }
}

extension Callout: View {
  public var body: some View {
    composeFeedbackNotice(
      message: message,
      title: title,
      tone: tone,
      icon: icon,
      action: action,
      dismissLabel: dismissLabel,
      onDismiss: onDismiss,
      edgeToEdge: false,
      context: ComposeRenderContext.current
    )
  }
}
#endif
