/// Error correction capacity levels defined by ISO/IEC 18004.
public enum QRCodeErrorCorrection: String, CaseIterable, Hashable, Sendable {
  /// Recovers approximately 7% of codewords.
  case low = "L"
  /// Recovers approximately 15% of codewords.
  case medium = "M"
  /// Recovers approximately 25% of codewords.
  case quartile = "Q"
  /// Recovers approximately 30% of codewords.
  case high = "H"

  /// Two-bit format indicator defined by ISO/IEC 18004 Table 12.
  var formatBits: Int {
    switch self {
    case .low: return 1
    case .medium: return 0
    case .quartile: return 3
    case .high: return 2
    }
  }

  fileprivate var tableIndex: Int {
    switch self {
    case .low: return 0
    case .medium: return 1
    case .quartile: return 2
    case .high: return 3
    }
  }
}

/// Axis-aligned rectangle of dark QR modules in quiet-zone-shifted coordinates.
public struct QRCodeRect: Equatable, Hashable, Sendable {
  public let x: Int
  public let y: Int
  public let width: Int
  public let height: Int

  public init(x: Int, y: Int, width: Int, height: Int) {
    self.x = x
    self.y = y
    self.width = width
    self.height = height
  }
}

/// Pure-Swift ISO/IEC 18004 QR code matrix encoder (byte mode, versions 1–40).
public struct QRCodeMatrix: Equatable, Hashable, Sendable {
  /// Symbol version in `1...40`.
  public let version: Int
  /// Side length in modules (`version * 4 + 17`).
  public let size: Int
  /// Applied error correction level.
  public let errorCorrection: QRCodeErrorCorrection
  /// Selected data mask pattern in `0...7`.
  public let maskPattern: Int
  /// Row-major module grid of length `size * size` (`true` for dark).
  public let modules: [Bool]

  /// Returns `true` when the module at `(row, column)` is dark.
  public subscript(row: Int, column: Int) -> Bool {
    isDark(row: row, column: column)
  }

  /// Returns `true` when `(row, column)` is within bounds and dark.
  public func isDark(row: Int, column: Int) -> Bool {
    guard row >= 0, row < size, column >= 0, column < size else { return false }
    return modules[row * size + column]
  }

  /// Encode a UTF-8 string in byte mode. Returns `nil` when empty or oversized.
  public static func encode(
    _ payload: String,
    errorCorrection: QRCodeErrorCorrection = .medium
  ) -> QRCodeMatrix? {
    encode(bytes: Array(payload.utf8), errorCorrection: errorCorrection)
  }

  /// Encode raw bytes in byte mode. Returns `nil` when empty or oversized.
  public static func encode(
    bytes: [UInt8],
    errorCorrection: QRCodeErrorCorrection = .medium
  ) -> QRCodeMatrix? {
    guard !bytes.isEmpty else { return nil }
    guard let version = selectVersion(byteCount: bytes.count, errorCorrection: errorCorrection) else {
      return nil
    }
    let dataCapacityBytes = dataCodewordCount(version: version, errorCorrection: errorCorrection)
    let dataCodewords = makeDataCodewords(
      bytes: bytes,
      version: version,
      capacityBytes: dataCapacityBytes
    )
    let allCodewords = addErrorCorrectionAndInterleave(
      data: dataCodewords,
      version: version,
      errorCorrection: errorCorrection
    )
    return buildMatrix(
      version: version,
      errorCorrection: errorCorrection,
      codewords: allCodewords
    )
  }

  /// Maximum number of raw bytes supported in byte mode for a given version and ECC level.
  public static func maxByteCapacity(
    version: Int,
    errorCorrection: QRCodeErrorCorrection
  ) -> Int {
    guard (1...40).contains(version) else { return 0 }
    let totalBits = dataCodewordCount(version: version, errorCorrection: errorCorrection) * 8
    let headerBits = 4 + characterCountBits(version: version)
    return max(0, (totalBits - headerBits) / 8)
  }

  /// Total raw data + ECC codewords for a version (ISO/IEC 18004).
  static func rawCodewordCount(version: Int) -> Int {
    rawDataModuleCount(version: version) / 8
  }

  /// Total data codewords available for a version and ECC level.
  static func dataCodewordCount(version: Int, errorCorrection: QRCodeErrorCorrection) -> Int {
    let idx = errorCorrection.tableIndex
    let ecPerBlock = eccCodewordsPerBlock[idx][version - 1]
    let numBlocks = errorCorrectionBlockCount[idx][version - 1]
    return rawCodewordCount(version: version) - ecPerBlock * numBlocks
  }

  /// Alignment pattern center coordinates for a version (empty for version 1).
  static func alignmentPatternPositions(version: Int) -> [Int] {
    guard version >= 2 else { return [] }
    let numAlign = version / 7 + 2
    let size = version * 4 + 17
    let step = version == 32
      ? 26
      : ((version * 4 + numAlign * 2 + 1) / (numAlign * 2 - 2)) * 2
    var result = [Int](repeating: 0, count: numAlign)
    result[0] = 6
    var pos = size - 7
    for i in stride(from: numAlign - 1, through: 1, by: -1) {
      result[i] = pos
      pos -= step
    }
    return result
  }

  /// 15-bit BCH(15, 5) format information codeword masked with `0x5412`.
  static func formatInfoBits(errorCorrection: QRCodeErrorCorrection, maskPattern: Int) -> Int {
    let data = (errorCorrection.formatBits << 3) | (maskPattern & 7)
    var rem = data
    for _ in 0..<10 {
      rem = (rem << 1) ^ ((rem >> 9) * 0x537)
    }
    return ((data << 10) | rem) ^ 0x5412
  }

  /// 18-bit BCH(18, 6) version information codeword for versions 7–40.
  static func versionInfoBits(version: Int) -> Int {
    var rem = version
    for _ in 0..<12 {
      rem = (rem << 1) ^ ((rem >> 11) * 0x1F25)
    }
    return (version << 12) | rem
  }

  /// Compute Reed-Solomon remainder bytes over GF(256) with polynomial `0x11D`.
  static func reedSolomonRemainder(data: [UInt8], degree: Int) -> [UInt8] {
    let divisor = reedSolomonDivisor(degree: degree)
    var result = [UInt8](repeating: 0, count: degree)
    for byte in data {
      let factor = byte ^ result.removeFirst()
      result.append(0)
      for i in 0..<degree {
        result[i] ^= gfMultiply(divisor[i], factor)
      }
    }
    return result
  }

  /// Merge contiguous dark modules horizontally and identical spans vertically.
  public func mergedRects(quietZone: Int = 4) -> [QRCodeRect] {
    let q = max(0, quietZone)
    var active: [Int: (endX: Int, startY: Int, height: Int)] = [:]
    var rects: [QRCodeRect] = []
    rects.reserveCapacity(size * 4)

    for row in 0..<size {
      let rowOffset = row * size
      var rowRuns: [(startX: Int, endX: Int)] = []
      var col = 0
      while col < size {
        if !modules[rowOffset + col] {
          col += 1
          continue
        }
        let start = col
        while col < size && modules[rowOffset + col] {
          col += 1
        }
        rowRuns.append((startX: start, endX: col))
      }

      var nextActive: [Int: (endX: Int, startY: Int, height: Int)] = [:]
      nextActive.reserveCapacity(rowRuns.count)
      for run in rowRuns {
        if let prev = active.removeValue(forKey: run.startX) {
          if prev.endX == run.endX {
            nextActive[run.startX] = (endX: prev.endX, startY: prev.startY, height: prev.height + 1)
          } else {
            rects.append(
              QRCodeRect(
                x: run.startX + q,
                y: prev.startY + q,
                width: prev.endX - run.startX,
                height: prev.height
              )
            )
            nextActive[run.startX] = (endX: run.endX, startY: row, height: 1)
          }
        } else {
          nextActive[run.startX] = (endX: run.endX, startY: row, height: 1)
        }
      }
      for (startX, prev) in active {
        rects.append(
          QRCodeRect(
            x: startX + q,
            y: prev.startY + q,
            width: prev.endX - startX,
            height: prev.height
          )
        )
      }
      active = nextActive
    }

    for (startX, prev) in active {
      rects.append(
        QRCodeRect(
          x: startX + q,
          y: prev.startY + q,
          width: prev.endX - startX,
          height: prev.height
        )
      )
    }
    return rects.sorted { lhs, rhs in
      if lhs.y != rhs.y { return lhs.y < rhs.y }
      return lhs.x < rhs.x
    }
  }

  /// Emit a portable SVG path using only `M`, `L`, and `Z` commands.
  public func svgPath(quietZone: Int = 4) -> (path: String, viewBox: Double) {
    let q = max(0, quietZone)
    let rects = mergedRects(quietZone: q)
    var parts: [String] = []
    parts.reserveCapacity(rects.count * 10)
    for rect in rects {
      let x0 = rect.x
      let y0 = rect.y
      let x1 = rect.x + rect.width
      let y1 = rect.y + rect.height
      parts.append("M \(x0) \(y0) L \(x1) \(y0) L \(x1) \(y1) L \(x0) \(y1) Z")
    }
    return (path: parts.joined(separator: " "), viewBox: Double(size + q * 2))
  }
}

private func selectVersion(byteCount: Int, errorCorrection: QRCodeErrorCorrection) -> Int? {
  for version in 1...40 {
    if QRCodeMatrix.maxByteCapacity(version: version, errorCorrection: errorCorrection) >= byteCount {
      return version
    }
  }
  return nil
}

private func characterCountBits(version: Int) -> Int {
  version <= 9 ? 8 : 16
}

private func rawDataModuleCount(version: Int) -> Int {
  var result = (16 * version + 128) * version + 64
  if version >= 2 {
    let numAlign = version / 7 + 2
    result -= (25 * numAlign - 10) * numAlign - 55
    if version >= 7 {
      result -= 36
    }
  }
  return result
}

private struct BitBuffer {
  var bits: [Bool] = []

  mutating func append(_ value: Int, bitCount: Int) {
    for shift in stride(from: bitCount - 1, through: 0, by: -1) {
      bits.append(((value >> shift) & 1) != 0)
    }
  }

  func toBytes() -> [UInt8] {
    var result = [UInt8](repeating: 0, count: (bits.count + 7) / 8)
    for i in 0..<bits.count where bits[i] {
      result[i >> 3] |= UInt8(1 << (7 - (i & 7)))
    }
    return result
  }
}

private func makeDataCodewords(bytes: [UInt8], version: Int, capacityBytes: Int) -> [UInt8] {
  var buffer = BitBuffer()
  let capacityBits = capacityBytes * 8
  buffer.bits.reserveCapacity(capacityBits)
  buffer.append(0b0100, bitCount: 4)
  buffer.append(bytes.count, bitCount: characterCountBits(version: version))
  for byte in bytes {
    buffer.append(Int(byte), bitCount: 8)
  }
  let terminatorBits = min(4, capacityBits - buffer.bits.count)
  buffer.append(0, bitCount: terminatorBits)
  let alignBits = (8 - (buffer.bits.count % 8)) % 8
  buffer.append(0, bitCount: alignBits)
  var padByte = 0xEC
  while buffer.bits.count < capacityBits {
    buffer.append(padByte, bitCount: 8)
    padByte ^= 0xFD
  }
  return buffer.toBytes()
}

private func gfMultiply(_ x: UInt8, _ y: UInt8) -> UInt8 {
  var z = 0
  let a = Int(x)
  let b = Int(y)
  for i in stride(from: 7, through: 0, by: -1) {
    var shifted = z << 1
    shifted ^= (shifted >> 8) * 0x11D
    z = shifted ^ (((b >> i) & 1) * a)
  }
  return UInt8(z)
}

private func reedSolomonDivisor(degree: Int) -> [UInt8] {
  var result = [UInt8](repeating: 0, count: degree)
  result[degree - 1] = 1
  var root: UInt8 = 1
  for _ in 0..<degree {
    for j in 0..<degree {
      result[j] = gfMultiply(result[j], root)
      if j + 1 < degree {
        result[j] ^= result[j + 1]
      }
    }
    root = gfMultiply(root, 0x02)
  }
  return result
}

private func addErrorCorrectionAndInterleave(
  data: [UInt8],
  version: Int,
  errorCorrection: QRCodeErrorCorrection
) -> [UInt8] {
  let idx = errorCorrection.tableIndex
  let numBlocks = errorCorrectionBlockCount[idx][version - 1]
  let blockEccLen = eccCodewordsPerBlock[idx][version - 1]
  let rawCodewords = QRCodeMatrix.rawCodewordCount(version: version)
  let numShortBlocks = numBlocks - (rawCodewords % numBlocks)
  let shortBlockLen = rawCodewords / numBlocks

  var blocks: [[UInt8]] = []
  blocks.reserveCapacity(numBlocks)
  var offset = 0
  for i in 0..<numBlocks {
    let dataLen = shortBlockLen - blockEccLen + (i < numShortBlocks ? 0 : 1)
    let slice = Array(data[offset..<(offset + dataLen)])
    let ecc = QRCodeMatrix.reedSolomonRemainder(data: slice, degree: blockEccLen)
    var block = slice
    if i < numShortBlocks {
      block.append(0)
    }
    block.append(contentsOf: ecc)
    blocks.append(block)
    offset += dataLen
  }

  var result: [UInt8] = []
  result.reserveCapacity(rawCodewords)
  for i in 0..<blocks[0].count {
    for j in 0..<numBlocks {
      if i != shortBlockLen - blockEccLen || j >= numShortBlocks {
        result.append(blocks[j][i])
      }
    }
  }
  return result
}

private func buildMatrix(
  version: Int,
  errorCorrection: QRCodeErrorCorrection,
  codewords: [UInt8]
) -> QRCodeMatrix {
  let size = version * 4 + 17
  var modules = [Bool](repeating: false, count: size * size)
  var isFunction = [Bool](repeating: false, count: size * size)

  drawFunctionPatterns(version: version, size: size, modules: &modules, isFunction: &isFunction)
  drawCodewords(size: size, codewords: codewords, modules: &modules, isFunction: isFunction)

  var bestMask = 0
  var bestPenalty = Int.max
  for mask in 0..<8 {
    var candidate = modules
    applyMask(pattern: mask, size: size, modules: &candidate, isFunction: isFunction)
    drawFormatBits(
      errorCorrection: errorCorrection,
      maskPattern: mask,
      size: size,
      modules: &candidate,
      isFunction: &isFunction
    )
    let penalty = computePenaltyScore(size: size, modules: candidate)
    if penalty < bestPenalty {
      bestPenalty = penalty
      bestMask = mask
    }
  }

  applyMask(pattern: bestMask, size: size, modules: &modules, isFunction: isFunction)
  drawFormatBits(
    errorCorrection: errorCorrection,
    maskPattern: bestMask,
    size: size,
    modules: &modules,
    isFunction: &isFunction
  )
  return QRCodeMatrix(
    version: version,
    size: size,
    errorCorrection: errorCorrection,
    maskPattern: bestMask,
    modules: modules
  )
}

private func setFunctionModule(
  row: Int,
  col: Int,
  isDark: Bool,
  size: Int,
  modules: inout [Bool],
  isFunction: inout [Bool]
) {
  let index = row * size + col
  modules[index] = isDark
  isFunction[index] = true
}

private func drawFunctionPatterns(
  version: Int,
  size: Int,
  modules: inout [Bool],
  isFunction: inout [Bool]
) {
  for i in 0..<size {
    setFunctionModule(row: 6, col: i, isDark: i % 2 == 0, size: size, modules: &modules, isFunction: &isFunction)
    setFunctionModule(row: i, col: 6, isDark: i % 2 == 0, size: size, modules: &modules, isFunction: &isFunction)
  }

  drawFinderPattern(centerRow: 3, centerCol: 3, size: size, modules: &modules, isFunction: &isFunction)
  drawFinderPattern(centerRow: 3, centerCol: size - 4, size: size, modules: &modules, isFunction: &isFunction)
  drawFinderPattern(centerRow: size - 4, centerCol: 3, size: size, modules: &modules, isFunction: &isFunction)

  let positions = QRCodeMatrix.alignmentPatternPositions(version: version)
  let count = positions.count
  for i in 0..<count {
    for j in 0..<count {
      let isCorner = (i == 0 && j == 0) || (i == 0 && j == count - 1) || (i == count - 1 && j == 0)
      if !isCorner {
        drawAlignmentPattern(
          centerRow: positions[i],
          centerCol: positions[j],
          size: size,
          modules: &modules,
          isFunction: &isFunction
        )
      }
    }
  }

  drawFormatBits(
    errorCorrection: .low,
    maskPattern: 0,
    size: size,
    modules: &modules,
    isFunction: &isFunction
  )
  drawVersionInfo(version: version, size: size, modules: &modules, isFunction: &isFunction)
}

private func drawFinderPattern(
  centerRow: Int,
  centerCol: Int,
  size: Int,
  modules: inout [Bool],
  isFunction: inout [Bool]
) {
  for dy in -4...4 {
    for dx in -4...4 {
      let row = centerRow + dy
      let col = centerCol + dx
      guard row >= 0, row < size, col >= 0, col < size else { continue }
      let dist = max(abs(dx), abs(dy))
      let dark = dist != 2 && dist != 4
      setFunctionModule(row: row, col: col, isDark: dark, size: size, modules: &modules, isFunction: &isFunction)
    }
  }
}

private func drawAlignmentPattern(
  centerRow: Int,
  centerCol: Int,
  size: Int,
  modules: inout [Bool],
  isFunction: inout [Bool]
) {
  for dy in -2...2 {
    for dx in -2...2 {
      let dark = max(abs(dx), abs(dy)) != 1
      setFunctionModule(
        row: centerRow + dy,
        col: centerCol + dx,
        isDark: dark,
        size: size,
        modules: &modules,
        isFunction: &isFunction
      )
    }
  }
}

private func drawFormatBits(
  errorCorrection: QRCodeErrorCorrection,
  maskPattern: Int,
  size: Int,
  modules: inout [Bool],
  isFunction: inout [Bool]
) {
  let bits = QRCodeMatrix.formatInfoBits(errorCorrection: errorCorrection, maskPattern: maskPattern)
  func bit(_ index: Int) -> Bool { ((bits >> index) & 1) != 0 }

  for i in 0...5 {
    setFunctionModule(row: i, col: 8, isDark: bit(i), size: size, modules: &modules, isFunction: &isFunction)
  }
  setFunctionModule(row: 7, col: 8, isDark: bit(6), size: size, modules: &modules, isFunction: &isFunction)
  setFunctionModule(row: 8, col: 8, isDark: bit(7), size: size, modules: &modules, isFunction: &isFunction)
  setFunctionModule(row: 8, col: 7, isDark: bit(8), size: size, modules: &modules, isFunction: &isFunction)
  for i in 9..<15 {
    setFunctionModule(row: 8, col: 14 - i, isDark: bit(i), size: size, modules: &modules, isFunction: &isFunction)
  }

  for i in 0..<8 {
    setFunctionModule(
      row: 8,
      col: size - 1 - i,
      isDark: bit(i),
      size: size,
      modules: &modules,
      isFunction: &isFunction
    )
  }
  for i in 8..<15 {
    setFunctionModule(
      row: size - 15 + i,
      col: 8,
      isDark: bit(i),
      size: size,
      modules: &modules,
      isFunction: &isFunction
    )
  }
  setFunctionModule(row: size - 8, col: 8, isDark: true, size: size, modules: &modules, isFunction: &isFunction)
}

private func drawVersionInfo(
  version: Int,
  size: Int,
  modules: inout [Bool],
  isFunction: inout [Bool]
) {
  guard version >= 7 else { return }
  let bits = QRCodeMatrix.versionInfoBits(version: version)
  for i in 0..<18 {
    let dark = ((bits >> i) & 1) != 0
    let a = size - 11 + (i % 3)
    let b = i / 3
    setFunctionModule(row: b, col: a, isDark: dark, size: size, modules: &modules, isFunction: &isFunction)
    setFunctionModule(row: a, col: b, isDark: dark, size: size, modules: &modules, isFunction: &isFunction)
  }
}

private func drawCodewords(
  size: Int,
  codewords: [UInt8],
  modules: inout [Bool],
  isFunction: [Bool]
) {
  var bitIndex = 0
  let totalBits = codewords.count * 8
  var right = size - 1
  while right >= 1 {
    if right == 6 { right = 5 }
    for vert in 0..<size {
      for j in 0..<2 {
        let col = right - j
        let upward = ((right + 1) & 2) == 0
        let row = upward ? size - 1 - vert : vert
        let index = row * size + col
        if !isFunction[index] && bitIndex < totalBits {
          let dark = ((codewords[bitIndex >> 3] >> (7 - (bitIndex & 7))) & 1) != 0
          modules[index] = dark
          bitIndex += 1
        }
      }
    }
    right -= 2
  }
}

private func applyMask(
  pattern: Int,
  size: Int,
  modules: inout [Bool],
  isFunction: [Bool]
) {
  for row in 0..<size {
    for col in 0..<size {
      let index = row * size + col
      if isFunction[index] { continue }
      let invert: Bool
      switch pattern {
      case 0: invert = (row + col) % 2 == 0
      case 1: invert = row % 2 == 0
      case 2: invert = col % 3 == 0
      case 3: invert = (row + col) % 3 == 0
      case 4: invert = (row / 2 + col / 3) % 2 == 0
      case 5: invert = (row * col) % 2 + (row * col) % 3 == 0
      case 6: invert = ((row * col) % 2 + (row * col) % 3) % 2 == 0
      default: invert = ((row + col) % 2 + (row * col) % 3) % 2 == 0
      }
      if invert {
        modules[index].toggle()
      }
    }
  }
}

private func computePenaltyScore(size: Int, modules: [Bool]) -> Int {
  var result = 0
  let n1 = 3
  let n2 = 3
  let n3 = 40
  let n4 = 10

  // Rule 1 & Rule 3 across rows.
  for row in 0..<size {
    var runColor = false
    var runX = 0
    var runHistory = [Int](repeating: 0, count: 7)
    for col in 0..<size {
      let dark = modules[row * size + col]
      if dark == runColor {
        runX += 1
        if runX == 5 {
          result += n1
        } else if runX > 5 {
          result += 1
        }
      } else {
        finderPenaltyAddHistory(runX, history: &runHistory, size: size)
        if !runColor {
          result += finderPenaltyCountPatterns(history: runHistory) * n3
        }
        runColor = dark
        runX = 1
      }
    }
    result += finderPenaltyTerminateAndCount(
      currentRunColor: runColor,
      currentRunLength: runX,
      history: &runHistory,
      size: size
    ) * n3
  }

  // Rule 1 & Rule 3 down columns.
  for col in 0..<size {
    var runColor = false
    var runY = 0
    var runHistory = [Int](repeating: 0, count: 7)
    for row in 0..<size {
      let dark = modules[row * size + col]
      if dark == runColor {
        runY += 1
        if runY == 5 {
          result += n1
        } else if runY > 5 {
          result += 1
        }
      } else {
        finderPenaltyAddHistory(runY, history: &runHistory, size: size)
        if !runColor {
          result += finderPenaltyCountPatterns(history: runHistory) * n3
        }
        runColor = dark
        runY = 1
      }
    }
    result += finderPenaltyTerminateAndCount(
      currentRunColor: runColor,
      currentRunLength: runY,
      history: &runHistory,
      size: size
    ) * n3
  }

  // Rule 2: 2x2 blocks of the same color.
  for row in 0..<(size - 1) {
    for col in 0..<(size - 1) {
      let color = modules[row * size + col]
      if color == modules[row * size + col + 1]
        && color == modules[(row + 1) * size + col]
        && color == modules[(row + 1) * size + col + 1] {
        result += n2
      }
    }
  }

  // Rule 4: balance of dark and light modules.
  var darkCount = 0
  for dark in modules where dark {
    darkCount += 1
  }
  let total = size * size
  let k = (abs(darkCount * 20 - total * 10) + total - 1) / total - 1
  result += max(0, k) * n4
  return result
}

private func finderPenaltyAddHistory(_ currentRunLength: Int, history: inout [Int], size: Int) {
  var length = currentRunLength
  if history[0] == 0 {
    length += size
  }
  for i in stride(from: history.count - 1, through: 1, by: -1) {
    history[i] = history[i - 1]
  }
  history[0] = length
}

private func finderPenaltyCountPatterns(history: [Int]) -> Int {
  let n = history[1]
  let core = n > 0
    && history[2] == n
    && history[3] == n * 3
    && history[4] == n
    && history[5] == n
  guard core else { return 0 }
  return (history[0] >= n * 4 && history[6] >= n ? 1 : 0)
    + (history[6] >= n * 4 && history[0] >= n ? 1 : 0)
}

private func finderPenaltyTerminateAndCount(
  currentRunColor: Bool,
  currentRunLength: Int,
  history: inout [Int],
  size: Int
) -> Int {
  var length = currentRunLength
  if currentRunColor {
    finderPenaltyAddHistory(length, history: &history, size: size)
    length = 0
  }
  length += size
  finderPenaltyAddHistory(length, history: &history, size: size)
  return finderPenaltyCountPatterns(history: history)
}

// ISO/IEC 18004 Table 9: ECC codewords per block for L, M, Q, H (versions 1–40).
private let eccCodewordsPerBlock: [[Int]] = [
  [
    7, 10, 15, 20, 26, 18, 20, 24, 30, 18,
    20, 24, 26, 30, 22, 24, 28, 30, 28, 28,
    28, 28, 30, 30, 26, 28, 30, 30, 30, 30,
    30, 30, 30, 30, 30, 30, 30, 30, 30, 30,
  ],
  [
    10, 16, 26, 18, 24, 16, 18, 22, 22, 26,
    30, 22, 22, 24, 24, 28, 28, 26, 26, 26,
    26, 28, 28, 28, 28, 28, 28, 28, 28, 28,
    28, 28, 28, 28, 28, 28, 28, 28, 28, 28,
  ],
  [
    13, 22, 18, 26, 18, 24, 18, 22, 20, 24,
    28, 26, 24, 20, 30, 24, 28, 28, 26, 30,
    28, 30, 30, 30, 30, 28, 30, 30, 30, 30,
    30, 30, 30, 30, 30, 30, 30, 30, 30, 30,
  ],
  [
    17, 28, 22, 16, 22, 28, 26, 26, 24, 28,
    24, 28, 22, 24, 24, 30, 28, 28, 26, 28,
    30, 24, 30, 30, 30, 30, 30, 30, 30, 30,
    30, 30, 30, 30, 30, 30, 30, 30, 30, 30,
  ],
]

// ISO/IEC 18004 Table 9: total error correction blocks for L, M, Q, H (versions 1–40).
private let errorCorrectionBlockCount: [[Int]] = [
  [
    1, 1, 1, 1, 1, 2, 2, 2, 2, 4,
    4, 4, 4, 4, 6, 6, 6, 6, 7, 8,
    8, 9, 9, 10, 12, 12, 12, 13, 14, 15,
    16, 17, 18, 19, 19, 20, 21, 22, 24, 25,
  ],
  [
    1, 1, 1, 2, 2, 4, 4, 4, 5, 5,
    5, 8, 9, 9, 10, 10, 11, 13, 14, 16,
    17, 17, 18, 20, 21, 23, 25, 26, 28, 29,
    31, 33, 35, 37, 38, 40, 43, 45, 47, 49,
  ],
  [
    1, 1, 2, 2, 4, 4, 6, 6, 8, 8,
    8, 10, 12, 16, 12, 17, 16, 18, 21, 20,
    23, 23, 25, 27, 29, 34, 34, 35, 38, 40,
    43, 45, 48, 51, 53, 56, 59, 62, 65, 68,
  ],
  [
    1, 1, 2, 4, 4, 4, 5, 6, 8, 8,
    11, 11, 16, 16, 18, 16, 19, 21, 25, 25,
    25, 34, 30, 32, 35, 37, 40, 42, 45, 48,
    51, 54, 57, 60, 63, 66, 70, 74, 77, 81,
  ],
]
