import SwiftUI

/// A preference row with a switch: the setting every app's settings page is
/// mostly made of.
///
/// ```swift
/// SettingToggle(
///   "Show tray icon",
///   subtitle: "Keep DazzDesk in the menu bar",
///   checked: store.showsTrayIcon
/// ) { store.showsTrayIcon = $0 }
/// ```
public struct SettingToggle: View {
  public var title: String
  public var subtitle: String?
  public var checked: Bool
  public var tint: Tint
  public var enabled: Bool
  public var onCheckedChange: (Bool) -> Void

  @Environment(\.accessibilityDisplayPreferences) private var preferences

  public init(
    _ title: String,
    subtitle: String? = nil,
    checked: Bool,
    tint: Tint = .primary,
    enabled: Bool = true,
    onCheckedChange: @escaping (Bool) -> Void
  ) {
    self.title = title
    self.subtitle = subtitle
    self.checked = checked
    self.tint = tint
    self.enabled = enabled
    self.onCheckedChange = onCheckedChange
  }

  public var body: some View {
    PreferenceRow(title: title, subtitle: subtitle, tint: tint, trailing: {
      Switch(
        checked: checked,
        onCheckedChange: onCheckedChange,
        size: .medium,
        tint: tint,
        enabled: enabled
      )
      .accessibleSwitch(label: title, isOn: checked)
    })
  }
}

/// The standard settings window: a `Dialog` with a header (title, optional
/// subtitle, a close button), a scrolling body of `PreferenceSection`s and an
/// optional footer, closed by Escape or the close button through `onClose`.
///
/// ```swift
/// SettingsDialog("Settings", onClose: { open = false }) {
///   AppearanceSettingsTab()
/// } footer: {
///   SettingsDialogFooter()
/// }
/// ```
public struct SettingsDialog<Content: View, Footer: View>: View {
  public var title: String
  public var subtitle: String?
  public var width: CGFloat?
  public var tone: DialogTone
  public var closeLabel: String
  public var onClose: () -> Void
  @ViewBuilder public var content: () -> Content
  @ViewBuilder public var footer: () -> Footer

  public init(
    _ title: String,
    subtitle: String? = nil,
    width: CGFloat? = nil,
    tone: DialogTone = .default,
    closeLabel: String = "Close",
    onClose: @escaping () -> Void,
    @ViewBuilder content: @escaping () -> Content,
    @ViewBuilder footer: @escaping () -> Footer
  ) {
    self.title = title
    self.subtitle = subtitle
    self.width = width
    self.tone = tone
    self.closeLabel = closeLabel
    self.onClose = onClose
    self.content = content
    self.footer = footer
  }

  public init(
    _ title: String,
    subtitle: String? = nil,
    width: CGFloat? = nil,
    tone: DialogTone = .default,
    closeLabel: String = "Close",
    onClose: @escaping () -> Void,
    @ViewBuilder content: @escaping () -> Content
  ) where Footer == EmptyView {
    self.init(
      title, subtitle: subtitle, width: width, tone: tone, closeLabel: closeLabel,
      onClose: onClose, content: content
    ) { EmptyView() }
  }

  public var body: some View {
    let resolvedSubtitle = subtitle.flatMap { $0.isEmpty ? nil : $0 }

    Dialog(width: width, tone: tone, onDismiss: onClose) {
      DialogHeader(
        title: title,
        subtitle: resolvedSubtitle,
        leading: { EmptyView() },
        accessory: {
          IconButton(label: closeLabel, size: .small, variant: .plain, action: onClose) {
            Icon(.close)
          }
          .accessibilityIdentifier("\(A11yID.Settings.window).close")
        }
      )
      DialogBody {
        content()
      }
      if Footer.self != EmptyView.self {
        DialogFooter {
          footer()
        }
      }
    }
    .accessibilityIdentifier(A11yID.Settings.window)
  }
}

/// A right-aligned pair of buttons for the settings window's footer, in the
/// platform's order: the action that confirms, then the one that dismisses.
public struct SettingsDialogFooter: View {
  public var confirmLabel: String
  public var cancelLabel: String
  public var onConfirm: (() -> Void)?
  public var onCancel: (() -> Void)?

  public init(
    confirmLabel: String = "Done",
    cancelLabel: String = "Cancel",
    onConfirm: (() -> Void)? = nil,
    onCancel: (() -> Void)? = nil
  ) {
    self.confirmLabel = confirmLabel
    self.cancelLabel = cancelLabel
    self.onConfirm = onConfirm
    self.onCancel = onCancel
  }

  public var body: some View {
    if let onCancel {
      Button(cancelLabel, action: onCancel)
    }
    if let onConfirm {
      Button(confirmLabel, action: onConfirm)
    }
  }
}
