#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension ProgressIndicator: SwiftUI.View {
  public var body: some SwiftUI.View {
    ProgressIndicatorBody(value: value, total: total, label: label, style: style, tone: tone)
  }
}

private struct ProgressIndicatorBody: SwiftUI.View {
  let value: Double?
  let total: Double
  let label: String?
  let style: MobileProgressStyle
  let tone: MobileTone
  @Environment(\.mobilePalette) private var palette

  var body: some SwiftUI.View {
    let progressTint = palette.fill(for: tone)
    if let value {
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
#endif
