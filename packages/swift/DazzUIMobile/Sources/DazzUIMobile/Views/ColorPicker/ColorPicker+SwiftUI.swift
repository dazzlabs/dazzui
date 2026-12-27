#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension ColorPicker: SwiftUI.View {
  public var body: some SwiftUI.View {
    let opaque = Self.normalizedOpaque(selection)
    #if canImport(CoreGraphics)
    let binding = SwiftUI.Binding<CGColor>(
      get: { mobileCGColor(opaque) },
      set: { next in
        if let rgb = mobileSRGB(next), rgb != opaque {
          selection = rgb
        }
      }
    )
    SwiftUI.ColorPicker(title, selection: binding, supportsOpacity: false)
    #else
    let r = Double((opaque >> 16) & 255) / 255
    let g = Double((opaque >> 8) & 255) / 255
    let b = Double(opaque & 255) / 255
    SwiftUI.HStack {
      SwiftUI.Text(title)
      SwiftUI.Spacer()
      Circle()
        .fill(SwiftUI.Color(red: r, green: g, blue: b))
        .frame(width: 24, height: 24)
    }
    #endif
  }
}

#if canImport(CoreGraphics)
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
#endif
