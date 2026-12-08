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
          #if os(Linux) && !CROSS_SWIFTUI_HARMONY
            if let gtk4 = (targetWindow.flatMap { GTK4Backend.host(for: $0.id) })
              ?? GTK4Backend.primaryHost
            {
              gtk4.toggleMaximize()
              return
            }
          #endif
          _ = targetWindow?.performTitleBarDoubleClick()
        }
        .gesture(
          DragGesture(minimumDistance: 2)
            .onChanged { value in
              guard !dragging else { return }
              dragging = true
              #if os(Linux) && !CROSS_SWIFTUI_HARMONY
                if let gtk4 = (targetWindow.flatMap { GTK4Backend.host(for: $0.id) })
                  ?? GTK4Backend.primaryHost
                {
                  gtk4.startDragging()
                } else {
                  targetWindow?.startDragging()
                }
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
        guard let window = targetWindow, !window.isFullScreen else {
          dragging = false
          return
        }
        let anchor: NativeAPI.Point
        if window.isMaximized {
          let width = max(1.0, window.contentBounds.width)
          let ratio = max(0.0, min(1.0, Double(value.startLocation.x) / width))
          window.unmaximize()
          anchor = NativeAPI.Point(
            x: window.bounds.width * ratio,
            y: min(Double(value.startLocation.y), 24.0)
          )
        } else {
          let offsetX = window.contentBounds.x - window.bounds.x
          let offsetY = window.contentBounds.y - window.bounds.y
          anchor = NativeAPI.Point(
            x: Double(value.startLocation.x) + offsetX,
            y: Double(value.startLocation.y) + offsetY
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
