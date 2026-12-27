#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Toast: SwiftUI.View {
  public var body: some SwiftUI.View {
    ToastBody(
      message: message,
      tone: tone,
      icon: icon,
      action: action,
      dismissLabel: dismissLabel,
      onDismiss: onDismiss
    )
  }
}

private struct ToastBody: SwiftUI.View {
  let message: String
  let tone: MobileTone
  let icon: MobileIconName?
  let action: MobileFeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    let surface = palette.surface(for: tone)
    let hairline = tone == .neutral ? palette.colorBorderStrong : palette.hairline(for: tone)
    let ink = tone == .neutral ? palette.colorContent : palette.ink(for: tone)
    let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)

    SwiftUI.HStack(spacing: 10) {
      if let icon {
        MobileVectorIconView(name: icon, size: 17, pack: iconPack)
          .foregroundStyle(ink)
          .accessibilityHidden(true)
      }
      SwiftUI.Text(message)
        .font(.callout.weight(.medium))
        .foregroundStyle(ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
      if let action {
        let button = SwiftUI.Button(role: action.role, action: action.action) {
          SwiftUI.Text(action.title)
            .font(.callout.weight(.semibold))
        }
        .buttonStyle(.borderless)
        if isEnabled {
          button.foregroundStyle(action.role == .destructive ? palette.ink(for: .danger) : ink)
        } else {
          button
        }
      }
      if let onDismiss {
        SwiftUI.Button(action: onDismiss) {
          MobileVectorIconView(name: .close, size: 14, pack: iconPack)
            .frame(width: 24, height: 24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .foregroundStyle(isEnabled ? ink : palette.colorContentMuted)
        .accessibilityLabel(dismissLabel)
      }
    }
    .padding(.leading, 14)
    .padding(.trailing, onDismiss == nil ? 14 : 8)
    .padding(.vertical, 10)
    .background {
      shape.fill(palette.colorSurfaceOverlay)
      if tone != .neutral {
        shape.fill(surface)
      }
    }
    .overlay(shape.strokeBorder(hairline, lineWidth: 1))
    .shadow(color: .black.opacity(palette.isDark ? 0.32 : 0.10), radius: 10, y: 4)
    .accessibilityElement(children: .combine)
  }
}
#endif
