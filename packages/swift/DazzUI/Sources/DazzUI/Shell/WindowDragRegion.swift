import SwiftUI

#if os(macOS)
  import AppKit
#elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
  import NativeAPI
#endif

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
  public init() {}

  public var body: some SwiftUI.View {
    #if os(macOS)
      MacOSWindowDragRegion()
    #elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
      PortableWindowDragRegion()
    #else
      SwiftUI.Color.clear
    #endif
  }
}

#if os(macOS)
  private struct MacOSWindowDragRegion: NSViewRepresentable {
    func makeNSView(context: Context) -> WindowDragNSView { WindowDragNSView() }
    func updateNSView(_ view: WindowDragNSView, context: Context) {}
  }

  private final class WindowDragNSView: NSView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
      guard let window else { return }
      if event.clickCount == 2 {
        Self.handleDoubleClick(window)
        return
      }
      window.performDrag(with: event)
    }

    private static func handleDoubleClick(_ window: NSWindow) {
      switch UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") {
      case "Minimize":
        window.performMiniaturize(nil)
      case "None":
        break
      default:
        window.performZoom(nil)
      }
    }
  }
#elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
  private struct PortableWindowDragRegion: SwiftUI.View {
    @Environment(\.nativeWindow) private var nativeWindow
    @State private var dragging = false
    #if os(Windows) && !CROSS_SWIFTUI_HARMONY
      @State private var dragSession: WindowDragSession?
    #endif

    private var targetWindow: NativeAPI.Window? {
      nativeWindow ?? Application.shared.getPrimaryWindow()
    }

    var body: some SwiftUI.View {
      SwiftUI.Color.clear
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
          _ = targetWindow?.performTitleBarDoubleClick()
        }
        .gesture(
          DragGesture(minimumDistance: 2)
            .onChanged { value in
              guard !dragging else { return }
              dragging = true
              #if os(Linux) && !CROSS_SWIFTUI_HARMONY
                targetWindow?.startDragging()
                DispatchQueue.main.async {
                  dragging = false
                }
              #elseif os(Windows) && !CROSS_SWIFTUI_HARMONY
                startWindowsDrag(value: value)
              #else
                targetWindow?.startDragging()
              #endif
            }
            .onEnded { _ in
              dragging = false
              #if os(Windows) && !CROSS_SWIFTUI_HARMONY
                dragSession?.cancel()
                dragSession = nil
              #endif
            }
        )
    }

    #if os(Windows) && !CROSS_SWIFTUI_HARMONY
      /// Uses `WindowDragSession` (timer-polled `GetCursorPos` + `GetAsyncKeyState` +
      /// `SetWindowPos`) instead of `WM_NCLBUTTONDOWN(HTCAPTION)` on WinUI 3 XAML
      /// Islands. `DesktopChildSiteBridge` holds CoreInput pointer capture until
      /// `WM_LBUTTONUP`, which starves `WM_NCLBUTTONDOWN`'s modal loop while the
      /// button is held down and then glues the window to the cursor after release.
      private func startWindowsDrag(value: DragGesture.Value) {
        _ = value
        guard let window = targetWindow, !window.isFullScreen else {
          dragging = false
          return
        }
        // `DragGesture` coordinates are local to the drag region (e.g. offset
        // past the sidebar inside a split toolbar). Derive the anchor from the
        // live global cursor and window bounds so dragging starts with zero jump
        // from any region in the window.
        let cursor = DisplayManager.shared.getCursorPosition()
        let bounds = window.bounds
        let anchor: NativeAPI.Point
        if window.isMaximized {
          let ratio = max(0.0, min(1.0, (cursor.x - bounds.x) / max(1.0, bounds.width)))
          let localY = max(0.0, min(cursor.y - bounds.y, 24.0))
          window.unmaximize()
          anchor = NativeAPI.Point(
            x: window.bounds.width * ratio,
            y: localY
          )
        } else {
          anchor = NativeAPI.Point(
            x: cursor.x - bounds.x,
            y: cursor.y - bounds.y
          )
        }
        dragSession?.cancel()
        guard let session = WindowDragSession.create() else {
          dragging = false
          return
        }
        _ = session.addListener { event in
          switch event {
          case .ended, .cancelled:
            dragging = false
            dragSession = nil
          case .moved:
            break
          }
        }
        dragSession = session
        if !session.start(window, anchor: anchor) {
          dragging = false
          dragSession = nil
        }
      }
    #endif
  }
#endif
