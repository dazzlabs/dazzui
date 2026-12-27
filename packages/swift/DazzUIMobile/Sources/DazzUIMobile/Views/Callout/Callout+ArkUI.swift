#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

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

extension ArkUIRenderContext {
  func surface(for tone: MobileTone) -> UInt32 {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return scheme.compBackgroundSecondary
    case .accent: return scheme.compEmphasizeSecondary
    case .info: return status.info.container
    case .success: return status.success.container
    case .warning: return status.warning.container
    case .danger: return status.danger.container
    }
  }

  func hairline(for tone: MobileTone) -> UInt32 {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return scheme.compDivider
    case .accent: return feedbackWithAlpha(scheme.brand, 0x40)
    case .info: return feedbackWithAlpha(status.info.content, 0x40)
    case .success: return feedbackWithAlpha(status.success.content, 0x40)
    case .warning: return feedbackWithAlpha(status.warning.content, 0x40)
    case .danger: return feedbackWithAlpha(status.danger.content, 0x40)
    }
  }

  func ink(for tone: MobileTone) -> UInt32 {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return scheme.fontSecondary
    case .accent: return scheme.fontEmphasize
    case .info: return status.info.content
    case .success: return status.success.content
    case .warning: return status.warning.content
    case .danger: return status.danger.content
    }
  }
}

func arkUIFeedbackIcon(
  _ name: MobileIconName,
  size: Double,
  color: UInt32?,
  description: String?,
  context: ArkUIRenderContext
) -> SwiftArkUI.VectorIcon {
  let glyph = MobileVectorGlyph.resolve(name, pack: context.iconPack)
  if glyph.isStroked {
    let scaledStroke = glyph.viewBox > 0 ? max(glyph.strokeWidth * (size / glyph.viewBox), 1.5) : 2.0
    return SwiftArkUI.VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: nil,
      fillCurrentContent: false,
      strokeColor: color,
      strokeCurrentContent: color == nil,
      strokeWidth: scaledStroke,
      contentDescription: description
    )
  } else {
    return SwiftArkUI.VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: color,
      fillCurrentContent: color == nil,
      strokeColor: nil,
      strokeCurrentContent: false,
      strokeWidth: 0,
      contentDescription: description
    )
  }
}

func arkUIFeedbackNotice(
  message: String,
  title: String?,
  tone: MobileTone,
  icon: MobileIconName?,
  action: MobileFeedbackAction?,
  dismissLabel: String,
  onDismiss: (() -> Void)?,
  edgeToEdge: Bool,
  context: ArkUIRenderContext
) -> any ArkUIElement {
  let surface = context.surface(for: tone)
  let hairline = context.hairline(for: tone)
  let ink = context.ink(for: tone)
  let titleColor = tone == .neutral ? context.scheme.fontPrimary : ink
  let messageColor = tone == .neutral ? context.scheme.fontSecondary : ink
  let hasTitle = title.map { !$0.isEmpty } ?? false

  func actionColor(_ action: MobileFeedbackAction) -> UInt32 {
    action.role == .destructive ? context.ink(for: .danger) : ink
  }

  let row = SwiftArkUI.Row(
    space: 10,
    alignItems: hasTitle ? .top : .center,
    modifier: .empty
      .widthPercent(100)
      .padding(horizontal: edgeToEdge ? 16 : 14, vertical: 12)
  ) {
    if let icon {
      arkUIFeedbackIcon(icon, size: 18, color: ink, description: nil, context: context)
    }
    SwiftArkUI.Column(space: 3, alignItems: .start, modifier: .empty.weight(1)) {
      if let title, !title.isEmpty {
        SwiftArkUI.Text(title, fontSize: 14, fontWeight: .medium, fontColor: titleColor)
      }
      SwiftArkUI.Text(message, fontSize: 14, fontColor: messageColor)
      if !edgeToEdge, let action {
        SwiftArkUI.Button(
          action.title,
          buttonStyle: .textual,
          fontColor: context.isEnabled ? actionColor(action) : nil,
          enabled: context.isEnabled,
          onClick: action.action
        )
      }
    }
    if edgeToEdge, let action {
      SwiftArkUI.Button(
        action.title,
        buttonStyle: .textual,
        fontColor: context.isEnabled ? actionColor(action) : nil,
        enabled: context.isEnabled,
        onClick: action.action
      )
    }
    if let onDismiss {
      SwiftArkUI.IconButton(buttonStyle: .textual, enabled: context.isEnabled, onClick: onDismiss) {
        arkUIFeedbackIcon(
          .close,
          size: 16,
          color: context.isEnabled ? ink : nil,
          description: dismissLabel,
          context: context
        )
      }
    }
  }

  if edgeToEdge {
    return SwiftArkUI.Column(modifier: .empty.widthPercent(100).backgroundColor(surface)) {
      row
      SwiftArkUI.Divider(color: hairline)
    }
  } else {
    return SwiftArkUI.Row(
      modifier: .empty
        .widthPercent(100)
        .backgroundColor(surface)
        .borderRadius(12)
        .border(width: 1, color: hairline)
    ) {
      row
    }
  }
}

extension Callout: View {
  public var body: some View {
    arkUIFeedbackNotice(
      message: message,
      title: title,
      tone: tone,
      icon: icon,
      action: action,
      dismissLabel: dismissLabel,
      onDismiss: onDismiss,
      edgeToEdge: false,
      context: ArkUIRenderContext.current
    )
  }
}
#endif
