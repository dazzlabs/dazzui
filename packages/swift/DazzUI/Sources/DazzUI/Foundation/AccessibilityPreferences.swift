import class NativeAPI.AccessibilityManager
import typealias NativeAPI.ListenerId
import class NativeAPI.SystemTypography
import SwiftUI

/// System accessibility settings combined with local SwiftUI preferences.
public struct AccessibilityDisplayPreferences: Equatable, Sendable {
  public var reduceMotion: Bool = false
  public var increaseContrast: Bool = false
  public var reduceTransparency: Bool = false
  public var differentiateWithoutColor: Bool = false
  /// Ratio of the system preferred reading body font size to the standard base
  /// body size (`>= 1.0` when the user raises macOS text size).
  public var textScale: CGFloat = 1.0

  public init(
    reduceMotion: Bool = false,
    increaseContrast: Bool = false,
    reduceTransparency: Bool = false,
    differentiateWithoutColor: Bool = false,
    textScale: CGFloat = 1.0
  ) {
    self.reduceMotion = reduceMotion
    self.increaseContrast = increaseContrast
    self.reduceTransparency = reduceTransparency
    self.differentiateWithoutColor = differentiateWithoutColor
    self.textScale = textScale
  }

  public static let `default` = AccessibilityDisplayPreferences()

  /// Scales a base design font size according to the active system text scale
  /// while preserving readable bounds on desktop surfaces.
  public func scaledFontSize(_ base: CGFloat, maxScale: CGFloat = 1.45) -> CGFloat {
    let clamped = min(max(textScale, 0.9), maxScale)
    return (base * clamped).rounded()
  }

  @MainActor
  public static var shouldReduceMotionNow: Bool {
    AccessibilityManager.shared.getDisplayPreferences().reduceMotion == .enabled
  }

  @MainActor
  public static var shouldIncreaseContrastNow: Bool {
    AccessibilityManager.shared.getDisplayPreferences().increaseContrast == .enabled
  }

  @MainActor
  public static var shouldReduceTransparencyNow: Bool {
    AccessibilityManager.shared.getDisplayPreferences().reduceTransparency == .enabled
  }

  @MainActor
  public static var currentTextScaleNow: CGFloat { current.textScale }

  @MainActor
  static var current: Self {
    let prefs = AccessibilityManager.shared.getDisplayPreferences()
    let scale = prefs.hasTextScale ? prefs.textScale : SystemTypography.shared.getSnapshot().textScaleFactor
    return Self(
      reduceMotion: prefs.reduceMotion == .enabled,
      increaseContrast: prefs.increaseContrast == .enabled,
      reduceTransparency: prefs.reduceTransparency == .enabled,
      textScale: scale.isFinite && scale > 0 ? min(max(scale, 0.9), 1.5) : 1
    )
  }
}

private struct AccessibilityDisplayPreferencesKey: EnvironmentKey {
  static let defaultValue = AccessibilityDisplayPreferences.default
}

extension EnvironmentValues {
  public var accessibilityDisplayPreferences: AccessibilityDisplayPreferences {
    get { self[AccessibilityDisplayPreferencesKey.self] }
    set { self[AccessibilityDisplayPreferencesKey.self] = newValue }
  }
}

/// Observes system accessibility preferences at window roots and publishes a
/// unified `AccessibilityDisplayPreferences` value down the SwiftUI hierarchy.
private struct AccessibilityDisplayPreferencesModifier: ViewModifier {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.colorSchemeContrast) private var colorSchemeContrast
  @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
  @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
  @State private var system = AccessibilityDisplayPreferences.current
  @State private var preferencesListener: ListenerId?
  @State private var typographyListener: ListenerId?

  func body(content: Content) -> some View {
    let prefs = AccessibilityDisplayPreferences(
      reduceMotion: reduceMotion || system.reduceMotion,
      increaseContrast: colorSchemeContrast == .increased || system.increaseContrast,
      reduceTransparency: reduceTransparency || system.reduceTransparency,
      differentiateWithoutColor: differentiateWithoutColor,
      textScale: system.textScale
    )
    content
      .environment(\.accessibilityDisplayPreferences, prefs)
      .onAppear {
        guard preferencesListener == nil else { return }
        system = .current
        preferencesListener = AccessibilityManager.shared.addListener { _ in
          Task { @MainActor in system = .current }
        }
        typographyListener = SystemTypography.shared.addListener { _ in
          Task { @MainActor in system = .current }
        }
      }
      .onDisappear {
        if let preferencesListener { _ = AccessibilityManager.shared.removeListener(preferencesListener) }
        if let typographyListener { _ = SystemTypography.shared.removeListener(typographyListener) }
        preferencesListener = nil
        typographyListener = nil
      }
  }
}

extension View {
  /// Installs the cross-platform accessibility preference observer on a root.
  public func observeAccessibilityDisplayPreferences() -> some View {
    modifier(AccessibilityDisplayPreferencesModifier())
  }
}
