#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension MobileColorPicker: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    let opaque = Self.normalizedOpaque(selection)
    let hex = Self.hexLabel(for: opaque)
    let contentColor: UInt32 = Self.isLight(opaque) ? 0xFF00_0000 : 0xFFFF_FFFF
    SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.Row(space: 8, alignItems: .center, modifier: .empty.widthPercent(100)) {
        SwiftArkUI.Text(title)
        SwiftArkUI.Text(
          hex,
          fontSize: 12,
          fontWeight: .medium,
          fontColor: contentColor,
          modifier: .empty
            .backgroundColor(opaque)
            .borderRadius(999)
            .padding(horizontal: 10, vertical: 4)
        )
      }
      channelSlider("Red", shift: 16, opaque: opaque, enabled: enabled)
      channelSlider("Green", shift: 8, opaque: opaque, enabled: enabled)
      channelSlider("Blue", shift: 0, opaque: opaque, enabled: enabled)
    }
  }

  private func channelSlider(
    _ name: String,
    shift: Int,
    opaque: UInt32,
    enabled: Bool
  ) -> any ArkUIElement {
    let current = (opaque >> shift) & 255
    let scale = MobileSliderScale(
      value: Double(current),
      min: 0,
      max: 255,
      steps: 255,
      enabled: enabled
    ) { next in
      let byte = UInt32(min(255, max(0, next.rounded())))
      let updated = (opaque & ~(UInt32(255) << shift)) | (byte << shift)
      if enabled && updated != opaque { selection = updated }
    }
    return SwiftArkUI.Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.Text("\(name) \(current)")
      SwiftArkUI.Slider(
        value: scale.value,
        min: scale.lower,
        max: scale.upper,
        step: scale.step,
        enabled: scale.enabled,
        modifier: .empty.widthPercent(100),
        onChange: scale.change
      )
    }
  }
}
#endif
