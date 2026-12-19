import NativeAPI

#if os(macOS) || ((os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY)
  import SwiftUI
  #if os(macOS)
    import AppKit
  #endif

  // The native backend needs a host anchor to position and dismiss a popup.
  internal var canPresentNativeMenus: Bool { NativeAPI.Menu.isBackendSupported(.native) }

  /// Owns a single popup and every item listener, including nested choices.
  /// NativeAPI opens synchronously on Windows and asynchronously on macOS/Linux.
  @MainActor
  internal final class NativeMenuSession {
    let menu: NativeAPI.Menu?
    private static var trackingCount = 0
    static var isTracking: Bool { trackingCount > 0 }
    private var listeners: [(NativeAPI.MenuItem, NativeAPI.ListenerId)] = []
    private var menuListener: NativeAPI.ListenerId?
    private var keepAlive: NativeMenuSession?
    private(set) var opened = false
    private var finished = false
    private var timer: NativeAPI.RunLoopTimer?
    // A session presents once. Reuse its coordinate origin while polling the cursor.
    private(set) lazy var primaryHeight = DisplayManager.shared.getPrimary()?.size.height
    #if os(Windows) || os(Linux)
      private var pendingOpen: (() -> Void)?
    #endif
    private(set) var cancelled = false
    private(set) var selected = false
    private(set) var tracking = false
    var didClose: () -> Void = {}
    var whileTracking: (() -> Void)?

    init(entries: [NativeMenuEntry], theme: Theme, scale: CGFloat = 2) {
      menu = NativeAPI.Menu.create()
      guard let menu else { return }
      NativeMenuBuilder.fill(menu, entries: entries) { item, choice in
        configure(item, choice: choice, theme: theme, scale: scale)
      }
      menuListener = menu.addListener { [weak self] event in
        guard let self else { return }
        switch event {
        case .opened:
          self.opened = true
        case .closed:
          self.finish()
        default: break
        }
      }
    }

    private func configure(
      _ item: NativeAPI.MenuItem, choice: MenuItem, theme: Theme, scale: CGFloat
    ) {
      #if os(macOS)
        if let icon = choice.icon {
          let renderer = ImageRenderer(
            content:
              icon.environment(\.dazzIconSize, NSFont.systemFontSize)
              .foregroundStyle(Color(nsColor: .labelColor))
              .environment(\.theme, theme).environment(\.colorScheme, theme.colorScheme)
              .fixedSize())
          renderer.scale = scale
          if let cgImage = renderer.cgImage,
            let data = NSBitmapImageRep(cgImage: cgImage).representation(
              using: .png, properties: [:]),
            let image = NativeAPI.Image.fromBase64(data.base64EncodedString())
          {
            item.setIcon(image)
          }
        }
      #endif
      guard choice.items == nil, !choice.disabled, let action = choice.onSelect else { return }
      let listener = item.addListener { [weak self] event in
        guard case .itemClicked = event, let self,
          !self.cancelled, !self.selected, !self.finished
        else { return }
        self.selected = true
        action()
      }
      listeners.append((item, listener))
    }

    func present(strategy: NativeAPI.PositioningStrategy?, placement: NativeAPI.Placement) {
      guard !cancelled, !finished, !tracking else { return }
      guard let menu, menu.itemCount > 0, let strategy else {
        finish()
        return
      }
      tracking = true
      Self.trackingCount += 1
      keepAlive = self
      timer = NativeAPI.RunLoopTimer(milliseconds: 20) { [weak self] in
        MainActor.assumeIsolated { self?.tick() }
      }
      #if os(macOS)
        if !menu.open(strategy, placement: placement) { finish() }
      #else
        // Leave the render transaction before entering Win32's nested menu loop.
        pendingOpen = { [weak self] in
          guard let self else { return }
          if !menu.open(strategy, placement: placement) { self.finish() }
        }
      #endif
    }

    private func tick() {
      #if os(Windows) || os(Linux)
        if let open = pendingOpen {
          pendingOpen = nil
          if cancelled { finish() } else { open() }
          return
        }
      #endif
      if cancelled && opened { _ = menu?.close() } else if !cancelled && opened { whileTracking?() }
    }

    func cancel() {
      cancelled = true
      #if os(macOS)
        _ = menu?.close()
        if !opened { finish() }
      #else
        if opened { _ = menu?.close() }
      #endif
      // No native open has been queued yet: nothing needs to keep us alive.
      if !tracking { finish() }
    }

    private func finish() {
      guard !finished else { return }
      finished = true
      if tracking { Self.trackingCount -= 1 }
      tracking = false
      #if os(Windows) || os(Linux)
        pendingOpen = nil
      #endif
      timer?.invalidate()
      timer = nil
      didClose()
      keepAlive = nil
    }

    static func placement(side: PopoverSide, align: MenuAlign) -> NativeAPI.Placement {
      switch (side, align) {
      case (.top, .start): return .topStart
      case (.top, .center): return .top
      case (.top, .end): return .topEnd
      case (.bottom, .start): return .bottomStart
      case (.bottom, .center): return .bottom
      case (.bottom, .end): return .bottomEnd
      case (.leading, .start): return .leftStart
      case (.leading, .center): return .left
      case (.leading, .end): return .leftEnd
      case (.trailing, .start): return .rightStart
      case (.trailing, .center): return .right
      case (.trailing, .end): return .rightEnd
      }
    }

    deinit {
      if let menuListener { _ = menu?.removeListener(menuListener) }
      for (item, listener) in listeners { _ = item.removeListener(listener) }
    }
  }

  #if os(macOS)
    extension NativeMenuSession {
      func present(
        at point: NSPoint, in view: NSView, side: PopoverSide = .bottom, align: MenuAlign = .start
      ) {
        guard let window = view.window, let primaryHeight else {
          finish()
          return
        }
        let screen = window.convertPoint(toScreen: view.convert(point, to: nil))
        present(
          strategy: .absolute(NativeAPI.Point(x: screen.x, y: primaryHeight - screen.y)),
          placement: Self.placement(side: side, align: align))
      }
    }
  #endif
#else
  internal let canPresentNativeMenus = false
#endif
