import NativeAPI
import SwiftUI

// MARK: - AppearanceMode

/// Orthogonal light/dark preference paired with a theme family.
public enum AppearanceMode: String, CaseIterable, Sendable, Hashable, Codable {
  case light
  case dark
  case system

  /// Explicit SwiftUI color scheme, or `nil` when following the OS.
  public var colorScheme: ColorScheme? {
    switch self {
    case .light: return .light
    case .dark: return .dark
    case .system: return nil
    }
  }

  /// Resolves the active color scheme given the current system scheme.
  public func effectiveColorScheme(system: ColorScheme) -> ColorScheme {
    colorScheme ?? system
  }
}

// MARK: - ThemeName helpers

public extension ThemeName {
  /// Whether this theme is a dark palette.
  var isDark: Bool {
    colorScheme == .dark
  }

  /// Resolves a typed ``ThemeFamily`` and light/dark flag into a ``ThemeName``.
  static func resolve(family: ThemeFamily, dark: Bool) -> ThemeName {
    family.themeName(dark: dark)
  }

  /// Resolves a typed ``ThemeFamily`` against a SwiftUI `ColorScheme`.
  static func resolve(family: ThemeFamily, scheme: ColorScheme) -> ThemeName {
    family.themeName(for: scheme)
  }

  /// Resolves a theme family identifier (e.g. `"lime"`, `"cobalt"`,
  /// `"omarchy-tokyo-night"`) and light/dark flag into a `ThemeName`.
  static func resolve(
    family: String,
    dark: Bool,
    fallback: ThemeName = .limeLight
  ) -> ThemeName {
    if let typed = ThemeFamily(rawValue: family) {
      return typed.themeName(dark: dark)
    }
    let suffix = dark ? "dark" : "light"
    if let paired = ThemeName(rawValue: "\(family)-\(suffix)") {
      return paired
    }
    if let exact = ThemeName(rawValue: family) {
      return exact
    }
    return fallback.family.themeName(dark: dark)
  }

  /// Resolves a theme family identifier against a SwiftUI `ColorScheme`.
  static func resolve(
    family: String,
    scheme: ColorScheme,
    fallback: ThemeName = .limeLight
  ) -> ThemeName {
    resolve(family: family, dark: scheme == .dark, fallback: fallback)
  }
}

// MARK: - ThemeAppearanceController

/// Applies the application's native appearance and tracks the system scheme
/// independently so that switching back to system mode is immediate.
@MainActor
public final class ThemeAppearanceController: ObservableObject {
  public static let shared = ThemeAppearanceController()

  @Published public private(set) var mode: AppearanceMode = .system
  @Published public private(set) var systemColorScheme: ColorScheme

  /// The effective color scheme after applying `mode` over `systemColorScheme`.
  public var effectiveColorScheme: ColorScheme {
    mode.effectiveColorScheme(system: systemColorScheme)
  }

  /// Whether the effective appearance is dark.
  public var isDark: Bool {
    effectiveColorScheme == .dark
  }

  private var appListenerId: ListenerId?

  public init() {
    self.systemColorScheme = Self.detectSystemColorScheme()
    appListenerId = Application.shared.addListener { [weak self] event in
      MainActor.assumeIsolated {
        switch event {
        case .systemBrightnessChanged(let brightness):
          self?.handleSystemBrightnessChange(brightness)
        case .activated:
          self?.refreshSystemAppearance()
        default:
          break
        }
      }
    }
  }

  /// Passing system mode releases the native brightness override.
  public func apply(_ mode: AppearanceMode) {
    self.mode = mode
    refreshSystemAppearance()
    let brightness: Brightness
    switch mode {
    case .light: brightness = .light
    case .dark: brightness = .dark
    case .system: brightness = .system
    }
    _ = Application.shared.setBrightness(brightness)
  }

  /// Re-reads the operating system's current light/dark setting.
  public func refreshSystemAppearance() {
    let detected = Self.detectSystemColorScheme()
    if systemColorScheme != detected {
      systemColorScheme = detected
    }
  }

  /// Synchronizes a `NativeAPI.Window`'s background and titlebar colors.
  public static func syncWindowChrome(
    _ window: NativeAPI.Window?,
    surface: SwiftUI.Color,
    chrome: SwiftUI.Color,
    content: SwiftUI.Color
  ) {
    guard let target = window ?? Application.shared.getPrimaryWindow(),
      !target.isStatusBarWindow
    else { return }
    let scheme: ColorScheme?
    switch target.brightness {
    case .dark: scheme = .dark
    case .light: scheme = .light
    case .system: scheme = nil
    }
    let colors = resolveWindowChromeColors(
      scheme: scheme, surface: surface, chrome: chrome, content: content)
    WindowAppearanceSession.applyChrome(
      to: target,
      background: colors.background,
      titleBarBackground: colors.titleBarBackground,
      titleBarForeground: colors.titleBarForeground
    )
  }

  internal static func resolveWindowChromeColors(
    scheme: ColorScheme?,
    surface: SwiftUI.Color,
    chrome: SwiftUI.Color,
    content: SwiftUI.Color
  ) -> (
    background: NativeAPI.Color,
    titleBarBackground: NativeAPI.Color,
    titleBarForeground: NativeAPI.Color
  ) {
    let isDark = (scheme ?? Self.detectSystemColorScheme()) == .dark
    let resolve: (SwiftUI.Color) -> NativeAPI.Color = { color in
      ColorMathCache.shared.nativeColor(for: color)
        ?? color.nativeResolvedRGBA(dark: isDark)?.nativeColor
        ?? color.srgbBytes(in: scheme)
    }
    return (resolve(surface), resolve(chrome), resolve(content))
  }

  private func handleSystemBrightnessChange(_ brightness: Brightness) {
    let detected: ColorScheme
    switch brightness {
    case .dark: detected = .dark
    case .light: detected = .light
    case .system: detected = Self.detectSystemColorScheme()
    }
    if systemColorScheme != detected {
      systemColorScheme = detected
    }
  }

  /// Reads the current operating system color scheme.
  public static func detectSystemColorScheme() -> ColorScheme {
    Application.shared.getSystemBrightness() == .dark ? .dark : .light
  }

  deinit {
    if let appListenerId {
      _ = Application.shared.removeListener(appListenerId)
    }
  }
}

public extension EnvironmentValues {
  /// Supply the host window at a scene root for window colors and menu placement.
  var dazzWindow: NativeAPI.Window? {
    get { nativeWindow }
    set { nativeWindow = newValue }
  }
}

// MARK: - Reactive Omarchy helper & View modifiers

/// Observable holder for the live Omarchy palette on Linux, falling back to
/// `nil` off Omarchy.
@MainActor
public final class OmarchyPaletteObserver: ObservableObject {
  public static let shared = OmarchyPaletteObserver()

  @Published public private(set) var palette: OmarchyPalette?

  public var isAvailable: Bool { palette != nil }

  private var watchTask: Task<Void, Never>?

  /// - Parameter reader: where the theme's files are read from; the file
  ///   system through NativeAPI unless another ``OmarchySourceReader`` is given.
  public init(
    directory: String? = nil,
    config: String? = nil,
    watch: Bool = true,
    reader: OmarchySourceReader = NativeAPIFileReader()
  ) {
    let initial = readOmarchyPalette(directory: directory, config: config, reader: reader)
    self.palette = initial
    guard watch, initial != nil else { return }
    watchTask = Task { [weak self] in
      for await next in watchOmarchyPalette(directory: directory, config: config, reader: reader) {
        if Task.isCancelled { break }
        if let next {
          self?.palette = next
        }
      }
    }
  }

  /// Resolves the live Omarchy palette against an optional forced color scheme.
  public func resolvedTheme(for scheme: ColorScheme? = nil) -> Theme? {
    guard let palette else { return nil }
    if let scheme, scheme != palette.colorScheme {
      return palette.opposite.theme
    }
    return palette.theme
  }

  deinit {
    watchTask?.cancel()
  }
}

public extension SwiftUI.View {
  /// Scopes a theme resolved from a typed ``ThemeFamily`` and ``AppearanceMode``.
  ///
  /// Observes `ThemeAppearanceController` so system appearance switches update
  /// the scoped theme automatically. When `followOmarchy` is true and an
  /// Omarchy palette is present on Linux, the live Omarchy palette takes
  /// precedence.
  @MainActor
  func theme(
    family: ThemeFamily,
    mode: AppearanceMode = .system,
    sizing: ThemeSizing = .design,
    scaling: CGFloat = 1,
    followOmarchy: Bool = false,
    controller: ThemeAppearanceController? = nil
  ) -> some SwiftUI.View {
    theme(
      family: family.rawValue,
      mode: mode,
      sizing: sizing,
      scaling: scaling,
      followOmarchy: followOmarchy,
      controller: controller
    )
  }

  /// Scopes a theme resolved from a family identifier and ``AppearanceMode``.
  @MainActor
  func theme(
    family: String,
    mode: AppearanceMode = .system,
    sizing: ThemeSizing = .design,
    scaling: CGFloat = 1,
    followOmarchy: Bool = false,
    controller: ThemeAppearanceController? = nil
  ) -> some SwiftUI.View {
    modifier(
      FamilyAppearanceThemeModifier(
        family: family,
        mode: mode,
        sizing: sizing,
        scaling: scaling,
        followOmarchy: followOmarchy,
        controller: controller ?? .shared
      )
    )
  }

  /// Paints a `ThemeVariables` color behind this view, resolved from the
  /// nearest scoped `@Environment(\.theme)`.
  func themeBackground(_ color: KeyPath<ThemeVariables, SwiftUI.Color>) -> some SwiftUI.View {
    modifier(ThemeBackgroundModifier(color: color))
  }

  /// Synchronizes the theme with the injected or mounted host window.
  func syncNativeWindowChrome() -> some SwiftUI.View {
    modifier(NativeWindowChromeSyncModifier())
  }
}

private struct NativeWindowChromeSyncModifier: ViewModifier {
  @Environment(\.dazzWindow) private var window
  @Environment(\.theme) private var theme

  @State private var host: NativeAPI.Window?
  @State private var appearanceSession = WindowAppearanceSession()

  func body(content: Content) -> some SwiftUI.View {
    content
      .environment(\.dazzWindow, window ?? host)
      .onNativeWindowChange { host = $0 }
      .onAppear { sync() }
      .onChange(of: (window ?? host)?.id) { _ in sync() }
      .onChange(of: theme) { _ in sync() }
      .onDisappear { appearanceSession.release() }
  }

  @MainActor
  private func sync() {
    let target = window ?? host
    guard let target, !target.isStatusBarWindow else {
      appearanceSession.release()
      return
    }
    let desired: Brightness = theme.colorScheme == .dark ? .dark : .light
    let colors = ThemeAppearanceController.resolveWindowChromeColors(
      scheme: theme.colorScheme,
      surface: theme.vars.colorSurface,
      chrome: theme.vars.colorSurfaceChrome,
      content: theme.vars.colorContent
    )
    appearanceSession.apply(
      to: target,
      brightness: desired,
      background: colors.background,
      titleBarBackground: colors.titleBarBackground,
      titleBarForeground: colors.titleBarForeground
    )
  }
}

@MainActor
private struct FamilyAppearanceThemeModifier: ViewModifier {
  let family: String
  let mode: AppearanceMode
  let sizing: ThemeSizing
  let scaling: CGFloat
  let followOmarchy: Bool
  @ObservedObject var controller: ThemeAppearanceController

  @ViewBuilder
  func body(content: Content) -> some SwiftUI.View {
    let effective = mode.effectiveColorScheme(system: controller.systemColorScheme)
    let resolvedName = ThemeName.resolve(family: family, scheme: effective)
    if followOmarchy {
      content.omarchyTheme(
        fallback: Theme(resolvedName, scaling: scaling), colorScheme: mode.colorScheme)
    } else if sizing == .system {
      content.theme(resolvedName, sizing: .system, scaling: scaling)
    } else {
      // Design family scopes preserve the host's ambient font.
      content.theme(Theme(resolvedName, scaling: scaling))
    }
  }
}

private struct ThemeBackgroundModifier: ViewModifier {
  let color: KeyPath<ThemeVariables, SwiftUI.Color>
  @Environment(\.theme) private var theme

  func body(content: Content) -> some SwiftUI.View {
    content.background(theme.vars[keyPath: color])
  }
}
