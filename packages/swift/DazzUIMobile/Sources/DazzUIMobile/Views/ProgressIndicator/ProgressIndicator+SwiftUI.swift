#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension ProgressIndicator: SwiftUI.View {
  public var body: some SwiftUI.View {
    ProgressIndicatorBody(
      value: value,
      total: total,
      label: label,
      style: style,
      tone: tone,
      customRing: hasCustomCircularRing,
      diameter: resolvedDiameter,
      lineWidth: resolvedLineWidth,
      centerContent: centerContent
    )
  }
}

private struct ProgressIndicatorBody: SwiftUI.View {
  let value: Double?
  let total: Double
  let label: String?
  let style: MobileProgressStyle
  let tone: MobileTone
  let customRing: Bool
  let diameter: Double
  let lineWidth: Double
  let centerContent: AnyView?
  @Environment(\.mobilePalette) private var palette

  var body: some SwiftUI.View {
    let progressTint = palette.fill(for: tone)
    let trackColor = palette.hairline(for: tone)
    if customRing {
      let ringSize = CGFloat(diameter)
      let stroke = CGFloat(lineWidth)
      SwiftUI.VStack(alignment: .center, spacing: 8) {
        if let value {
          let fraction = total > 0 ? min(max(value / total, 0), 1) : 0
          CustomDeterminateRing(
            fraction: fraction,
            diameter: ringSize,
            lineWidth: stroke,
            tint: progressTint,
            trackColor: trackColor,
            label: label,
            centerContent: centerContent,
            contentColor: palette.colorContent
          )
        } else {
          CustomIndeterminateRing(
            diameter: ringSize,
            lineWidth: stroke,
            tint: progressTint,
            trackColor: trackColor,
            label: label,
            centerContent: centerContent
          )
        }
        if let label, !label.isEmpty {
          SwiftUI.Text(label)
            .font(.subheadline)
            .foregroundStyle(palette.colorContentSecondary)
            .accessibilityHidden(true)
        }
      }
    } else if let value {
      SwiftUI.VStack(alignment: .leading, spacing: 6) {
        if let label, !label.isEmpty {
          SwiftUI.Text(label)
            .font(.subheadline)
            .accessibilityHidden(style == .circular)
            .foregroundStyle(palette.colorContentSecondary)
        }
        if style == .circular {
          let fraction = total > 0 ? min(max(value / total, 0), 1) : 0
          SwiftUI.Gauge(value: fraction) {
            SwiftUI.EmptyView()
          } currentValueLabel: {
            SwiftUI.Text(fraction, format: .percent.precision(.fractionLength(0)))
          }
          .accessibilityLabel(label ?? "Progress")
          .gaugeStyle(.accessoryCircular)
          .tint(progressTint)
        } else {
          SwiftUI.ProgressView(value: min(max(value, 0), total), total: max(total, 0.001))
            .progressViewStyle(.linear)
            .tint(progressTint)
        }
      }
    } else {
      SwiftUI.HStack(spacing: 10) {
        SwiftUI.ProgressView()
          .tint(progressTint)
        if let label, !label.isEmpty {
          SwiftUI.Text(label)
            .font(.subheadline)
            .foregroundStyle(palette.colorContentSecondary)
        }
      }
    }
  }
}

private struct CustomDeterminateRing: SwiftUI.View {
  let fraction: Double
  let diameter: CGFloat
  let lineWidth: CGFloat
  let tint: Color
  let trackColor: Color
  let label: String?
  let centerContent: AnyView?
  let contentColor: Color

  var body: some SwiftUI.View {
    let ring = SwiftUI.ZStack {
      SwiftUI.Circle()
        .inset(by: lineWidth / 2)
        .stroke(trackColor, lineWidth: lineWidth)
      SwiftUI.Circle()
        .inset(by: lineWidth / 2)
        .trim(from: 0, to: fraction)
        .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .rotationEffect(.degrees(-90))
      if let centerContent {
        centerContent
      } else if diameter >= 36 {
        SwiftUI.Text(fraction, format: .percent.precision(.fractionLength(0)))
          .font(.system(size: max(10, diameter * 0.24), weight: .semibold).monospacedDigit())
          .foregroundStyle(contentColor)
      }
    }
    .frame(width: diameter, height: diameter)
    let percent = "\(Int((fraction * 100).rounded()))%"
    if centerContent != nil {
      ring
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label ?? "Progress")
        .accessibilityValue(percent)
    } else {
      ring
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? "Progress")
        .accessibilityValue(percent)
    }
  }
}

private struct CustomIndeterminateRing: SwiftUI.View {
  let diameter: CGFloat
  let lineWidth: CGFloat
  let tint: Color
  let trackColor: Color
  let label: String?
  let centerContent: AnyView?
  @SwiftUI.State private var spinning = false

  var body: some SwiftUI.View {
    let ring = SwiftUI.ZStack {
      SwiftUI.Circle()
        .inset(by: lineWidth / 2)
        .stroke(trackColor, lineWidth: lineWidth)
      SwiftUI.Circle()
        .inset(by: lineWidth / 2)
        .trim(from: 0, to: 0.28)
        .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .rotationEffect(.degrees(spinning ? 270 : -90))
      if let centerContent {
        centerContent
      }
    }
    .frame(width: diameter, height: diameter)
    .onAppear {
      withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
        spinning = true
      }
    }
    if centerContent != nil {
      ring
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label ?? "Loading")
    } else {
      ring
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? "Loading")
    }
  }
}
#endif
