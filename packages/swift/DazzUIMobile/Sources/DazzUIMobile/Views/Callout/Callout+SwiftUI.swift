#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Callout: SwiftUI.View {
  public var body: some SwiftUI.View {
    MobileNoticeBody(
      message: message,
      title: title,
      tone: tone,
      icon: icon,
      action: action,
      dismissLabel: dismissLabel,
      onDismiss: onDismiss,
      edgeToEdge: false
    )
  }
}

internal struct MobileNoticeBody: SwiftUI.View {
  let message: String
  let title: String?
  let tone: MobileTone
  let icon: MobileIconName?
  let action: MobileFeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?
  let edgeToEdge: Bool

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    let surface = palette.surface(for: tone)
    let hairline = palette.hairline(for: tone)
    let ink = palette.ink(for: tone)
    let titleColor = tone == .neutral ? palette.colorContent : ink
    let messageColor = tone == .neutral ? palette.colorContentSecondary : ink
    let hasTitle = title.map { !$0.isEmpty } ?? false

    let row = SwiftUI.HStack(alignment: hasTitle ? .top : .center, spacing: 10) {
      if let icon {
        MobileVectorIconView(name: icon, size: 18, pack: iconPack)
          .foregroundStyle(ink)
          .padding(.top, hasTitle ? 2 : 0)
          .accessibilityHidden(true)
      }
      SwiftUI.VStack(alignment: .leading, spacing: 3) {
        if let title, !title.isEmpty {
          SwiftUI.Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(titleColor)
            .fixedSize(horizontal: false, vertical: true)
        }
        SwiftUI.Text(message)
          .font(.subheadline)
          .foregroundStyle(messageColor)
          .fixedSize(horizontal: false, vertical: true)
        if !edgeToEdge, let action {
          actionButton(action, ink: ink)
            .padding(.top, 4)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      if edgeToEdge, let action {
        actionButton(action, ink: ink)
      }

      if let onDismiss {
        SwiftUI.Button(action: onDismiss) {
          MobileVectorIconView(name: .close, size: 15, pack: iconPack)
            .frame(width: 28, height: 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .foregroundStyle(isEnabled ? ink : palette.colorContentMuted)
        .accessibilityLabel(dismissLabel)
      }
    }

    if edgeToEdge {
      row
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(surface)
        .overlay(alignment: .bottom) {
          Rectangle().fill(hairline).frame(height: 1)
        }
    } else {
      let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
      row
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(surface, in: shape)
        .overlay(shape.strokeBorder(hairline, lineWidth: 1))
    }
  }

  @SwiftUI.ViewBuilder
  private func actionButton(_ action: MobileFeedbackAction, ink: Color) -> some SwiftUI.View {
    let button = SwiftUI.Button(role: action.role, action: action.action) {
      SwiftUI.Text(action.title)
        .font(.subheadline.weight(.semibold))
    }
    .buttonStyle(.borderless)
    if isEnabled {
      button.foregroundStyle(action.role == .destructive ? palette.ink(for: .danger) : ink)
    } else {
      button
    }
  }
}
#endif
