// Pure-Swift CommonMark + GFM parser with zero Foundation or external dependencies.

public enum MarkdownAlertKind: String, Equatable, Sendable {
  case note
  case tip
  case important
  case warning
  case caution
}

public enum MarkdownTableAlignment: Equatable, Sendable {
  case leading
  case center
  case trailing
}

public struct MarkdownListItem: Equatable, Sendable {
  public var checked: Bool?
  public var blocks: [MarkdownBlock]

  public init(checked: Bool? = nil, blocks: [MarkdownBlock]) {
    self.checked = checked
    self.blocks = blocks
  }
}

public struct MarkdownFootnote: Equatable, Sendable {
  public var id: String
  public var index: Int
  public var blocks: [MarkdownBlock]

  public init(id: String, index: Int, blocks: [MarkdownBlock]) {
    self.id = id
    self.index = index
    self.blocks = blocks
  }
}

public enum MarkdownBlock: Equatable, Sendable {
  case heading(level: Int, inlines: [MarkdownInline])
  case paragraph(inlines: [MarkdownInline])
  case codeBlock(language: String?, code: String)
  case blockQuote(alert: MarkdownAlertKind?, blocks: [MarkdownBlock])
  case unorderedList(items: [MarkdownListItem])
  case orderedList(start: Int, items: [MarkdownListItem])
  case table(
    headers: [[MarkdownInline]],
    alignments: [MarkdownTableAlignment],
    rows: [[[MarkdownInline]]]
  )
  case thematicBreak
}

public enum MarkdownInline: Equatable, Sendable {
  case text(String)
  case softBreak
  case hardBreak
  case code(String)
  case strong([MarkdownInline])
  case emphasis([MarkdownInline])
  case strikethrough([MarkdownInline])
  case link(label: [MarkdownInline], url: String?, title: String?)
  case image(alt: String, url: String?, title: String?)
  case footnoteRef(id: String, index: Int)
}

public struct MarkdownDocument: Equatable, Sendable {
  public var blocks: [MarkdownBlock]
  public var footnotes: [MarkdownFootnote]

  public init(blocks: [MarkdownBlock], footnotes: [MarkdownFootnote] = []) {
    self.blocks = blocks
    self.footnotes = footnotes
  }
}

public enum MarkdownParser {
  private struct LinkDef {
    let url: String
    let title: String?
  }

  private struct Context {
    var linkDefs: [String: LinkDef] = [:]
    var footnoteDefs: [String: [String]] = [:]
    var footnoteOrder: [String] = []
    var footnoteIndex: [String: Int] = [:]
  }

  private static let hardBreakSentinel: Character = "\u{E000}"

  private static let namedEntities: [String: String] = [
    "amp": "&",
    "lt": "<",
    "gt": ">",
    "quot": "\"",
    "apos": "'",
    "nbsp": "\u{00A0}",
    "mdash": "\u{2014}",
    "ndash": "\u{2013}",
    "hellip": "\u{2026}",
    "copy": "\u{00A9}",
    "reg": "\u{00AE}",
    "trade": "\u{2122}",
    "times": "\u{00D7}",
    "divide": "\u{00F7}",
    "plusmn": "\u{00B1}",
    "laquo": "\u{00AB}",
    "raquo": "\u{00BB}",
    "lsquo": "\u{2018}",
    "rsquo": "\u{2019}",
    "ldquo": "\u{201C}",
    "rdquo": "\u{201D}",
    "bull": "\u{2022}",
    "middot": "\u{00B7}",
    "deg": "\u{00B0}",
    "euro": "\u{20AC}",
    "pound": "\u{00A3}",
    "yen": "\u{00A5}",
    "cent": "\u{00A2}",
    "sect": "\u{00A7}",
    "para": "\u{00B6}",
    "larr": "\u{2190}",
    "rarr": "\u{2192}",
    "uarr": "\u{2191}",
    "darr": "\u{2193}",
  ]

  public static func parse(_ source: String) -> MarkdownDocument {
    let rawLines = splitLines(source)
    var ctx = Context()
    let bodyLines = extractDefinitions(rawLines, ctx: &ctx)
    let blocks = parseBlocks(bodyLines[...], ctx: &ctx)

    var footnotes: [MarkdownFootnote] = []
    var cursor = 0
    while cursor < ctx.footnoteOrder.count {
      let id = ctx.footnoteOrder[cursor]
      cursor += 1
      guard let defLines = ctx.footnoteDefs[id], let index = ctx.footnoteIndex[id] else {
        continue
      }
      let fnBlocks = parseBlocks(defLines[...], ctx: &ctx)
      footnotes.append(
        MarkdownFootnote(
          id: id,
          index: index,
          blocks: fnBlocks.isEmpty ? [.paragraph(inlines: [.text("")])] : fnBlocks
        )
      )
    }

    return MarkdownDocument(blocks: blocks, footnotes: footnotes)
  }

  public static func safeLinkURL(_ raw: String) -> String? {
    let trimmed = trimWhitespace(raw)
    guard !trimmed.isEmpty else { return nil }
    for scalar in trimmed.unicodeScalars where scalar.value < 0x20 || scalar.value == 0x7F {
      return nil
    }
    let lower = trimmed.lowercased()
    if lower.hasPrefix("http://") || lower.hasPrefix("https://") || lower.hasPrefix("mailto:") {
      return trimmed
    }
    return nil
  }

  public static func safeImageURL(_ raw: String) -> String? {
    let trimmed = trimWhitespace(raw)
    guard !trimmed.isEmpty else { return nil }
    for scalar in trimmed.unicodeScalars where scalar.value < 0x20 || scalar.value == 0x7F {
      return nil
    }
    let lower = trimmed.lowercased()
    if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
      return trimmed
    }
    return nil
  }

  // MARK: - String utilities (Foundation-free)

  private static func splitLines(_ source: String) -> [String] {
    var lines: [String] = []
    var current = ""
    let chars = Array(source)
    var i = 0
    while i < chars.count {
      let ch = chars[i]
      if ch == "\r\n" || ch == "\n" || ch == "\r" {
        lines.append(current)
        current = ""
      } else {
        current.append(ch)
      }
      i += 1
    }
    lines.append(current)
    return lines
  }

  private static func trimWhitespace(_ text: String) -> String {
    guard let first = text.firstIndex(where: { !$0.isWhitespace && !$0.isNewline }),
      let last = text.lastIndex(where: { !$0.isWhitespace && !$0.isNewline })
    else { return "" }
    return String(text[first...last])
  }

  private static func trimLeadingSpacesAndTabs(_ text: String) -> String {
    guard let first = text.firstIndex(where: { $0 != " " && $0 != "\t" }) else { return "" }
    return String(text[first...])
  }

  private static func trimTrailingSpaces(_ text: String) -> String {
    guard let last = text.lastIndex(where: { $0 != " " }) else { return "" }
    return String(text[...last])
  }

  private static func isBlank(_ line: String) -> Bool {
    line.allSatisfy { $0 == " " || $0 == "\t" || $0 == "\r" }
  }

  private static func normalizeRefLabel(_ raw: String) -> String {
    var out = ""
    var inSpace = false
    for ch in trimWhitespace(raw) {
      if ch.isWhitespace || ch.isNewline {
        if !inSpace {
          out.append(" ")
          inSpace = true
        }
      } else {
        out.append(ch)
        inSpace = false
      }
    }
    return out.lowercased()
  }

  private static func isASCIIPunctuation(_ ch: Character) -> Bool {
    "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~".contains(ch)
  }

  private static func unescapeBackslashes(_ text: String) -> String {
    let chars = Array(text)
    var out = ""
    var i = 0
    while i < chars.count {
      if chars[i] == "\\", i + 1 < chars.count, isASCIIPunctuation(chars[i + 1]) {
        out.append(chars[i + 1])
        i += 2
      } else {
        out.append(chars[i])
        i += 1
      }
    }
    return out
  }

  // MARK: - Pass 1: Definitions

  private static func extractDefinitions(_ lines: [String], ctx: inout Context) -> [String] {
    var out: [String] = []
    var activeFence: (marker: Character, length: Int)?
    var i = 0

    while i < lines.count {
      let line = lines[i]

      if let fence = activeFence {
        out.append(line)
        if isFenceClose(line, marker: fence.marker, minLength: fence.length) {
          activeFence = nil
        }
        i += 1
        continue
      }

      if let fence = parseFenceOpen(line) {
        activeFence = (fence.marker, fence.length)
        out.append(line)
        i += 1
        continue
      }

      if let fnStart = parseFootnoteDefStart(line) {
        let key = normalizeRefLabel(fnStart.id)
        var defLines: [String] = [fnStart.rest]
        i += 1
        while i < lines.count {
          let next = lines[i]
          if isBlank(next) {
            var look = i + 1
            while look < lines.count, isBlank(lines[look]) { look += 1 }
            if look < lines.count, leadingIndentWidth(lines[look]).spaces >= 4 {
              defLines.append("")
              i = look
              continue
            }
            break
          }
          let indent = leadingIndentWidth(next).spaces
          if indent >= 2 {
            defLines.append(stripLeadingSpaces(next, count: min(4, indent)))
            i += 1
            continue
          }
          break
        }
        if ctx.footnoteDefs[key] == nil {
          ctx.footnoteDefs[key] = defLines
        }
        continue
      }

      if let linkDef = parseLinkDefinition(lines, startIndex: i) {
        let key = normalizeRefLabel(linkDef.label)
        if !key.isEmpty, ctx.linkDefs[key] == nil {
          ctx.linkDefs[key] = LinkDef(url: linkDef.url, title: linkDef.title)
        }
        i = linkDef.nextIndex
        continue
      }

      out.append(line)
      i += 1
    }

    return out
  }

  private static func parseFootnoteDefStart(_ line: String) -> (id: String, rest: String)? {
    let trimmed = String(stripUpToThreeSpaces(line))
    guard trimmed.hasPrefix("[^") else { return nil }
    let chars = Array(trimmed)
    var closeIdx: Int?
    var i = 2
    while i + 1 < chars.count {
      if chars[i] == "]" && chars[i + 1] == ":" {
        closeIdx = i
        break
      }
      if chars[i].isWhitespace || chars[i] == "[" || chars[i] == "]" {
        return nil
      }
      i += 1
    }
    guard let closeIdx, closeIdx > 2 else { return nil }
    let id = String(chars[2..<closeIdx])
    var restStart = closeIdx + 2
    if restStart < chars.count, chars[restStart] == " " || chars[restStart] == "\t" {
      restStart += 1
    }
    let rest = restStart < chars.count ? String(chars[restStart...]) : ""
    return (id, rest)
  }

  private static func parseLinkDefinition(
    _ lines: [String], startIndex: Int
  ) -> (label: String, url: String, title: String?, nextIndex: Int)? {
    let line = String(stripUpToThreeSpaces(lines[startIndex]))
    guard line.hasPrefix("["), !line.hasPrefix("[^") else { return nil }
    let chars = Array(line)
    var closeBracket: Int?
    var idx = 1
    while idx < chars.count {
      if chars[idx] == "\\" {
        idx += 2
        continue
      }
      if chars[idx] == "[" { return nil }
      if chars[idx] == "]" {
        closeBracket = idx
        break
      }
      idx += 1
    }
    guard let closeBracket, closeBracket > 1, closeBracket + 1 < chars.count,
      chars[closeBracket + 1] == ":"
    else { return nil }

    let label = String(chars[1..<closeBracket])
    guard !trimWhitespace(label).isEmpty else { return nil }

    var rest =
      closeBracket + 2 < chars.count
      ? trimWhitespace(String(chars[(closeBracket + 2)...])) : ""
    var nextIndex = startIndex + 1

    if rest.isEmpty, nextIndex < lines.count {
      rest = trimWhitespace(lines[nextIndex])
      nextIndex += 1
    }
    guard !rest.isEmpty else { return nil }

    let restChars = Array(rest)
    var url = ""
    var cursor = 0
    if restChars[0] == "<" {
      cursor = 1
      while cursor < restChars.count, restChars[cursor] != ">" {
        url.append(restChars[cursor])
        cursor += 1
      }
      guard cursor < restChars.count, restChars[cursor] == ">" else { return nil }
      cursor += 1
    } else {
      while cursor < restChars.count, !restChars[cursor].isWhitespace {
        url.append(restChars[cursor])
        cursor += 1
      }
    }
    guard !url.isEmpty else { return nil }

    var title: String?
    let afterUrl = cursor < restChars.count ? trimWhitespace(String(restChars[cursor...])) : ""
    if !afterUrl.isEmpty {
      guard let parsed = parseTitleLiteral(afterUrl) else { return nil }
      title = parsed
    } else if nextIndex < lines.count {
      let candidate = trimWhitespace(lines[nextIndex])
      if let parsed = parseTitleLiteral(candidate) {
        title = parsed
        nextIndex += 1
      }
    }

    return (label, url, title, nextIndex)
  }

  private static func parseTitleLiteral(_ raw: String) -> String? {
    let chars = Array(raw)
    guard chars.count >= 2 else { return nil }
    let open = chars[0]
    let close: Character
    switch open {
    case "\"", "'": close = open
    case "(": close = ")"
    default: return nil
    }
    guard chars[chars.count - 1] == close else { return nil }
    return unescapeBackslashes(String(chars[1..<(chars.count - 1)]))
  }

  // MARK: - Pass 2: Blocks

  private static func parseBlocks(
    _ slice: ArraySlice<String>, ctx: inout Context
  ) -> [MarkdownBlock] {
    var blocks: [MarkdownBlock] = []
    var index = slice.startIndex
    let end = slice.endIndex

    while index < end {
      let line = slice[index]

      if isBlank(line) {
        index += 1
        continue
      }

      // 1. Fenced code block (``` or ~~~, tolerant of unclosed streaming fences)
      if let fence = parseFenceOpen(line) {
        let language =
          fence.info
          .split(whereSeparator: { $0.isWhitespace })
          .first
          .map(String.init)
        index += 1
        var codeLines: [String] = []
        while index < end {
          let candidate = slice[index]
          if isFenceClose(candidate, marker: fence.marker, minLength: fence.length) {
            index += 1
            break
          }
          codeLines.append(candidate)
          index += 1
        }
        blocks.append(.codeBlock(language: language, code: codeLines.joined(separator: "\n")))
        continue
      }

      // 2. Indented code block (4 spaces or tab)
      if leadingIndentWidth(line).spaces >= 4 {
        var codeLines: [String] = []
        while index < end {
          let candidate = slice[index]
          if isBlank(candidate) {
            codeLines.append("")
            index += 1
            continue
          }
          if leadingIndentWidth(candidate).spaces >= 4 {
            codeLines.append(stripLeadingSpaces(candidate, count: 4))
            index += 1
            continue
          }
          break
        }
        while let last = codeLines.last, isBlank(last) {
          codeLines.removeLast()
        }
        blocks.append(.codeBlock(language: nil, code: codeLines.joined(separator: "\n")))
        continue
      }

      // 3. ATX heading (# .. ######)
      if let heading = parseATXHeading(line) {
        blocks.append(
          .heading(level: heading.level, inlines: parseInlines(heading.content, ctx: &ctx))
        )
        index += 1
        continue
      }

      // 4. Thematic break (---, ***, ___)
      if isThematicBreak(line) {
        blocks.append(.thematicBreak)
        index += 1
        continue
      }

      // 5. Blockquote (> ...) + GitHub Alerts
      if let firstQuote = stripBlockQuoteLine(line) {
        var quoteLines: [String] = [firstQuote]
        index += 1
        while index < end, let nextQuote = stripBlockQuoteLine(slice[index]) {
          quoteLines.append(nextQuote)
          index += 1
        }
        var alert: MarkdownAlertKind?
        if !quoteLines.isEmpty, let detected = parseAlertHeader(quoteLines[0]) {
          alert = detected
          quoteLines.removeFirst()
        }
        blocks.append(.blockQuote(alert: alert, blocks: parseBlocks(quoteLines[...], ctx: &ctx)))
        continue
      }

      // 6. GFM table (header + alignment delimiter row with 1+ dashes)
      if index + 1 < end,
        line.contains("|"),
        let alignments = parseTableDelimiterRow(slice[index + 1])
      {
        let headerCells = splitTableRow(line, columnCount: alignments.count)
        index += 2
        var bodyRows: [[[MarkdownInline]]] = []
        while index < end {
          let rowLine = slice[index]
          let trimmedRow = trimWhitespace(rowLine)
          if trimmedRow.isEmpty || !trimmedRow.contains("|") || isNonTableBlockStarter(rowLine) {
            break
          }
          let cells = splitTableRow(rowLine, columnCount: alignments.count)
          bodyRows.append(cells.map { parseInlines($0, ctx: &ctx) })
          index += 1
        }
        blocks.append(
          .table(
            headers: headerCells.map { parseInlines($0, ctx: &ctx) },
            alignments: alignments,
            rows: bodyRows
          )
        )
        continue
      }

      // 6b. Compatibility pipe-bordered rows without delimiter (|A|B|\n|1|2|)
      if index + 1 < end,
        isPipeBorderedRow(line),
        isPipeBorderedRow(slice[index + 1])
      {
        let headerCells = splitRawTableCells(trimWhitespace(line)).map(trimWhitespace)
        let colCount = headerCells.count
        let alignments = Array(repeating: MarkdownTableAlignment.leading, count: colCount)
        index += 1
        var bodyRows: [[[MarkdownInline]]] = []
        while index < end, isPipeBorderedRow(slice[index]) {
          let cells = splitTableRow(slice[index], columnCount: colCount)
          bodyRows.append(cells.map { parseInlines($0, ctx: &ctx) })
          index += 1
        }
        blocks.append(
          .table(
            headers: headerCells.map { parseInlines($0, ctx: &ctx) },
            alignments: alignments,
            rows: bodyRows
          )
        )
        continue
      }

      // 7. Lists
      if let marker = parseListMarker(line) {
        let parsed = parseList(slice, from: index, firstMarker: marker, ctx: &ctx)
        blocks.append(parsed.block)
        index = parsed.nextIndex
        continue
      }

      // 8. Setext heading
      if index + 1 < end, let level = parseSetextUnderline(slice[index + 1]) {
        blocks.append(
          .heading(level: level, inlines: parseInlines(trimWhitespace(line), ctx: &ctx))
        )
        index += 2
        continue
      }

      // 9. Paragraph
      var paragraphLines: [String] = [line]
      index += 1
      var promotedSetextLevel: Int?
      while index < end {
        let next = slice[index]
        if isBlank(next) { break }
        if let level = parseSetextUnderline(next) {
          promotedSetextLevel = level
          index += 1
          break
        }
        if isBlockStarter(slice, at: index) { break }
        paragraphLines.append(next)
        index += 1
      }
      if let level = promotedSetextLevel {
        let joined = paragraphLines.map(trimWhitespace).joined(separator: "\n")
        blocks.append(.heading(level: level, inlines: parseInlines(joined, ctx: &ctx)))
      } else {
        blocks.append(.paragraph(inlines: parseParagraphInlines(paragraphLines, ctx: &ctx)))
      }
    }

    return blocks
  }

  private static func isNonTableBlockStarter(_ line: String) -> Bool {
    parseFenceOpen(line) != nil
      || parseATXHeading(line) != nil
      || isThematicBreak(line)
      || stripBlockQuoteLine(line) != nil
      || parseListMarker(line) != nil
  }

  private static func isBlockStarter(_ slice: ArraySlice<String>, at index: Int) -> Bool {
    let line = slice[index]
    if isNonTableBlockStarter(line) {
      return true
    }
    if index + 1 < slice.endIndex {
      if line.contains("|"), parseTableDelimiterRow(slice[index + 1]) != nil {
        return true
      }
      if isPipeBorderedRow(line), isPipeBorderedRow(slice[index + 1]) {
        return true
      }
    }
    return false
  }

  private static func parseParagraphInlines(
    _ lines: [String], ctx: inout Context
  ) -> [MarkdownInline] {
    if lines.count == 1 {
      return parseInlines(trimLeadingSpacesAndTabs(lines[0]), ctx: &ctx)
    }
    var combined = ""
    for (idx, raw) in lines.enumerated() {
      var part = trimLeadingSpacesAndTabs(raw)
      if idx < lines.count - 1 {
        if part.hasSuffix("  ") {
          part = trimTrailingSpaces(part)
          combined.append(part)
          combined.append(hardBreakSentinel)
        } else if part.hasSuffix("\\") {
          part.removeLast()
          combined.append(part)
          combined.append(hardBreakSentinel)
        } else {
          combined.append(trimTrailingSpaces(part))
          combined.append("\n")
        }
      } else {
        combined.append(part)
      }
    }
    return parseInlines(combined, ctx: &ctx)
  }

  // MARK: - Block helpers

  private struct FenceOpen {
    let marker: Character
    let length: Int
    let info: String
  }

  private static func stripUpToThreeSpaces(_ line: String) -> Substring {
    var idx = line.startIndex
    var count = 0
    while idx < line.endIndex, count < 3, line[idx] == " " {
      idx = line.index(after: idx)
      count += 1
    }
    return line[idx...]
  }

  private static func leadingIndentWidth(_ line: String) -> (spaces: Int, index: String.Index) {
    var spaces = 0
    var idx = line.startIndex
    while idx < line.endIndex {
      if line[idx] == " " {
        spaces += 1
      } else if line[idx] == "\t" {
        spaces += 4 - (spaces % 4)
      } else {
        break
      }
      idx = line.index(after: idx)
    }
    return (spaces, idx)
  }

  private static func stripLeadingSpaces(_ line: String, count: Int) -> String {
    var idx = line.startIndex
    var remaining = count
    while idx < line.endIndex, remaining > 0 {
      if line[idx] == " " {
        remaining -= 1
      } else if line[idx] == "\t" {
        remaining -= min(4, remaining)
      } else {
        break
      }
      idx = line.index(after: idx)
    }
    return String(line[idx...])
  }

  private static func parseFenceOpen(_ line: String) -> FenceOpen? {
    let trimmed = stripUpToThreeSpaces(line)
    guard let first = trimmed.first, first == "`" || first == "~" else { return nil }
    let run = trimmed.prefix { $0 == first }
    guard run.count >= 3 else { return nil }
    let rest = trimmed.dropFirst(run.count)
    if first == "`", rest.contains("`") { return nil }
    return FenceOpen(marker: first, length: run.count, info: trimWhitespace(String(rest)))
  }

  private static func isFenceClose(_ line: String, marker: Character, minLength: Int) -> Bool {
    let trimmed = stripUpToThreeSpaces(line)
    guard trimmed.first == marker else { return false }
    let run = trimmed.prefix { $0 == marker }
    guard run.count >= minLength else { return false }
    return isBlank(String(trimmed.dropFirst(run.count)))
  }

  private static func parseATXHeading(_ line: String) -> (level: Int, content: String)? {
    let trimmed = stripUpToThreeSpaces(line)
    let hashes = trimmed.prefix { $0 == "#" }
    guard (1...6).contains(hashes.count) else { return nil }
    let rest = trimmed.dropFirst(hashes.count)
    guard rest.isEmpty || rest.first == " " || rest.first == "\t" else { return nil }
    var content = trimWhitespace(String(rest))
    // Strip optional closing ` ###` sequence when preceded by whitespace or alone.
    if !content.isEmpty {
      var endIdx = content.endIndex
      while endIdx > content.startIndex {
        let prev = content.index(before: endIdx)
        if content[prev] == "#" {
          endIdx = prev
        } else {
          break
        }
      }
      if endIdx < content.endIndex {
        if endIdx == content.startIndex {
          content = ""
        } else {
          let before = content[content.index(before: endIdx)]
          if before == " " || before == "\t" {
            content = trimWhitespace(String(content[..<endIdx]))
          }
        }
      }
    }
    return (hashes.count, content)
  }

  private static func parseSetextUnderline(_ line: String) -> Int? {
    let trimmed = trimWhitespace(String(stripUpToThreeSpaces(line)))
    guard trimmed.count >= 3 else { return nil }
    if trimmed.allSatisfy({ $0 == "=" }) { return 1 }
    if trimmed.allSatisfy({ $0 == "-" }) { return 2 }
    return nil
  }

  private static func isThematicBreak(_ line: String) -> Bool {
    let trimmed = stripUpToThreeSpaces(line)
    guard let first = trimmed.first, first == "-" || first == "*" || first == "_" else {
      return false
    }
    var count = 0
    for ch in trimmed {
      if ch == first {
        count += 1
      } else if ch != " " && ch != "\t" {
        return false
      }
    }
    return count >= 3
  }

  private static func stripBlockQuoteLine(_ line: String) -> String? {
    let trimmed = stripUpToThreeSpaces(line)
    guard trimmed.first == ">" else { return nil }
    var after = trimmed.dropFirst()
    if after.first == " " {
      after = after.dropFirst()
    }
    return String(after)
  }

  private static func parseAlertHeader(_ line: String) -> MarkdownAlertKind? {
    let trimmed = trimWhitespace(line)
    guard trimmed.hasPrefix("[!"), trimmed.hasSuffix("]"), trimmed.count > 3 else { return nil }
    let inner = String(trimmed.dropFirst(2).dropLast()).lowercased()
    return MarkdownAlertKind(rawValue: inner)
  }

  // MARK: - Lists

  private struct ListMarker {
    let ordered: Bool
    let delim: Character
    let number: Int
    let indent: Int
    let contentIndent: Int
    let checked: Bool?
    let rest: String
  }

  private static func parseListMarker(_ line: String) -> ListMarker? {
    if isThematicBreak(line) { return nil }
    let (indent, start) = leadingIndentWidth(line)
    let rest = line[start...]
    guard let first = rest.first else { return nil }

    if first == "-" || first == "*" || first == "+" {
      let after = rest.dropFirst()
      guard after.first == " " || after.first == "\t" else { return nil }
      let spaceCount = after.prefix { $0 == " " || $0 == "\t" }.count
      let body = String(after.dropFirst(spaceCount))
      let (checked, cleaned) = extractTaskPrefix(body)
      return ListMarker(
        ordered: false,
        delim: first,
        number: 1,
        indent: indent,
        contentIndent: indent + 1 + max(spaceCount, 1),
        checked: checked,
        rest: cleaned
      )
    }

    if first.isNumber && first.isASCII {
      let digits = rest.prefix { $0.isNumber && $0.isASCII }
      guard (1...9).contains(digits.count), let number = Int(digits) else { return nil }
      let afterDigits = rest.dropFirst(digits.count)
      guard let punct = afterDigits.first, punct == "." || punct == ")" else { return nil }
      let afterPunct = afterDigits.dropFirst()
      guard afterPunct.first == " " || afterPunct.first == "\t" else { return nil }
      let spaceCount = afterPunct.prefix { $0 == " " || $0 == "\t" }.count
      let body = String(afterPunct.dropFirst(spaceCount))
      let (checked, cleaned) = extractTaskPrefix(body)
      return ListMarker(
        ordered: true,
        delim: punct,
        number: number,
        indent: indent,
        contentIndent: indent + digits.count + 1 + max(spaceCount, 1),
        checked: checked,
        rest: cleaned
      )
    }

    return nil
  }

  private static func extractTaskPrefix(_ text: String) -> (Bool?, String) {
    guard text.count >= 3, text.hasPrefix("[") else { return (nil, text) }
    let chars = Array(text.prefix(4))
    guard chars.count >= 3, chars[2] == "]" else { return (nil, text) }
    if chars.count == 4, chars[3] != " " && chars[3] != "\t" { return (nil, text) }
    let checked: Bool
    switch chars[1] {
    case " ": checked = false
    case "x", "X": checked = true
    default: return (nil, text)
    }
    let remaining = trimLeadingSpacesAndTabs(String(text.dropFirst(min(text.count, 4))))
    return (checked, remaining)
  }

  private static func parseList(
    _ slice: ArraySlice<String>,
    from startIndex: Int,
    firstMarker: ListMarker,
    ctx: inout Context
  ) -> (block: MarkdownBlock, nextIndex: Int) {
    var items: [MarkdownListItem] = []
    var index = startIndex
    let end = slice.endIndex
    let baseIndent = firstMarker.indent

    func sameListKind(_ m: ListMarker) -> Bool {
      m.ordered == firstMarker.ordered && (!m.ordered || m.delim == firstMarker.delim)
    }

    while index < end {
      let line = slice[index]
      if isBlank(line) {
        var look = index + 1
        while look < end, isBlank(slice[look]) { look += 1 }
        if look < end,
          let nextMarker = parseListMarker(slice[look]),
          abs(nextMarker.indent - baseIndent) <= 1,
          sameListKind(nextMarker)
        {
          index = look
          continue
        }
        break
      }

      guard let marker = parseListMarker(line),
        abs(marker.indent - baseIndent) <= 1,
        sameListKind(marker)
      else {
        break
      }

      var itemLines: [String] = [marker.rest]
      index += 1
      while index < end {
        let subLine = slice[index]
        if isBlank(subLine) {
          var look = index + 1
          while look < end, isBlank(slice[look]) { look += 1 }
          if look < end, leadingIndentWidth(slice[look]).spaces >= marker.contentIndent {
            itemLines.append("")
            index = look
            continue
          }
          break
        }
        let (subSpaces, subStart) = leadingIndentWidth(subLine)
        if let subMarker = parseListMarker(subLine) {
          if subMarker.indent > baseIndent + 1 {
            let dropCount = min(subSpaces, marker.contentIndent)
            itemLines.append(stripLeadingSpaces(subLine, count: dropCount))
            index += 1
            continue
          }
          break
        }
        if subSpaces >= marker.contentIndent {
          itemLines.append(stripLeadingSpaces(subLine, count: marker.contentIndent))
          index += 1
          continue
        }
        if isBlockStarter(slice, at: index) {
          break
        }
        itemLines.append(String(subLine[subStart...]))
        index += 1
      }

      let itemBlocks = parseBlocks(itemLines[...], ctx: &ctx)
      items.append(
        MarkdownListItem(
          checked: marker.checked,
          blocks: itemBlocks.isEmpty ? [.paragraph(inlines: [.text("")])] : itemBlocks
        )
      )
    }

    if firstMarker.ordered {
      return (.orderedList(start: firstMarker.number, items: items), index)
    }
    return (.unorderedList(items: items), index)
  }

  // MARK: - Tables

  private static func parseTableDelimiterRow(_ line: String) -> [MarkdownTableAlignment]? {
    let trimmed = trimWhitespace(line)
    guard trimmed.contains("|"), trimmed.contains("-") else { return nil }
    let rawCells = splitRawTableCells(trimmed)
    guard !rawCells.isEmpty else { return nil }
    var alignments: [MarkdownTableAlignment] = []
    for rawCell in rawCells {
      let cell = trimWhitespace(rawCell)
      let leftColon = cell.hasPrefix(":")
      let rightColon = cell.hasSuffix(":")
      var core = cell[...]
      while core.first == ":" { core = core.dropFirst() }
      while core.last == ":" { core = core.dropLast() }
      // GFM allows 1+ dashes per column (e.g. `|-|`, `| :- | -: |`)
      guard !core.isEmpty, core.allSatisfy({ $0 == "-" }) else { return nil }
      switch (leftColon, rightColon) {
      case (true, true): alignments.append(.center)
      case (false, true): alignments.append(.trailing)
      default: alignments.append(.leading)
      }
    }
    return alignments
  }

  private static func isPipeBorderedRow(_ line: String) -> Bool {
    let trimmed = trimWhitespace(line)
    return trimmed.count >= 2 && trimmed.hasPrefix("|") && trimmed.hasSuffix("|")
  }

  private static func splitTableRow(_ line: String, columnCount: Int) -> [String] {
    var cells = splitRawTableCells(trimWhitespace(line)).map(trimWhitespace)
    if cells.count < columnCount {
      cells.append(contentsOf: Array(repeating: "", count: columnCount - cells.count))
    } else if cells.count > columnCount {
      cells = Array(cells.prefix(columnCount))
    }
    return cells
  }

  private static func splitRawTableCells(_ trimmed: String) -> [String] {
    var slice = trimmed[...]
    if slice.first == "|" { slice = slice.dropFirst() }
    if slice.last == "|", !slice.hasSuffix("\\|") { slice = slice.dropLast() }

    var cells: [String] = []
    var current = ""
    var idx = slice.startIndex
    var inCode = false
    while idx < slice.endIndex {
      let ch = slice[idx]
      if ch == "\\" {
        let next = slice.index(after: idx)
        if next < slice.endIndex, slice[next] == "|" {
          current.append("|")
          idx = slice.index(after: next)
          continue
        }
      }
      if ch == "`" {
        inCode.toggle()
        current.append(ch)
      } else if ch == "|", !inCode {
        cells.append(current)
        current = ""
      } else {
        current.append(ch)
      }
      idx = slice.index(after: idx)
    }
    cells.append(current)
    return cells
  }

  // MARK: - Pass 3: Inlines (CommonMark delimiter stack + GFM)

  private enum InlineToken {
    case inline(MarkdownInline)
    case delim(marker: Character, count: Int, origCount: Int, canOpen: Bool, canClose: Bool)
  }

  private static func parseInlines(
    _ input: String, ctx: inout Context, insideLink: Bool = false
  ) -> [MarkdownInline] {
    let chars = Array(input)
    let len = chars.count
    var tokens: [InlineToken] = []
    var buffer = ""
    var i = 0

    func flush() {
      if !buffer.isEmpty {
        tokens.append(.inline(.text(buffer)))
        buffer = ""
      }
    }

    while i < len {
      let ch = chars[i]

      if ch == hardBreakSentinel {
        flush()
        tokens.append(.inline(.hardBreak))
        i += 1
        continue
      }

      if ch == "\n" {
        flush()
        tokens.append(.inline(.softBreak))
        i += 1
        continue
      }

      // Backslash escape for ASCII punctuation
      if ch == "\\", i + 1 < len, isASCIIPunctuation(chars[i + 1]) {
        buffer.append(chars[i + 1])
        i += 2
        continue
      }

      // Inline code span
      if ch == "`" {
        var tickLen = 0
        while i + tickLen < len, chars[i + tickLen] == "`" { tickLen += 1 }
        if let closeIdx = findClosingBackticks(chars, from: i + tickLen, length: tickLen) {
          flush()
          var literalChars = Array(chars[(i + tickLen)..<closeIdx])
          for idx in literalChars.indices
          where literalChars[idx] == "\n" || literalChars[idx] == hardBreakSentinel {
            literalChars[idx] = " "
          }
          var literal = String(literalChars)
          if literal.count >= 2, literal.first == " ", literal.last == " ",
            !literal.allSatisfy({ $0 == " " })
          {
            literal = String(literal.dropFirst().dropLast())
          }
          tokens.append(.inline(.code(literal)))
          i = closeIdx + tickLen
          continue
        }
        buffer.append(contentsOf: repeatElement("`", count: tickLen))
        i += tickLen
        continue
      }

      // <br> / <br/> or angle-bracket autolink
      if ch == "<" {
        if let brEnd = matchBRTag(chars, at: i) {
          flush()
          tokens.append(.inline(.hardBreak))
          i = brEnd
          continue
        }
        if !insideLink, let auto = parseAngleAutolink(chars, from: i) {
          flush()
          tokens.append(.inline(.link(label: [.text(auto.display)], url: auto.url, title: nil)))
          i = auto.nextIndex
          continue
        }
      }

      // HTML entities
      if ch == "&", let ent = decodeEntity(chars, at: i) {
        buffer.append(ent.value)
        i = ent.nextIndex
        continue
      }

      // Image ![alt](url) or ![alt][ref]
      if ch == "!", i + 1 < len, chars[i + 1] == "[",
        let parsed = parseLinkOrRef(chars, bracketStart: i + 1, ctx: ctx)
      {
        flush()
        let altInlines = parseInlines(parsed.labelRaw, ctx: &ctx, insideLink: true)
        let alt = plainText(from: altInlines)
        tokens.append(
          .inline(
            .image(alt: alt, url: safeImageURL(parsed.destination), title: parsed.title)
          )
        )
        i = parsed.nextIndex
        continue
      }

      // Footnote reference [^id] or link [label](url) / [label][ref]
      if ch == "[" {
        if i + 1 < len, chars[i + 1] == "^",
          let fnRef = parseFootnoteRef(chars, at: i, ctx: &ctx)
        {
          flush()
          tokens.append(.inline(.footnoteRef(id: fnRef.id, index: fnRef.index)))
          i = fnRef.nextIndex
          continue
        }
        if !insideLink, let parsed = parseLinkOrRef(chars, bracketStart: i, ctx: ctx) {
          flush()
          let label = parseInlines(parsed.labelRaw, ctx: &ctx, insideLink: true)
          tokens.append(
            .inline(
              .link(label: label, url: safeLinkURL(parsed.destination), title: parsed.title)
            )
          )
          i = parsed.nextIndex
          continue
        }
      }

      // Delimiter runs (*, _, ~)
      if ch == "*" || ch == "_" || ch == "~" {
        var runLen = 0
        while i + runLen < len, chars[i + runLen] == ch { runLen += 1 }
        let prev: Character = i > 0 ? chars[i - 1] : " "
        let next: Character = i + runLen < len ? chars[i + runLen] : " "

        if ch == "~" {
          if runLen == 2 {
            flush()
            let (canOpen, canClose) = delimiterFlanking(marker: ch, prev: prev, next: next)
            tokens.append(
              .delim(
                marker: ch, count: runLen, origCount: runLen, canOpen: canOpen, canClose: canClose)
            )
            i += runLen
            continue
          }
          buffer.append(contentsOf: repeatElement("~", count: runLen))
          i += runLen
          continue
        }

        let (canOpen, canClose) = delimiterFlanking(marker: ch, prev: prev, next: next)
        if canOpen || canClose {
          flush()
          tokens.append(
            .delim(
              marker: ch, count: runLen, origCount: runLen, canOpen: canOpen, canClose: canClose)
          )
        } else {
          buffer.append(contentsOf: repeatElement(ch, count: runLen))
        }
        i += runLen
        continue
      }

      // GFM bare URL / email autolink
      if !insideLink, let bare = tryParseBareAutolink(chars, at: i) {
        flush()
        tokens.append(.inline(.link(label: [.text(bare.display)], url: bare.url, title: nil)))
        i = bare.nextIndex
        continue
      }

      buffer.append(ch)
      i += 1
    }

    flush()
    return resolveDelimiters(tokens)
  }

  private static func delimiterFlanking(
    marker: Character, prev: Character, next: Character
  ) -> (canOpen: Bool, canClose: Bool) {
    let prevWs = prev.isWhitespace || prev.isNewline || prev == hardBreakSentinel
    let nextWs = next.isWhitespace || next.isNewline || next == hardBreakSentinel
    let prevPunct = prev.isPunctuation || prev.isSymbol
    let nextPunct = next.isPunctuation || next.isSymbol

    let leftFlanking = !nextWs && (!nextPunct || prevWs || prevPunct)
    let rightFlanking = !prevWs && (!prevPunct || nextWs || nextPunct)

    if marker == "_" {
      return (
        leftFlanking && (!rightFlanking || prevPunct),
        rightFlanking && (!leftFlanking || nextPunct)
      )
    }
    return (leftFlanking, rightFlanking)
  }

  private static func resolveDelimiters(_ initial: [InlineToken]) -> [MarkdownInline] {
    var list = initial
    var closerIdx = 0

    while closerIdx < list.count {
      guard case .delim(let marker, let closerCount, let closerOrig, let closerOpens, let closerCloses) = list[closerIdx],
        closerCloses, closerCount > 0
      else {
        closerIdx += 1
        continue
      }

      var openerIdx: Int?
      var j = closerIdx - 1
      while j >= 0 {
        if case .delim(let oMarker, let oCount, let oOrig, let oOpens, let oCloses) = list[j],
          oOpens, oCount > 0, oMarker == marker
        {
          if (closerOpens || oCloses) && closerOrig % 3 != 0 && (oOrig + closerOrig) % 3 == 0 {
            j -= 1
            continue
          }
          openerIdx = j
          break
        }
        j -= 1
      }

      guard let openerIdx,
        case .delim(_, let openerCount, let openerOrig, let openerOpens, let openerCloses) = list[openerIdx]
      else {
        closerIdx += 1
        continue
      }

      let useCount = marker == "~" ? 2 : (openerCount >= 2 && closerCount >= 2 ? 2 : 1)
      let innerTokens = Array(list[(openerIdx + 1)..<closerIdx])
      let innerInlines = tokensToInlines(innerTokens)

      let wrapped: MarkdownInline
      if marker == "~" {
        wrapped = .strikethrough(innerInlines)
      } else if useCount == 2 {
        wrapped = .strong(innerInlines)
      } else {
        wrapped = .emphasis(innerInlines)
      }

      let newOpenerCount = openerCount - useCount
      let newCloserCount = closerCount - useCount

      var replacement: [InlineToken] = []
      if newOpenerCount > 0 {
        replacement.append(
          .delim(
            marker: marker, count: newOpenerCount, origCount: openerOrig,
            canOpen: openerOpens, canClose: openerCloses)
        )
      }
      replacement.append(.inline(wrapped))
      if newCloserCount > 0 {
        replacement.append(
          .delim(
            marker: marker, count: newCloserCount, origCount: closerOrig,
            canOpen: closerOpens, canClose: closerCloses)
        )
      }

      list.replaceSubrange(openerIdx...closerIdx, with: replacement)
      closerIdx = openerIdx + (newOpenerCount > 0 ? 2 : 1)
    }

    return tokensToInlines(list)
  }

  private static func tokensToInlines(_ tokens: [InlineToken]) -> [MarkdownInline] {
    var out: [MarkdownInline] = []
    for token in tokens {
      let node: MarkdownInline
      switch token {
      case .inline(let inline):
        node = inline
      case .delim(let marker, let count, _, _, _):
        guard count > 0 else { continue }
        node = .text(String(repeating: marker, count: count))
      }
      if case .text(let next) = node {
        if next.isEmpty { continue }
        if case .text(let prev)? = out.last {
          out[out.count - 1] = .text(prev + next)
        } else {
          out.append(node)
        }
      } else {
        out.append(node)
      }
    }
    return out
  }

  private static func findClosingBackticks(
    _ chars: [Character], from start: Int, length: Int
  ) -> Int? {
    var i = start
    while i < chars.count {
      if chars[i] == "`" {
        var run = 0
        while i + run < chars.count, chars[i + run] == "`" { run += 1 }
        if run == length { return i }
        i += run
      } else {
        i += 1
      }
    }
    return nil
  }

  private static func skipInlineCode(_ chars: [Character], at index: Int) -> Int? {
    var tickLen = 0
    while index + tickLen < chars.count, chars[index + tickLen] == "`" { tickLen += 1 }
    guard let close = findClosingBackticks(chars, from: index + tickLen, length: tickLen) else {
      return nil
    }
    return close + tickLen
  }

  private static func matchBRTag(_ chars: [Character], at start: Int) -> Int? {
    guard start + 3 < chars.count, chars[start] == "<" else { return nil }
    let b = chars[start + 1]
    let r = chars[start + 2]
    guard (b == "b" || b == "B") && (r == "r" || r == "R") else { return nil }
    var i = start + 3
    while i < chars.count, chars[i] == " " || chars[i] == "\t" { i += 1 }
    if i < chars.count, chars[i] == "/" { i += 1 }
    guard i < chars.count, chars[i] == ">" else { return nil }
    return i + 1
  }

  private static func decodeEntity(
    _ chars: [Character], at start: Int
  ) -> (value: String, nextIndex: Int)? {
    var semi: Int?
    let limit = min(chars.count, start + 13)
    var i = start + 2
    while i < limit {
      if chars[i] == ";" {
        semi = i
        break
      }
      if chars[i] == "&" || chars[i].isWhitespace { return nil }
      i += 1
    }
    guard let semi else { return nil }
    let body = String(chars[(start + 1)..<semi])
    if body.hasPrefix("#x") || body.hasPrefix("#X") {
      let hex = String(body.dropFirst(2))
      guard (1...6).contains(hex.count), let cp = UInt32(hex, radix: 16) else { return nil }
      return (safeUnicodeScalar(cp), semi + 1)
    }
    if body.hasPrefix("#") {
      let dec = String(body.dropFirst())
      guard (1...7).contains(dec.count), let cp = UInt32(dec, radix: 10) else { return nil }
      return (safeUnicodeScalar(cp), semi + 1)
    }
    if let named = namedEntities[body.lowercased()] {
      return (named, semi + 1)
    }
    return nil
  }

  private static func safeUnicodeScalar(_ cp: UInt32) -> String {
    guard cp > 0, let scalar = UnicodeScalar(cp) else { return "\u{FFFD}" }
    return String(scalar)
  }

  private static func parseLinkOrRef(
    _ chars: [Character], bracketStart: Int, ctx: Context
  ) -> (labelRaw: String, destination: String, title: String?, nextIndex: Int)? {
    var depth = 0
    var i = bracketStart
    var labelEnd: Int?

    while i < chars.count {
      let ch = chars[i]
      if ch == "\\" {
        i += 2
        continue
      }
      if ch == "`", let skip = skipInlineCode(chars, at: i) {
        i = skip
        continue
      }
      if ch == "[" {
        depth += 1
      } else if ch == "]" {
        depth -= 1
        if depth == 0 {
          labelEnd = i
          break
        }
      }
      i += 1
    }
    guard let labelEnd else { return nil }
    let labelRaw = String(chars[(bracketStart + 1)..<labelEnd])

    // 1. Inline link [label](dest "title")
    if labelEnd + 1 < chars.count, chars[labelEnd + 1] == "(",
      let inline = parseInlineDestination(chars, from: labelEnd + 2)
    {
      return (labelRaw, inline.destination, inline.title, inline.nextIndex)
    }

    // 2. Full / collapsed reference [label][ref] or [label][]
    if labelEnd + 1 < chars.count, chars[labelEnd + 1] == "[" {
      var refEnd: Int?
      var j = labelEnd + 2
      while j < chars.count {
        if chars[j] == "\\" {
          j += 2
          continue
        }
        if chars[j] == "[" { break }
        if chars[j] == "]" {
          refEnd = j
          break
        }
        j += 1
      }
      if let refEnd {
        let refRaw = String(chars[(labelEnd + 2)..<refEnd])
        let key = normalizeRefLabel(refRaw.isEmpty ? labelRaw : refRaw)
        if let def = ctx.linkDefs[key] {
          return (labelRaw, def.url, def.title, refEnd + 1)
        }
      }
    }

    // 3. Shortcut reference [label]
    if labelEnd + 1 >= chars.count || chars[labelEnd + 1] != "[" {
      let key = normalizeRefLabel(labelRaw)
      if let def = ctx.linkDefs[key] {
        return (labelRaw, def.url, def.title, labelEnd + 1)
      }
    }

    return nil
  }

  private static func parseInlineDestination(
    _ chars: [Character], from start: Int
  ) -> (destination: String, title: String?, nextIndex: Int)? {
    var cursor = start
    let end = chars.count
    while cursor < end, chars[cursor] == " " || chars[cursor] == "\t" { cursor += 1 }
    guard cursor < end else { return nil }

    var destination = ""
    if chars[cursor] == "<" {
      cursor += 1
      while cursor < end, chars[cursor] != ">", chars[cursor] != "\n" {
        destination.append(chars[cursor])
        cursor += 1
      }
      guard cursor < end, chars[cursor] == ">" else { return nil }
      cursor += 1
    } else {
      var parenDepth = 0
      while cursor < end {
        let ch = chars[cursor]
        if ch == "\\", cursor + 1 < end {
          destination.append(chars[cursor + 1])
          cursor += 2
          continue
        }
        if ch.isWhitespace || ch.isNewline || ch == hardBreakSentinel { break }
        if ch == "(" {
          parenDepth += 1
          destination.append(ch)
        } else if ch == ")" {
          if parenDepth == 0 { break }
          parenDepth -= 1
          destination.append(ch)
        } else {
          destination.append(ch)
        }
        cursor += 1
      }
    }

    while cursor < end, chars[cursor] == " " || chars[cursor] == "\t" { cursor += 1 }

    var title: String?
    if cursor < end, chars[cursor] == "\"" || chars[cursor] == "'" {
      let quote = chars[cursor]
      cursor += 1
      var buf = ""
      while cursor < end, chars[cursor] != quote {
        if chars[cursor] == "\\", cursor + 1 < end {
          buf.append(chars[cursor + 1])
          cursor += 2
          continue
        }
        buf.append(chars[cursor])
        cursor += 1
      }
      guard cursor < end, chars[cursor] == quote else { return nil }
      title = buf
      cursor += 1
      while cursor < end, chars[cursor] == " " || chars[cursor] == "\t" { cursor += 1 }
    }

    guard cursor < end, chars[cursor] == ")" else { return nil }
    return (destination, title, cursor + 1)
  }

  private static func parseFootnoteRef(
    _ chars: [Character], at start: Int, ctx: inout Context
  ) -> (id: String, index: Int, nextIndex: Int)? {
    var i = start + 2
    while i < chars.count {
      if chars[i] == "]" {
        guard i > start + 2 else { return nil }
        let rawId = String(chars[(start + 2)..<i])
        let key = normalizeRefLabel(rawId)
        guard ctx.footnoteDefs[key] != nil else { return nil }
        let idx: Int
        if let existing = ctx.footnoteIndex[key] {
          idx = existing
        } else {
          idx = ctx.footnoteOrder.count + 1
          ctx.footnoteOrder.append(key)
          ctx.footnoteIndex[key] = idx
        }
        return (key, idx, i + 1)
      }
      if chars[i].isWhitespace || chars[i] == "[" { return nil }
      i += 1
    }
    return nil
  }

  private static func parseAngleAutolink(
    _ chars: [Character], from start: Int
  ) -> (display: String, url: String, nextIndex: Int)? {
    var cursor = start + 1
    var raw = ""
    while cursor < chars.count, chars[cursor] != ">", !chars[cursor].isWhitespace,
      !chars[cursor].isNewline
    {
      raw.append(chars[cursor])
      cursor += 1
    }
    guard cursor < chars.count, chars[cursor] == ">" else { return nil }
    if let url = safeLinkURL(raw) {
      return (raw, url, cursor + 1)
    }
    if isSimpleEmail(raw) {
      return (raw, "mailto:\(raw)", cursor + 1)
    }
    return nil
  }

  private static func tryParseBareAutolink(
    _ chars: [Character], at start: Int
  ) -> (display: String, url: String, nextIndex: Int)? {
    if start > 0 {
      let prev = chars[start - 1]
      if prev.isASCII && (prev.isLetter || prev.isNumber || prev == "_" || prev == "@" || prev == "/") {
        return nil
      }
    }

    // 1. Bare http://, https://, www.
    if hasPrefixASCII(chars, at: start, "https://")
      || hasPrefixASCII(chars, at: start, "http://")
      || hasPrefixASCII(chars, at: start, "www.")
    {
      var end = start
      while end < chars.count {
        let ch = chars[end]
        if ch.isWhitespace || ch.isNewline || ch == "<" || ch == ">" || ch == hardBreakSentinel {
          break
        }
        end += 1
      }
      let raw = trimAutolinkTrailing(String(chars[start..<end]))
      guard raw.count >= 8 else { return nil }
      let candidate = raw.lowercased().hasPrefix("www.") ? "https://\(raw)" : raw
      guard hasHostWithDot(candidate), let safe = safeLinkURL(candidate) else { return nil }
      return (raw, safe, start + raw.count)
    }

    // 2. Bare email address
    if isEmailLocalChar(chars[start]) {
      var cursor = start
      var atPos: Int?
      while cursor < chars.count {
        let ch = chars[cursor]
        if ch == "@" {
          if atPos != nil { return nil }
          atPos = cursor
          cursor += 1
          continue
        }
        if atPos == nil {
          if !isEmailLocalChar(ch) { break }
        } else {
          if !isEmailDomainChar(ch) { break }
        }
        cursor += 1
      }
      if let atPos, atPos > start, cursor > atPos + 3 {
        var raw = String(chars[start..<cursor])
        while let last = raw.last, "._+-".contains(last) { raw.removeLast() }
        if isSimpleEmail(raw) {
          return (raw, "mailto:\(raw)", start + raw.count)
        }
      }
    }

    return nil
  }

  private static func hasPrefixASCII(
    _ chars: [Character], at start: Int, _ prefix: String
  ) -> Bool {
    let target = Array(prefix)
    guard start + target.count <= chars.count else { return false }
    for idx in 0..<target.count {
      if chars[start + idx].lowercased() != String(target[idx]) { return false }
    }
    return true
  }

  private static func trimAutolinkTrailing(_ raw: String) -> String {
    var out = raw
    while let last = out.last {
      if ".,;:!?*_'~\"".contains(last) {
        out.removeLast()
        continue
      }
      if last == ")" {
        let opens = out.filter { $0 == "(" }.count
        let closes = out.filter { $0 == ")" }.count
        if closes > opens {
          out.removeLast()
          continue
        }
      }
      if last == "]" {
        let opens = out.filter { $0 == "[" }.count
        let closes = out.filter { $0 == "]" }.count
        if closes > opens {
          out.removeLast()
          continue
        }
      }
      break
    }
    return out
  }

  private static func hasHostWithDot(_ url: String) -> Bool {
    let lower = url.lowercased()
    let rest: Substring
    if lower.hasPrefix("https://") {
      rest = url.dropFirst(8)
    } else if lower.hasPrefix("http://") {
      rest = url.dropFirst(7)
    } else {
      return false
    }
    let host = rest.prefix { $0 != "/" && $0 != "?" && $0 != "#" }
    guard let dot = host.firstIndex(of: ".") else { return false }
    return dot > host.startIndex && host.index(after: dot) < host.endIndex
  }

  private static func isEmailLocalChar(_ ch: Character) -> Bool {
    ch.isASCII && (ch.isLetter || ch.isNumber || "._%+-".contains(ch))
  }

  private static func isEmailDomainChar(_ ch: Character) -> Bool {
    ch.isASCII && (ch.isLetter || ch.isNumber || ".-".contains(ch))
  }

  private static func isSimpleEmail(_ raw: String) -> Bool {
    let parts = raw.split(separator: "@", omittingEmptySubsequences: false)
    guard parts.count == 2, !parts[0].isEmpty, !parts[1].isEmpty else { return false }
    guard parts[0].allSatisfy(isEmailLocalChar) else { return false }
    let labels = parts[1].split(separator: ".", omittingEmptySubsequences: false)
    guard labels.count >= 2 else { return false }
    return labels.allSatisfy { !$0.isEmpty && $0.allSatisfy(isEmailDomainChar) }
  }

  private static func plainText(from inlines: [MarkdownInline]) -> String {
    inlines.map { inline in
      switch inline {
      case .text(let s), .code(let s): return s
      case .image(let alt, _, _): return alt
      case .softBreak, .hardBreak: return " "
      case .footnoteRef(_, let idx): return "[\(idx)]"
      case .strong(let inner), .emphasis(let inner), .strikethrough(let inner),
        .link(let inner, _, _):
        return plainText(from: inner)
      }
    }.joined()
  }
}
