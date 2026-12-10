import Foundation
import SwiftUI

#if (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
  import NativeAPI
#endif

#if os(Linux) && !CROSS_SWIFTUI_HARMONY
  import Glibc
#endif

#if os(Windows) && !CROSS_SWIFTUI_HARMONY
  /// Hides the default Win32 titlebar on the workbench window while preserving
  /// DWM shadow, resize borders, and Windows 11 Snap Layouts on the custom
  /// maximize button.
  @MainActor
  final class WindowsWorkbenchChrome: ObservableObject {
    static let shared = WindowsWorkbenchChrome()
    static let buttonWidth: CGFloat = WindowChromeMetrics.windowsCaptionButtonWidth

    @Published private(set) var isMaximized = false
    @Published private(set) var isFocused = true
    @Published private(set) var isFullScreen = false

    private var attachedWindowId: WindowId?
    private var window: NativeAPI.Window?
    private var listenerId: ListenerId?
    private var titlebarHeight: Double = 38

    private init() {}

    func attach(to window: NativeAPI.Window, titlebarHeight: Double) {
      self.titlebarHeight = titlebarHeight
      if attachedWindowId == window.id {
        syncState()
        updateMaximizeBounds()
        return
      }
      if let previous = self.window, let listenerId {
        _ = previous.removeListener(listenerId)
      }
      self.window = window
      self.attachedWindowId = window.id
      let targetContentSize = window.contentSize
      window.setTitleBarStyle(.hidden)
      window.setHasShadow(true)
      if !window.isVisible, targetContentSize.width > 0, targetContentSize.height > 0 {
        window.setContentSize(targetContentSize)
      }
      syncState()
      updateMaximizeBounds()
      listenerId = window.addListener { [weak self] event in
        MainActor.assumeIsolated {
          self?.handle(event)
        }
      }
    }

    func updateTitlebarHeight(_ height: CGFloat) {
      let next = Double(height)
      guard abs(titlebarHeight - next) > 0.1 else { return }
      titlebarHeight = next
      updateMaximizeBounds()
    }

    func minimize() {
      (window ?? Application.shared.getPrimaryWindow())?.minimize()
    }

    func toggleMaximize() {
      guard let target = window ?? Application.shared.getPrimaryWindow() else { return }
      if target.isMaximized {
        target.unmaximize()
      } else {
        target.maximize()
      }
    }

    func close() {
      _ = (window ?? Application.shared.getPrimaryWindow())?.close()
    }

    private func handle(_ event: WindowEvent) {
      switch event {
      case .maximized:
        isMaximized = true
        updateMaximizeBounds()
      case .restored:
        isMaximized = false
        updateMaximizeBounds()
      case .resized:
        syncState()
        updateMaximizeBounds()
      case .focused:
        isFocused = true
      case .blurred:
        isFocused = false
      case .enteredFullScreen:
        isFullScreen = true
        updateMaximizeBounds()
      case .exitedFullScreen:
        isFullScreen = false
        syncState()
        updateMaximizeBounds()
      default:
        break
      }
    }

    private func syncState() {
      guard let window else { return }
      isMaximized = window.isMaximized
      isFullScreen = window.isFullScreen
      isFocused = window.isFocused
    }

    private func updateMaximizeBounds() {
      guard let window else { return }
      if isFullScreen {
        _ = window.setMaximizeButtonBounds(
          NativeAPI.Rectangle(x: 0, y: 0, width: 0, height: 0)
        )
        return
      }
      let width = window.contentSize.width
      guard width > Double(Self.buttonWidth * 3) else { return }
      _ = window.setMaximizeButtonBounds(
        NativeAPI.Rectangle(
          x: width - Double(Self.buttonWidth * 2),
          y: 0,
          width: Double(Self.buttonWidth),
          height: titlebarHeight
        )
      )
    }
  }
#elseif os(Linux) && !CROSS_SWIFTUI_HARMONY
  /// Hides the native titlebar on the Linux workbench window (including
  /// Omarchy's floating `hyprbars` decoration) and exposes system-adapted
  /// minimize, maximize/restore, and close actions.
  @MainActor
  final class LinuxWorkbenchChrome: ObservableObject {
    static let shared = LinuxWorkbenchChrome()

    let style: LinuxDesktopStyle

    @Published private(set) var isMaximized = false
    @Published private(set) var isFocused = true
    @Published private(set) var isFullScreen = false

    private(set) var attachedWindowId: WindowId?
    private var window: NativeAPI.Window?
    private var listenerId: ListenerId?
    private var hyprlandSyncGeneration = 0

    private init() {
      style = Self.detectDesktopStyle()
    }

    func attach(to window: NativeAPI.Window, minimumSize: CGSize? = nil) {
      if attachedWindowId == window.id {
        syncState()
        return
      }
      if let previous = self.window, let listenerId {
        _ = previous.removeListener(listenerId)
      }
      self.window = window
      self.attachedWindowId = window.id

      if style == .omarchy {
        Self.suppressOmarchyTitleBar()
        window.setTitleBarStyle(.hidden)
        window.setHasShadow(false)
      } else {
        let targetContentSize = window.contentSize
        window.setTitleBarStyle(.hidden)
        window.setHasShadow(true)
        if !window.isVisible, targetContentSize.width > 0, targetContentSize.height > 0 {
          window.setContentSize(targetContentSize)
        }
      }
      if let minimumSize {
        window.setMinimumSize(
          NativeAPI.Size(
            width: Double(minimumSize.width),
            height: Double(minimumSize.height)
          )
        )
      }

      syncState()
      listenerId = window.addListener { [weak self] event in
        MainActor.assumeIsolated {
          self?.handle(event)
        }
      }
    }

    func minimize() {
      if style == .omarchy,
        FileManager.default.isExecutableFile(atPath: "/usr/bin/omarchy-hyprland-window-minimize")
      {
        let env = Self.hyprlandEnvironment()
        DispatchQueue.global(qos: .userInitiated).async {
          _ = Self.runCommand(
            "/usr/bin/omarchy-hyprland-window-minimize", arguments: [], environment: env)
        }
        return
      }
      guard let target = window ?? Application.shared.getPrimaryWindow() else { return }
      target.minimize()
    }

    func toggleMaximize() {
      if style == .omarchy, let signature = Self.hyprlandSignature() {
        let pid = getpid()
        var env = ProcessInfo.processInfo.environment
        env["HYPRLAND_INSTANCE_SIGNATURE"] = signature
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
          let luaExpr =
            "hl.dsp.window.fullscreen({ mode = 'maximized', action = 'toggle', window = 'pid:\(pid)' })"
          let status = Self.runCommand(
            "/usr/bin/hyprctl", arguments: ["dispatch", luaExpr], environment: env)
          if status != 0 {
            _ = Self.runCommand(
              "/usr/bin/hyprctl", arguments: ["dispatch", "fullscreen", "1"], environment: env)
          }
          let state = Self.queryHyprlandFullscreenMode(pid: pid, environment: env)
          DispatchQueue.main.async {
            guard let self, let state else { return }
            self.isMaximized = (state == 1)
            self.isFullScreen = (state == 2)
          }
        }
        return
      }
      guard let target = window ?? Application.shared.getPrimaryWindow() else { return }
      if target.isMaximized {
        target.unmaximize()
      } else {
        target.maximize()
      }
    }

    func performTitleBarDoubleClick(on target: NativeAPI.Window?) {
      if style == .omarchy, target?.id == attachedWindowId || target == nil {
        toggleMaximize()
        return
      }
      _ = (target ?? window ?? Application.shared.getPrimaryWindow())?.performTitleBarDoubleClick()
    }

    func close() {
      _ = (window ?? Application.shared.getPrimaryWindow())?.close()
    }

    private func handle(_ event: WindowEvent) {
      switch event {
      case .maximized:
        if style != .omarchy {
          isMaximized = true
        } else {
          syncHyprlandState()
        }
      case .restored:
        if style != .omarchy {
          isMaximized = false
        } else {
          syncHyprlandState()
        }
      case .resized:
        syncState()
      case .focused:
        isFocused = true
      case .blurred:
        isFocused = false
      case .enteredFullScreen:
        isFullScreen = true
      case .exitedFullScreen:
        isFullScreen = false
        syncState()
      default:
        break
      }
    }

    private func syncState() {
      guard let window else { return }
      isFocused = window.isFocused
      if style == .omarchy {
        // Hyprland sets GDK_WINDOW_STATE_MAXIMIZED on floating windows too;
        // read the real Hyprland fullscreen mode (0 normal, 1 maximized, 2 fullscreen).
        syncHyprlandState()
      } else {
        isMaximized = window.isMaximized
        isFullScreen = window.isFullScreen
      }
    }

    private func syncHyprlandState() {
      guard let signature = Self.hyprlandSignature() else { return }
      hyprlandSyncGeneration += 1
      let generation = hyprlandSyncGeneration
      let pid = getpid()
      var env = ProcessInfo.processInfo.environment
      env["HYPRLAND_INSTANCE_SIGNATURE"] = signature
      DispatchQueue.global(qos: .utility).async { [weak self] in
        let state = Self.queryHyprlandFullscreenMode(pid: pid, environment: env)
        DispatchQueue.main.async {
          guard let self, self.hyprlandSyncGeneration == generation, let state else { return }
          self.isMaximized = (state == 1)
          self.isFullScreen = (state == 2)
        }
      }
    }

    private static func detectDesktopStyle() -> LinuxDesktopStyle {
      let env = ProcessInfo.processInfo.environment
      if let override = env["BEYONDTRANSLATE_LINUX_DESKTOP"]?.trimmingCharacters(
        in: .whitespacesAndNewlines
      ).lowercased(),
        let parsed = LinuxDesktopStyle(rawValue: override)
      {
        return parsed
      }

      let detected = LinuxDesktopStyle.detect(environment: env)
      if detected != .omarchy, hyprlandSignature() != nil {
        return .omarchy
      }
      return detected
    }

    private static func hyprlandSignature() -> String? {
      let env = ProcessInfo.processInfo.environment
      if let sig = env["HYPRLAND_INSTANCE_SIGNATURE"], !sig.isEmpty {
        return sig
      }
      let runtimeDir = env["XDG_RUNTIME_DIR"] ?? "/run/user/\(getuid())"
      let hyprDir = "\(runtimeDir)/hypr"
      guard let entries = try? FileManager.default.contentsOfDirectory(atPath: hyprDir) else {
        return nil
      }
      return entries.first { !$0.hasPrefix(".") }
    }

    private static func hyprlandEnvironment() -> [String: String] {
      var env = ProcessInfo.processInfo.environment
      if let sig = hyprlandSignature() {
        env["HYPRLAND_INSTANCE_SIGNATURE"] = sig
      }
      return env
    }

    private static func suppressOmarchyTitleBar() {
      guard FileManager.default.isExecutableFile(atPath: "/usr/bin/hyprctl"),
        hyprlandSignature() != nil
      else { return }
      let env = hyprlandEnvironment()
      let luaRule =
        #"hl.window_rule({ name = "beyondtranslate-no-bar", match = { class = "^com\\.beyondtranslate\\.app$", title = "^Beyond Translate$" }, ["hyprbars:no_bar"] = true })"#
      if runCommand("/usr/bin/hyprctl", arguments: ["eval", luaRule], environment: env) != 0 {
        _ = runCommand(
          "/usr/bin/hyprctl",
          arguments: [
            "keyword", "windowrulev2",
            "plugin:hyprbars:nobar, class:^com\\.beyondtranslate\\.app$, title:^Beyond Translate$",
          ],
          environment: env
        )
      }
    }

    @discardableResult
    nonisolated private static func runCommand(
      _ executable: String,
      arguments: [String],
      environment: [String: String]
    ) -> Int32 {
      let process = Process()
      process.executableURL = URL(fileURLWithPath: executable)
      process.arguments = arguments
      process.environment = environment
      process.standardOutput = FileHandle.nullDevice
      process.standardError = FileHandle.nullDevice
      do {
        try process.run()
        process.waitUntilExit()
        return process.terminationStatus
      } catch {
        return -1
      }
    }

    nonisolated private static func queryHyprlandFullscreenMode(
      pid: pid_t,
      environment: [String: String]
    ) -> Int? {
      guard FileManager.default.isExecutableFile(atPath: "/usr/bin/hyprctl") else { return nil }
      let process = Process()
      let pipe = Pipe()
      process.executableURL = URL(fileURLWithPath: "/usr/bin/hyprctl")
      process.arguments = ["clients", "-j"]
      process.environment = environment
      process.standardOutput = pipe
      process.standardError = FileHandle.nullDevice
      do {
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0,
          let clients = try JSONSerialization.jsonObject(with: data) as? [[String: Any]]
        else { return nil }
        for client in clients {
          guard let clientPid = client["pid"] as? Int, clientPid == Int(pid),
            (client["title"] as? String) == "Beyond Translate"
          else { continue }
          if let mode = client["fullscreen"] as? Int {
            return mode
          }
          if let flag = client["fullscreen"] as? Bool {
            return flag ? 1 : 0
          }
        }
      } catch {
        return nil
      }
      return nil
    }
  }
#endif


// MARK: - Cross-platform DesktopWindowChrome facade

/// Cross-platform window chrome coordinator for custom-titlebar desktop windows
/// on Windows and Linux. No-op on macOS, HarmonyOS, and WASI.
@MainActor
public enum DesktopWindowChrome {
  public static func attach(
    to window: AnyObject? = nil,
    minimumSize: CGSize? = nil,
    titlebarHeight: CGFloat
  ) {
    #if (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
      let target = (window as? NativeAPI.Window) ?? Application.shared.getPrimaryWindow()
      guard let target else { return }
      if let minimumSize {
        target.setMinimumSize(
          NativeAPI.Size(width: Double(minimumSize.width), height: Double(minimumSize.height)))
      }
      #if os(Windows)
        WindowsWorkbenchChrome.shared.attach(to: target, titlebarHeight: Double(titlebarHeight))
      #elseif os(Linux)
        LinuxWorkbenchChrome.shared.attach(to: target, minimumSize: minimumSize)
      #endif
    #else
      _ = (window, minimumSize, titlebarHeight)
    #endif
  }

  public static func updateTitlebarHeight(_ height: CGFloat) {
    #if os(Windows) && !CROSS_SWIFTUI_HARMONY
      WindowsWorkbenchChrome.shared.updateTitlebarHeight(Double(height))
    #else
      _ = height
    #endif
  }
}

/// Renders platform-native window caption buttons (Windows 11 caption buttons
/// on Windows, GTK/CSD window control buttons on Linux, empty on macOS/web/Harmony).
public struct PlatformWindowCaptionButtons: SwiftUI.View {
  public var height: CGFloat

  public init(height: CGFloat) {
    self.height = height
  }

  public var body: some SwiftUI.View {
    #if os(Windows) && !CROSS_SWIFTUI_HARMONY
      DesktopWindowsCaptionButtons(height: height)
    #elseif os(Linux) && !CROSS_SWIFTUI_HARMONY
      DesktopLinuxWindowControlButtons(height: height)
    #else
      EmptyView()
    #endif
  }
}

#if os(Windows) && !CROSS_SWIFTUI_HARMONY
  private struct DesktopWindowsCaptionButtons: SwiftUI.View {
    let height: CGFloat
    @ObservedObject private var chrome = WindowsWorkbenchChrome.shared

    var body: some SwiftUI.View {
      WindowsCaptionButtons(
        isMaximized: chrome.isMaximized,
        isFocused: chrome.isFocused,
        isFullScreen: chrome.isFullScreen,
        height: height,
        buttonWidth: WindowsWorkbenchChrome.buttonWidth,
        onMinimize: { chrome.minimize() },
        onToggleMaximize: { chrome.toggleMaximize() },
        onClose: { chrome.close() }
      )
    }
  }
#elseif os(Linux) && !CROSS_SWIFTUI_HARMONY
  private struct DesktopLinuxWindowControlButtons: SwiftUI.View {
    let height: CGFloat
    @ObservedObject private var chrome = LinuxWorkbenchChrome.shared

    var body: some SwiftUI.View {
      LinuxWindowControlButtons(
        style: chrome.style,
        isMaximized: chrome.isMaximized,
        isFocused: chrome.isFocused,
        isFullScreen: chrome.isFullScreen,
        height: height,
        onMinimize: { chrome.minimize() },
        onToggleMaximize: { chrome.toggleMaximize() },
        onClose: { chrome.close() }
      )
    }
  }
#endif
