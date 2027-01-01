import SwiftUI

// The helpers every app in the family reached for — `withAccessibleAnimation`,
// `.accessibleMotion`, `.accessibleSelected`, `.accessibleDecorative`,
// `.accessibleProgress` and the backdrop helpers — live in
// `AccessibilityPreferences.swift`. This file adds the semantics modifiers
// the app shell needs on top of them.

// MARK: - Motion

public extension View {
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

  /// Reads `content` as one element with a label and a value: "Version, 1.2.0".
  func accessibleLabeledContent(_ label: String, value: String) -> some View {
    modifier(AccessibleLabeledContentModifier(label: label, value: value))
  }
}
