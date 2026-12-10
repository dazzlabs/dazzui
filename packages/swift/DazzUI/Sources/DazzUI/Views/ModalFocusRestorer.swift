import Foundation

#if os(macOS)
  import AppKit
#elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
  import NativeAPI
#endif

/// Saves and restores window first-responder focus across modal dialog
/// presentation on macOS, and clears active native focus on Windows/Linux so
/// underlying controls do not retain a focus ring behind a modal scrim.
@MainActor
public final class ModalFocusRestorer {
  #if os(macOS)
    private weak var previousWindow: NSWindow?
    private weak var previousResponder: NSResponder?
  #endif

  public init() {}

  /// Captures the current key window and first responder, then clears focus so
  /// keyboard traversal starts inside the newly presented modal.
  public func captureAndClearFocus() {
    #if os(macOS)
      let keyWindow = NSApp?.keyWindow
      previousWindow = keyWindow
      previousResponder = keyWindow?.firstResponder
      DispatchQueue.main.async {
        keyWindow?.makeFirstResponder(nil)
      }
    #elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
      DispatchQueue.main.async {
        Application.shared.getPrimaryWindow()?.contentView?.blur()
      }
    #endif
  }

  /// Restores the previously captured first responder after the modal closes.
  public func restoreFocus() {
    #if os(macOS)
      let window = previousWindow
      let responder = previousResponder
      previousWindow = nil
      previousResponder = nil
      DispatchQueue.main.async {
        if let window, let responder {
          window.makeFirstResponder(responder)
        }
      }
    #endif
  }
}
