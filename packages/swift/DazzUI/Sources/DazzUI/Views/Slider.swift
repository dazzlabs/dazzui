import SwiftUI

/// Three weights of the same groove, each with its own thumb.
public enum SliderSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large

  /// The shared size profile the row's height comes off, so a slider in a form
  /// sits on the same rhythm as the fields around it.
  var controlSize: ControlSize {
    switch self {
    case .small: return .small
    case .medium: return .medium
    case .large: return .large
    }
  }
}

/// A value picked along a range.
///
/// A range is the same view: pass more than one value and it draws a thumb per
/// value. There is no second view, because everything but the number of thumbs
/// is identical — and which thumb the pointer grabbed when the two sit on the
/// same value is the part a hand-rolled range never finishes.
public struct Slider: View {
  /// One entry per thumb, in order.
  @Binding public var values: [Double]
  public var minimum: Double
  public var maximum: Double
  /// What one notch of the pointer, and one arrow key, moves.
  public var step: Double
  public var size: SliderSize
  public var tint: Tint
  /// Printed at the trailing edge. A slider whose value the reader has to be
  /// able to say — a font size, a threshold — needs it; one they only have to
  /// feel — a volume — does not.
  public var valueLabel: String?
  public var enabled: Bool
  public var marks: [Double]
  public var vertical: Bool
  public var valueTooltip: Bool
  @State private var dragging = false

  @Environment(\.layoutDirection) private var direction
  @Environment(\.theme) private var theme
  @Environment(\.isGlassActive) private var glass
  @Environment(\.reduceControlMotion) private var reduceMotion
  @Environment(\.isTouchDevice) private var isTouchDevice
  /// Which thumb the pointer took hold of. A range whose thumbs sit on the
  /// same value is the case this exists for: without it every drag would move
  /// whichever one the array happens to start with.
  @State private var active = 0

  public init(
    values: Binding<[Double]>,
    minimum: Double = 0,
    maximum: Double = 100,
    step: Double = 1,
    size: SliderSize = .medium,
    tint: Tint = .primary,
    valueLabel: String? = nil,
    enabled: Bool = true,
    marks: [Double] = [],
    vertical: Bool = false,
    valueTooltip: Bool = false
  ) {
    self._values = values
    self.minimum = minimum
    self.maximum = maximum
    self.step = step
    self.size = size
    self.tint = tint
    self.valueLabel = valueLabel
    self.enabled = enabled
    self.marks = marks
    self.vertical = vertical
    self.valueTooltip = valueTooltip
  }

  public init(
    value: Binding<Double>,
    minimum: Double = 0,
    maximum: Double = 100,
    step: Double = 1,
    size: SliderSize = .medium,
    tint: Tint = .primary,
    valueLabel: String? = nil,
    enabled: Bool = true,
    marks: [Double] = [],
    vertical: Bool = false,
    valueTooltip: Bool = false
  ) {
    self.init(
      values: Binding(
        get: { [value.wrappedValue] },
        set: { value.wrappedValue = $0.first ?? minimum }
      ),
      minimum: minimum,
      maximum: maximum,
      step: step,
      size: size,
      tint: tint,
      valueLabel: valueLabel,
      enabled: enabled,
      marks: marks,
      vertical: vertical,
      valueTooltip: valueTooltip
    )
  }

  public var body: some View {
    let vars = theme.vars

    let layout = vertical
      ? AnyLayout(VStackLayout(spacing: vars.spacing3))
      : AnyLayout(HStackLayout(spacing: vars.spacing3))
    layout {
      GeometryReader { geometry in
        let length = vertical ? geometry.size.height : geometry.size.width
        let filled = max(0, length * (end - start))
        ZStack(alignment: vertical ? .bottom : .leading) {
          Capsule(style: .circular)
            .fill(vars.colorSurfaceSunken)
            .frame(width: vertical ? track : nil, height: vertical ? nil : track)
            .overlay(alignment: vertical ? .bottom : .leading) {
              Capsule(style: .circular)
                .fill(fill)
                .frame(width: vertical ? track : filled, height: vertical ? filled : track)
                .offset(x: vertical ? 0 : length * start, y: vertical ? -length * start : 0)
            }
          ForEach(marks.indices, id: \.self) { index in
            let mark = marks[index]
            if mark >= minimum && mark <= maximum {
              let offset = length * fraction(mark) - vars.spacing05 / 2
              Circle().fill(vars.colorContentMuted)
                .frame(width: vars.spacing05, height: vars.spacing05)
                .offset(x: vertical ? 0 : offset, y: vertical ? -offset : 0)
            }
          }
          ForEach(values.indices, id: \.self) { index in
            let offset = length * fraction(values[index]) - thumb / 2
            thumbView(at: index)
              .overlay {
                if valueTooltip && dragging && active == index {
                  Text(values[index].formatted())
                    .font(vars.captionSmall.font)
                    .foregroundStyle(vars.colorContent)
                    .padding(.vertical, vars.spacing1)
                    .padding(.horizontal, vars.spacing2)
                    .background(vars.colorSurfaceOverlay)
                    .cornerRadius(vars.radiusSmall)
                    .tokenShadow(vars.shadowXs)
                    .fixedSize()
                    .offset(x: vertical ? vars.spacing8 : 0, y: vertical ? 0 : -vars.spacing6)
                    .allowsHitTesting(false)
                }
              }
              .offset(x: vertical ? 0 : offset, y: vertical ? -offset : 0)
              .zIndex(glass && dragging && active == index ? 1 : 0)
          }
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .contentShape(Rectangle())
        .gesture(drag(length: length))
      }
      .frame(width: vertical ? rowHeight : nil, height: vertical ? nil : rowHeight)
      if let valueLabel {
        // A reading rather than a label: the mono face, so the row does not
        // reflow as the digits change under the pointer.
        Text(valueLabel)
          .font(.system(size: vars.labelTiny.size, design: .monospaced))
          .foregroundStyle(vars.colorContentMuted)
          .frame(minWidth: vars.spacing10, alignment: .trailing)
      }
    }
    .accessibilityElement()
    .accessibilityValue(valueLabel ?? "")
  }

  @ViewBuilder
  private func thumbView(at index: Int) -> some View {
    #if os(macOS)
      if #available(macOS 26.0, *), glass && enabled {
        let vars = theme.vars
        let held = dragging && active == index
        let diameter = thumb + (held && !reduceMotion ? vars.spacing1 : 0)
        ControlGlass(
          radius: vars.radiusFull,
          tint: held ? vars.colorSurfaceRaised.opacity(0.35) : fill.opacity(0.12),
          interactive: true,
          material: held ? .clear : .regular
        )
        .frame(width: diameter, height: diameter)
        .overlay {
          Circle().strokeBorder(held ? fill : vars.colorBorderStrong, lineWidth: vars.strokeHairline)
        }
        .animation(reduceMotion ? nil : vars.motion, value: held)
        // Keep the thumb's center and gesture coordinates fixed as it grows.
        .frame(width: thumb, height: thumb)
      } else {
        standardThumb
      }
    #else
      standardThumb
    #endif
  }

  /// The raised control that sits on the groove: paper, a hairline edge and
  /// the small lift a `filled` button carries, so it reads as sitting on the
  /// track rather than in it.
  private var standardThumb: some View {
    let vars = theme.vars

    return Circle()
      .fill(
        enabled
          ? vars.colorSurface
          : vars.controlColor(.normal, .surface, tint: tint, state: .disabled)
      )
      .frame(width: thumb, height: thumb)
      .overlay(Circle().strokeBorder(edge, lineWidth: vars.strokeHairline))
      .tokenShadow(enabled ? vars.shadowXs : [.none])
  }

  private func drag(length: CGFloat) -> some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { gesture in
        guard enabled, length > 0 else { return }
        let horizontal = direction == .rightToLeft ? length - gesture.location.x : gesture.location.x
        let position = vertical ? length - gesture.location.y : horizontal
        let ratio = min(1, max(0, position / length))
        let raw = minimum + Double(ratio) * span
        let snapped = step > 0 ? minimum + (raw - minimum).rounded(toStep: step) : raw

        // The nearest thumb is chosen once, at the moment the press lands, so
        // a drag that crosses another thumb does not hand it over.
        if !dragging {
          dragging = true
          active = nearest(to: snapped)
        }
        commit(snapped, at: active)
      }
      .onEnded { _ in dragging = false }
  }

  private func commit(_ value: Double, at index: Int) {
    guard values.indices.contains(index) else { return }
    // A range's thumbs cannot pass each other, which is the least surprising
    // of the three behaviours a range can have.
    let low = index == 0 ? minimum : values[index - 1]
    let high = index == values.count - 1 ? maximum : values[index + 1]
    var next = values
    next[index] = min(high, max(low, value))
    if next != values { values = next }
  }

  private func nearest(to value: Double) -> Int {
    values.enumerated()
      .min { abs($0.element - value) < abs($1.element - value) }
      .map(\.offset) ?? 0
  }

  private var span: Double { maximum - minimum }

  private func fraction(_ value: Double) -> CGFloat {
    guard span > 0 else { return 0 }
    return CGFloat(min(1, max(0, (value - minimum) / span)))
  }

  private var start: CGFloat { values.count > 1 ? fraction(values.first ?? minimum) : 0 }
  private var end: CGFloat { fraction(values.last ?? minimum) }

  /// Disabled flattens to the groove, like every other control: no lift, no
  /// accent, one dead look.
  private var fill: Color {
    enabled
      ? theme.vars.ramp(tint)[600]
      : theme.vars.controlColor(.normal, .content, tint: tint, state: .disabled)
  }

  private var edge: Color {
    if dragging && enabled { return theme.vars.ramp(tint)[600] }
    return enabled ? theme.vars.colorBorderStrong : theme.vars.colorBorder
  }

  private var track: CGFloat {
    switch size {
    case .small: return theme.vars.sliderSmallTrack
    case .medium: return theme.vars.sliderMediumTrack
    case .large: return theme.vars.sliderLargeTrack
    }
  }

  private var thumb: CGFloat {
    switch size {
    case .small: return theme.vars.sliderSmallThumb
    case .medium: return theme.vars.sliderMediumThumb
    case .large: return theme.vars.sliderLargeThumb
    }
  }

  private var rowHeight: CGFloat {
    let base = theme.vars.metrics(size.controlSize).size
    return isTouchDevice ? max(base, 40) : base
  }
}

private extension Double {
  /// Snapped to a multiple of the step, which is what makes a discrete slider
  /// land on its own values rather than between them.
  func rounded(toStep step: Double) -> Double {
    (self / step).rounded() * step
  }
}
