import SwiftUI

/// Pure-Swift vector QR code view with a high-contrast quiet zone and themed border.
public struct QRCode: View {
  public let payload: String
  public var size: CGFloat
  public var errorCorrection: QRCodeErrorCorrection
  public var quietZone: Int
  public var accessibilityLabel: String?
  public let matrix: QRCodeMatrix?

  @Environment(\.theme) private var theme

  public init(
    _ payload: String,
    size: CGFloat = 180,
    errorCorrection: QRCodeErrorCorrection = .medium,
    quietZone: Int = 4,
    accessibilityLabel: String? = nil
  ) {
    self.payload = payload
    self.size = size
    self.errorCorrection = errorCorrection
    self.quietZone = quietZone
    self.accessibilityLabel = accessibilityLabel
    self.matrix = QRCodeMatrix.encode(payload, errorCorrection: errorCorrection)
  }

  public var body: some View {
    let vars = theme.vars
    let safeSize = size.isFinite && size > 0 ? size : 0
    let cornerRadius = min(vars.radiusLarge, safeSize * 0.08)
    let resolvedQuietZone = max(0, quietZone)
    let label = accessibilityLabel ?? (matrix == nil ? "QR code unavailable" : payload)

    ZStack {
      if let matrix {
        QRCodeShape(matrix: matrix, quietZone: resolvedQuietZone)
          .fill(Color.black)
      }
    }
    .frame(width: safeSize, height: safeSize)
    .background(matrix == nil ? vars.colorSurfaceMuted : Color.white)
    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .circular))
    .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: cornerRadius)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)
    .accessibilityAddTraits(.isImage)
  }
}

private struct QRCodeShape: Shape {
  let matrix: QRCodeMatrix
  let quietZone: Int

  func path(in rect: CGRect) -> Path {
    var path = Path()
    let totalModules = CGFloat(matrix.size + quietZone * 2)
    guard totalModules > 0, rect.width > 0, rect.height > 0 else { return path }
    let scale = min(rect.width, rect.height) / totalModules
    let originX = rect.minX + (rect.width - totalModules * scale) / 2
    let originY = rect.minY + (rect.height - totalModules * scale) / 2
    for moduleRect in matrix.mergedRects(quietZone: quietZone) {
      path.addRect(
        CGRect(
          x: originX + CGFloat(moduleRect.x) * scale,
          y: originY + CGFloat(moduleRect.y) * scale,
          width: CGFloat(moduleRect.width) * scale,
          height: CGFloat(moduleRect.height) * scale
        )
      )
    }
    return path
  }
}
