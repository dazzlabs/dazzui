import DazzUI
import SwiftUI

/// A read-only subset of Markdown. Unsupported markup stays plain text.
public struct Markdown: View {
  @Environment(\.theme) private var theme
  private enum Block {
    case heading(String)
    case paragraph(String)
    case quote(String)
    case code(String, String)
    case task(String, Bool)
    case table([[String]])
  }
  /// Opt into a long-form measure. Code and tables retain the full available width.
  public enum Reading: Sendable { case chinese, latin }
  private let reading: Reading?
  private let blocks: [Block]

  public init(_ source: String) {
    self.init(source, reading: nil)
  }

  public init(_ source: String, reading: Reading?) {
    self.reading = reading
    var result: [Block] = []
    var lines = source.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
      .map(String.init)[...]
    while let line = lines.popFirst() {
      if line.hasPrefix("```") {
        var code: [String] = []
        while let next = lines.popFirst(), !next.hasPrefix("```") { code.append(next) }
        result.append(.code(String(line.dropFirst(3)), code.joined(separator: "\n")))
      } else if line.hasPrefix("# ") {
        result.append(.heading(String(line.dropFirst(2))))
      } else if line.hasPrefix("> ") {
        result.append(.quote(String(line.dropFirst(2))))
      } else if line.hasPrefix("- [ ] ") || line.lowercased().hasPrefix("- [x] ") {
        result.append(.task(String(line.dropFirst(6)), !line.hasPrefix("- [ ] ")))
      } else if line.hasPrefix("|") {
        var rows = [line]
        while let next = lines.first, next.hasPrefix("|") {
          rows.append(next)
          lines.removeFirst()
        }
        let cells = rows.map { row in
          let body = row.drop(while: { $0 == "|" })
          let end = body.lastIndex(where: { $0 != "|" }).map { body.index(after: $0) } ?? body.startIndex
          return body[..<end].split(separator: "|", omittingEmptySubsequences: false).map { cell in
            guard let first = cell.firstIndex(where: { !$0.isWhitespace }),
              let last = cell.lastIndex(where: { !$0.isWhitespace })
            else { return "" }
            return String(cell[first...last])
          }
        }
        var table = cells
        if cells.count > 1
          && cells[1].allSatisfy({ $0.contains("-") && $0.allSatisfy { "-:".contains($0) } })
        {
          table.remove(at: 1)
        }
        result.append(.table(table))
      } else if !line.isEmpty {
        result.append(.paragraph(line))
      }
    }
    blocks = result
  }
  public var body: some View {
    let v = theme.vars
    let width = reading.map { PlatformTypography.readingWidth(v, ideographic: $0 == .chinese) }
    VStack(alignment: .leading, spacing: reading == nil ? v.spacing2 : v.spacing3) {
      ForEach(blocks.indices, id: \.self) { index in
        switch blocks[index] {
        case .heading(let text):
          if let width {
            BalancedHeading {
              Text(text).font(v.titleLarge.font).proseLineBox(v.titleLarge)
            }
            .accessibilityAddTraits(.isHeader)
            .readingColumn(width)
          } else {
            Text(text).font(v.titleMedium.font)
          }
        case .paragraph(let text):
          paragraph(text, v).readingColumn(width)
        case .quote(let text):
          paragraph(text, v).foregroundStyle(v.colorContentMuted)
            .padding(.leading, v.spacing3).padding(.vertical, v.spacing1)
            .overlay(alignment: .leading) {
              Rectangle().fill(v.colorBorderStrong).frame(width: v.spacing05)
            }
            .readingColumn(width)
        case .code(let language, let text):
          CodeBlock(code: text, language: language.isEmpty ? nil : language, wrap: true)
        case .task(let text, let done):
          HStack(spacing: v.spacing2) {
            Image(systemName: done ? "checkmark.square.fill" : "square")
              .foregroundStyle(done ? v.colorPrimary[600] : v.colorContentMuted)
              .accessibilityLabel(done ? "Complete" : "Incomplete")
            paragraph(text, v)
          }
          .readingColumn(width)
        case .table(let rows):
          VStack(spacing: 0) {
            ForEach(rows.indices, id: \.self) { r in
              HStack(spacing: 0) {
                ForEach(rows[r].indices, id: \.self) { col in
                  Text(rows[r][col]).font(r == 0 ? v.labelMedium.font : v.bodyMedium.font)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(v.spacing15)
                    .border(v.colorBorder, width: v.strokeHairline)
                }
              }.background(r == 0 ? v.colorSurfaceMuted : Color.clear)
            }
          }
        }
      }
    }
    .font(v.bodyMedium.font).foregroundStyle(v.colorContent)
    .frame(maxWidth: .infinity, alignment: .leading)
    .textSelection(.enabled)
  }

  @ViewBuilder
  private func paragraph(_ text: String, _ v: ThemeVariables) -> some View {
    if reading != nil {
      let face = v.bodyLarge
      // Native shaping already spaces adjacent Han and Latin runs. Keep one
      // verbatim run for selection and avoid applying the spacing twice.
      Text(verbatim: text).font(face.font)
        .proseLineBox(face, lineHeight: face.size * v.readingLeading)
    } else {
      Text(text)
    }
  }
}

/// Supply aligned text lines. A missing side denotes a deletion or an insertion.
public struct DiffViewer: View {
  public enum Layout { case unified, split }
  public struct Row {
    public let old: String?
    public let new: String?
    public init(_ old: String?, _ new: String?) {
      self.old = old
      self.new = new
    }
  }
  private struct Pair {
    let row: Row
    let oldNumber: Int?
    let newNumber: Int?
  }
  @Environment(\.theme) private var theme
  private let pairs: [Pair]
  private let layout: Layout

  public init(_ rows: [Row], layout: Layout = .unified) {
    self.layout = layout
    var old = 0
    var new = 0
    pairs = rows.compactMap { row in
      guard row.old != nil || row.new != nil else { return nil }
      if row.old != nil { old += 1 }
      if row.new != nil { new += 1 }
      return Pair(
        row: row, oldNumber: row.old == nil ? nil : old, newNumber: row.new == nil ? nil : new)
    }
  }

  public var body: some View {
    let v = theme.vars
    VStack(spacing: 0) {
      ForEach(pairs.indices, id: \.self) { index in
        let pair = pairs[index]
        let row = pair.row
        if layout == .split {
          HStack(spacing: 0) {
            line(row.old, pair.oldNumber, row.old == row.new ? .neutral : .danger)
            Rectangle().fill(v.colorBorder).frame(width: v.strokeHairline)
            line(row.new, pair.newNumber, row.old == row.new ? .neutral : .success)
          }.fixedSize(horizontal: false, vertical: true)
        } else if row.old == row.new {
          line(row.new, pair.newNumber, .neutral)
        } else {
          if let old = row.old { line(old, pair.oldNumber, .danger) }
          if let new = row.new { line(new, pair.newNumber, .success) }
        }
      }
    }
    .font(v.codeFont(size: v.bodySmall.size))
    .textSelection(.enabled)
    .border(v.colorBorder, width: v.strokeHairline)
  }
  private func line(_ text: String?, _ number: Int?, _ tint: Tint) -> some View {
    let v = theme.vars
    let changed = text != nil && tint != .neutral
    return HStack(spacing: v.spacing2) {
      Text(number.map(String.init) ?? "").frame(minWidth: v.spacing5, alignment: .trailing)
        .foregroundStyle(v.colorContentMuted)
      Text(changed ? (tint == .danger ? "−" : "+") : " ").foregroundStyle(v.ramp(tint)[700])
      Text(text ?? " ").frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, v.spacing2).padding(.vertical, v.spacing1)
    .foregroundStyle(v.colorContent)
    .background(
      changed ? v.controlColor(.tinted, .surface, tint: tint, state: .normal) : v.colorSurface)
  }
}

public struct Timeline: View {
  public struct Item {
    public let time: String
    public let title: String
    public let tint: Tint
    public init(_ time: String, _ title: String, _ tint: Tint = .neutral) {
      self.time = time
      self.title = title
      self.tint = tint
    }
  }
  private let items: [Item]
  @Environment(\.theme) private var theme
  public init(_ items: [Item]) { self.items = items }
  public var body: some View {
    let v = theme.vars
    VStack(spacing: 0) {
      ForEach(items.indices, id: \.self) { i in
        let item = items[i]
        HStack(spacing: v.spacing3) {
          ZStack {
            Rectangle().fill(v.colorBorderStrong).frame(width: v.strokeHairline)
              .padding(.top, i == 0 ? v.spacing4 : 0).padding(
                .bottom, i == items.count - 1 ? v.spacing4 : 0)
            Circle().fill(v.ramp(item.tint)[600]).frame(width: v.spacing2, height: v.spacing2)
          }
          PlatformTypography.tabularText(item.time, face: v.bodySmall)
            .foregroundStyle(v.colorContentMuted)
          Text(item.title).font(v.labelMedium.font).foregroundStyle(v.colorContent)
        }
        .frame(maxWidth: .infinity, minHeight: v.spacing8, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityValue(item.tint.rawValue)
      }
    }
  }
}

public struct Sparkline: View {
  @Environment(\.theme) private var theme
  private let values: [Double]
  private let tint: Tint
  public init(_ values: [Double], tint: Tint = .primary) {
    self.values = values.filter(\.isFinite)
    self.tint = tint
  }
  public var body: some View {
    let v = theme.vars
    let low = values.min() ?? 0
    let high = values.max() ?? 0
    Canvas { context, size in
      var path = Path()
      for (i, n) in values.enumerated() {
        let x = size.width * CGFloat(i) / CGFloat(max(values.count - 1, 1))
        let y = size.height * (high == low ? 0.5 : CGFloat((high - n) / (high - low)))
        let point = CGPoint(x: x, y: y)
        if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
      }
      if values.count == 1 { path.addLine(to: CGPoint(x: size.width, y: size.height / 2)) }
      context.stroke(
        path, with: .color(v.ramp(tint)[600]),
        style: StrokeStyle(lineWidth: v.spacing05, lineCap: .round, lineJoin: .round))
    }
    .padding(v.spacing05)
    .frame(height: v.spacing8)
    .accessibilityElement()
    .accessibilityLabel("Trend")
    .accessibilityValue(values.map { String($0) }.joined(separator: ", "))
  }
}

public struct Stat: View {
  @Environment(\.theme) private var theme
  private let label: String
  private let value: String
  private let change: Double
  private let samples: [Double]
  public init(_ label: String, value: String, change: Double, samples: [Double] = []) {
    self.label = label
    self.value = value
    self.change = change
    self.samples = samples
  }
  public var body: some View {
    let v = theme.vars
    let tint: Tint = change == 0 ? .neutral : change > 0 ? .success : .danger
    let shape = RoundedRectangle(cornerRadius: v.radiusLarge, style: .circular)
    VStack(alignment: .leading, spacing: v.spacing2) {
      Text(label).font(v.labelSmall.font).foregroundStyle(v.colorContentMuted)
      HStack {
        PlatformTypography.tabularText(value, face: v.headlineSmall).foregroundStyle(v.colorContent)
        Spacer()
        let delta = (change == 0 ? "" : change > 0 ? "↑ " : "↓ ") + abs(change).formatted() + "%"
        PlatformTypography.tabularText(delta, face: v.labelSmall).foregroundStyle(v.ramp(tint)[700])
      }
      if !samples.isEmpty { Sparkline(samples, tint: tint) }
    }
    .padding(v.spacing3).background(shape.fill(v.colorSurface)).overlay(
      shape.strokeBorder(v.colorBorder, lineWidth: v.strokeHairline))
  }
}
