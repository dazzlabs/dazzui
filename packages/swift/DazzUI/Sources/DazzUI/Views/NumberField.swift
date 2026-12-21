import FluentIcons
import SwiftUI

#if os(macOS)
  import AppKit
#endif

/// A number, with the two things a plain text control never gets right: a
/// stepper you can hold down, and a value that stays a number.
///
/// The box is the ``TextField``'s — `FieldStyle` draws it for both — so a form
/// mixing the two does not step. What is this view's own is the stepper at the
/// trailing edge, and the clamp that keeps the value inside its bounds.
public struct NumberField: View {
  /// The value, or `nil` while the field is empty.
  @Binding public var value: Double?
  public var minimum: Double?
  public var maximum: Double?
  /// What one press of the stepper, and one arrow key, moves.
  public var step: Double
  public var placeholder: String
  /// A trailing unit inside the box — `px`, `%`, `ms`. It is a hint rather
  /// than part of the value, so it never enters what the field holds.
  public var unit: String?
  /// Enable horizontal dragging on the prefix on macOS.
  public var scrubbable: Bool
  public var scrubLabel: String
  public var size: TextFieldSize
  public var state: TextFieldState
  public var tint: Tint
  public var enabled: Bool

  @Environment(\.theme) private var theme
  @Environment(\.isGlassActive) private var glass
  @Environment(\.isEnabled) private var isEnabled
  @FocusState private var focused: Bool
  @State private var text: String
  @State private var lastOffset: CGFloat = 0

  public init(
    value: Binding<Double?>,
    minimum: Double? = nil,
    maximum: Double? = nil,
    step: Double = 1,
    placeholder: String = "",
    unit: String? = nil,
    scrubbable: Bool = false,
    scrubLabel: String = "↔",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    enabled: Bool = true
  ) {
    self._value = value
    self.minimum = minimum
    self.maximum = maximum
    self.step = step
    self.placeholder = placeholder
    self.unit = unit
    self.scrubbable = scrubbable
    self.scrubLabel = scrubLabel
    self.size = size
    self.state = state
    self.tint = tint
    self.enabled = enabled
    self._text = State(initialValue: Self.format(value.wrappedValue))
  }

  public var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.controlSize)
    let ramp = tintFor(state, tint)
    // The validation recipe pairs dark red text with a light surface even in
    // dark mode. Keep that pair together when reporting an error.
    let glassField = glass && enabled && isEnabled && state != .error
    let hintInk = enabled && isEnabled ? vars.colorContentMuted : vars.colorContentFaint

    #if os(Windows) || os(Linux) || os(WASI)
      let nativePlaceholder = placeholder
    #else
      let nativePlaceholder = ""
    #endif
    return HStack(spacing: vars.spacing1) {
      #if os(macOS)
        if scrubbable {
          Text(scrubLabel)
            .font(vars.labelSmall.font)
            .foregroundStyle(vars.colorContentMuted)
            .contentShape(Rectangle())
            .help("Drag to adjust. Hold Shift for large steps or Option for fine steps.")
            .gesture(
              DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { drag in
                  guard enabled else { return }
                  let offset = drag.translation.width.rounded()
                  let delta = offset - lastOffset
                  lastOffset = offset
                  guard delta != 0 else { return }
                  let flags = NSEvent.modifierFlags
                  let amount = flags.contains(.option) ? 0.1 : flags.contains(.shift) ? 10 : step
                  let next = clamp((value ?? minimum ?? 0) + Double(delta) * amount)
                  // Remove binary noise when taking repeated tenths.
                  let adjusted = flags.contains(.option) ? (next * 1e10).rounded() / 1e10 : next
                  value = clamp(adjusted)
                  text = Self.format(value)
                }
                .onEnded { _ in lastOffset = 0 }
            )
        }
      #endif
      ZStack(alignment: .leading) {
        #if !os(Windows) && !os(Linux) && !os(WASI)
          if text.isEmpty {
            Text(placeholder).foregroundStyle(hintInk)
          }
        #endif
        SwiftUI.TextField(nativePlaceholder, text: $text)
          .textFieldStyle(.plain)
          .focused($focused)
          .disabled(!enabled)
          // The single-argument `onChange` rather than the pair: the package
          // deploys to macOS 13, where the two-argument form does not exist.
          .onChange(of: text) { next in
            value = Double(next.trimmingCharacters(in: .whitespaces)).map(clamp)
          }
          .onChange(of: value) { next in
            // Only when the caller moved it: rewriting on every change would
            // fight the caret while the reader is typing.
            if Double(text) != next { text = Self.format(next) }
          }
      }
      .lineLimit(1)
      .font(FieldStyle.font(size: metrics.content.size, mono: false, vars: vars))
      if let unit {
        Text(unit)
          .font(.system(size: vars.labelTiny.size, weight: .medium))
          .foregroundStyle(hintInk)
      }
      // Stacked rather than a minus and a plus on either side: the field is
      // read left to right, and a value with a control on both sides of it
      // reads as three things. The pair is one AppKit stepper.
      Stepper(
        height: metrics.size - vars.spacing1 * 2,
        increase: canIncrease ? { nudge(step) } : nil,
        decrease: canDecrease ? { nudge(-step) } : nil
      )
    }
    // The trailing step is the stepper's own inset: it is a control rather
    // than text, so it sits closer to the edge than a value.
    .padding(.leading, metrics.paddingInline)
    .padding(.trailing, vars.spacing1)
    .frame(height: metrics.size)
    .fieldChrome(
      FieldStyle(
        vars: vars,
        tint: ramp,
        invalid: state == .error,
        enabled: enabled,
        focused: focused
      ),
      cornerRadius: vars.radiusMedium,
      vars: vars,
      glass: glassField
    )
  }

  private func nudge(_ delta: Double) {
    let next = clamp((value ?? minimum ?? 0) + delta)
    value = next
    text = Self.format(next)
  }

  private func clamp(_ candidate: Double) -> Double {
    var result = candidate
    if let minimum { result = max(minimum, result) }
    if let maximum { result = min(maximum, result) }
    return result
  }

  private var canIncrease: Bool {
    enabled && maximum.map { (value ?? minimum ?? 0) < $0 } ?? true
  }

  private var canDecrease: Bool {
    enabled && minimum.map { (value ?? maximum ?? 0) > $0 } ?? true
  }

  /// A whole number prints without its zeros; anything else prints as typed.
  private static func format(_ value: Double?) -> String {
    guard let value else { return "" }
    return Int(exactly: value).map(String.init) ?? String(value)
  }
}

/// Two half-height buttons in one column, hairlined off the value.
private struct Stepper: View {
  let height: CGFloat
  let increase: (() -> Void)?
  let decrease: (() -> Void)?

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars

    VStack(spacing: 0) {
      StepButton(icon: .chevronUp12Regular, action: increase, help: "Increase")
      StepButton(icon: .chevronDown12Regular, action: decrease, help: "Decrease")
    }
    // Split rather than given a height each: a fixed one overflows the small
    // profile, whose box is barely two glyphs tall.
    .frame(height: max(0, height))
    .padding(.leading, vars.spacing1)
    .rule(vars.colorBorder, edge: .leading, width: vars.strokeHairline)
  }
}

private struct StepButton: View {
  let icon: FluentIcon
  let action: (() -> Void)?
  let help: String

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars

    Pressable(
      action: action,
      enabled: action != nil,
      cornerRadius: vars.radiusTiny,
      help: help
    ) { state in
      Icon(icon, size: min(vars.iconSmall, vars.spacing3))
        .foregroundStyle(ink(state: state))
        .frame(width: vars.spacing4)
        .frame(maxHeight: .infinity)
        .background(wash(state: state))
        .clipShape(RoundedRectangle(cornerRadius: vars.radiusTiny, style: .circular))
        .animation(vars.motion, value: state.controlState)
        .glassPress(state.enabled && state.pressed)
    }
  }

  private func wash(state: PressableState) -> Color {
    guard state.enabled, state.hovered || state.pressed else { return .clear }
    return theme.vars.controlColor(.normal, .surface, tint: .neutral, state: .hovered)
  }

  private func ink(state: PressableState) -> Color {
    guard state.enabled else {
      return theme.vars.controlColor(.normal, .content, tint: .neutral, state: .disabled)
    }
    return state.hovered ? theme.vars.colorContent : theme.vars.colorContentSubtle
  }
}
