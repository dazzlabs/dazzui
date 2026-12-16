#if os(macOS)
  import SwiftUI

  /// The entire row is one adjustable value, even when half stars are enabled.
  public struct Rating: View {
    @Binding private var value: Double
    public let maximum: Int
    public var half: Bool
    public var readOnly: Bool
    public var tint: Tint
    public var label: String
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var enabled
    @Environment(\.layoutDirection) private var direction
    @FocusState private var focused: Bool

    public init(
      _ label: String, value: Binding<Double>, maximum: Int = 5, half: Bool = false,
      readOnly: Bool = false, tint: Tint = .primary
    ) {
      self.label = label
      _value = value
      self.maximum = max(1, maximum)
      self.half = half
      self.readOnly = readOnly
      self.tint = tint
    }

    private var step: Double { half ? 0.5 : 1 }
    private func bounded(_ raw: Double) -> Double {
      min(Double(maximum), max(0, (raw / step).rounded() * step))
    }

    public var body: some View {
      let vars = theme.vars
      let side = vars.spacing6
      let score = bounded(value)
      let stars = HStack(spacing: 0) {
        ForEach(0..<maximum, id: \.self) { index in
          let fraction = CGFloat(min(1, max(0, score - Double(index))))
          let star = Text("★")
            .font(.system(size: vars.iconLarge))
            .frame(width: side, height: side)
          star.foregroundStyle(vars.colorBorderMuted)
            .overlay(alignment: .leading) {
              star.foregroundStyle(vars.ramp(tint)[600])
                .frame(width: fraction * side, alignment: .leading)
                .clipped()
            }
        }
      }
      .fixedSize()
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(label)
      .accessibilityValue("\(score.formatted()) of \(maximum)")
      .opacity(enabled ? 1 : 0.6)

      if readOnly || !enabled {
        stars
      } else {
        stars
          .contentShape(Rectangle())
          .gesture(
            DragGesture(minimumDistance: 0).onChanged { event in
              focused = true
              let x = event.location.x / side
              let amount = direction == .rightToLeft ? CGFloat(maximum) - x : x
              value = bounded(ceil(Double(amount) / step) * step)
            }
          )
          .focusable()
          .focused($focused)
          .focusRing(
            visible: focused, color: vars.focusRing, cornerRadius: vars.radiusSmall,
            width: vars.focusWidth
          )
          .onMoveCommand { move in
            switch move {
            case .up: value = bounded(score + step)
            case .down: value = bounded(score - step)
            case .left: value = bounded(score + (direction == .rightToLeft ? step : -step))
            case .right: value = bounded(score + (direction == .rightToLeft ? -step : step))
            default: break
            }
          }
          .accessibilityAdjustableAction { action in
            switch action {
            case .increment: value = bounded(score + step)
            case .decrement: value = bounded(score - step)
            @unknown default: break
            }
          }
      }
    }
  }
#endif
