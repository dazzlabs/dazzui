#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension MobileColorPicker: SwiftUI.View {
  public var body: some SwiftUI.View {
    let opaque = Self.normalizedOpaque(selection)
    let binding = SwiftUI.Binding<CGColor>(
      get: { mobileCGColor(opaque) },
      set: { next in
        if let rgb = mobileSRGB(next), rgb != opaque {
          selection = rgb
        }
      }
    )
    SwiftUI.ColorPicker(title, selection: binding, supportsOpacity: false)
  }
}

internal func mobileSRGB(_ source: CGColor) -> UInt32? {
  guard let space = CGColorSpace(name: CGColorSpace.sRGB),
        let values = source.converted(to: space, intent: .defaultIntent, options: nil)?.components,
        values.count >= 3 else { return nil }
  return values.prefix(3).reduce(UInt32(0xFF)) { rgb, channel in
    (rgb << 8) | UInt32(UInt8(clamping: Int((channel * 255).rounded())))
  }
}

internal func mobileCGColor(_ argb: UInt32) -> CGColor {
  CGColor(
    srgbRed: CGFloat((argb >> 16) & 255) / 255,
    green: CGFloat((argb >> 8) & 255) / 255,
    blue: CGFloat(argb & 255) / 255,
    alpha: CGFloat(argb >> 24) / 255
  )
}
#endif
