import XCTest
@testable import DazzUI
@testable import DazzUIText

final class QRCodeTests: XCTestCase {
  func testVersionDimensionsAndCapacities() throws {
    let v1 = try XCTUnwrap(QRCodeMatrix.encode("hello", errorCorrection: .low))
    XCTAssertEqual(v1.version, 1)
    XCTAssertEqual(v1.size, 21)

    let v2 = try XCTUnwrap(QRCodeMatrix.encode(String(repeating: "A", count: 18), errorCorrection: .low))
    XCTAssertEqual(v2.version, 2)
    XCTAssertEqual(v2.size, 25)

    let v3 = try XCTUnwrap(QRCodeMatrix.encode(String(repeating: "B", count: 33), errorCorrection: .low))
    XCTAssertEqual(v3.version, 3)
    XCTAssertEqual(v3.size, 29)

    for version in 1...40 {
      let raw = QRCodeMatrix.rawCodewordCount(version: version)
      for level in QRCodeErrorCorrection.allCases {
        let data = QRCodeMatrix.dataCodewordCount(version: version, errorCorrection: level)
        XCTAssertGreaterThan(data, 0, "v\(version) \(level.rawValue)")
        XCTAssertLessThan(data, raw, "v\(version) \(level.rawValue)")
        let maxBytes = QRCodeMatrix.maxByteCapacity(version: version, errorCorrection: level)
        let headerBits = 4 + (version <= 9 ? 8 : 16)
        XCTAssertEqual(maxBytes, (data * 8 - headerBits) / 8, "v\(version) \(level.rawValue)")
      }
    }
  }

  func testEmptyAndOversizedPayloadsReturnNil() {
    XCTAssertNil(QRCodeMatrix.encode(""))
    XCTAssertNil(QRCodeMatrix.encode(bytes: []))
    let maxH = QRCodeMatrix.maxByteCapacity(version: 40, errorCorrection: .high)
    XCTAssertNotNil(QRCodeMatrix.encode(bytes: Array(repeating: 0x41, count: maxH), errorCorrection: .high))
    XCTAssertNil(QRCodeMatrix.encode(bytes: Array(repeating: 0x41, count: maxH + 1), errorCorrection: .high))
    XCTAssertNil(QRCode("").matrix)
  }

  func testFinderTimingAlignmentAndDarkModule() throws {
    let matrix = try XCTUnwrap(
      QRCodeMatrix.encode(
        "https://dazzdrop.example/pair?token=0123456789abcdefghijklmnopqrstuvwxyz&name=desk",
        errorCorrection: .medium
      )
    )
    let size = matrix.size

    // Verify all three 7x7 finder patterns and dark module.
    for (baseRow, baseCol) in [(0, 0), (0, size - 7), (size - 7, 0)] {
      for r in 0..<7 {
        for c in 0..<7 {
          let dist = max(abs(r - 3), abs(c - 3))
          let expected = dist != 2
          XCTAssertEqual(matrix[baseRow + r, baseCol + c], expected, "finder (\(baseRow),\(baseCol)) @ (\(r),\(c))")
        }
      }
    }
    XCTAssertTrue(matrix[size - 8, 8], "Dark module must always be set")

    // Verify timing patterns between finder separators.
    for i in 8..<(size - 8) {
      XCTAssertEqual(matrix[6, i], i % 2 == 0, "Horizontal timing @ \(i)")
      XCTAssertEqual(matrix[i, 6], i % 2 == 0, "Vertical timing @ \(i)")
    }

    // Verify alignment patterns on version >= 2.
    XCTAssertGreaterThanOrEqual(matrix.version, 2)
    let positions = QRCodeMatrix.alignmentPatternPositions(version: matrix.version)
    XCTAssertFalse(positions.isEmpty)
    let count = positions.count
    for i in 0..<count {
      for j in 0..<count {
        let isCorner = (i == 0 && j == 0) || (i == 0 && j == count - 1) || (i == count - 1 && j == 0)
        if isCorner { continue }
        for dy in -2...2 {
          for dx in -2...2 {
            let expected = max(abs(dx), abs(dy)) != 1
            XCTAssertEqual(matrix[positions[i] + dy, positions[j] + dx], expected)
          }
        }
      }
    }
  }

  func testFormatAndVersionInfoBCHCodes() throws {
    // ISO/IEC 18004: M (00) + mask 0 (000) -> BCH rem 0, XOR 0x5412.
    XCTAssertEqual(QRCodeMatrix.formatInfoBits(errorCorrection: .medium, maskPattern: 0), 0x5412)
    // L (01) + mask 4 -> 0x77C4? Verify BCH(15,5) divisibility before mask XOR 0x5412.
    for level in QRCodeErrorCorrection.allCases {
      for mask in 0..<8 {
        let unmasked = QRCodeMatrix.formatInfoBits(errorCorrection: level, maskPattern: mask) ^ 0x5412
        var rem = unmasked
        for shift in stride(from: 14, through: 10, by: -1) where ((rem >> shift) & 1) != 0 {
          rem ^= 0x537 << (shift - 10)
        }
        XCTAssertEqual(rem, 0, "\(level.rawValue) mask \(mask)")
      }
    }

    // ISO/IEC 18004 version 7 known value: 0x07C94.
    XCTAssertEqual(QRCodeMatrix.versionInfoBits(version: 7), 0x07C94)
    for version in 7...40 {
      let info = QRCodeMatrix.versionInfoBits(version: version)
      var rem = info
      for shift in stride(from: 17, through: 12, by: -1) where ((rem >> shift) & 1) != 0 {
        rem ^= 0x1F25 << (shift - 12)
      }
      XCTAssertEqual(rem, 0, "v\(version)")
    }

    // Verify version 7 matrix carries both version info copies accurately.
    let v7Payload = String(repeating: "V", count: 150)
    let v7 = try XCTUnwrap(QRCodeMatrix.encode(v7Payload, errorCorrection: .low))
    XCTAssertEqual(v7.version, 7)
    let bits = QRCodeMatrix.versionInfoBits(version: 7)
    for i in 0..<18 {
      let expected = ((bits >> i) & 1) != 0
      let a = v7.size - 11 + (i % 3)
      let b = i / 3
      XCTAssertEqual(v7[b, a], expected, "top-right version bit \(i)")
      XCTAssertEqual(v7[a, b], expected, "bottom-left version bit \(i)")
    }
  }

  func testReedSolomonMatchesKnownVectorAndZeroSyndrome() {
    // Classic ISO/IEC 18004 Annex I example ("HELLO WORLD" v1-M, 16 data -> 10 ECC).
    let data: [UInt8] = [
      32, 91, 11, 120, 209, 114, 220, 77,
      67, 64, 236, 17, 236, 17, 236, 17,
    ]
    let ecc = QRCodeMatrix.reedSolomonRemainder(data: data, degree: 10)
    XCTAssertEqual(ecc, [196, 35, 39, 119, 235, 215, 231, 226, 93, 23])

    // Full codeword polynomial (data || ecc) must have zero remainder.
    let syndrome = QRCodeMatrix.reedSolomonRemainder(data: data + ecc, degree: 10)
    XCTAssertEqual(syndrome, [UInt8](repeating: 0, count: 10))
  }

  func testAllECCLevelsAndUTF8PayloadsEncodeCleanly() throws {
    let payload = "https://dazzdrop.local/s/配对-🔐-你好"
    for level in QRCodeErrorCorrection.allCases {
      let matrix = try XCTUnwrap(QRCodeMatrix.encode(payload, errorCorrection: level))
      XCTAssertEqual(matrix.errorCorrection, level)
      XCTAssertEqual(matrix.modules.count, matrix.size * matrix.size)
      XCTAssertTrue((0..<8).contains(matrix.maskPattern))

      // Reconstruct grid from mergedRects and verify exact module-by-module parity.
      let quiet = 4
      var reconstructed = [Bool](repeating: false, count: matrix.size * matrix.size)
      for rect in matrix.mergedRects(quietZone: quiet) {
        XCTAssertGreaterThanOrEqual(rect.x, quiet)
        XCTAssertGreaterThanOrEqual(rect.y, quiet)
        XCTAssertLessThanOrEqual(rect.x + rect.width, quiet + matrix.size)
        XCTAssertLessThanOrEqual(rect.y + rect.height, quiet + matrix.size)
        for r in (rect.y - quiet)..<(rect.y - quiet + rect.height) {
          for c in (rect.x - quiet)..<(rect.x - quiet + rect.width) {
            XCTAssertFalse(reconstructed[r * matrix.size + c], "Overlapping merged rect at (\(r),\(c))")
            reconstructed[r * matrix.size + c] = true
          }
        }
      }
      XCTAssertEqual(reconstructed, matrix.modules)
    }

    let svg = try XCTUnwrap(QRCodeMatrix.encode("dazzui", errorCorrection: .quartile)).svgPath(quietZone: 4)
    XCTAssertEqual(svg.viewBox, 29)
    XCTAssertTrue(svg.path.hasPrefix("M "))
    XCTAssertTrue(svg.path.hasSuffix(" Z"))
  }

  func testQRCodeViewConstruction() {
    let view = QRCode("https://dazzui.dev", size: 220, errorCorrection: .high, quietZone: 4)
    XCTAssertEqual(view.size, 220)
    XCTAssertEqual(view.errorCorrection, .high)
    XCTAssertEqual(view.quietZone, 4)
    XCTAssertNotNil(view.matrix)

    let empty = QRCode("", size: -10, quietZone: -2)
    XCTAssertNil(empty.matrix)
  }
}
