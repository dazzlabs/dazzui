import NativeAPI
import SwiftUI
import FluentIcons

/// A single-line TextField whose secure editor is replaced only while revealed.
public struct PasswordField: SwiftUI.View {
  @Binding private var text: String
  private var placeholder: String
  private var size: TextFieldSize
  private var state: TextFieldState
  private var enabled: Bool
  private var visibility: Binding<Bool>?
  private var showLabel: String
  private var hideLabel: String
  private var capsLockLabel: String?
  private var newPassword: Bool
  private var onSubmit: (() -> Void)?
  @State private var revealed = false
  @State private var capsLock = false
  @State private var focusRequest = 0
  @FocusState private var focused: Bool
  @Environment(\.theme) private var theme
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @Environment(\.dazzWindow) private var window
  @State private var host: NativeAPI.Window?
  @State private var monitor: (window: NativeAPI.Window, id: ListenerId)?

  public init(text: Binding<String>, placeholder: String = "", size: TextFieldSize = .medium,
              state: TextFieldState = .default, enabled: Bool = true,
              visible: Binding<Bool>? = nil, newPassword: Bool = false,
              showLabel: String = "Show password",
              hideLabel: String = "Hide password", capsLockLabel: String? = "Caps Lock",
              onSubmit: (() -> Void)? = nil) {
    self._text = text
    self.placeholder = placeholder
    self.size = size
    self.state = state
    self.enabled = enabled
    self.visibility = visible
    self.showLabel = showLabel
    self.hideLabel = hideLabel
    self.capsLockLabel = capsLockLabel
    self.newPassword = newPassword
    self.onSubmit = onSubmit
  }

  public var body: some SwiftUI.View {
    let shown = visibility ?? $revealed
    // The enclosing TextField owns the material in both secure and plain modes.
    let highlight = allowsGlass && enabled && state != .error && shown.wrappedValue
    TextField(text: $text, placeholder: placeholder, size: size, state: state, enabled: enabled,
              secure: !shown.wrappedValue, onSubmit: onSubmit, trailing: {
      HStack(spacing: theme.vars.spacing1) {
        if let capsLockLabel, enabled && focused && capsLock {
          Text(capsLockLabel)
            .font(.system(size: theme.vars.captionSmall.size))
            .foregroundStyle(theme.vars.colorContentMuted)
        }
        IconButton(label: shown.wrappedValue ? hideLabel : showLabel,
                   icon: shown.wrappedValue ? .eyeOff20Regular : .eye20Regular,
                   size: .small, variant: highlight ? .tinted : .plain,
                   tint: highlight ? .primary : .neutral, enabled: enabled) {
          focused = false
          shown.wrappedValue.toggle()
          focusRequest += 1
        }
      }
    })
    .focused($focused)
    .onChange(of: focusRequest) { _ in
      // Let the replacement editor join the focus chain first.
      if enabled { Task { @MainActor in focused = true } }
    }
    .modifier(PasswordContentType(newPassword: newPassword))
    .onNativeWindowChange { host = $0 }
    .onChange(of: (window ?? host)?.id) { _ in updateMonitor() }
    .onChange(of: focused && enabled && capsLockLabel != nil) { _ in updateMonitor() }
    .onAppear { updateMonitor() }
    .onDisappear { stopMonitoring() }
  }

  private func updateMonitor() {
    stopMonitoring()
    guard focused, enabled, capsLockLabel != nil,
      let target = window ?? host ?? WindowInput.focusedWindow
    else { return }
    capsLock = target.isCapsLockOn
    let id = target.addListener { event in
      guard case .modifiersChanged = event else { return }
      MainActor.assumeIsolated {
        capsLock = target.isCapsLockOn
      }
    }
    monitor = (target, id)
  }

  private func stopMonitoring() {
    if let monitor { _ = monitor.window.removeListener(monitor.id) }
    monitor = nil
    capsLock = false
  }
}

private struct PasswordContentType: ViewModifier {
  let newPassword: Bool

  func body(content: Content) -> some SwiftUI.View {
    if #available(macOS 14, *), newPassword {
      content.textContentType(.newPassword)
    } else {
      content.textContentType(.password)
    }
  }
}
