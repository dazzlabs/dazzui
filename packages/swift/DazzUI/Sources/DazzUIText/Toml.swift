/// The flat subset of TOML Omarchy's files are written in, as Omarchy's shell
/// reads them (`shell/Commons/Color.qml`): `key = value` lines, a key under a
/// `[section]` named `section.key`, a value's quotes and a trailing `#`
/// comment dropped. Arrays, inline tables and multi-line strings are not read;
/// neither `colors.toml` nor `shell.toml` writes one.
///
/// This is the reference reading for the Rust and Dart packages, which carry
/// the same parser; a change here is a change there.
public enum TomlParser {
  /// Every `key = value` line, keyed by its dotted path (`section.key`).
  public static func parse(_ source: String) -> [String: String] {
    var values: [String: String] = [:]
    var section = ""

    for raw in source.split(whereSeparator: \.isNewline) {
      let line = raw.trimmedWhitespace[...]
      if line.isEmpty || line.hasPrefix("#") { continue }

      if line.hasPrefix("["), let close = line.dropFirst().firstIndex(of: "]") {
        let header = line[line.index(after: line.startIndex)..<close]
          .trimmedHorizontalWhitespace
        if !header.isEmpty {
          section = header
          continue
        }
      }

      guard let entry = parseEntry(line) else { continue }
      let key = section.isEmpty ? entry.key : "\(section).\(entry.key)"
      values[key] = entry.value
    }

    return values
  }

  private static func parseEntry(_ line: Substring) -> (key: String, value: String)? {
    var index = line.startIndex
    while index < line.endIndex, isKeyScalar(line[index]) {
      index = line.index(after: index)
    }
    guard index > line.startIndex else { return nil }
    let key = String(line[..<index])

    while index < line.endIndex, line[index].isWhitespace {
      index = line.index(after: index)
    }
    guard index < line.endIndex, line[index] == "=" else { return nil }
    index = line.index(after: index)

    while index < line.endIndex, line[index].isWhitespace {
      index = line.index(after: index)
    }

    let rest = line[index...]
    if let quote = rest.first, quote == "\"" || quote == "'" {
      let afterQuote = rest.dropFirst()
      if let closing = afterQuote.firstIndex(of: quote) {
        return (key, String(afterQuote[..<closing]))
      }
    }

    let unquoted = rest.prefix { $0 != "#" }
    return (key, unquoted.trimmedHorizontalWhitespace)
  }

  private static func isKeyScalar(_ ch: Character) -> Bool {
    ch.isASCII && (ch.isLetter || ch.isNumber || ch == "_" || ch == "-")
  }
}

/// A parsed TOML document with typed readers over its flat string table.
///
/// Every value is read as the string the file wrote; a typed reader returns
/// `nil` for a missing key and for one it cannot parse, so a file that adds a
/// field in a new shape is ignored rather than refused.
public struct TomlTable: Equatable, Sendable {
  public var values: [String: String]

  public init(_ source: String) {
    values = TomlParser.parse(source)
  }

  public init(values: [String: String]) {
    self.values = values
  }

  public subscript(key: String) -> String? {
    values[key]
  }

  public func string(_ key: String) -> String? {
    values[key]
  }

  /// An integer, read in any of TOML's integer shapes (`1_000`, `0x1F`).
  public func int(_ key: String) -> Int? {
    guard var raw = values[key]?.trimmedHorizontalWhitespace else { return nil }
    if raw.hasPrefix("0x"), let value = Int(raw.dropFirst(2), radix: 16) { return value }
    if raw.hasPrefix("0o"), let value = Int(raw.dropFirst(2), radix: 8) { return value }
    if raw.hasPrefix("0b"), let value = Int(raw.dropFirst(2), radix: 2) { return value }
    if raw.hasSuffix("_") { return nil }
    raw.removeAll { $0 == "_" }
    return Int(raw)
  }

  public func double(_ key: String) -> Double? {
    guard let raw = values[key]?.trimmedHorizontalWhitespace else { return nil }
    switch raw {
    case "inf": return .infinity
    case "-inf": return -.infinity
    case "nan": return .nan
    default: return Double(raw)
    }
  }

  /// `true` or `false`, as TOML writes them.
  public func bool(_ key: String) -> Bool? {
    switch values[key]?.trimmedHorizontalWhitespace {
    case "true": return true
    case "false": return false
    default: return nil
    }
  }
}

extension StringProtocol {
  var trimmedWhitespace: String {
    trimmed(where: \.isWhitespace)
  }

  var trimmedHorizontalWhitespace: String {
    trimmed { $0.isWhitespace && !$0.isNewline }
  }

  private func trimmed(where skip: (Character) -> Bool) -> String {
    guard let start = firstIndex(where: { !skip($0) }),
      let end = lastIndex(where: { !skip($0) })
    else { return "" }
    return String(self[start...end])
  }
}
