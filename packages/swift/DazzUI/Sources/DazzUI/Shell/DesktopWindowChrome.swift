import NativeAPI
import SwiftUI

/// Coordinates a custom desktop titlebar. Platforms with system-provided
/// caption buttons (such as macOS) keep their native window chrome, while
/// desktop-capable hosts whose `NativeAPI.Window.isCloseSupported()` is `true`
/// (including Windows, Linux, and Web desktop mode) dynamically enable custom
/// ``PlatformWindowCaptionButtons``.
@MainActor
public enum DesktopWindowChrome {
  private static var controllers: [WindowId: DesktopChromeController] = [:]

  /// Resolves the custom window caption style for the active platform and
  /// window capability set. Returns `nil` when native system controls are used
  /// (macOS) or when closing windows is unsupported.
  internal static func resolvedStyle(
    platformDisplayName: String,
    isCloseSupported: Bool,
    linuxStyle: LinuxDesktopStyle? = nil,
    detectLinuxStyle: () -> LinuxDesktopStyle = { LinuxDesktopStyle.detect() }
  ) -> DesktopChromeController.Style? {
    guard isCloseSupported else { return nil }
    switch platformDisplayName {
    case "macOS":
      return nil
    case "Windows":
      return .windows
    case "Linux":
      return .linux(linuxStyle ?? detectLinuxStyle())
    default:
      if let linuxStyle {
        return .linux(linuxStyle)
      }
      return .windows
    }
  }

  private static func currentStyle(linuxStyle: LinuxDesktopStyle? = nil)
    -> DesktopChromeController.Style?
  {
    resolvedStyle(
      platformDisplayName: DeviceInfo.shared.platformDisplayName,
      isCloseSupported: NativeAPI.Window.isCloseSupported(),
      linuxStyle: linuxStyle
    )
  }

  /// Whether the current host environment dynamically enables custom desktop
  /// caption buttons via ``PlatformWindowCaptionButtons``.
  public static var supportsCustomCaptionButtons: Bool {
    currentStyle() != nil
  }

  static var controller: DesktopChromeController? {
    controller(for: Application.shared.getPrimaryWindow())
  }

  static func controller(
    for window: NativeAPI.Window?,
    linuxStyle: LinuxDesktopStyle? = nil
  ) -> DesktopChromeController? {
    guard let style = currentStyle(linuxStyle: linuxStyle),
      let window, !window.isStatusBarWindow
    else { return nil }
    let id = window.id
    if let existing = controllers[id] { return existing }
    let chrome = DesktopChromeController(style: style)
    chrome.onClose = { controllers[id] = nil }
    controllers[id] = chrome
    return chrome
  }

  /// Attach the supplied window, or the application's primary window. A host
  /// that knows its Linux desktop can supply a more specific control style.
  public static func attach(
    to window: NativeAPI.Window? = nil,
    minimumSize: NativeAPI.Size? = nil,
    titlebarHeight: Double,
    linuxStyle: LinuxDesktopStyle? = nil
  ) {
    guard let target = window ?? Application.shared.getPrimaryWindow(),
      let controller = controller(for: target, linuxStyle: linuxStyle)
    else { return }
    controller.attach(
      to: target, minimumSize: minimumSize, titlebarHeight: titlebarHeight, linuxStyle: linuxStyle)
  }

  public static func updateTitlebarHeight(_ height: Double, in window: NativeAPI.Window? = nil) {
    guard let target = window ?? Application.shared.getPrimaryWindow() else { return }
    controllers[target.id]?.updateTitlebarHeight(height)
  }
}

@MainActor
final class DesktopChromeController {
  enum Style: Equatable {
    case windows
    case linux(LinuxDesktopStyle)
  }

  struct State: Equatable {
    var style: Style
    var isMaximized = false
    var isFocused = true
    var isFullScreen = false
  }

  var onClose: (() -> Void)?
  var isAttached: Bool { window != nil }
  private let defaultStyle: Style
  private(set) var state: State {
    didSet {
      guard state != oldValue else { return }
      for observer in observers.values { observer(state) }
    }
  }
  private var observers: [Int: (State) -> Void] = [:]
  private var nextObserver = 0
  private var window: NativeAPI.Window?
  private var listener: ListenerId?
  private var titlebarHeight = 0.0

  init(style: Style) {
    defaultStyle = style
    state = State(style: style)
  }

  func observe(_ update: @escaping (State) -> Void) -> () -> Void {
    nextObserver += 1
    let id = nextObserver
    observers[id] = update
    update(state)
    return { [weak self] in self?.observers[id] = nil }
  }

  func attach(
    to target: NativeAPI.Window, minimumSize: NativeAPI.Size?, titlebarHeight: Double,
    linuxStyle: LinuxDesktopStyle? = nil
  ) {
    self.titlebarHeight = titlebarHeight
    var style = defaultStyle
    if case .linux = defaultStyle, let linuxStyle { style = .linux(linuxStyle) }
    if window?.id != target.id {
      detach()
      window = target
      let size = target.contentSize
      if target.titleBarStyle == .normal {
        target.setTitleBarStyle(.hidden)
      }
      target.setHasShadow(style != .linux(.omarchy))
      if !target.isVisible, size.width > 0, size.height > 0 {
        target.setContentSize(size)
      }
      listener = target.addListener { [weak self] event in
        MainActor.assumeIsolated { self?.handle(event) }
      }
    } else if state.style != style {
      target.setHasShadow(style != .linux(.omarchy))
    }
    if let minimumSize { target.setMinimumSize(minimumSize) }
    syncState(style: style)
  }

  func detach() {
    if let window {
      if let listener { _ = window.removeListener(listener) }
      if NativeAPI.Window.isMaximizeButtonBoundsSupported() {
        _ = window.setMaximizeButtonBounds(.init(x: 0, y: 0, width: 0, height: 0))
      }
    }
    window = nil
    listener = nil
  }

  func updateTitlebarHeight(_ height: Double) {
    guard abs(height - titlebarHeight) > 0.1 else { return }
    titlebarHeight = height
    updateMaximizeBounds()
  }

  func minimize() { window?.minimize() }
  func close() { _ = window?.close() }

  func toggleMaximize() {
    guard let window else { return }
    if window.isMaximized {
      window.unmaximize()
    } else {
      window.maximize()
    }
  }

  private func handle(_ event: WindowEvent) {
    switch event {
    case .focused: state.isFocused = true
    case .blurred: state.isFocused = false
    case .maximized, .restored, .resized, .enteredFullScreen, .exitedFullScreen, .scaleFactorChanged:
      syncState(style: state.style)
    case .closed:
      detach()
      state = State(style: defaultStyle)
      onClose?()
    default: break
    }
  }

  private func syncState(style: Style) {
    guard let window else { return }
    state = State(
      style: style, isMaximized: window.isMaximized, isFocused: window.isFocused,
      isFullScreen: window.isFullScreen)
    updateMaximizeBounds()
  }

  private func updateMaximizeBounds() {
    guard let window, NativeAPI.Window.isMaximizeButtonBoundsSupported() else { return }
    _ = window.setMaximizeButtonBounds(Self.maximizeButtonBounds(
      width: window.contentSize.width,
      height: titlebarHeight,
      fullScreen: state.isFullScreen,
      isMaximizable: window.isMaximizable
    ))
  }

  // The maximize button is the middle of the three trailing caption buttons.
  static func maximizeButtonBounds(
    width: Double, height: Double, fullScreen: Bool, isMaximizable: Bool = true
  ) -> NativeAPI.Rectangle {
    let button = Double(WindowChromeMetrics.windowsCaptionButtonWidth)
    guard isMaximizable, !fullScreen, width >= button * 3, height > 0 else {
      return .init(x: 0, y: 0, width: 0, height: 0)
    }
    return .init(x: width - button * 2, y: 0, width: button, height: height)
  }
}

/// Custom caption buttons for desktop-capable windows (Windows, Linux, and
/// other hosts such as Web desktop mode where `Window.isCloseSupported()` is
/// true).
public struct PlatformWindowCaptionButtons: SwiftUI.View {
  public var height: Double
  @Environment(\.dazzWindow) private var window
  @State private var host: NativeAPI.Window?
  @State private var state: DesktopChromeController.State?
  @State private var stopObserving: (() -> Void)?

  public init(height: Double) {
    self.height = height
  }

  public var body: some SwiftUI.View {
    let target = window ?? host ?? Application.shared.getPrimaryWindow()
    Group {
      if let target, let chrome = DesktopWindowChrome.controller(for: target) {
        controls(chrome, state: state ?? chrome.state)
          .id(target.id)
          .onAppear {
            if !chrome.isAttached {
              chrome.attach(to: target, minimumSize: nil, titlebarHeight: height)
            }
            stopObserving?()
            stopObserving = chrome.observe { state = $0 }
          }
          .onChange(of: height) { chrome.updateTitlebarHeight($0) }
          .onDisappear {
            stopObserving?()
            stopObserving = nil
          }
      }
    }
    .onNativeWindowChange { host = $0 }
  }

  @ViewBuilder
  private func controls(_ chrome: DesktopChromeController, state: DesktopChromeController.State)
    -> some SwiftUI.View
  {
    switch state.style {
    case .windows:
      WindowsCaptionButtons(
        isMaximized: state.isMaximized, isFocused: state.isFocused,
        isFullScreen: state.isFullScreen, height: height,
        onMinimize: chrome.minimize, onToggleMaximize: chrome.toggleMaximize, onClose: chrome.close)
    case .linux(let style):
      LinuxWindowControlButtons(
        style: style, isMaximized: state.isMaximized, isFocused: state.isFocused,
        isFullScreen: state.isFullScreen, height: height,
        onMinimize: chrome.minimize, onToggleMaximize: chrome.toggleMaximize, onClose: chrome.close)
    }
  }
}

/// Platform-resolved close button for modal and utility windows without
/// minimize or maximize controls.
///
/// Renders nothing on platforms with native system window controls (macOS),
/// ``WindowsCaptionCloseButton`` on Windows, and ``LinuxWindowCloseButton``
/// (adapted to the active ``LinuxDesktopStyle``) on Linux.
public struct PlatformWindowCloseButton: SwiftUI.View {
  public var height: Double
  public var label: String
  public var action: (() -> Void)?
  @Environment(\.dazzWindow) private var window
  @State private var host: NativeAPI.Window?
  @State private var state: DesktopChromeController.State?
  @State private var stopObserving: (() -> Void)?

  public init(
    height: Double,
    label: String = "Close window",
    action: (() -> Void)? = nil
  ) {
    self.height = height
    self.label = label
    self.action = action
  }

  public var body: some SwiftUI.View {
    let target = window ?? host ?? Application.shared.getPrimaryWindow()
    Group {
      if let target, let chrome = DesktopWindowChrome.controller(for: target) {
        let resolvedState = state ?? chrome.state
        let performClose = action ?? chrome.close
        closeControl(
          style: resolvedState.style,
          isFocused: resolvedState.isFocused,
          action: performClose
        )
        .id(target.id)
        .onAppear {
          if !chrome.isAttached {
            chrome.attach(to: target, minimumSize: nil, titlebarHeight: height)
          }
          stopObserving?()
          stopObserving = chrome.observe { state = $0 }
        }
        .onChange(of: height) { chrome.updateTitlebarHeight($0) }
        .onDisappear {
          stopObserving?()
          stopObserving = nil
        }
      }
    }
    .onNativeWindowChange { host = $0 }
  }

  @ViewBuilder
  private func closeControl(
    style: DesktopChromeController.Style,
    isFocused: Bool,
    action: @escaping () -> Void
  ) -> some SwiftUI.View {
    switch style {
    case .windows:
      WindowsCaptionCloseButton(
        isFocused: isFocused,
        height: height,
        label: label,
        action: action
      )
    case .linux(let linuxStyle):
      LinuxWindowCloseButton(
        style: linuxStyle,
        isFocused: isFocused,
        height: height,
        label: label,
        action: action
      )
    }
  }
}
