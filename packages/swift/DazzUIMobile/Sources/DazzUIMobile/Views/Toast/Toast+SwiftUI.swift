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
  let tone: Tone
  let icon: IconName?
  let action: FeedbackAction?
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

private struct MobileToastModifier: ViewModifier {
  let message: String?
  let tone: Tone
  let icon: IconName?
  let revision: Int
  let duration: Double
  let action: FeedbackAction?
  let onDismiss: (() -> Void)?

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @SwiftUI.State private var dismissedKey: String? = nil

  private var activeKey: String? {
    guard let message, !message.isEmpty else { return nil }
    return "\(revision):\(message)"
  }

  func body(content: Content) -> some View {
    let isInteractive = action != nil || onDismiss != nil
    let isVisible = activeKey != nil && activeKey != dismissedKey
    content
      .overlay(alignment: .bottom) {
        if isVisible, let message, let key = activeKey {
          Toast(message, tone: tone, icon: icon, action: action, onDismiss: onDismiss)
            .padding()
            .allowsHitTesting(isInteractive)
            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            .id(key)
            .task(id: key) {
              guard duration.isFinite, duration > 0 else { return }
              try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
              guard !Task.isCancelled else { return }
              dismissedKey = key
              onDismiss?()
            }
        }
      }
      .animation(
        reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.3, dampingFraction: 0.85),
        value: isVisible
      )
  }
}

public extension SwiftUI.View {
  /// Overlay a standalone transient ``Toast`` at the bottom of any view when
  /// `message` is non-empty, auto-dismissing after `duration` seconds.
  func mobileToast(
    message: String?,
    tone: Tone = .neutral,
    icon: IconName? = nil,
    revision: Int = 0,
    duration: Double = 2.0,
    action: FeedbackAction? = nil,
    onDismiss: (() -> Void)? = nil
  ) -> some SwiftUI.View {
    modifier(
      MobileToastModifier(
        message: message,
        tone: tone,
        icon: icon,
        revision: revision,
        duration: duration,
        action: action,
        onDismiss: onDismiss
      )
    )
  }

  /// Overlay a standalone transient ``Toast`` bound to an optional message string,
  /// clearing the binding to `nil` when dismissed or after `duration` seconds.
  func mobileToast(
    message: SwiftUI.Binding<String?>,
    tone: Tone = .neutral,
    icon: IconName? = nil,
    duration: Double = 2.0,
    action: FeedbackAction? = nil
  ) -> some SwiftUI.View {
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
