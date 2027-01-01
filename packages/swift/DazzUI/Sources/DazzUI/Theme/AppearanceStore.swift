import class NativeAPI.Preferences
import SwiftUI

/// The app's appearance — a theme family and a light/dark mode — kept in one
/// place, applied live and persisted through `NativeAPI.Preferences`.
///
/// Six apps each carried a copy of this store. DazzUI already had the
/// pieces it composes — ``ThemeFamily``, ``AppearanceMode`` and
/// ``ThemeAppearanceController``, which drives the native window brightness —
/// so the store itself belongs here too: a host creates one, reads
/// ``themeFamily`` and ``appearanceMode`` to install its theme, and hands the
/// same object to ``AppearanceSettingsTab`` so the settings page and every
/// window agree.
///
/// ```swift
/// @StateObject private var appearance = AppearanceStore()
///
/// WindowGroup {
///   RootView()
///     .theme(family: appearance.themeFamily, mode: appearance.appearanceMode)
///     .appearanceSettings(appearance)
/// }
/// ```
///
/// Persistence is a `Preferences` store in the application's own scope, so
/// nothing here touches a platform settings API. Pass `preferences: nil` for a
/// store that lives only as long as the process (tests, previews), or a
/// `keyPrefix` to keep several stores apart in one preferences file.
@MainActor
public final class AppearanceStore: ObservableObject {
  /// The key the theme family is stored under, after `keyPrefix`.
  public static let themeFamilyKey = "themeFamily"
  /// The key the appearance mode is stored under, after `keyPrefix`.
  public static let appearanceModeKey = "appearanceMode"
  /// The key the surface material is stored under, after `keyPrefix`.
  public static let surfaceMaterialKey = "surfaceMaterial"

  /// Where the two values are written. `nil` when persistence is off or the
  /// platform has no preferences store, in which case the store is in memory only.
  ///
  /// Named through its module: this package has its own `Preferences` view, which
  /// would otherwise shadow the store for an unqualified lookup.
  public let preferences: NativeAPI.Preferences?
  /// The prefix every key is stored under.
  public let keyPrefix: String

  /// Whether `appearanceMode` changes are pushed to the native windows.
  public let syncsNativeAppearance: Bool

  @Published public var themeFamily: ThemeFamily {
    didSet { guard themeFamily != oldValue else { return }; persistThemeFamily() }
  }

  @Published public var appearanceMode: AppearanceMode {
    didSet {
      guard appearanceMode != oldValue else { return }
      if syncsNativeAppearance { ThemeAppearanceController.shared.apply(appearanceMode) }
      persistAppearanceMode()
    }
  }

  /// Whether panels and bars draw in Liquid Glass where the platform can.
  /// Stored as `.standard` where it cannot; `effective` resolves that.
  @Published public var surfaceMaterial: SurfaceMaterial {
    didSet { guard surfaceMaterial != oldValue else { return }; persistSurfaceMaterial() }
  }

  /// The name of the active theme for the system's current light/dark state.
  public var themeName: ThemeName {
    themeFamily.themeName(for: effectiveColorScheme)
  }

  /// The color scheme `appearanceMode` resolves to right now.
  public var effectiveColorScheme: ColorScheme {
    appearanceMode.effectiveColorScheme(system: ThemeAppearanceController.shared.systemColorScheme)
  }

  /// - Parameters:
  ///   - defaultFamily: used when nothing is stored yet.
  ///   - defaultMode: used when nothing is stored yet.
  ///   - preferences: the store to persist into; the application's own
  ///     `Preferences` by default. Pass `nil` for an in-memory store.
  ///   - keyPrefix: every key is stored as `"<prefix>.<key>"`.
  ///   - syncNativeAppearance: whether changing the mode also drives the
  ///     native window brightness through ``ThemeAppearanceController``.
  public init(
    defaultFamily: ThemeFamily = .lime,
    defaultMode: AppearanceMode = .system,
    preferences: NativeAPI.Preferences? = NativeAPI.Preferences.create(),
    keyPrefix: String = "dazzui.appearance",
    syncNativeAppearance: Bool = true
  ) {
    self.preferences = NativeAPI.Preferences.isSupported() ? preferences : nil
    self.keyPrefix = keyPrefix
    self.syncsNativeAppearance = syncNativeAppearance

    let store = self.preferences
    let family = store?.get(Self.key(keyPrefix, Self.themeFamilyKey), defaultValue: "")
      .flatMap(ThemeFamily.init(rawValue:))
    let mode = store?.get(Self.key(keyPrefix, Self.appearanceModeKey), defaultValue: "")
      .flatMap(AppearanceMode.init(rawValue:))
    let material = store?.get(Self.key(keyPrefix, Self.surfaceMaterialKey), defaultValue: "")
      .flatMap(SurfaceMaterial.init(rawValue:))

    self.themeFamily = family ?? defaultFamily
    self.appearanceMode = mode ?? defaultMode
    self.surfaceMaterial = material ?? .standard

    if syncNativeAppearance {
      ThemeAppearanceController.shared.apply(appearanceMode)
    }
  }

  /// Sets both values at once, writing each once.
  public func set(family: ThemeFamily, mode: AppearanceMode) {
    themeFamily = family
    appearanceMode = mode
  }

  /// Forgets the stored family, mode and material and returns to the defaults.
  public func reset(defaultFamily: ThemeFamily = .lime, defaultMode: AppearanceMode = .system) {
    if let preferences {
      _ = preferences.remove(Self.key(keyPrefix, Self.themeFamilyKey))
      _ = preferences.remove(Self.key(keyPrefix, Self.appearanceModeKey))
      _ = preferences.remove(Self.key(keyPrefix, Self.surfaceMaterialKey))
    }
    themeFamily = defaultFamily
    appearanceMode = defaultMode
    surfaceMaterial = .standard
  }

  private func persistThemeFamily() {
    _ = preferences?.set(
      Self.key(keyPrefix, Self.themeFamilyKey), value: themeFamily.rawValue)
  }

  private func persistAppearanceMode() {
    _ = preferences?.set(
      Self.key(keyPrefix, Self.appearanceModeKey), value: appearanceMode.rawValue)
  }

  private func persistSurfaceMaterial() {
    _ = preferences?.set(
      Self.key(keyPrefix, Self.surfaceMaterialKey), value: surfaceMaterial.rawValue)
  }

  private static func key(_ prefix: String, _ key: String) -> String {
    prefix.isEmpty ? key : "\(prefix).\(key)"
  }
}

// MARK: - Environment

private struct AppearanceStoreKey: EnvironmentKey {
  static let defaultValue: AppearanceStore? = nil
}

public extension EnvironmentValues {
  /// The app's ``AppearanceStore``, for settings pages and any control that
  /// changes the theme. Set it once at the scene root with ``appearanceStore(_:)``.
  var appearanceStore: AppearanceStore? {
    get { self[AppearanceStoreKey.self] }
    set { self[AppearanceStoreKey.self] = newValue }
  }
}

public extension View {
  /// Publishes `store` to the environment and installs its theme and mode on
  /// `self`, so the scene and every settings control read one source.
  @MainActor
  func appearanceStore(_ store: AppearanceStore, sizing: ThemeSizing = .system) -> some View {
    modifier(AppearanceStoreModifier(store: store, sizing: sizing))
  }
}

@MainActor
private struct AppearanceStoreModifier: ViewModifier {
  @ObservedObject var store: AppearanceStore
  let sizing: ThemeSizing

  func body(content: Content) -> some View {
    content
      .theme(family: store.themeFamily, mode: store.appearanceMode, sizing: sizing)
      .surfaceMaterial(store.surfaceMaterial)
      .environment(\.appearanceStore, store)
  }
}
