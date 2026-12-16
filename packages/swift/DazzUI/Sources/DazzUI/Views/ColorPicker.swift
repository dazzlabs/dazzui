import SwiftUI

/// Hue is measured in degrees. Other channels are unit fractions.
public struct PickerColor: Equatable, Sendable {
  public private(set) var h, s, v, a: Double

  public init(h: Double, s: Double, v: Double, a: Double = 1) {
    self.h = min(360, max(0, h))
    self.s = min(1, max(0, s))
    self.v = min(1, max(0, v))
    self.a = min(1, max(0, a))
  }

  public var color: Color {
    Color(red: channel(5), green: channel(3), blue: channel(1), opacity: a)
  }

  private func channel(_ offset: Double) -> Double {
    let k = (offset + h / 60).truncatingRemainder(dividingBy: 6)
    return v - v * s * max(0, min(k, 4 - k, 1))
  }

  fileprivate var rgb: [Int] {
    [5.0, 3, 1].map { Int((255 * channel($0)).rounded()) }
  }

  public func hex(alpha: Bool = false) -> String {
    let bytes = rgb + (alpha ? [Int((a * 255).rounded())] : [])
    return "#" + bytes.map { String(format: "%02X", $0) }.joined()
  }

  fileprivate var hsl: [Int] {
    let l = v * (1 - s / 2)
    let saturation = l == 0 || l == 1 ? 0 : (v - l) / min(l, 1 - l)
    return [Int(h.rounded()), Int((saturation * 100).rounded()), Int((l * 100).rounded())]
  }

  fileprivate func replacingRGB(_ channels: [Int], alpha: Double? = nil) -> Self {
    let r = Double(channels[0]), g = Double(channels[1]), b = Double(channels[2])
    let high = max(r, g, b), diff = high - min(r, g, b)
    var hue = h
    if diff != 0 {
      let sector = high == r ? (g - b) / diff : high == g ? (b - r) / diff + 2 : (r - g) / diff + 4
      hue = (sector * 60 + 360).truncatingRemainder(dividingBy: 360)
    }
    return Self(h: hue, s: high == 0 ? 0 : diff / high, v: high / 255, a: alpha ?? a)
  }
}

private struct Checker: View {
  @Environment(\.theme) private var theme
  var body: some View {
    let vars = theme.vars
    Canvas { context, size in
      let step = vars.spacing15
      for y in 0...Int(size.height / step) {
        for x in 0...Int(size.width / step) where (x + y).isMultiple(of: 2) {
          let rect = CGRect(x: CGFloat(x) * step, y: CGFloat(y) * step, width: step, height: step)
          context.fill(Path(rect), with: .color(vars.colorBorderStrong))
        }
      }
    }
    .background(vars.colorSurface)
  }
}

public struct ColorWell: View {
  @Binding private var value: PickerColor
  private let alpha: Bool
  private let showHex: Bool
  private let swatches: [PickerColor]
  private let label: String
  private let enabled: Bool
  private let onPickNative: ((PickerColor) -> Void)?
  @Environment(\.theme) private var theme

  public init(value: Binding<PickerColor>, alpha: Bool = false, showHex: Bool = true,
              swatches: [PickerColor] = [], label: String = "Choose color", enabled: Bool = true,
              onPickNative: ((PickerColor) -> Void)? = nil) {
    _value = value
    self.alpha = alpha
    self.showHex = showHex
    self.swatches = swatches
    self.label = label
    self.enabled = enabled
    self.onPickNative = onPickNative
  }

  public var body: some View {
    if let onPickNative {
      trigger { onPickNative(value) }
    } else {
      Popover { state in trigger(state.toggle) } content: {
        ColorPicker(value: $value, alpha: alpha, swatches: swatches)
      }
    }
  }

  private func trigger(_ action: @escaping () -> Void) -> some View {
    let vars = theme.vars
    return Button(variant: .normal, tint: .neutral, enabled: enabled, action: action) {
      HStack(spacing: vars.spacing2) {
        value.color.background(Checker())
          .frame(width: vars.iconMedium, height: vars.iconMedium)
          .clipShape(RoundedRectangle(cornerRadius: vars.radiusSmall))
        if showHex { Text(value.hex(alpha: alpha)) }
      }
    }
    .accessibilityLabel(label)
    .accessibilityValue(value.hex(alpha: alpha))
  }
}

public struct ColorPicker: View {
  public enum Mode: String, CaseIterable, Sendable { case hex = "Hex", rgb = "RGB", hsl = "HSL" }
  @Binding private var value: PickerColor
  private let alpha: Bool
  private let swatches: [PickerColor]
  @State private var mode: Mode
  @Environment(\.theme) private var theme

  public init(value: Binding<PickerColor>, alpha: Bool = false, swatches: [PickerColor] = [],
              defaultMode: Mode = .hex) {
    _value = value
    self.alpha = alpha
    self.swatches = swatches
    _mode = State(initialValue: defaultMode)
  }

  public var body: some View {
    let vars = theme.vars
    VStack(spacing: vars.spacing3) {
      spectrum(.area)
      spectrum(.hue)
      if alpha { spectrum(.alpha) }
      SegmentedControl(items: Mode.allCases.map { SegmentedItem(value: $0, label: $0.rawValue) },
                       value: mode, onValueChange: { mode = $0 }, size: .small, stretch: true)
      fields
      if !swatches.isEmpty {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: vars.spacing5), spacing: vars.spacing2)],
                  alignment: .leading, spacing: vars.spacing2) {
          ForEach(Array(swatches.enumerated()), id: \.offset) { _, color in
            SwiftUI.Button {
              value = PickerColor(h: color.h, s: color.s, v: color.v, a: alpha ? color.a : value.a)
            } label: {
              color.color.background(Checker())
                .frame(width: vars.spacing5, height: vars.spacing5)
                .clipShape(RoundedRectangle(cornerRadius: vars.radiusSmall))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(color.hex(alpha: alpha))
          }
        }
      }
    }
    .padding(vars.spacing1)
    .frame(width: 3 * vars.spacing20)
  }

  private enum Axis { case area, hue, alpha }

  private func spectrum(_ axis: Axis) -> some View {
    let vars = theme.vars
    let solid = PickerColor(h: value.h, s: value.s, v: value.v).color
    let x = axis == .area ? value.s : axis == .hue ? value.h / 360 : value.a
    let y = axis == .area ? 1 - value.v : 0.5
    return GeometryReader { proxy in
      ZStack {
        Group {
          switch axis {
          case .area:
            PickerColor(h: value.h, s: 1, v: 1).color
              .overlay(LinearGradient(colors: [.white, .white.opacity(0)], startPoint: .leading, endPoint: .trailing))
              .overlay(LinearGradient(colors: [.black.opacity(0), .black], startPoint: .top, endPoint: .bottom))
          case .hue:
            LinearGradient(colors: (0...6).map { PickerColor(h: Double($0) * 60, s: 1, v: 1).color },
                           startPoint: .leading, endPoint: .trailing)
          case .alpha:
            Checker().overlay(LinearGradient(colors: [solid.opacity(0), solid], startPoint: .leading, endPoint: .trailing))
          }
        }
        .clipShape(RoundedRectangle(cornerRadius: vars.radiusSmall))
        Circle().fill(axis == .area ? solid : .clear)
          .overlay(Circle().strokeBorder(Color.white, lineWidth: vars.spacing05))
          .overlay(Circle().stroke(vars.colorContentMuted, lineWidth: vars.strokeHairline))
          .frame(width: vars.iconSmall, height: vars.iconSmall)
          .position(x: proxy.size.width * x, y: proxy.size.height * y)
      }
      .contentShape(Rectangle())
      .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
        update(axis, drag.location.x / max(1, proxy.size.width), drag.location.y / max(1, proxy.size.height))
      })
    }
    .frame(height: axis == .area ? 2 * vars.spacing16 : vars.spacing2)
    .environment(\.layoutDirection, .leftToRight)
    .focusable()
    .accessibilityElement()
    .accessibilityLabel(axis == .area ? "Saturation and brightness" : axis == .hue ? "Hue" : "Opacity")
    .accessibilityValue(axis == .area ? "\(Int(x * 100))%, \(Int((1 - y) * 100))%" : "\(Int(x * (axis == .hue ? 360 : 100)))")
    .accessibilityAdjustableAction { update(axis, x + ($0 == .increment ? 1 : -1) / (axis == .hue ? 360 : 100), y) }
    #if os(macOS)
    .onMoveCommand { direction in
      let delta = direction == .right || direction == .up ? 1.0 : -1.0
      if axis == .area && (direction == .down || direction == .up) {
        update(axis, x, y - delta / 100)
      } else {
        update(axis, x + delta / (axis == .hue ? 360 : 100), y)
      }
    }
    #endif
  }

  private func update(_ axis: Axis, _ x: Double, _ y: Double) {
    switch axis {
    case .area: value = PickerColor(h: value.h, s: x, v: 1 - y, a: value.a)
    case .hue: value = PickerColor(h: x * 360, s: value.s, v: value.v, a: value.a)
    case .alpha: value = PickerColor(h: value.h, s: value.s, v: value.v, a: x)
    }
  }

  @ViewBuilder private var fields: some View {
    if mode == .hex {
      Channel(label: "Hex", value: value.hex(alpha: alpha)) { text in
        let raw = text.hasPrefix("#") ? String(text.dropFirst()) : text
        guard raw.count == 6 || (alpha && raw.count == 8), let n = UInt32(raw, radix: 16) else { return }
        let rgb = raw.count == 8 ? n >> 8 : n
        value = value.replacingRGB([Int(rgb >> 16), Int((rgb >> 8) & 255), Int(rgb & 255)],
                                   alpha: raw.count == 8 ? Double(n & 255) / 255 : nil)
      }
    } else {
      HStack(spacing: theme.vars.spacing2) {
        ForEach(0..<3, id: \.self) { i in
          let channels = mode == .rgb ? value.rgb : value.hsl
          Channel(label: String(Array(mode.rawValue)[i]), value: String(channels[i])) { text in
            guard let next = Int(text) else { return }
            var updated = channels
            updated[i] = min(mode == .rgb ? 255 : i == 0 ? 360 : 100, max(0, next))
            if mode == .rgb {
              value = value.replacingRGB(updated)
            } else {
              let light = Double(updated[2]) / 100
              let v = light + Double(updated[1]) / 100 * min(light, 1 - light)
              value = PickerColor(h: Double(updated[0]), s: v == 0 ? 0 : 2 * (1 - light / v), v: v, a: value.a)
            }
          }
        }
      }
    }
  }

  private struct Channel: View {
    let label: String
    let value: String
    let commit: (String) -> Void
    @State private var draft: String?
    @FocusState private var focused: Bool

    var body: some View {
      TextField(text: Binding(get: { draft ?? value }, set: { draft = $0 }),
                size: .small, mono: true, onSubmit: finish)
        .accessibilityLabel(label)
        .focused($focused)
        .onChange(of: focused) { if !$0 { finish() } }
    }

    func finish() {
      if let draft { commit(draft) }
      draft = nil
    }
  }
}
