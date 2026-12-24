import NativeAPI
import SwiftUI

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
  private var icons: [NativeAPI.Image] = []
  private var menuListener: NativeAPI.ListenerId?
  private var keepAlive: NativeMenuSession?
  private(set) var opened = false
  private var finished = false
  private var timer: NativeAPI.RunLoopTimer?
  private var requestedOpen = false
  private(set) var cancelled = false
  private(set) var selected = false
  private(set) var tracking = false
  var didClose: () -> Void = {}
  var whileTracking: (() -> Void)?

  init(entries: [NativeMenuEntry], theme: Theme, iconSet: IconSet = .default, scale: CGFloat = 2) {
    menu = NativeAPI.Menu.create()
    guard let menu else { return }
    NativeMenuBuilder.fill(menu, entries: entries) { item, choice in
      configure(item, choice: choice, theme: theme, iconSet: iconSet, scale: scale)
    }
    menuListener = menu.addListener { [weak self] event in
      guard let self else { return }
      switch event {
      case .opened:
        self.opened = true
        // A synchronous backend can still be inside the opening timer's
        // callback. Use a separate timer for its nested tracking loop.
        if self.whileTracking != nil {
          self.timer = NativeAPI.RunLoopTimer(milliseconds: 16) { [weak self] in
            guard let self, !self.cancelled, !self.finished else { return }
            self.whileTracking?()
          }
        }
      case .closed:
        self.finish()
      default: break
      }
    }
  }

  private func configure(
    _ item: NativeAPI.MenuItem, choice: MenuItem, theme: Theme, iconSet: IconSet, scale: CGFloat
  ) {
    if let icon = choice.icon {
      let bodySize = SystemTypography.shared.getBodyFont().size
      let size = bodySize > 0 ? bodySize : theme.vars.bodyMedium.size
      let image = NativeAPI.Image.fromSwiftUIView(
        size: NativeAPI.Size(width: size, height: size), scale: scale, colorScheme: theme.colorScheme
      ) {
        icon.environment(\.dazzIconSize, size)
          .foregroundStyle(theme.vars.colorContent)
          .environment(\.theme, theme)
          .environment(\.iconSet, iconSet)
          .fixedSize()
      }
      if let image {
        icons.append(image)
        item.setIcon(image)
      }
    }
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
    // Leave the SwiftUI update before entering a backend's native tracking loop.
    timer = NativeAPI.RunLoopTimer(milliseconds: 1) { [weak self] in
      guard let self, !self.finished, !self.cancelled else { return }
      self.timer?.invalidate()
      self.timer = nil
      self.requestedOpen = true
      if !menu.open(strategy, placement: placement) { self.finish() }
    }
  }

  func cancel() {
    guard !finished else { return }
    cancelled = true
    if requestedOpen { _ = menu?.close() }
    if !opened { finish() }
  }

  private func finish() {
    guard !finished else { return }
    finished = true
    if tracking { Self.trackingCount -= 1 }
    tracking = false
    timer?.invalidate()
    timer = nil
    whileTracking = nil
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
