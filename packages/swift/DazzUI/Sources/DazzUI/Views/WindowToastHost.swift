import NativeAPI
import SwiftUI

/// Presents a ``Toaster``'s notifications in a non-activating floating
/// `NativeAPI.NativeOverlay` attached to the owning desktop window.
///
/// - Never steals keyboard focus from the parent window or active text editor.
/// - Repositions automatically when the parent window moves, resizes, or
///   changes display scale, and tears down cleanly when the parent closes.
/// - Supports quick `Escape` dismissal via `NativeAPI.WindowShortcutRecorder`
///   without interrupting active IME composition.
/// - Announces newly raised toasts via ``AccessibilityAnnouncement``.
/// - Gracefully falls back to ``ToasterViewport`` in host environments where
///   transparent floating overlays are unavailable (such as Web / WASI).
public struct WindowToastHost: SwiftUI.View {
  /// Optional caller-owned toaster. When `nil`, reads `@Environment(\.toaster)`.
  public var toaster: Toaster?
  /// Which edge of the parent window the toast stack hangs from.
  public var placement: ToastPlacement
  /// Distance in logical points from the window's top or bottom edge.
  public var edgeInset: CGFloat
  /// Enables dismissing the newest dismissable toast when `Escape` is pressed.
  public var dismissOnEscape: Bool
  /// Tones that automatically wrap onto multiple lines even when
  /// `ToastOptions.multiline` is left `false`.
  public var multilineTones: Set<Tint>

  @Environment(\.toaster) private var envToaster

  public init(
    toaster: Toaster? = nil,
    placement: ToastPlacement = .bottom,
    edgeInset: CGFloat = 16,
    dismissOnEscape: Bool = true,
    multilineTones: Set<Tint> = [.warning, .danger]
  ) {
    self.toaster = toaster
    self.placement = placement
    self.edgeInset = edgeInset
    self.dismissOnEscape = dismissOnEscape
    self.multilineTones = multilineTones
  }

  public var body: some SwiftUI.View {
    if let activeToaster = toaster ?? envToaster {
      WindowToastHostBridge(
        toaster: activeToaster,
        placement: placement,
        edgeInset: edgeInset,
        dismissOnEscape: dismissOnEscape,
        multilineTones: multilineTones
      )
    }
  }

  // MARK: - Placement & Policy Helpers

  /// Padding reserved inside the transparent overlay around the toast stack so
  /// dark-theme token shadows never clip against the overlay window's edges.
  internal static let shadowInset: CGFloat = 48

  internal static func overlayFrame(
    parentBounds: NativeAPI.Rectangle,
    contentSize: CGSize,
    placement: ToastPlacement,
    edgeInset: CGFloat,
    shadowInset: CGFloat = WindowToastHost.shadowInset
  ) -> NativeAPI.Rectangle {
    let inset = max(0, edgeInset)
    let shadow = max(0, shadowInset)
    let width = max(1, contentSize.width.rounded(.up))
    let height = max(1, contentSize.height.rounded(.up))
    let x = (parentBounds.x + (parentBounds.width - width) / 2).rounded()
    let y: Double
    switch placement {
    case .bottom:
      y = (parentBounds.y + parentBounds.height - inset + shadow - height).rounded()
    case .top:
      y = (parentBounds.y + inset - shadow).rounded()
    }
    return NativeAPI.Rectangle(x: x, y: y, width: width, height: height)
  }

  internal static func availableToastWidth(
    parentWidth: CGFloat,
    edgeInset: CGFloat,
    defaultMaxWidth: CGFloat
  ) -> CGFloat {
    guard parentWidth.isFinite, parentWidth > 0 else { return defaultMaxWidth }
    let inset = max(0, edgeInset)
    let usable = max(200, parentWidth - inset * 2)
    return min(defaultMaxWidth, usable)
  }

  internal static func announcementPriority(for tint: Tint) -> AccessibilityAnnouncement.Priority {
    (tint == .danger || tint == .warning) ? .high : .polite
  }

  internal static func escapeDismissTarget(in toasts: [Toaster.Raised]) -> Toaster.Raised? {
    toasts.last { $0.options.dismissable }
  }

  internal static func resolvesMultiline(
    for options: ToastOptions,
    multilineTones: Set<Tint>
  ) -> Bool {
    options.multiline || multilineTones.contains(options.tint)
  }
}

public extension SwiftUI.View {
  /// Attaches a cross-platform ``WindowToastHost`` to the view hierarchy.
  func windowToastHost(
    toaster: Toaster? = nil,
    placement: ToastPlacement = .bottom,
    edgeInset: CGFloat = 16,
    dismissOnEscape: Bool = true,
    multilineTones: Set<Tint> = [.warning, .danger]
  ) -> some SwiftUI.View {
    background {
      WindowToastHost(
        toaster: toaster,
        placement: placement,
        edgeInset: edgeInset,
        dismissOnEscape: dismissOnEscape,
        multilineTones: multilineTones
      )
    }
  }
}

// MARK: - Imperative Window-Scoped API

public extension WindowToastHost {
  /// Raises a toast in a non-activating floating overlay attached to `window`
  /// (defaults to the currently focused `NativeAPI.Window`).
  @MainActor
  @discardableResult
  static func show(
    _ options: ToastOptions,
    over window: NativeAPI.Window? = nil,
    placement: ToastPlacement = .bottom,
    edgeInset: CGFloat = 16,
    dismissOnEscape: Bool = true,
    multilineTones: Set<Tint> = [.warning, .danger],
    theme: Theme = Theme(.limeLight),
    surfaceMaterial: SurfaceMaterial = .standard,
    iconSet: IconSet = .default
  ) -> Int? {
    guard let target = window ?? WindowInput.focusedWindow else { return nil }
    let entry = ImperativeToastRegistry.shared.entry(for: target)
    let id = entry.toaster.add(options)
    let scope = WindowToastScope(
      theme: theme,
      surfaceMaterial: surfaceMaterial,
      iconSet: iconSet,
      accessibilityPrefs: AccessibilityDisplayPreferences.current
    )
    entry.sync(
      parent: target,
      placement: placement,
      edgeInset: edgeInset,
      dismissOnEscape: dismissOnEscape,
      multilineTones: multilineTones,
      scope: scope
    )
    return id
  }

  /// Dismisses every imperative toast currently presented over `window`.
  @MainActor
  static func hide(over window: NativeAPI.Window? = nil) {
    guard let target = window ?? WindowInput.focusedWindow else { return }
    ImperativeToastRegistry.shared.hide(windowId: target.id)
  }

  /// Dismisses every imperative toast across all windows.
  @MainActor
  static func hideAll() {
    ImperativeToastRegistry.shared.hideAll()
  }
}

@MainActor
private final class ImperativeToastRegistry {
  static let shared = ImperativeToastRegistry()

  @MainActor
  final class Entry {
    let windowId: WindowId
    let toaster = Toaster()
    let controller = WindowToastOverlayController()
    private var parent: NativeAPI.Window?
    private var config: WindowToastHostConfig?

    init(windowId: WindowId) {
      self.windowId = windowId
      toaster.onToastsChange = { [weak self] in
        self?.handleToastsChange()
      }
    }

    func sync(
      parent: NativeAPI.Window,
      placement: ToastPlacement,
      edgeInset: CGFloat,
      dismissOnEscape: Bool,
      multilineTones: Set<Tint>,
      scope: WindowToastScope
    ) {
      let nextConfig = WindowToastHostConfig(
        placement: placement,
        edgeInset: edgeInset,
        dismissOnEscape: dismissOnEscape,
        multilineTones: multilineTones,
        scope: scope
      )
      self.parent = parent
      self.config = nextConfig
      _ = controller.sync(toaster: toaster, parent: parent, config: nextConfig)
    }

    private func handleToastsChange() {
      if toaster.toasts.isEmpty {
        controller.teardown()
        parent = nil
        config = nil
        ImperativeToastRegistry.shared.remove(windowId: windowId)
      } else if let parent, let config {
        _ = controller.sync(toaster: toaster, parent: parent, config: config)
      }
    }

    func dismissAll() {
      toaster.onToastsChange = nil
      toaster.close(nil)
      controller.teardown()
      parent = nil
      config = nil
    }
  }

  private var entries: [WindowId: Entry] = [:]

  func entry(for window: NativeAPI.Window) -> Entry {
    if let existing = entries[window.id] {
      return existing
    }
    let created = Entry(windowId: window.id)
    entries[window.id] = created
    return created
  }

  func hide(windowId: WindowId) {
    entries.removeValue(forKey: windowId)?.dismissAll()
  }

  func hideAll() {
    let all = Array(entries.values)
    entries.removeAll()
    for entry in all {
      entry.dismissAll()
    }
  }

  func remove(windowId: WindowId) {
    entries.removeValue(forKey: windowId)
  }
}

// MARK: - Declarative SwiftUI Bridge

private struct WindowToastScope: Equatable {
  let theme: Theme
  let surfaceMaterial: SurfaceMaterial
  let iconSet: IconSet
  let accessibilityPrefs: AccessibilityDisplayPreferences
}

private struct WindowToastHostConfig: Equatable {
  let placement: ToastPlacement
  let edgeInset: CGFloat
  let dismissOnEscape: Bool
  let multilineTones: Set<Tint>
  let scope: WindowToastScope
}

private struct WindowToastHostBridge: SwiftUI.View {
  @ObservedObject var toaster: Toaster
  let placement: ToastPlacement
  let edgeInset: CGFloat
  let dismissOnEscape: Bool
  let multilineTones: Set<Tint>

  @Environment(\.dazzWindow) private var window
  @Environment(\.theme) private var theme
  @Environment(\.surfaceMaterial) private var surfaceMaterial
  @Environment(\.iconSet) private var iconSet
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPrefs

  @StateObject private var anchor = HostWindowAnchor()
  @StateObject private var controller = WindowToastOverlayController()
  @State private var useFallback = false

  private var currentConfig: WindowToastHostConfig {
    WindowToastHostConfig(
      placement: placement,
      edgeInset: edgeInset,
      dismissOnEscape: dismissOnEscape,
      multilineTones: multilineTones,
      scope: WindowToastScope(
        theme: theme,
        surfaceMaterial: surfaceMaterial,
        iconSet: iconSet,
        accessibilityPrefs: accessibilityPrefs
      )
    )
  }

  var body: some SwiftUI.View {
    let resolvedParent = anchor.window ?? window
    SwiftUI.Color.clear
      .frame(width: 0, height: 0)
      .nativeWindowAnchor(anchor)
      .background {
        if useFallback {
          ToasterViewport(placement: placement)
            .environment(\.toaster, toaster)
        }
      }
      .onAppear { syncHost(parent: resolvedParent) }
      .onChange(of: toaster.toasts.map(\.id)) { _ in syncHost(parent: resolvedParent) }
      .onChange(of: currentConfig) { _ in syncHost(parent: resolvedParent) }
      .onChange(of: resolvedParent?.id) { _ in syncHost(parent: anchor.window ?? window) }
      .onReceive(anchor.objectWillChange) { _ in syncHost(parent: anchor.window ?? window) }
      .onDisappear {
        controller.teardown()
        useFallback = false
      }
  }

  private func syncHost(parent: NativeAPI.Window?) {
    controller.announceNewToasts(in: toaster.toasts)
    guard !toaster.toasts.isEmpty else {
      controller.teardown()
      if useFallback { useFallback = false }
      return
    }
    let mounted = controller.sync(toaster: toaster, parent: parent, config: currentConfig)
    let needsFallback = !mounted
    if useFallback != needsFallback {
      useFallback = needsFallback
    }
  }
}

// MARK: - NativeOverlay Controller

@MainActor
private final class WindowToastOverlayController: ObservableObject {
  private var overlay: NativeOverlay?
  private var parent: NativeAPI.Window?
  private var parentListenerId: ListenerId?
  private let escapeRecorder = WindowShortcutRecorder()
  private var announcedIds: Set<Int> = []
  private var contentSize: CGSize = .zero
  private var lastConfig: WindowToastHostConfig?
  private weak var activeToaster: Toaster?

  func announceNewToasts(in toasts: [Toaster.Raised]) {
    let activeIds = Set(toasts.map(\.id))
    announcedIds.formIntersection(activeIds)
    for raised in toasts where !announcedIds.contains(raised.id) {
      announcedIds.insert(raised.id)
      AccessibilityAnnouncement.post(
        raised.options.title,
        priority: WindowToastHost.announcementPriority(for: raised.options.tint)
      )
    }
  }

  /// Mounts or updates the floating `NativeOverlay` for `toaster` over `parent`.
  /// Returns `true` when the native floating overlay is active, or `false` when
  /// the caller should fall back to ``ToasterViewport``.
  @discardableResult
  func sync(
    toaster: Toaster,
    parent: NativeAPI.Window?,
    config: WindowToastHostConfig
  ) -> Bool {
    announceNewToasts(in: toaster.toasts)
    guard !toaster.toasts.isEmpty, let parent else {
      teardown()
      return false
    }

    if self.parent?.id != parent.id {
      teardown()
    }
    self.parent = parent
    self.activeToaster = toaster
    self.lastConfig = config

    let stackView = makeOverlayContent(toaster: toaster, parent: parent, config: config)
    if let overlay, overlay.isPresented {
      overlay.updateContent { stackView }
      syncEscapeRecorder(in: parent, enabled: config.dismissOnEscape)
      place()
      return true
    }

    let bounds = Self.effectiveBounds(for: parent)
    let provisional = NativeOverlayConfiguration(
      frame: NativeAPI.Rectangle(x: bounds.x, y: bounds.y, width: 1, height: 1),
      level: parent.level,
      ignoresMouseEvents: false,
      forwardsMouseMoveWhenIgnoring: false,
      isFocusable: false,
      hasShadow: false,
      enablesInactiveHover: true,
      lightDismiss: false,
      backgroundColor: NativeAPI.Color.fromRgba(0, green: 0, blue: 0, alpha: 0)
    )
    guard let created = NativeOverlay.present(
      parent: parent,
      configuration: provisional,
      onClose: { [weak self] in self?.handleOverlayClosed() },
      content: { stackView }
    ) else {
      teardown()
      return false
    }

    self.overlay = created
    created.window?.setOpacity(0)
    installParentListener(on: parent)
    syncEscapeRecorder(in: parent, enabled: config.dismissOnEscape)
    place()
    return true
  }

  func teardown() {
    escapeRecorder.stop()
    if let id = parentListenerId {
      _ = parent?.removeListener(id)
      parentListenerId = nil
    }
    parent = nil
    activeToaster = nil
    lastConfig = nil
    contentSize = .zero
    let existing = overlay
    overlay = nil
    existing?.close()
  }

  private func makeOverlayContent(
    toaster: Toaster,
    parent: NativeAPI.Window,
    config: WindowToastHostConfig
  ) -> AnyView {
    let bounds = Self.effectiveBounds(for: parent)
    let windowMaxWidth = WindowToastHost.availableToastWidth(
      parentWidth: bounds.width,
      edgeInset: config.edgeInset,
      defaultMaxWidth: config.scope.theme.vars.toastMaxWidth
    )
    let toasts = config.placement == .top ? Array(toaster.toasts.reversed()) : toaster.toasts
    let view = VStack(spacing: config.scope.theme.vars.spacing2) {
      ForEach(toasts) { raised in
        let wraps = WindowToastHost.resolvesMultiline(
          for: raised.options,
          multilineTones: config.multilineTones
        )
        let rowMaxWidth = raised.options.maxWidth.map { min($0, windowMaxWidth) } ?? windowMaxWidth
        Toast(
          tint: raised.options.tint,
          multiline: wraps,
          maxWidth: rowMaxWidth,
          onDismiss: raised.options.dismissable ? { toaster.close(raised.id) } : nil,
          leading: {
            if raised.options.loading {
              Spinner(size: .small, tint: raised.options.tint)
            } else if let leading = raised.options.leading {
              leading
            } else if let icon = raised.options.icon {
              Icon(icon)
            }
          },
          message: { Text(raised.options.title) },
          trailing: {
            if let action = raised.options.action {
              Button(size: .small, variant: .plain, tint: raised.options.tint) {
                action.action()
                toaster.close(raised.id)
              } label: {
                Text(action.label)
              }
            }
          }
        )
        .onHover { hovering in
          if hovering {
            toaster.pause(raised.id)
          } else {
            toaster.resume(raised.id)
          }
        }
      }
    }
    .padding(WindowToastHost.shadowInset)
    .fixedSize()
    .background {
      GeometryReader { [weak self] proxy in
        SwiftUI.Color.clear
          .onAppear { self?.measure(proxy.size) }
          .onChange(of: proxy.size) { self?.measure($0) }
      }
    }
    .theme(config.scope.theme)
    .surfaceMaterial(config.scope.surfaceMaterial)
    .environment(\.iconSet, config.scope.iconSet)
    .environment(\.accessibilityDisplayPreferences, config.scope.accessibilityPrefs)

    return AnyView(view)
  }

  private func installParentListener(on parent: NativeAPI.Window) {
    if let id = parentListenerId {
      _ = self.parent?.removeListener(id)
    }
    parentListenerId = parent.addListener { [weak self] event in
      guard let self else { return }
      switch event {
      case .moved, .scaleFactorChanged:
        self.place()
      case .resized:
        if let toaster = self.activeToaster, let config = self.lastConfig,
          let currentParent = self.parent, let overlay = self.overlay, overlay.isPresented
        {
          overlay.updateContent {
            self.makeOverlayContent(toaster: toaster, parent: currentParent, config: config)
          }
        }
        self.place()
      case .closed:
        self.activeToaster?.close(nil)
        self.teardown()
      default:
        break
      }
    }
  }

  private func syncEscapeRecorder(in parent: NativeAPI.Window, enabled: Bool) {
    guard enabled else {
      escapeRecorder.stop()
      return
    }
    guard !escapeRecorder.isRecording else { return }
    escapeRecorder.start(in: parent, stopOnBlur: false) { [weak self] action in
      guard let self, case .cancel = action else { return .passThrough }
      guard !parent.isTextComposing, let toaster = self.activeToaster,
        let target = WindowToastHost.escapeDismissTarget(in: toaster.toasts)
      else {
        return .passThrough
      }
      toaster.close(target.id)
      return .consume
    }
  }

  private func measure(_ measured: CGSize) {
    let next = CGSize(width: measured.width.rounded(.up), height: measured.height.rounded(.up))
    guard next.width > 0, next.height > 0, contentSize != next else { return }
    contentSize = next
    Task { @MainActor [weak self] in self?.place() }
  }

  private func place() {
    guard let overlay, overlay.isPresented, let parent, let config = lastConfig,
      contentSize.width > 0, contentSize.height > 0
    else { return }
    var nextConfig = overlay.configuration
    nextConfig.frame = WindowToastHost.overlayFrame(
      parentBounds: Self.effectiveBounds(for: parent),
      contentSize: contentSize,
      placement: config.placement,
      edgeInset: config.edgeInset
    )
    nextConfig.level = parent.level
    if nextConfig != overlay.configuration {
      overlay.update(configuration: nextConfig)
    }
    if overlay.window?.opacity == 0 {
      overlay.window?.setOpacity(1)
    }
  }

  private func handleOverlayClosed() {
    guard overlay != nil else { return }
    teardown()
  }

  private static func effectiveBounds(for window: NativeAPI.Window) -> NativeAPI.Rectangle {
    let content = window.contentBounds
    if content.width > 0 && content.height > 0 {
      return content
    }
    return window.bounds
  }

  deinit {
    if let id = parentListenerId {
      _ = parent?.removeListener(id)
    }
  }
}
