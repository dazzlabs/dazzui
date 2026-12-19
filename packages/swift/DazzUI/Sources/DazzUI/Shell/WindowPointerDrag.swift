import NativeAPI

@MainActor
public extension NativeAPI.Window {
  // A single primary pointer can move only one window at a time. Starting
  // again retargets the same session without ending the previous drag.
  private static let pointerDragSession: WindowDragSession? = {
    guard let session = WindowDragSession.create() else { return nil }
    session.addListener { event in
      guard case .ended(let windowId, _) = event else { return }
      MainActor.assumeIsolated {
        WindowManager.shared.get(windowId)?.keepTopEdgeInWorkArea()
      }
    }
    return session
  }()

  /// Whether this window is currently following the primary pointer.
  var isFollowingPointer: Bool {
    guard let session = Self.pointerDragSession else { return false }
    return session.isActive && session.windowId == id
  }

  /// Starts following the primary pointer at its current offset in the window.
  /// Returns immediately. On release the top edge settles inside the display's
  /// work area. Returns false if global pointer tracking is unavailable.
  @discardableResult
  func followPointer() -> Bool {
    guard let session = Self.pointerDragSession else { return false }
    let cursor = DisplayManager.shared.getCursorPosition()
    let origin = position
    let anchor = NativeAPI.Point(x: cursor.x - origin.x, y: cursor.y - origin.y)
    return session.start(self, anchor: anchor)
  }

  private func keepTopEdgeInWorkArea() {
    let displays = DisplayManager.shared.getAll().map { display in
      let origin = display.position
      let size = display.size
      return WindowDragDisplay(
        bounds: .init(x: origin.x, y: origin.y, width: size.width, height: size.height),
        workAreaTop: display.workArea.y)
    }
    let frame = bounds
    let offset = WindowDragDisplay.topInset(for: frame, on: displays)
    guard offset > 0 else { return }
    setPosition(.init(x: frame.x, y: frame.y + offset))
  }
}

struct WindowDragDisplay {
  let bounds: NativeAPI.Rectangle
  let workAreaTop: Double

  /// Prefer the display just inside the window's top edge. In a gap between
  /// displays, use the one containing the largest part of the window.
  static func topInset(for window: NativeAPI.Rectangle, on displays: [Self]) -> Double {
    let x = window.x + window.width / 2
    let y = window.y + 1
    var largestArea = 0.0
    var offset = 0.0
    for display in displays {
      let b = display.bounds
      let inset = max(0, display.workAreaTop - window.y)
      if x >= b.x && x < b.x + b.width && y > b.y && y <= b.y + b.height {
        return inset
      }
      let width = min(window.x + window.width, b.x + b.width) - max(window.x, b.x)
      let height = min(window.y + window.height, b.y + b.height) - max(window.y, b.y)
      let area = max(0, width) * max(0, height)
      if area > largestArea {
        largestArea = area
        offset = inset
      }
    }
    return offset
  }
}
