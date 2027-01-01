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

  /// Resolves a backdrop scrim opacity, boosting low-alpha translucency to at
  /// least `reducedOpacity` when Reduce Transparency is enabled.
  public static func resolvedBackdropOpacity(
    baseOpacity: Double,
    reduceTransparency: Bool,
    reducedOpacity: Double = 0.68
  ) -> Double {
    let clampedBase = baseOpacity.isFinite ? min(1, max(0, baseOpacity)) : 0.25
    guard reduceTransparency else { return clampedBase }
    let clampedReduced = reducedOpacity.isFinite ? min(1, max(0, reducedOpacity)) : 0.68
    return min(1, max(clampedBase, clampedReduced))
  }

  /// Resolves a backdrop scrim opacity using this preference snapshot.
  public func backdropOpacity(_ baseOpacity: Double, reducedOpacity: Double = 0.68) -> Double {
    Self.resolvedBackdropOpacity(
      baseOpacity: baseOpacity,
      reduceTransparency: reduceTransparency,
      reducedOpacity: reducedOpacity
    )
  }

  /// Resolves the keyboard focus ring width, enhancing stroke width in high-
  /// contrast mode while preserving exact token geometry otherwise.
  public static func resolvedFocusRingWidth(
    baseWidth: CGFloat,
    increaseContrast: Bool
  ) -> CGFloat {
    guard baseWidth.isFinite, baseWidth > 0 else { return 0 }
    guard increaseContrast else { return baseWidth }
    return max(baseWidth + 1, 3)
  }

  /// Resolves the keyboard focus ring width using this preference snapshot.
  public func focusRingWidth(_ baseWidth: CGFloat) -> CGFloat {
    Self.resolvedFocusRingWidth(baseWidth: baseWidth, increaseContrast: increaseContrast)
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

/// Runs `body` inside `withAnimation` only when Reduce Motion is disabled.
@MainActor
public func withAccessibleAnimation<Result>(
  _ animation: Animation? = .default,
  reduceMotion: Bool? = nil,
  _ body: () throws -> Result
) rethrows -> Result {
  let reduced = reduceMotion ?? AccessibilityDisplayPreferences.shouldReduceMotionNow
  if reduced {
    return try body()
  }
  return try withAnimation(animation, body)
}

private struct AccessibleMotionModifier<V: Equatable>: ViewModifier {
  let animation: Animation?
  let value: V
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

  func body(content: Content) -> some View {
    let reduced = accessibilityPreferences.reduceMotion || systemReduceMotion
    content.animation(reduced ? nil : animation, value: value)
  }
}

private struct AccessibleBackdropFillModifier: ViewModifier {
  let color: Color
  let opacity: Double
  let reducedOpacity: Double
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceTransparency) private var systemReduceTransparency

  func body(content: Content) -> some View {
    let reduced = accessibilityPreferences.reduceTransparency || systemReduceTransparency
    let resolved = AccessibilityDisplayPreferences.resolvedBackdropOpacity(
      baseOpacity: opacity,
      reduceTransparency: reduced,
      reducedOpacity: reducedOpacity
    )
    content.background(color.opacity(resolved).ignoresSafeArea())
  }
}

extension View {
  /// Installs the cross-platform accessibility preference observer on a root.
  public func observeAccessibilityDisplayPreferences() -> some View {
    modifier(AccessibilityDisplayPreferencesModifier())
  }

  /// Applies an animation only when Reduce Motion is disabled across both
  /// `accessibilityDisplayPreferences` and SwiftUI's system environment.
  public func accessibleMotion<V: Equatable>(_ animation: Animation?, value: V) -> some View {
    modifier(AccessibleMotionModifier(animation: animation, value: value))
  }

  /// Disables interaction and hides background content from assistive
  /// technologies whenever a modal dialog or sheet overlay is presented above it.
  public func accessibleModalBackdrop(isPresented: Bool) -> some View {
    self
      .disabled(isPresented)
      .allowsHitTesting(!isPresented)
      .accessibilityHidden(isPresented)
  }

  /// Paints a backdrop scrim fill whose opacity automatically increases when
  /// Reduce Transparency is enabled.
  public func accessibleBackdropFill(
    _ color: Color,
    opacity: Double,
    reducedOpacity: Double = 0.68
  ) -> some View {
    modifier(
      AccessibleBackdropFillModifier(
        color: color,
        opacity: opacity,
        reducedOpacity: reducedOpacity
      )
    )
  }

  /// Attaches selection state semantics to selectable rows, cards, or segments.
  public func accessibleSelected(_ isSelected: Bool) -> some View {
    accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  /// Marks a decorative visual element as hidden from assistive technologies.
  public func accessibleDecorative() -> some View {
    accessibilityHidden(true)
  }

  /// Gives a progress indicator a descriptive label alongside an optional value.
  public func accessibleProgress(label: String, value: String? = nil) -> some View {
    Group {
      if let value {
        self.accessibilityLabel(label).accessibilityValue(value)
      } else {
        self.accessibilityLabel(label)
      }
    }
  }
}
