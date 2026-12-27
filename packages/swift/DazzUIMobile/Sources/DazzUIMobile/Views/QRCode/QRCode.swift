/// Cross-platform pure-Swift vector QR code view with a high-contrast quiet zone and themed border.
public struct QRCode {
  public let payload: String
  public let size: Double
  public let errorCorrection: QRCodeErrorCorrection
  public let quietZone: Int
  public let accessibilityLabel: String?
  public let matrix: QRCodeMatrix?

  public init(
    _ payload: String,
    size: Double = 200,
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

  var safeSize: Double {
    size.isFinite && size > 0 ? size : 0
  }

  var resolvedQuietZone: Int {
    max(0, quietZone)
  }

  var cornerRadius: Double {
    min(16, safeSize * 0.08)
  }

  var resolvedAccessibilityLabel: String {
    accessibilityLabel ?? (matrix == nil ? "QR code unavailable" : payload)
  }

  /// Portable SVG vector glyph shared across SwiftUI, Compose, and ArkUI backends.
  public var vectorGlyph: MobileVectorGlyph? {
    guard let matrix else { return nil }
    let svg = matrix.svgPath(quietZone: resolvedQuietZone)
    return MobileVectorGlyph(
      svgPath: svg.path,
      viewBox: svg.viewBox,
      isStroked: false,
      strokeWidth: 0
    )
  }
}
