import FluentIcons
import SwiftUI

/// A checkbox has its own three sizes rather than the control profile's four:
/// only the gap comes off the shared vocabulary, and the box keeps a per-size
/// square of its own — that is the point of `checkbox.<size>.box`.
public enum CheckboxSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large
}

extension View {
  /// SF Pro's native medium advances are slightly wider than CSS weight 500.
  /// Match the measured difference over the Latin alphabet and digits before
  /// SwiftUI rounds the line to display pixels. Selected labels use the
  /// token's own weight and need no adjustment.
  func choiceLabel(_ style: TypeStyle, checked: Bool) -> some View {
    let mediumTracking = style.family.first == "-apple-system" ? -style.size / 800 : 0
    return self
      .typeStyle(style, weight: checked ? nil : .medium, tracking: checked ? 0 : mediumTracking)
      .frame(height: style.lineHeight)
  }
}

/// A box and a label on one row.
///
/// The box defines the row — there is no minimum height, so a stacked
/// checklist sits at the density the boxes set — and the label carries the
/// selection signal twice over: it rests quiet, one ink step back, and takes
/// the full ink and the label weight only once its box is checked. A checked
/// row you cannot pick out of the list by its label alone is not signalling.
public struct Checkbox<Label: View>: View {
  public var checked: Bool
  /// Neither on nor off — the state a parent arrives at when only some of its
  /// children are checked. A lone checkbox can never reach it on its own,
  /// which is why it is a property rather than a third value.
  public var indeterminate: Bool
  public var onCheckedChange: ((Bool) -> Void)?
  public var size: CheckboxSize
  /// Which colour ramp the checked box fills from.
  public var tint: Tint
  /// Optional explicit accent colour overriding `tint` when checked (for
  /// category / calendar colour checkboxes).
  public var accentColor: Color?
  /// A de-emphasised aside on the label — a count, a size.
  public var note: String?
  public var enabled: Bool
  @ViewBuilder public var label: () -> Label

  @Environment(\.dazzStretchedControl) private var stretch
  @Environment(\.theme) private var theme
  @Environment(\.isGlassActive) private var glass
  @Environment(\.isEnabled) private var isEnabled
  @FocusState private var focused: Bool

  public init(
    checked: Bool,
    indeterminate: Bool = false,
    onCheckedChange: ((Bool) -> Void)? = nil,
    size: CheckboxSize = .medium,
    tint: Tint = .primary,
    accentColor: Color? = nil,
    note: String? = nil,
    enabled: Bool = true,
    @ViewBuilder label: @escaping () -> Label
  ) {
    self.checked = checked
    self.indeterminate = indeterminate
    self.onCheckedChange = onCheckedChange
    self.size = size
    self.tint = tint
    self.accentColor = accentColor
    self.note = note
    self.enabled = enabled
    self.label = label
  }

  public var body: some View {
    let vars = theme.vars

    Pressable(
      action: { onCheckedChange?(!checked) },
      enabled: enabled,
      cornerRadius: vars.radiusNone
    ) { state in
      HStack(alignment: .center, spacing: vars.spacing25) {
        box
          .glassPress(state.enabled && state.pressed)
        // A trailing note rides on the label rather than on the row, so it
        // wraps with it instead of being pushed to the far edge the way a
        // control would be.
        HStack(alignment: .firstTextBaseline, spacing: vars.spacing0) {
          label()
          if let note {
            Text(" \(note)").foregroundStyle(vars.colorContentFaint)
          }
        }
        // The line box the stylesheet states. Left to itself a `Text` is as
        // tall as its font's own leading, and a row whose box is smaller
        // than that would be set by the face rather than by the design —
        // which is the opposite of what `checkbox.css` says, where the
        // boxes set the density of a stacked checklist.
        .choiceLabel(vars.labelMedium, checked: checked)
      }
      .foregroundStyle(checked ? vars.colorContent : vars.colorContentMuted)
      .frame(maxWidth: stretch ? .infinity : nil, alignment: .leading)
      .multilineTextAlignment(.leading)
      .opacity(state.enabled ? 1 : Self.disabledOpacity)
      .animation(vars.motion, value: checked)
    }
    .focused($focused)
    .focusRing(
      visible: focused && enabled,
      color: vars.focusRing,
      cornerRadius: vars.radiusNone,
      width: vars.focusWidth
    )
    .accessibilityAddTraits(checked ? [.isSelected] : [])
  }

  /// The row's own box: neutral while empty — an unchecked box is an outline,
  /// not a quiet accent — and the filled recipe's surface once checked, border
  /// and all, so the square reads as one solid rather than as a fill inside a
  /// grey ring.
  private var box: some View {
    let vars = theme.vars
    // Mixed fills like checked: a parent that is partly on is on. What
    // separates the two is the glyph, not the box.
    let marked = checked || indeterminate
    let glassBox = glass && enabled && isEnabled
    let filled = marked ? (accentColor ?? recipe(.surface)) : Color.clear
    let surface = glassBox ? Color.clear : filled
    let markInk: Color = {
      guard let accentColor else { return recipe(.content) }
      let c = accentColor.srgbComponents(in: theme.colorScheme)
      let luminance = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
      return luminance > 0.6 ? Color(argb: 0xFF11_1C2E) : .white
    }()

    // A tick says every one; a dash says some. Both sit a step under the label
    // so they clear the box's corners.
    return Icon(
      indeterminate ? .subtract12Filled : .checkmark12Filled,
      size: min(vars.iconSmall, boxSize - vars.checkboxThickness * 2)
    )
    .opacity(marked ? 1 : 0)
    .foregroundStyle(markInk)
    .frame(width: boxSize, height: boxSize)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: vars.checkboxRadius, style: .circular))
    #if os(macOS)
      .background {
        if #available(macOS 26.0, *), glassBox {
          ControlGlass(radius: vars.checkboxRadius, tint: marked ? filled : nil, interactive: true)
        }
      }
    #endif
    .border(
      marked ? surface : vars.colorBorderMuted,
      width: glassBox ? vars.strokeHairline : vars.checkboxThickness,
      cornerRadius: vars.checkboxRadius
    )
  }

  /// The checked box paints the resting `filled` recipe. A checkbox has no
  /// hover or press colour of its own, so it stays out of the shared state
  /// machine and reads the `-normal` recipes directly.
  private func recipe(_ part: ControlPart) -> Color {
    theme.vars.controlColor(.filled, part, tint: tint, state: .normal)
  }

  /// The box corner is the component's own token: any shared step doubles as a
  /// pill under Lime, and a checkbox that goes round is a radio.
  private var boxSize: CGFloat {
    switch size {
    case .small: return theme.vars.checkboxSmallBox
    case .medium: return theme.vars.checkboxMediumBox
    case .large: return theme.vars.checkboxLargeBox
    }
  }

  /// `:disabled { opacity: 0.6 }` — the stylesheet states the number outright,
  /// so there is no token to read it from.
  private static var disabledOpacity: CGFloat { 0.6 }
}

public extension Checkbox where Label == Text {
  /// A checkbox whose label is a plain string.
  init(
    _ title: String,
    checked: Bool,
    indeterminate: Bool = false,
    onCheckedChange: ((Bool) -> Void)? = nil,
    size: CheckboxSize = .medium,
    tint: Tint = .primary,
    accentColor: Color? = nil,
    note: String? = nil,
    enabled: Bool = true
  ) {
    self.init(
      checked: checked,
      indeterminate: indeterminate,
      onCheckedChange: onCheckedChange,
      size: size,
      tint: tint,
      accentColor: accentColor,
      note: note,
      enabled: enabled,
      label: { Text(title) }
    )
  }
}
