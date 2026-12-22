import NativeAPI

/// Saves a window's focus across modal presentation.
@MainActor
public final class ModalFocusRestorer {
  private var saved: (window: NativeAPI.Window, id: WindowFocusId)?

  public init() {}

  public func captureAndClearFocus() {
    captureAndClearFocus(in: WindowInput.focusedWindow)
  }

  /// Keep the focus token paired with its owner even if the active window changes.
  public func captureAndClearFocus(in window: NativeAPI.Window?) {
    if let saved { _ = saved.window.discardSavedFocus(saved.id) }
    saved = nil
    guard let window else { return }
    let id = window.saveFocus()
    if id != 0 { saved = (window, id) }
    window.clearFocus()
  }

  public func restoreFocus() {
    guard let saved else { return }
    self.saved = nil
    _ = saved.window.restoreFocus(saved.id)
  }

  deinit {
    if let saved { _ = saved.window.discardSavedFocus(saved.id) }
  }
}
