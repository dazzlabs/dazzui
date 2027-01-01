import NativeAPI

/// Saves a window's focus across modal presentation.
@MainActor
public final class ModalFocusRestorer {
  private let restorer = WindowFocusRestorer()

  public init() {}

  public func captureAndClearFocus() {
    restorer.captureAndClearFocus(in: WindowInput.focusedWindow)
  }

  /// Keep the focus token paired with its owner even if the active window changes.
  public func captureAndClearFocus(in window: NativeAPI.Window?) {
    restorer.captureAndClearFocus(in: window)
  }

  public func restoreFocus() {
    restorer.restoreFocus()
  }
}
