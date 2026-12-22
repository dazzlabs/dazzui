import FluentIcons
import typealias NativeAPI.ListenerId
import struct NativeAPI.ModifierKey
import enum NativeAPI.RecordedShortcutAction
import enum NativeAPI.ShortcutKeyDisposition
import class NativeAPI.Window
import class NativeAPI.WindowShortcutRecorder
import SwiftUI

private let keyGlyphs: [String: String] = [
  "Space": "Space",
  "Enter": "↩",
  "NumpadEnter": "⌤",
  "Tab": "⇥",
  "Backspace": "⌫",
  "Delete": "⌦",
  "ArrowUp": "↑",
  "ArrowDown": "↓",
  "ArrowLeft": "←",
  "ArrowRight": "→",
  "Home": "↖",
  "End": "↘",
  "PageUp": "⇞",
  "PageDown": "⇟",
  "Minus": "-",
  "Equal": "=",
  "BracketLeft": "[",
  "BracketRight": "]",
  "Backslash": "\\",
  "Semicolon": ";",
  "Quote": "'",
  "Comma": ",",
  "Period": ".",
  "Slash": "/",
  "Backquote": "`",
]

/// Maps normalized NativeAPI keys to the glyph vocabulary used by the public formatter.
extension ShortcutEvent {
  init(key: String, modifiers: ModifierKey) {
    let names = [
      "return": "Enter", "enter": "Enter", "space": "Space", "tab": "Tab",
      "backspace": "Backspace", "delete": "Delete", "up": "ArrowUp", "down": "ArrowDown",
      "left": "ArrowLeft", "right": "ArrowRight", "home": "Home", "end": "End",
      "pageup": "PageUp", "pagedown": "PageDown",
    ]
    self.init(
      key: names[key.lowercased()] ?? key.uppercased(),
      ctrlKey: modifiers.contains(.ctrl), altKey: modifiers.contains(.alt),
      shiftKey: modifiers.contains(.shift), metaKey: modifiers.contains(.meta))
  }
}

public struct ShortcutEvent: Sendable, Equatable {
  /// The physical key, named as the web names it — `KeyT`, `Digit2`, `Space`.
  public var code: String
  /// The character or key name the press produced.
  public var key: String
  public var ctrlKey: Bool
  public var altKey: Bool
  public var shiftKey: Bool
  public var metaKey: Bool

  public init(
    code: String = "",
    key: String = "",
    ctrlKey: Bool = false,
    altKey: Bool = false,
    shiftKey: Bool = false,
    metaKey: Bool = false
  ) {
    self.code = code
    self.key = key
    self.ctrlKey = ctrlKey
    self.altKey = altKey
    self.shiftKey = shiftKey
    self.metaKey = metaKey
  }
}
private func isASCIIUpper(_ byte: UInt8) -> Bool {
  byte >= 0x41 && byte <= 0x5A
}

private func isASCIIDigit(_ byte: UInt8) -> Bool {
  byte >= 0x30 && byte <= 0x39
}

private func isKeyLetterCode(_ code: String) -> Bool {
  let utf8 = code.utf8
  guard utf8.count == 4, code.hasPrefix("Key"), let last = utf8.last else { return false }
  return isASCIIUpper(last)
}

private func isDigitCode(_ code: String) -> Bool {
  let utf8 = code.utf8
  if utf8.count == 6, code.hasPrefix("Digit"), let last = utf8.last {
    return isASCIIDigit(last)
  }
  if utf8.count == 7, code.hasPrefix("Numpad"), let last = utf8.last {
    return isASCIIDigit(last)
  }
  return false
}

private func isFunctionKey1To20(_ value: String) -> Bool {
  let utf8 = value.utf8
  guard let first = utf8.first, first == 0x46 else { return false } // 'F'
  let rest = utf8.dropFirst()
  switch rest.count {
  case 1:
    let d = rest[rest.startIndex]
    return d >= 0x31 && d <= 0x39 // 1...9
  case 2:
    let a = rest[rest.startIndex]
    let b = rest[rest.index(after: rest.startIndex)]
    if a == 0x31 { return isASCIIDigit(b) } // 10...19
    return a == 0x32 && b == 0x30 // 20
  default:
    return false
  }
}

private func isAnyFunctionKey(_ value: String) -> Bool {
  let utf8 = value.utf8
  guard utf8.count >= 2, utf8.first == 0x46 else { return false }
  return utf8.dropFirst().allSatisfy(isASCIIDigit)
}

private func isPrintableASCII(_ value: String) -> Bool {
  let utf8 = value.utf8
  guard utf8.count == 1, let byte = utf8.first else { return false }
  return byte >= 0x21 && byte <= 0x7E
}

private func keyGlyph(_ code: String, _ key: String) -> String? {
  if let glyph = keyGlyphs[code] { return glyph }
  if isKeyLetterCode(code) { return String(code.dropFirst(3)) }
  if isDigitCode(code) { return String(code.suffix(1)) }
  if isFunctionKey1To20(code) { return code }

  // No position — a synthetic event, an on-screen keyboard — so fall back to
  // the character, which is only trustworthy while it is plain ASCII.
  if code.isEmpty {
    if key == " " { return "Space" }
    if let glyph = keyGlyphs[key] { return glyph }
    if isFunctionKey1To20(key) { return key }
    if isPrintableASCII(key) { return key.uppercased() }
  }
  return nil
}
private func modifierGlyphs(_ event: ShortcutEvent) -> String {
  var glyphs = ""
  if event.ctrlKey { glyphs += "⌃" }
  if event.altKey { glyphs += "⌥" }
  if event.shiftKey { glyphs += "⇧" }
  if event.metaKey { glyphs += "⌘" }
  return glyphs
}
public func formatShortcut(_ event: ShortcutEvent) -> String? {
  guard let key = keyGlyph(event.code, event.key) else { return nil }

  let isFunctionKey = isAnyFunctionKey(key)
  if !isFunctionKey && !event.ctrlKey && !event.altKey && !event.metaKey {
    return nil
  }

  let mods = modifierGlyphs(event)
  if key.count > 1 {
    return "\(mods)\(mods.isEmpty ? "" : " ")\(key)"
  }
  return "\(mods)\(key)"
}
public enum ShortcutRecorderState: String, CaseIterable, Sendable {
  case `default`
  case error
}
public struct ShortcutRecorder: View {
  /// The bound keys as printed — `⌥⇧2`, `⌥ Space`. Empty means unbound.
  public var value: String
  public var onValueChange: (String) -> Void
  /// Called on clear or ⌫ while recording; defaults to `onValueChange("")`.
  public var onClear: (() -> Void)?
  /// Shown while idle and unbound.
  public var placeholder: String
  /// Shown while the control waits for a key.
  public var recordingLabel: String
  /// Accessible name of the clear button.
  public var clearLabel: String
  public var state: ShortcutRecorderState
  public var disabled: Bool
  public var tint: Tint
  /// Accessible name of the recorder itself.
  public var accessibilityLabel: String?

  @Environment(\.theme) private var theme
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @FocusState private var focused: Bool

  @State private var recording = false
  /// Modifiers held right now, printed while recording.
  @State private var held = ""
  /// Set for a beat after a press the recorder could not take.
  @State private var rejected = false
  @State private var rejectTimer = RejectFlashTimer()
  @Environment(\.dazzWindow) private var window
  @State private var host: NativeAPI.Window?
  @StateObject private var recorder = WindowShortcutRecorder()
  @State private var monitor: (window: NativeAPI.Window, id: ListenerId)?

  public init(
    value: String,
    onValueChange: @escaping (String) -> Void,
    onClear: (() -> Void)? = nil,
    placeholder: String = "Record shortcut",
    recordingLabel: String = "Press keys…",
    clearLabel: String = "Clear shortcut",
    state: ShortcutRecorderState = .default,
    disabled: Bool = false,
    tint: Tint = .primary,
    accessibilityLabel: String? = nil
  ) {
    self.value = value
    self.onValueChange = onValueChange
    self.onClear = onClear
    self.placeholder = placeholder
    self.recordingLabel = recordingLabel
    self.clearLabel = clearLabel
    self.state = state
    self.disabled = disabled
    self.tint = tint
    self.accessibilityLabel = accessibilityLabel
  }

  private var glass: Bool { allowsGlass && !disabled && state != .error }

  public var body: some View {
    let vars = theme.vars

    Pressable(
      action: beginRecording,
      enabled: !disabled,
      cornerRadius: vars.radiusMedium
    ) { interaction in
      Text(label)
        .font(.system(size: vars.labelMedium.size, weight: labelWeight))
        .lineLimit(1)
        .foregroundStyle(content)
        // Room for the clear button, mirrored on the left so the keys stay
        // centred whether or not it is there.
        .padding(.horizontal, clearable ? vars.spacing8 : vars.spacing3)
        .frame(minWidth: vars.shortcutRecorderWidth)
        .frame(height: vars.controlMediumSize)
        .background(glass ? Color.clear : surface)
        .clipShape(RoundedRectangle(cornerRadius: vars.radiusMedium, style: .circular))
        #if os(macOS)
          .background {
            if #available(macOS 26.0, *), glass {
              ControlGlass(
                radius: vars.radiusMedium,
                tint: recording ? vars.ramp(tint)[600].opacity(vars.focusGlowAlpha) : surface.opacity(0.2),
                interactive: true
              )
            }
          }
        #endif
        .border(border, width: vars.strokeHairline, cornerRadius: vars.radiusMedium)
        // The glow behind the field: the accent while listening, danger for a
        // press it could not take.
        .focusRing(
          visible: glow != nil,
          color: glow ?? .clear,
          cornerRadius: vars.radiusMedium,
          width: vars.focusWidth
        )
        .opacity(disabled ? Self.disabledOpacity : 1)
        .animation(vars.motion, value: recording)
        .animation(vars.motion, value: rejected)
        .glassPress(glass && interaction.pressed)
    }
    .overlay(alignment: .trailing) {
      if clearable {
        ClearButton(label: clearLabel, action: clear)
          .padding(.trailing, vars.spacing2)
      }
    }
    .accessibilityLabel(accessibilityLabel ?? "")
    .focused($focused)
    .focusRing(
      visible: focused && !disabled,
      color: vars.focusRing,
      cornerRadius: vars.radiusMedium,
      width: vars.focusWidth
    )
    .onChange(of: focused) { isFocused in
      // Clicking away cancels, the way the blur handler does.
      if !isFocused { stop() }
    }
    .onNativeWindowChange { host = $0 }
    .onChange(of: (window ?? host)?.id) { _ in stop() }
    .onChange(of: disabled) { if $0 { stop() } }
    .onChange(of: rejected) { isRejected in
      if isRejected {
        rejectTimer.schedule(after: Self.rejectFlash) {
          rejected = false
        }
      } else {
        rejectTimer.cancel()
      }
    }
    .onDisappear {
      stop()
      rejectTimer.cancel()
    }
  }

  /// How long a refused press flashes for. A beat, not a token — nothing else
  /// in the system times a flash.
  private static var rejectFlash: Double { 0.36 }

  /// The stylesheet dims a disabled recorder rather than flattening it: the
  /// stored binding still has to be readable.
  private static var disabledOpacity: CGFloat { 0.6 }

  private var bound: Bool { value != "" }

  private var label: String {
    if recording { return held.isEmpty ? recordingLabel : held }
    return bound ? value : placeholder
  }

  /// Unbound, or waiting with nothing held: the label is a prompt, not a value.
  private var showsGlyphs: Bool {
    recording ? !held.isEmpty : bound
  }

  private var clearable: Bool { bound && !recording && !disabled }

  private var labelWeight: Font.Weight {
    showsGlyphs ? .bold : .medium
  }

  private var content: Color {
    let vars = theme.vars
    if disabled { return vars.colorContentFaint }
    if state == .error { return vars.colorDanger[800] }
    if !showsGlyphs { return vars.colorContentMuted }
    return vars.colorContent
  }

  private var surface: Color {
    let vars = theme.vars
    if state == .error { return vars.colorDanger[50] }
    return recording ? vars.colorSurface : vars.colorSurfaceMuted
  }

  /// A press the recorder could not take flashes a danger ring rather than
  /// beeping — the resting fill stays, because the flash is about the press,
  /// not the stored value. A *stored* conflict repaints the whole chip.
  private var border: Color {
    let vars = theme.vars
    if state == .error || rejected { return vars.colorDanger[600] }
    return recording ? vars.ramp(tint)[600] : vars.colorBorderStrong
  }

  private var glow: Color? {
    let vars = theme.vars
    if rejected { return vars.colorDanger[50] }
    if recording { return vars.ramp(tint)[600].opacity(vars.focusGlowAlpha) }
    return nil
  }

  private func beginRecording() {
    guard !recording, let target = window ?? host ?? WindowInput.focusedWindow else { return }
    guard recorder.start(in: target, onStop: endRecording, handler: handle) else { return }
    recording = true
    focused = true
    updateHeld(target.currentModifiers)
    let id = target.addListener { event in
      if case .modifiersChanged(_, let flags) = event { updateHeld(flags) }
    }
    monitor = (target, id)
  }

  private func updateHeld(_ flags: UInt32) {
    held = modifierGlyphs(ShortcutEvent(key: "", modifiers: ModifierKey(rawValue: flags)))
  }

  private func stop() {
    recorder.stop()
  }

  private func endRecording() {
    if let monitor { _ = monitor.window.removeListener(monitor.id) }
    monitor = nil
    recording = false
    held = ""
  }

  private func clear() {
    stop()
    if let onClear {
      onClear()
    } else {
      onValueChange("")
    }
  }

  private func handle(_ action: RecordedShortcutAction) -> ShortcutKeyDisposition {
    guard recording else { return .passThrough }
    switch action {
    case .cancel: stop()
    case .clear: clear()
    case .recorded(let accelerator):
      let key = accelerator.key ?? ""
      if key == "escape" {
        stop()
      } else if let next = formatShortcut(ShortcutEvent(key: key, modifiers: accelerator.modifiers)) {
        stop()
        onValueChange(next)
      } else {
        rejected = true
      }
    case .other(_, let down, _, let characters):
      if down, let characters, !characters.isEmpty { rejected = true }
    }
    return .consume
  }
}
private final class RejectFlashTimer {
  private var task: Task<Void, Never>?

  func schedule(after seconds: Double, action: @escaping @MainActor () -> Void) {
    task?.cancel()
    task = Task { @MainActor in
      try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
      guard !Task.isCancelled else { return }
      action()
    }
  }

  func cancel() {
    task?.cancel()
    task = nil
  }

  deinit {
    task?.cancel()
  }
}

private struct ClearButton: View {
  let label: String
  let action: () -> Void

  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool

  var body: some View {
    let vars = theme.vars

    Pressable(action: action, cornerRadius: vars.radiusNone, help: label) { state in
      Icon(.dismissCircle12Filled, size: vars.iconSmall)
        .foregroundStyle(
          state.hovered || state.pressed ? vars.colorContentSubtle : vars.colorContentFaint
        )
        .animation(vars.motion, value: state.controlState)
        .glassPress(state.enabled && state.pressed)
    }
    .accessibilityLabel(label)
    .focused($focused)
    .focusRing(
      visible: focused,
      color: vars.focusRing,
      cornerRadius: vars.radiusNone,
      width: vars.focusWidth
    )
  }
}
