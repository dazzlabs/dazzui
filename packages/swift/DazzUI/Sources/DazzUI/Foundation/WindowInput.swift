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
