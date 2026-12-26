// Compose and ArkUI build these controls from native buttons, labels and sliders.
func mobileStepperLayout(
  _ label: String, value: Int, range: ClosedRange<Int>, enabled: Bool, onChange: @escaping (Int) -> Void
) -> DazzMobileNode {
  DazzMobileColumn {
    DazzMobileText("\(label): \(value)")
    DazzMobileRow {
      DazzMobileButton("−", role: .outlined, enabled: enabled && value > range.lowerBound) {
        if enabled && value > range.lowerBound { onChange(value - 1) }
      }
      DazzMobileButton("+", role: .outlined, enabled: enabled && value < range.upperBound) {
        if enabled && value < range.upperBound { onChange(value + 1) }
      }
    }
  }
}

func mobileColorLayout(
  _ label: String, color: UInt32, enabled: Bool, onChange: @escaping (UInt32) -> Void
) -> DazzMobileNode {
  let hex = String(String(color, radix: 16, uppercase: true).suffix(6))
  let red = Int((color >> 16) & 255)
  let green = Int((color >> 8) & 255)
  let blue = Int(color & 255)
  let light = red * 299 + green * 587 + blue * 114 >= 128_000
  return DazzMobileColumn {
    DazzMobileRow {
      DazzMobileText(label)
      DazzMobileBadge("#\(hex)", containerColor: color, contentColor: light ? 0xFF000000 : 0xFFFFFFFF)
    }
    for (channel, shift) in [("Red", 16), ("Green", 8), ("Blue", 0)] {
      let value = (color >> shift) & 255
      DazzMobileSlider("\(channel) \(value)", value: Double(value), max: 255, steps: 255, enabled: enabled) {
        let byte = UInt32(min(255, max(0, $0.rounded())))
        onChange((color & ~(UInt32(255) << shift)) | (byte << shift))
      }
    }
  }
}

func mobileDisclosureLayout(
  _ label: String, expanded: Bool, enabled: Bool, onChange: @escaping (Bool) -> Void,
  children: [DazzMobileNode]
) -> DazzMobileNode {
  DazzMobileColumn {
    DazzMobileButton(expanded ? "\(label) ▴" : "\(label) ▾", role: .plain, enabled: enabled) {
      onChange(!expanded)
    }
    if expanded { DazzMobileNode.group(children) }
  }
}
