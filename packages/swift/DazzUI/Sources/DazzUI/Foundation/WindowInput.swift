import NativeAPI
import SwiftUI

/// Read modifiers at the time of the action, including during a drag.
@MainActor
struct WindowInput: DynamicProperty {
  @Environment(\.dazzWindow) private var window

  static var focusedWindow: NativeAPI.Window? {
    let manager = WindowManager.shared
    if let current = manager.getCurrent(), current.isFocused { return current }
    return manager.getAll().first(where: \.isFocused)
  }

  var modifiers: ModifierKey {
    ModifierKey(rawValue: (window ?? Self.focusedWindow)?.currentModifiers ?? 0)
  }
}

extension SwiftUI.View {
  @ViewBuilder
  func resizeCursor(horizontal: Bool, active: Bool) -> some SwiftUI.View {
    #if os(macOS)
      if #available(macOS 15.0, *) {
        // Keep the cursor region on the handle. Two adjacent sidebars must
        // never save and restore one another's window-wide resize cursor.
        pointerStyle(horizontal ? .columnResize : .rowResize)
      } else {
        modifier(ResizeCursor(horizontal: horizontal, active: active))
      }
    #else
      modifier(ResizeCursor(horizontal: horizontal, active: active))
    #endif
  }
}

/// Scope the cursor to the hovered handle. Keep the wrapper alive while its
/// tracking area is active and release it even when the handle disappears.
private struct ResizeCursor: ViewModifier {
  let horizontal: Bool
  let active: Bool
  @Environment(\.dazzWindow) private var window
  @StateObject private var anchor = HostWindowAnchor()
  @State private var previous: (view: NativeAPI.View, cursor: ViewCursor)?

  func body(content: Content) -> some SwiftUI.View {
    content
      .nativeWindowAnchor(anchor)
      .onChange(of: active) { _ in update() }
      .onChange(of: (window ?? anchor.window)?.id) { _ in update() }
      .onChange(of: horizontal) { _ in update() }
      .onDisappear { reset() }
  }

  private func update() {
    reset()
    guard active, let view = (window ?? anchor.window ?? WindowInput.focusedWindow)?.contentView
    else { return }
    previous = (view, view.cursor)
    view.setCursor(horizontal ? .resizeHorizontal : .resizeVertical)
  }

  private func reset() {
    guard let previous else { return }
    previous.view.setCursor(previous.cursor)
    previous.view.dispose()
    self.previous = nil
  }
}

/// Let the input method handle candidate selection before editing commands.
enum EditorCommand: Equatable {
  case submit, cancel, erase, up, down

  init?(_ action: RecordedShortcutAction, composing: Bool) {
    guard !composing else { return nil }
    switch action {
    case .cancel: self = .cancel
    case .clear: self = .erase
    case .recorded(let key):
      guard key.modifiers.intersection([.meta, .alt, .shift, .ctrl]).isEmpty else { return nil }
      switch key.key {
      case "return", "enter": self = .submit
      case "up": self = .up
      case "down": self = .down
      default: return nil
      }
    case .other: return nil
    }
  }
}

extension SwiftUI.View {
  func editorCommands(
    active: Bool, handle: @escaping (EditorCommand) -> Bool
  ) -> AnyView {
    AnyView(
      background {
        if active { EditorCommandListener(handle: handle) }
      }
    )
  }
}

private struct EditorCommandListener: SwiftUI.View {
  let handle: (EditorCommand) -> Bool
  @Environment(\.dazzWindow) private var window
  @StateObject private var host = HostWindowAnchor()
  @StateObject private var recorder = WindowShortcutRecorder()

  // Keep the listener stable as search results change on each keystroke.
  private final class Handler {
    var action: ((EditorCommand) -> Bool)?
  }
  @State private var handler = Handler()

  var body: some SwiftUI.View {
    let target = host.window ?? window
    let _ = handler.action = handle
    SwiftUI.Color.clear
      .nativeWindowAnchor(host)
      .onAppear { listen(in: target ?? host.window ?? WindowInput.focusedWindow) }
      .onChange(of: target?.id) { _ in listen(in: target) }
      .onDisappear {
        recorder.stop()
        handler.action = nil
      }
  }

  private func listen(in target: NativeAPI.Window?) {
    guard let target else { recorder.stop(); return }
    recorder.start(in: target, stopOnBlur: false) { [weak handler] action in
      guard let command = EditorCommand(action, composing: target.isTextComposing),
        handler?.action?(command) == true
      else { return .passThrough }
      return .consume
    }
  }
}
