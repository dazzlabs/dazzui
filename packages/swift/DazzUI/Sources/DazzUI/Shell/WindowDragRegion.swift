import NativeAPI
import SwiftUI

public extension SwiftUI.View {
  /// Makes a stretch of custom chrome behave like a native window titlebar:
  /// dragging bare space moves the window and double-clicking performs the
  /// platform's titlebar double-click action (zoom/minimize/maximize).
  func windowDragRegion() -> some SwiftUI.View {
    background(WindowDragRegion())
  }
}

/// An invisible region that hands pointer drags and titlebar double-clicks to
/// the enclosing native window.
public struct WindowDragRegion: SwiftUI.View {
  private enum DragState {
    case idle
    case handled
    case tracking(WindowDragSession)
  }

  // Reset even when the system takes over the drag and consumes the release.
  @Environment(\.dazzWindow) private var window
  @StateObject private var anchor = HostWindowAnchor()
  @GestureState private var drag = DragState.idle

  public init() {}

  public var body: some SwiftUI.View {
    if #available(macOS 15, iOS 18, *) {
      region.allowsWindowActivationEvents()
    } else {
      region
    }
  }

  private var region: some SwiftUI.View {
    SwiftUI.Color.clear
      .nativeWindowAnchor(anchor)
      .contentShape(SwiftUI.Rectangle())
      .onTapGesture(count: 2) {
        let target = window ?? anchor.window ?? Self.targetWindow(
          cursor: DisplayManager.shared.getCursorPosition())
        _ = target?.performTitleBarDoubleClick()
      }
      .gesture(
        DragGesture(minimumDistance: 2, coordinateSpace: .global)
          .updating($drag) { value, state, _ in
            guard case .idle = state else { return }
            state = startDrag(translation: value.translation)
          }
      )
  }

  private func startDrag(translation: CGSize) -> DragState {
    let cursor = DisplayManager.shared.getCursorPosition()
    guard let window = window ?? anchor.window ?? Self.targetWindow(
      cursor: cursor, dx: translation.width, dy: translation.height
    ), !window.isFullScreen else {
      return .handled
    }

    if WindowDragSession.isRecommendedForCapturedGesture(),
       let session = WindowDragSession.create()
    {
      // Pointer capture can starve the system move loop until button-up.
      // Keep the session alive for the duration of this gesture.
      let bounds = window.bounds
      let anchor: NativeAPI.Point
      if window.isMaximized {
        window.unmaximize()
        anchor = Self.dragAnchor(
          cursor: cursor,
          bounds: bounds,
          restoredWidth: window.bounds.width
        )
      } else {
        anchor = Self.dragAnchor(cursor: cursor, bounds: bounds)
      }
      if session.start(window, anchor: anchor) {
        return .tracking(session)
      }
    }

    window.startDragging()
    return .handled
  }

  static func dragAnchor(
    cursor: NativeAPI.Point,
    bounds: NativeAPI.Rectangle,
    restoredWidth: Double? = nil
  ) -> NativeAPI.Point {
    let raw = NativeAPI.Point(x: cursor.x - bounds.x, y: cursor.y - bounds.y)
    guard let restoredWidth else { return raw }
    let ratio = min(1, max(0, raw.x / max(1, bounds.width)))
    return NativeAPI.Point(x: restoredWidth * ratio, y: min(24, max(0, raw.y)))
  }

  static func targetWindow(
    cursor: NativeAPI.Point, dx: Double = 0, dy: Double = 0
  ) -> NativeAPI.Window? {
    let manager = WindowManager.shared
    // The cursor may already have crossed into a different window by the
    // time the drag threshold is reached. Hit-test the original press.
    let press = NativeAPI.Point(x: cursor.x - dx, y: cursor.y - dy)
    if let window = manager.getWindowAtPoint(press, excludedWindowId: 0) {
      return window
    }
    // Without global pointer coordinates NativeAPI reports (0, 0). A miss
    // anywhere else must not move an unrelated focused window.
    guard cursor.x == 0, cursor.y == 0, let current = manager.getCurrent(), current.isFocused else {
      return nil
    }
    return current
  }
}
