import class NativeAPI.AccessibilityManager
import class NativeAPI.Application
import enum NativeAPI.ControlSize
import class NativeAPI.FontManager
import class NativeAPI.SystemTypography
import SwiftUI

/// Runtime sizing is independent from the selected color family.
public enum ThemeSizing: String, CaseIterable, Sendable {
  case design
  case system
}
internal struct SystemSizingMetrics: Sendable, Hashable {
  struct Control: Sendable, Hashable {
    let fontSize: CGFloat
    let height: CGFloat
  }

  let bodyFontSize: CGFloat
  let controls: [Control]

  func scaled(by factor: CGFloat) -> Self {
    Self(
      bodyFontSize: bodyFontSize * factor,
      controls: controls.map { Control(fontSize: $0.fontSize * factor, height: $0.height * factor) }
    )
  }

  func control(_ size: DazzUI.ControlSize) -> Control {
    switch size {
    case .small: return controls[0]
    case .medium: return controls[1]
    case .large: return controls[2]
    }
  }

  func content(_ size: DazzUI.ControlSize, design: TypeStyle) -> TypeStyle {
    design.scaled(by: control(size).fontSize / design.size)
  }

  @MainActor static func read() -> SystemSizingMetrics {
    let typography = SystemTypography.shared
    let snapshot = typography.getSnapshot()
    let tiers: [NativeAPI.ControlSize] = [.small, .regular, .large]
    let controls = tiers.map { tier in
      let native = typography.getControlSizing(tier)
      return Control(fontSize: native.fontSize, height: max(native.standardHeight, native.minHeight))
    }
    guard snapshot.valid, snapshot.bodyFont.size > 0,
      controls.allSatisfy({ $0.fontSize > 0 && $0.height > 0 })
    else {
      let vars = Theme.default.vars
      return Self(
        bodyFontSize: vars.bodyMedium.size,
        controls: DazzUI.ControlSize.allCases.map {
          Control(fontSize: vars.metrics($0).content.size, height: vars.metrics($0).size)
        })
    }
    return Self(bodyFontSize: snapshot.bodyFont.size, controls: controls)
  }

  @MainActor static func current() -> SystemSizingMetrics {
    let cache = SystemSizingCache.shared
    if let cached = cache.value { return cached }
    let fresh = read()
    cache.value = fresh
    return fresh
  }
}

/// A single set of process-lifetime listeners invalidates all system-sized themes.
@MainActor
private final class SystemSizingCache {
  static let shared = SystemSizingCache()
  var value: SystemSizingMetrics?

  private init() {
    SystemTypography.shared.addListener { _ in Self.invalidate() }
    FontManager.shared.addListener { _ in Self.invalidate() }
    AccessibilityManager.shared.addListener { _ in Self.invalidate() }
    Application.shared.addListener { event in
      guard case .activated = event else { return }
      _ = SystemTypography.shared.refresh()
      Self.invalidate()
    }
  }

  func refreshForSceneActivation() {
    _ = SystemTypography.shared.refresh()
    value = nil
  }

  private nonisolated static func invalidate() {
    Task { @MainActor in
      shared.value = nil
      SystemSizingTicker.shared.fire()
    }
  }
}

/// Shared listener registry for mounted `.system`-sized modifiers.
/// Refreshes are driven by NativeAPI typography, font, accessibility, and
/// application-activation listeners plus scene activation and explicit
/// invalidations—without periodic polling.
@MainActor
internal final class SystemSizingTicker {
  static let shared = SystemSizingTicker()

  private struct Listener {
    let active: Bool
    let action: @MainActor () -> Void
  }
  private var listeners: [AnyHashable: Listener] = [:]

  var isRunning: Bool { listeners.values.contains(where: \.active) }
  var listenerCount: Int { listeners.count }

  func add(_ id: AnyHashable, active: Bool = true, action: @escaping @MainActor () -> Void) {
    listeners[id] = Listener(active: active, action: action)
  }

  func remove(_ id: AnyHashable) {
    listeners.removeValue(forKey: id)
  }

  /// Explicit changes reach every mounted host, even one without an active scene.
  func fire(activeOnly: Bool = false) {
    let ids = listeners.compactMap { id, listener in
      (!activeOnly || listener.active) ? id : nil
    }
    for id in ids {
      guard let listener = listeners[id], !activeOnly || listener.active else { continue }
      listener.action()
    }
  }
}

@MainActor
private struct SystemSizingObserver: View {
  let onRefresh: @MainActor () -> Void

  @Environment(\.scenePhase) private var scenePhase
  @Namespace private var id

  var body: some View {
    Color.clear
      .frame(width: 0, height: 0)
      .allowsHitTesting(false)
      .onAppear {
        onRefresh()
        syncTicker(active: scenePhase == .active)
      }
      .onDisappear {
        SystemSizingTicker.shared.remove(id)
      }
      .onChange(of: scenePhase) { phase in
        let active = phase == .active
        syncTicker(active: active)
        if active {
          SystemSizingCache.shared.refreshForSceneActivation()
          onRefresh()
        }
      }
  }

  private func syncTicker(active: Bool) {
    SystemSizingTicker.shared.add(id, active: active, action: onRefresh)
  }
}

@MainActor
internal struct SystemThemeModifier: ViewModifier {
  let name: ThemeName
  let sizing: ThemeSizing
  let variant: ThemeVariant
  let scaling: CGFloat
  private let readMetrics: @MainActor () -> SystemSizingMetrics
  @State private var metrics: SystemSizingMetrics?

  init(
    name: ThemeName, sizing: ThemeSizing, variant: ThemeVariant = .tinted, scaling: CGFloat = 1,
    readMetrics: @escaping @MainActor () -> SystemSizingMetrics = {
      SystemSizingMetrics.current()
    }
  ) {
    self.name = name
    self.sizing = sizing
    self.variant = variant
    self.scaling = scaling
    self.readMetrics = readMetrics
    // Never probe platform metrics inside `init`: SwiftUI re-runs `init` on
    // every parent body evaluation and discards `State(initialValue:)` after
    // mount. Metrics are read lazily in `body`/`onAppear` only in `.system`.
    _metrics = State(initialValue: nil)
  }

  func body(content: Content) -> some View {
    let base =
      sizing == .system
      ? Theme(name, sizing: .system, variant: variant, metrics: metrics ?? readMetrics())
      : Theme(name, variant: variant)
    let resolved = base.scaled(to: scaling)
    content
      .environment(\.theme, resolved)
      .font(resolved.vars.bodyMedium.font)
      .environment(\.colorScheme, name.colorScheme)
      .background {
        if sizing == .system {
          SystemSizingObserver(onRefresh: refresh)
        }
      }
      .onChange(of: sizing) { _ in refresh() }
  }

  private func refresh() {
    guard sizing == .system else { return }
    let updated = readMetrics()
    if updated != metrics { metrics = updated }
  }
}
