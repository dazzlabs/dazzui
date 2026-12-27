#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension QRCode: SwiftUI.View {
  public var body: some SwiftUI.View {
    QRCodeBody(
      matrix: matrix,
      size: CGFloat(safeSize),
      quietZone: resolvedQuietZone,
      cornerRadius: CGFloat(cornerRadius),
      accessibilityLabel: resolvedAccessibilityLabel
    )
  }
}

private struct QRCodeBody: SwiftUI.View {
  let matrix: QRCodeMatrix?
  let size: CGFloat
  let quietZone: Int
  let cornerRadius: CGFloat
  let accessibilityLabel: String

  @Environment(\.mobilePalette) private var palette

  var body: some SwiftUI.View {
    let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    ZStack {
      if let matrix {
        QRCodeShape(matrix: matrix, quietZone: quietZone)
          .fill(Color.black)
      }
    }
    .frame(width: size, height: size)
    .background(matrix == nil ? palette.cardBackground : Color.white, in: shape)
    .overlay {
      shape.strokeBorder(palette.colorBorder, lineWidth: 1)
    }
    .clipShape(shape)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(accessibilityLabel)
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
#endif
