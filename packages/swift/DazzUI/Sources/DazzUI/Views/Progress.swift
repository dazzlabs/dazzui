import SwiftUI

/// Three weights of the same rule. A progress bar has no type, so a size is
/// only its thickness — and its corner, which is half of that.
public enum ProgressSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large
}

/// A rule cut into the surface, not a capsule.
///
/// The corner is a soft square and the fill's leading edge is a hard clip
/// against it — a pill's rounded head would read as a thumb.
public struct Progress: View {
  /// 0–100. Omit for an indeterminate bar.
  public var value: Double?
  public var size: ProgressSize
  /// Which colour ramp the flat fill is drawn from.
  public var tint: Tint
  /// Paint the fill with the theme's two-stop accent ramp instead of a flat
  /// tint.
  public var gradient: Bool

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  public init(
    value: Double? = nil,
    size: ProgressSize = .medium,
    tint: Tint = .primary,
    gradient: Bool = false
  ) {
    self.value = value
    self.size = size
    self.tint = tint
    self.gradient = gradient
  }

  public var body: some View {
    let vars = theme.vars

    Group {
      if let clamped {
        ProportionalBarLayout(fraction: clamped / 100) {
          fill
        }
        .animation(travel, value: clamped)
      } else {
        GeometryReader { geometry in
          Sweep(reduceMotion: reduceMotion, track: geometry.size.width) { fill }
        }
      }
    }
    .frame(height: thickness)
    .background(vars.colorSurfaceSunken)
    .clipShape(RoundedRectangle(cornerRadius: thickness / 2, style: .circular))
    .accessibilityElement()
    .accessibilityValue(clamped.map { Text("\(Int($0))%") } ?? Text(""))
  }

  @ViewBuilder private var fill: some View {
    if gradient {
      // The document-progress fill: the theme's two-stop accent ramp.
      LinearGradient(
        colors: [theme.vars.progressGradientFrom, theme.vars.progressGradientTo],
        startPoint: .leading,
        endPoint: .trailing
      )
    } else {
      theme.vars.ramp(tint)[600]
    }
  }

  private var clamped: Double? {
    CircularProgress<EmptyView>.clampedValue(value)
  }

  /// The width transition the CSS states inline — its own curve rather than
  /// the system's colour crossfade, because a bar that eased like a hover
  /// would look like it was correcting itself.
  private var travel: Animation? {
    reduceMotion ? nil : .timingCurve(0.25, 0.1, 0.25, 1, duration: 0.3)
  }

  private var thickness: CGFloat {
    switch size {
    case .small: return theme.vars.spacing1
    case .medium: return theme.vars.spacing15
    case .large: return theme.vars.spacing2
    }
  }
}

/// Motion used by an indeterminate ``CircularProgress`` ring.
public enum CircularProgressIndeterminate: String, CaseIterable, Sendable {
  case spin
  case pulse
}

/// A circular counterpart to ``Progress`` supporting determinate arcs,
/// indeterminate spin or pulse states, custom ring sizing, and centered content.
public struct CircularProgress<Center: View>: View {
  /// 0–100. Omit for an indeterminate ring.
  public var value: Double?
  public var size: ProgressSize
  /// Explicit outer diameter in points; nil uses the ``size`` preset.
  public var diameter: CGFloat?
  /// Explicit stroke thickness in points; nil uses the ``size`` preset.
  public var lineWidth: CGFloat?
  /// Which colour ramp the active arc is drawn from.
  public var tint: Tint
  /// Paint the arc with the theme's two-stop accent ramp instead of a flat tint.
  public var gradient: Bool
  /// Animation style shown when ``value`` is `nil`.
  public var indeterminateStyle: CircularProgressIndeterminate
  /// Optional accessible name for the ring.
  public var label: String?
  @ViewBuilder public var center: () -> Center

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  public init(
    value: Double? = nil,
    size: ProgressSize = .medium,
    diameter: CGFloat? = nil,
    lineWidth: CGFloat? = nil,
    tint: Tint = .primary,
    gradient: Bool = false,
    indeterminateStyle: CircularProgressIndeterminate = .spin,
    label: String? = nil,
    @ViewBuilder center: @escaping () -> Center
  ) {
    self.value = value
    self.size = size
    self.diameter = diameter
    self.lineWidth = lineWidth
    self.tint = tint
    self.gradient = gradient
    self.indeterminateStyle = indeterminateStyle
    self.label = label
    self.center = center
  }

  /// Normalizes a progress value to `0...100`, keeping `nil` indeterminate.
  public static func clampedValue(_ value: Double?) -> Double? {
    guard let value else { return nil }
    guard value.isFinite else {
      if value.isNaN { return 0 }
      return value > 0 ? 100 : 0
    }
    return min(100, max(0, value))
  }

  /// Resolves safe ring geometry so stroke never exceeds the outer radius.
  public static func resolvedMetrics(
    diameter: CGFloat?,
    lineWidth: CGFloat?,
    defaultDiameter: CGFloat,
    defaultLineWidth: CGFloat
  ) -> (diameter: CGFloat, lineWidth: CGFloat) {
    let rawDiameter = diameter ?? defaultDiameter
    let resolvedDiameter = max(0, rawDiameter.isFinite ? rawDiameter : defaultDiameter)
    let rawStroke = lineWidth ?? defaultLineWidth
    let safeStroke = max(0, rawStroke.isFinite ? rawStroke : defaultLineWidth)
    return (resolvedDiameter, min(resolvedDiameter / 2, safeStroke))
  }

  public var body: some View {
    let vars = theme.vars
    let metrics = Self.resolvedMetrics(
      diameter: diameter,
      lineWidth: lineWidth,
      defaultDiameter: defaultDiameter(vars),
      defaultLineWidth: defaultLineWidth(vars)
    )
    let stroke = metrics.lineWidth
    let clamped = Self.clampedValue(value)

    ZStack {
      Circle()
        .inset(by: stroke / 2)
        .stroke(vars.colorSurfaceSunken, lineWidth: stroke)

      if let clamped {
        if clamped > 0 {
          arcShape(inset: stroke / 2, end: clamped / 100, stroke: stroke)
            .rotationEffect(.degrees(-90))
            .animation(travel, value: clamped)
        }
      } else {
        IndeterminateRing(
          style: indeterminateStyle,
          inset: stroke / 2,
          stroke: stroke,
          reduceMotion: reduceMotion
        ) {
          arcShape(inset: stroke / 2, end: 0.28, stroke: stroke)
        } pulseRing: {
          fullRing(inset: stroke / 2, stroke: stroke)
        }
      }

      center()
    }
    .frame(width: metrics.diameter, height: metrics.diameter)
    .accessibilityElement(children: Center.self == EmptyView.self ? .ignore : .combine)
    .accessibilityLabel(label.map(Text.init) ?? Text(""))
    .accessibilityValue(clamped.map { Text("\(Int($0))%") } ?? Text(""))
  }

  @ViewBuilder private func arcShape(inset: CGFloat, end: Double, stroke: CGFloat) -> some View {
    let style = StrokeStyle(lineWidth: stroke, lineCap: .round)
    if gradient {
      Circle()
        .inset(by: inset)
        .trim(from: 0, to: end)
        .stroke(gradientFill, style: style)
    } else {
      Circle()
        .inset(by: inset)
        .trim(from: 0, to: end)
        .stroke(theme.vars.ramp(tint)[600], style: style)
    }
  }

  @ViewBuilder private func fullRing(inset: CGFloat, stroke: CGFloat) -> some View {
    if gradient {
      Circle()
        .inset(by: inset)
        .stroke(gradientFill, lineWidth: stroke)
    } else {
      Circle()
        .inset(by: inset)
        .stroke(theme.vars.ramp(tint)[600], lineWidth: stroke)
    }
  }

  private var gradientFill: LinearGradient {
    LinearGradient(
      colors: [theme.vars.progressGradientFrom, theme.vars.progressGradientTo],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }

  private var travel: Animation? {
    reduceMotion ? nil : .timingCurve(0.25, 0.1, 0.25, 1, duration: 0.3)
  }

  private func defaultDiameter(_ vars: ThemeVariables) -> CGFloat {
    switch size {
    case .small: return vars.spacing5
    case .medium: return vars.spacing9
    case .large: return vars.spacing14
    }
  }

  private func defaultLineWidth(_ vars: ThemeVariables) -> CGFloat {
    switch size {
    case .small: return vars.spacing05
    case .medium: return vars.spacing1
    case .large: return vars.spacing15
    }
  }
}

public extension CircularProgress where Center == EmptyView {
  /// A circular progress ring without center content.
  init(
    value: Double? = nil,
    size: ProgressSize = .medium,
    diameter: CGFloat? = nil,
    lineWidth: CGFloat? = nil,
    tint: Tint = .primary,
    gradient: Bool = false,
    indeterminateStyle: CircularProgressIndeterminate = .spin,
    label: String? = nil
  ) {
    self.init(
      value: value,
      size: size,
      diameter: diameter,
      lineWidth: lineWidth,
      tint: tint,
      gradient: gradient,
      indeterminateStyle: indeterminateStyle,
      label: label,
      center: { EmptyView() }
    )
  }
}

private struct IndeterminateRing<Arc: View, Full: View>: View {
  let style: CircularProgressIndeterminate
  let inset: CGFloat
  let stroke: CGFloat
  let reduceMotion: Bool
  @ViewBuilder let arc: () -> Arc
  @ViewBuilder let pulseRing: () -> Full

  @State private var active = false

  var body: some View {
    Group {
      switch style {
      case .spin:
        arc()
          .rotationEffect(.degrees(-90))
          .rotationEffect(.degrees(active ? 360 : 0))
      case .pulse:
        pulseRing()
          .opacity(active ? 0.3 : 0.92)
          .scaleEffect(!reduceMotion && active ? 0.94 : 1)
      }
    }
    .task(id: "\(style.rawValue)-\(reduceMotion)") {
      active = false
      let duration: Double = {
        switch (style, reduceMotion) {
        case (.spin, false): return 1.1
        case (.spin, true): return 2.6
        case (.pulse, false): return 1.0
        case (.pulse, true): return 2.2
        }
      }()
      let animation: Animation =
        style == .spin
        ? .linear(duration: duration).repeatForever(autoreverses: false)
        : .easeInOut(duration: duration).repeatForever(autoreverses: true)
      withAnimation(animation) {
        active = true
      }
    }
  }
}

/// An indeterminate bar has no width to animate, so it sweeps instead — a
/// short head crossing the whole track and starting over.
private struct Sweep<Content: View>: View {
  let reduceMotion: Bool
  let track: CGFloat
  @ViewBuilder let content: () -> Content

  @State private var sweeping = false

  private var headWidth: CGFloat { track * headFraction }

  var body: some View {
    content()
      .frame(width: headWidth)
      .frame(maxWidth: .infinity, alignment: .leading)
      .offset(x: sweeping ? headWidth * farEdge : -headWidth)
      .animation(
        // Slowed rather than stopped: a still bar reads as a frozen app, which
        // is the opposite of what it is there to say.
        .easeInOut(duration: reduceMotion ? slowTurn : turn)
          .repeatForever(autoreverses: false),
        value: sweeping
      )
      .onAppear { sweeping = true }
  }

  /// The CSS states the head as a fraction of the track and its travel as
  /// multiples of its own width, so both stay ratios here.
  private var headFraction: CGFloat { 0.4 }
  private var farEdge: CGFloat { 2.5 }
  private var turn: Double { 1.2 }
  private var slowTurn: Double { 3 }
}
