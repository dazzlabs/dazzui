import XCTest
@testable import DazzUIMobile

final class QRCodeTests: XCTestCase {
  func testVersionDimensionsAndCapacities() throws {
    let v1 = try XCTUnwrap(QRCodeMatrix.encode("hello", errorCorrection: .low))
    XCTAssertEqual(v1.version, 1)
    XCTAssertEqual(v1.size, 21)

    let v2 = try XCTUnwrap(QRCodeMatrix.encode(String(repeating: "A", count: 18), errorCorrection: .low))
    XCTAssertEqual(v2.version, 2)
    XCTAssertEqual(v2.size, 25)

    for version in 1...40 {
      let raw = QRCodeMatrix.rawCodewordCount(version: version)
      for level in QRCodeErrorCorrection.allCases {
        let data = QRCodeMatrix.dataCodewordCount(version: version, errorCorrection: level)
        XCTAssertGreaterThan(data, 0)
        XCTAssertLessThan(data, raw)
      }
    }
  }

  func testEmptyAndOversizedReturnNil() {
    XCTAssertNil(QRCodeMatrix.encode(""))
    XCTAssertNil(QRCode("").vectorGlyph)
    let maxH = QRCodeMatrix.maxByteCapacity(version: 40, errorCorrection: .high)
    XCTAssertNotNil(QRCodeMatrix.encode(bytes: Array(repeating: 0x5A, count: maxH), errorCorrection: .high))
    XCTAssertNil(QRCodeMatrix.encode(bytes: Array(repeating: 0x5A, count: maxH + 1), errorCorrection: .high))
  }

  func testReedSolomonFormatVersionAndRectParity() throws {
    let data: [UInt8] = [
      32, 91, 11, 120, 209, 114, 220, 77,
      67, 64, 236, 17, 236, 17, 236, 17,
    ]
    let ecc = QRCodeMatrix.reedSolomonRemainder(data: data, degree: 10)
    XCTAssertEqual(ecc, [196, 35, 39, 119, 235, 215, 231, 226, 93, 23])
    XCTAssertEqual(QRCodeMatrix.reedSolomonRemainder(data: data + ecc, degree: 10), Array(repeating: 0, count: 10))
    XCTAssertEqual(QRCodeMatrix.formatInfoBits(errorCorrection: .medium, maskPattern: 0), 0x5412)
    XCTAssertEqual(QRCodeMatrix.versionInfoBits(version: 7), 0x07C94)

    let payload = "https://dazzdrop.local/pair/设备-🚀"
    for level in QRCodeErrorCorrection.allCases {
      let qr = QRCode(payload, size: 192, errorCorrection: level, quietZone: 4)
      let matrix = try XCTUnwrap(qr.matrix)
      let glyph = try XCTUnwrap(qr.vectorGlyph)
      XCTAssertFalse(glyph.isStroked)
      XCTAssertEqual(glyph.viewBox, Double(matrix.size + 8))
      XCTAssertFalse(glyph.parsePathCommands().isEmpty)

      var grid = [Bool](repeating: false, count: matrix.size * matrix.size)
      for rect in matrix.mergedRects(quietZone: 4) {
        for r in (rect.y - 4)..<(rect.y - 4 + rect.height) {
          for c in (rect.x - 4)..<(rect.x - 4 + rect.width) {
            XCTAssertFalse(grid[r * matrix.size + c])
            grid[r * matrix.size + c] = true
          }
        }
      }
      XCTAssertEqual(grid, matrix.modules)
    }
  }

  func testInvalidSizeAndNegativeQuietZoneClamp() {
    let qr = QRCode("https://dazzui.dev", size: .nan, quietZone: -5)
    XCTAssertEqual(qr.safeSize, 0)
    XCTAssertEqual(qr.resolvedQuietZone, 0)
    XCTAssertEqual(qr.cornerRadius, 0)
    XCTAssertEqual(qr.vectorGlyph?.viewBox, Double(qr.matrix?.size ?? 0))
  }
}
