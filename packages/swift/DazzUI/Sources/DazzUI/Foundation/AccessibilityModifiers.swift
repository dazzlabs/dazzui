import SwiftUI

/// Runs `body` inside `withAnimation` unless Reduce Motion is on.
///
/// The one motion helper that is a function rather than a modifier: for the
/// places that animate a state change from outside a view — a selection
/// change, a collapse — where `.animation(_:value:)` has no value to watch.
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

// MARK: - Motion

private struct AccessibleMotionModifier<Value: Equatable>: ViewModifier {
  let animation: Animation?
  let value: Value
  @Environment(\.accessibilityDisplayPreferences) private var preferences

  func body(content: Content) -> some View {
    content.animation(preferences.reduceMotion ? nil : animation, value: value)
  }
}

public extension View {
  /// Applies `animation` to changes of `value` only while Reduce Motion is off.
  func accessibleAnimation<Value: Equatable>(_ animation: Animation?, value: Value) -> some View {
    modifier(AccessibleMotionModifier(animation: animation, value: value))
  }

  /// The keyboard focus ring, drawn at least 2.5pt wide when Increase
  /// Contrast is on so it stays visible on every surface.
  func accessibleFocusRing(
    visible: Bool,
    color: Color,
    cornerRadius: CGFloat,
    width: CGFloat = 3
  ) -> some View {
    modifier(
      AccessibleFocusRingModifier(
        visible: visible, color: color, cornerRadius: cornerRadius, width: width))
  }
}

private struct AccessibleFocusRingModifier: ViewModifier {
  let visible: Bool
  let color: Color
  let cornerRadius: CGFloat
  let width: CGFloat
  @Environment(\.accessibilityDisplayPreferences) private var preferences

  func body(content: Content) -> some View {
    content.focusRing(
      visible: visible,
      color: color,
      cornerRadius: cornerRadius,
      width: preferences.increaseContrast ? max(width, 2.5) : width
    )
  }
}

// MARK: - Semantics

private struct AccessibleHeadingModifier: ViewModifier {
  let level: AccessibilityHeadingLevel

  func body(content: Content) -> some View {
    content
      .accessibilityAddTraits(.isHeader)
      .accessibilityHeading(level)
  }
}

private struct AccessibleSwitchModifier: ViewModifier {
  let label: String
  let isOn: Bool
  let onValue: String
  let offValue: String
  let hint: String?

  func body(content: Content) -> some View {
    content
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(label)
      .accessibilityValue(isOn ? onValue : offValue)
      .accessibilityHint(hint ?? "")
      .accessibilityAddTraits(isOn ? [.isToggle, .isSelected] : .isToggle)
  }
}

private struct AccessibleSelectableModifier: ViewModifier {
  let isSelected: Bool

  func body(content: Content) -> some View {
    content.accessibilityAddTraits(isSelected ? .isSelected : [])
  }
}

private struct AccessibleDecorativeModifier: ViewModifier {
  func body(content: Content) -> some View {
    content.accessibilityHidden(true)
  }
}

private struct AccessibleLabeledContentModifier: ViewModifier {
  let label: String
  let value: String

  func body(content: Content) -> some View {
    content
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(label)
      .accessibilityValue(value)
  }
}

public extension View {
  /// Marks a title or section header with the header trait and a level, so
  /// assistive technology can jump between a page's sections.
  func accessibleHeading(_ level: AccessibilityHeadingLevel = .h2) -> some View {
    modifier(AccessibleHeadingModifier(level: level))
  }

  /// Complete switch semantics — name, on/off value, toggle trait — for a
  /// `Switch` or any toggle drawn by the host.
  ///
  /// `onValue` and `offValue` are the words the screen reader says; pass the
  /// app's localized strings when it has them.
  func accessibleSwitch(
    label: String,
    isOn: Bool,
    onValue: String = "On",
    offValue: String = "Off",
    hint: String? = nil
  ) -> some View {
    modifier(
      AccessibleSwitchModifier(
        label: label, isOn: isOn, onValue: onValue, offValue: offValue, hint: hint))
  }

  /// The selected trait for a selected row, card or segment.
  func accessibleSelected(_ isSelected: Bool) -> some View {
    modifier(AccessibleSelectableModifier(isSelected: isSelected))
  }

  /// Hides a decorative element — a glyph that repeats its label, a divider —
  /// from assistive technology.
  func accessibleDecorative() -> some View {
    modifier(AccessibleDecorativeModifier())
  }

  /// Reads `content` as one element with a label and a value: "Version, 1.2.0".
  func accessibleLabeledContent(_ label: String, value: String) -> some View {
    modifier(AccessibleLabeledContentModifier(label: label, value: value))
  }
}
