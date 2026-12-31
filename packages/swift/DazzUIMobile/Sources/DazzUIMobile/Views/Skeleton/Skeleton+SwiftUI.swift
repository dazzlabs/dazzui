#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Skeleton: SwiftUI.View {
  public var body: some SwiftUI.View {
    SkeletonBody(skeleton: self)
  }
}

private struct SkeletonBody: SwiftUI.View {
  let skeleton: Skeleton

  @Environment(\.mobilePalette) private var palette
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @SwiftUI.State private var pulse = false

  private var shouldAnimate: Bool {
    skeleton.animated && !reduceMotion
  }

  var body: some SwiftUI.View {
    let opacity = shouldAnimate && pulse ? 0.55 : 0.95
    SwiftUI.VStack(alignment: .leading, spacing: CGFloat(skeleton.spacing)) {
      SwiftUI.ForEach(Array(skeleton.lines.enumerated()), id: \.offset) { _, fraction in
        bar(widthFraction: CGFloat(fraction), opacity: opacity)
      }
    }
    .padding(.vertical, 4)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Loading")
    .onAppear {
      updatePulse(enabled: shouldAnimate)
    }
    .onChange(of: shouldAnimate) { enabled in
      updatePulse(enabled: enabled)
    }
  }

  private func updatePulse(enabled: Bool) {
    if enabled {
      withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
        pulse = true
      }
    } else {
      withAnimation(nil) {
        pulse = false
      }
    }
  }

  private func bar(widthFraction: CGFloat, opacity: Double) -> some SwiftUI.View {
    let height = CGFloat(skeleton.lineHeight)
    return GeometryReader { proxy in
      let width = max(min(32, proxy.size.width), proxy.size.width * widthFraction)
      if let radius = skeleton.cornerRadius {
        RoundedRectangle(cornerRadius: CGFloat(radius), style: .continuous)
          .fill(palette.colorSurfaceSunken.opacity(opacity))
          .frame(width: width, height: height)
      } else {
        Capsule()
          .fill(palette.colorSurfaceSunken.opacity(opacity))
          .frame(width: width, height: height)
      }
    }
    .frame(height: height)
  }
}
#endif
