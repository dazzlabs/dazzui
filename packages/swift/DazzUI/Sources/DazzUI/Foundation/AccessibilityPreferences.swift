import Foundation
import SwiftUI

#if os(macOS)
  import AppKit
#endif

/// Cross-platform snapshot of system accessibility display preferences.
///
/// macOS populates every field from SwiftUI environment values and AppKit
/// display settings; non-macOS CrossSwift targets inherit `reduceMotion` from
/// `EnvironmentValues` and use safe defaults for keys not yet exposed by the
/// portable runtime.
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

  /// Imperative check usable from AppKit window controllers and coordinators.
  @MainActor
  public static var shouldReduceMotionNow: Bool {
    #if os(macOS)
      return NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    #else
      return false
    #endif
  }

  @MainActor
  public static var shouldIncreaseContrastNow: Bool {
    #if os(macOS)
      return NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
    #else
      return false
    #endif
  }

  @MainActor
  public static var shouldReduceTransparencyNow: Bool {
    #if os(macOS)
      return NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
    #else
      return false
    #endif
  }

  @MainActor
  public static var currentTextScaleNow: CGFloat {
    #if os(macOS)
      let preferred = NSFont.preferredFont(forTextStyle: .body, options: [:]).pointSize
      let base = NSFont.systemFontSize
      guard base > 0 else { return 1.0 }
      return min(max(preferred / base, 0.9), 1.5)
    #else
      return 1.0
    #endif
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
  #if os(macOS)
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @State private var textScale: CGFloat = AccessibilityDisplayPreferences.currentTextScaleNow
  #endif

  func body(content: Content) -> some View {
    #if os(macOS)
      let prefs = AccessibilityDisplayPreferences(
        reduceMotion: reduceMotion || AccessibilityDisplayPreferences.shouldReduceMotionNow,
        increaseContrast: colorSchemeContrast == .increased
          || AccessibilityDisplayPreferences.shouldIncreaseContrastNow,
        reduceTransparency: reduceTransparency
          || AccessibilityDisplayPreferences.shouldReduceTransparencyNow,
        differentiateWithoutColor: differentiateWithoutColor,
        textScale: textScale
      )
      content
        .environment(\.accessibilityDisplayPreferences, prefs)
        .onReceive(
          NSWorkspace.shared.notificationCenter.publisher(
            for: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification
          )
        ) { _ in
          textScale = AccessibilityDisplayPreferences.currentTextScaleNow
        }
    #else
      let prefs = AccessibilityDisplayPreferences(reduceMotion: reduceMotion)
      content.environment(\.accessibilityDisplayPreferences, prefs)
    #endif
  }
}

extension View {
  /// Installs the cross-platform accessibility preference observer on a root.
  public func observeAccessibilityDisplayPreferences() -> some View {
    modifier(AccessibilityDisplayPreferencesModifier())
  }
}
