import NativeAPI

#if os(macOS)
  import AppKit

  public extension NSWindow {
    private static weak var dazzWindowFollowingPointer: NSWindow?

    /// True while ``followPointer(from:)`` is actively moving this window.
    ///
    /// Custom `NSWindow` subclasses can return the proposed frame unchanged
    /// from `constrainFrameRect(_:to:)` while this holds, allowing smooth
    /// drags across displays with differing backing scales; the top edge is
    /// settled below the menu bar on release.
    var isFollowingPointer: Bool {
      NSWindow.dazzWindowFollowingPointer === self
    }

    /// Moves the window directly with the pointer until mouse-up, keeping
    /// AppKit's frame authoritative across mixed-DPI display transitions.
    func followPointer(from event: NSEvent) {
      NSWindow.dazzWindowFollowingPointer = self
      defer { NSWindow.dazzWindowFollowingPointer = nil }

      let pointerStart = DisplayManager.shared.getCursorPosition()
      let leftStart = frame.minX
      let topStart = frame.maxY

      trackEvents(
        matching: [.leftMouseDragged, .leftMouseUp],
        timeout: NSEvent.foreverDuration,
        mode: .eventTracking
      ) { nextEvent, stop in
        guard let nextEvent, nextEvent.type == .leftMouseDragged else {
          stop.pointee = true
          return
        }
        let pointer = DisplayManager.shared.getCursorPosition()
        let size = self.frame.size
        self.setFrame(
          NSRect(
            x: leftStart + pointer.x - pointerStart.x,
            y: topStart - (pointer.y - pointerStart.y) - size.height,
            width: size.width,
            height: size.height
          ),
          display: false
        )
      }

      keepTopEdgeBelowMenuBar()
    }

    private func keepTopEdgeBelowMenuBar() {
      let displays = DisplayManager.shared.getAll()
      guard let primary = displays.first(where: \.isPrimary) else { return }
      // NativeAPI uses points measured down from the primary display's top edge.
      let window = NativeAPI.Rectangle(
        x: frame.minX, y: primary.size.height - frame.maxY, width: frame.width, height: frame.height)
      let screens = displays.map { display in
        let origin = display.position
        let size = display.size
        return WindowDragDisplay(
          bounds: .init(x: origin.x, y: origin.y, width: size.width, height: size.height),
          workAreaTop: display.workArea.y)
      }
      let offset = WindowDragDisplay.topInset(for: window, on: screens)
      guard offset > 0 else { return }
      setFrame(frame.offsetBy(dx: 0, dy: -offset), display: false)
    }
  }
#endif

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
