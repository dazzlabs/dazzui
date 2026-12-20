import FluentIcons
import SwiftUI

/// The three track sizes. Each reads the matching control profile, so a
/// segmented control lines up with the buttons beside it.
public enum SegmentedControlSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large

  /// The control profile this track is drawn to.
  var control: ControlSize {
    switch self {
    case .small: return .small
    case .medium: return .medium
    case .large: return .large
    }
  }
}

/// How the chosen segment is picked out.
///
/// `raised` lifts it off the track, the way a desktop segmented control draws
/// it. `filled` paints it with the tint — louder, and worth reserving for a
/// choice that has to shout.
public enum SegmentedActiveStyle: String, CaseIterable, Sendable {
  case raised
  case filled
}

/// One segment in a ``SegmentedControl``.
public struct SegmentedItem<Value: Hashable>: Identifiable {
  public var value: Value
  /// The segment's name. With `iconOnly` it names the glyph to VoiceOver.
  public var label: String
  /// A glyph drawn before the label, or in its place with `iconOnly`.
  public var icon: FluentIcon?
  public var disabled: Bool

  public var id: Value { value }

  public init(
    value: Value,
    label: String,
    icon: FluentIcon? = nil,
    disabled: Bool = false
  ) {
    self.value = value
    self.label = label
    self.icon = icon
    self.disabled = disabled
  }
}

/// A recessed track with one segment picked out.
///
/// The nesting is derived, not restated: the track takes the control corner,
/// the capsule sits `segmentedControlInset` inside it, and its corner is the
/// track's minus the inset — the only relationship that keeps the two curves
/// concentric. The segment's height is likewise the control height minus the
/// inset on both sides.
public struct SegmentedControl<Value: Hashable>: View {
  public var items: [SegmentedItem<Value>]
  public var value: Value
  public var onValueChange: ((Value) -> Void)?
  public var size: SegmentedControlSize
  public var tint: Tint
  public var activeStyle: SegmentedActiveStyle
  /// Fill the available width, splitting it evenly between the segments.
  public var stretch: Bool
  /// Draw each segment's glyph alone; the label stays its accessible name.
  public var iconOnly: Bool

  @Environment(\.theme) private var theme
  @Environment(\.isGlassActive) private var glass
  #if os(macOS)
    @Namespace private var selection
    @State private var selectionPressed = false
    @Environment(\.reduceControlMotion) private var reduceMotion
  #endif

  public init(
    items: [SegmentedItem<Value>],
    value: Value,
    onValueChange: ((Value) -> Void)? = nil,
    size: SegmentedControlSize = .medium,
    tint: Tint = .primary,
    activeStyle: SegmentedActiveStyle = .raised,
    stretch: Bool = false,
    iconOnly: Bool = false
  ) {
    self.items = items
    self.value = value
    self.onValueChange = onValueChange
    self.size = size
    self.tint = tint
    self.activeStyle = activeStyle
    self.stretch = stretch
    self.iconOnly = iconOnly
  }

  public var body: some View {
    let vars = theme.vars

    HStack(spacing: 0) {
      ForEach(items) { item in
        Segment(
          item: item,
          checked: item.value == value,
          size: size,
          tint: tint,
          activeStyle: activeStyle,
          stretch: stretch,
          iconOnly: iconOnly,
          trackRadius: trackRadius,
          glass: glass,
          action: { onValueChange?(item.value) }
        )
        #if os(macOS)
          .matchedGeometryEffect(id: item.value, in: selection)
        #endif
      }
    }
    #if os(macOS)
      // One highlight follows the selected item's actual frame, including
      // unequal widths, icon-only items and right-to-left layouts.
      .background {
        if #available(macOS 26.0, *), glass, let item = items.first(where: { $0.value == value }) {
          ControlGlass(
            radius: max(0, trackRadius - vars.segmentedControlInset),
            tint: activeStyle == .filled
              ? vars.controlColor(.filled, .surface, tint: tint, state: .normal) : nil,
            interactive: !item.disabled
          )
          .glassPress(selectionPressed)
          .matchedGeometryEffect(id: value, in: selection, isSource: false)
          .opacity(item.disabled ? Segment<Value>.disabledOpacity : 1)
          .animation(reduceMotion ? nil : vars.motion, value: value)
        }
      }
    .onPreferenceChange(GlassMemberPressed.self) { selectionPressed = $0 }
    #endif
    .padding(vars.segmentedControlInset)
    .frame(maxWidth: stretch ? .infinity : nil)
    .background(vars.colorSurfaceInset)
    .clipShape(RoundedRectangle(cornerRadius: trackRadius, style: .circular))
    .accessibilityElement(children: .contain)
  }

  /// The medium track takes the regular control corner — one step above the
  /// button beside it, because the track is a container for capsules rather
  /// than a control face itself.
  private var trackRadius: CGFloat {
    size == .medium ? theme.vars.radiusMedium : theme.vars.metrics(size.control).radius
  }
}

private struct Segment<Value: Hashable>: View {
  let item: SegmentedItem<Value>
  let checked: Bool
  let size: SegmentedControlSize
  let tint: Tint
  let activeStyle: SegmentedActiveStyle
  let stretch: Bool
  let iconOnly: Bool
  let trackRadius: CGFloat
  let glass: Bool
  let action: () -> Void

  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool

  var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.control)
    // A glyph beside a label is drawn and padded the way Button draws it:
    // `control.label-glyph.shrink` under the profile's icon, and the end it
    // sits at `control.label-glyph.inset` closer. A glyph alone keeps the
    // full icon.
    let glyphOnly = iconOnly && item.icon != nil
    let besideLabel = item.icon != nil && !glyphOnly

    Pressable(action: action, enabled: !item.disabled, cornerRadius: radius) { state in
      HStack(spacing: metrics.gap) {
        if let icon = item.icon { Icon(icon) }
        if !glyphOnly { Text(item.label).fractionalLabelWidth() }
      }
      .environment(
        \.dazzIconSize,
        besideLabel ? metrics.iconSize - vars.controlLabelGlyphShrink : metrics.iconSize
      )
      .font(.system(size: metrics.content.size, weight: weight))
      .lineLimit(1)
      .multilineTextAlignment(.center)
      .foregroundStyle(content(state: state))
      .padding(.leading, metrics.paddingInline - (besideLabel ? vars.controlLabelGlyphInset : 0))
      .padding(.trailing, metrics.paddingInline)
      .frame(maxWidth: stretch ? .infinity : nil)
      .frame(height: height)
      .background(theme.usesMacControls && state.pressed && !checked
        ? vars.colorSurfaceSubtle : surface)
      .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
      // Glass supplies its own lift behind the selected label.
      .tokenShadow(
        checked && !glass ? (theme.usesMacControls ? vars.shadowXs : vars.shadow2xs) : [.none]
      )
      .opacity(item.disabled ? Self.disabledOpacity : 1)
      .animation(vars.motion, value: state.controlState)
      .glassPress(state.pressed && state.enabled)
      #if os(macOS)
        .preference(key: GlassMemberPressed.self, value: glass && checked && state.pressed)
      #endif
    }
    .accessibilityLabel(item.label)
    .focused($focused)
    .focusRing(
      visible: focused && !item.disabled,
      color: vars.focusRing,
      cornerRadius: radius,
      width: vars.focusWidth
    )
  }

  /// The half-strength the stylesheet dims a disabled segment to.
  static var disabledOpacity: CGFloat { 0.5 }

  private var height: CGFloat {
    let vars = theme.vars
    return vars.metrics(size.control).size - 2 * vars.segmentedControlInset
  }

  /// A square track (Omarchy) leaves the capsule square, not negative.
  private var radius: CGFloat {
    max(0, trackRadius - theme.vars.segmentedControlInset)
  }

  private var weight: Font.Weight {
    if theme.usesMacControls {
      return checked ? .medium : theme.vars.bodyMedium.weight
    }
    return checked ? theme.vars.labelMedium.weight : .medium
  }

  private var surface: Color {
    let vars = theme.vars
    guard checked && !glass else { return .clear }
    switch activeStyle {
    case .raised: return vars.colorSurfaceRaised
    case .filled:
      return vars.controlColor(.filled, .surface, tint: tint, state: .normal)
    }
  }

  private func content(state: PressableState) -> Color {
    let vars = theme.vars
    if checked {
      switch activeStyle {
      case .raised: return vars.colorContent
      case .filled:
        return vars.controlColor(.filled, .content, tint: tint, state: .normal)
      }
    }
    if state.enabled, state.hovered || state.pressed { return vars.colorContent }
    return vars.colorContentSecondary
  }
}
