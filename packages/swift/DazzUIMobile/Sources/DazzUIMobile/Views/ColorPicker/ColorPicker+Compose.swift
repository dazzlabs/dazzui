#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension MobileColorPicker: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    let opaque = Self.normalizedOpaque(selection)
    let hex = Self.hexLabel(for: opaque)
    let contentColor: UInt32 = Self.isLight(opaque) ? 0xFF00_0000 : 0xFFFF_FFFF
    SwiftCompose.Column(verticalSpacing: 8, modifier: .empty.fillMaxWidth()) {
      SwiftCompose.Row(
        horizontalSpacing: 8,
        verticalAlignment: .centerVertically,
        modifier: .empty.fillMaxWidth()
      ) {
        SwiftCompose.Text(title)
        SwiftCompose.Badge(text: hex, containerColor: opaque, contentColor: contentColor)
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
  ) -> any ComposeElement {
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
    return SwiftCompose.Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      SwiftCompose.Text("\(name) \(current)")
      SwiftCompose.Slider(
        value: scale.value,
        min: scale.lower,
        max: scale.upper,
        steps: max(0, scale.intervals - 1),
        enabled: scale.enabled,
        modifier: .empty.fillMaxWidth(),
        onValueChange: scale.change
      )
    }
  }
}
#endif
