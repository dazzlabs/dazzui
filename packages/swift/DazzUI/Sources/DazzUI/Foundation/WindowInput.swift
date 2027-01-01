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
typealias EditorCommand = NativeEditorCommand

extension SwiftUI.View {
  func editorCommands(
    active: Bool,
    composing: Binding<Bool>? = nil,
    handle: @escaping (EditorCommand) -> Bool
  ) -> AnyView {
    AnyView(
      modifier(DazzEditorCommandsModifier(active: active, composing: composing, handle: handle))
    )
  }
}

private struct DazzEditorCommandsModifier: ViewModifier {
  let active: Bool
  let composing: Binding<Bool>?
  let handle: (EditorCommand) -> Bool
  @Environment(\.dazzWindow) private var window

  func body(content: Content) -> some SwiftUI.View {
    content.onEditorCommand(
      active: active,
      in: window,
      composing: composing,
      perform: handle
    )
  }
}
