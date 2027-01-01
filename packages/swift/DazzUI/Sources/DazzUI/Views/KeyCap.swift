import class NativeAPI.DeviceInfo
import SwiftUI

/// Desktop platform conventions used when formatting shortcut modifier glyphs
/// for ``KeyCap``.
public enum KeyCapPlatform: String, CaseIterable, Sendable {
  case macOS
  case windows
  case linux

  /// Resolves the active platform from `NativeAPI.DeviceInfo`.
  public static var current: KeyCapPlatform {
    resolve(osName: DeviceInfo.shared.getOsName() ?? DeviceInfo.shared.platformDisplayName)
  }

  /// Resolves a `KeyCapPlatform` from an OS display name reported by
  /// `NativeAPI.DeviceInfo` (e.g. `"macOS"`, `"Darwin"`, `"Windows"`, `"Linux"`).
  public static func resolve(osName: String?) -> KeyCapPlatform {
    let normalized = (osName ?? "").trimmedWhitespace.lowercased()
    if normalized.contains("mac") || normalized.contains("darwin") || normalized.contains("osx") {
      return .macOS
    }
    if normalized.contains("win") {
      return .windows
    }
    return .linux
  }

  /// Whether this platform prints Apple modifier glyphs (`⌘`, `⌥`, `⌃`, `⇧`).
  public var usesAppleSymbols: Bool { self == .macOS }
}

/// Logical shortcut modifier keys formatted by ``KeyCapFormatter``.
public enum KeyCapModifier: String, CaseIterable, Sendable, Hashable {
  /// Control key (`⌃` on macOS, `Ctrl` on Windows/Linux).
  case control
  /// Option / Alt key (`⌥` on macOS, `Alt` on Windows/Linux).
  case option
  /// Shift key (`⇧` on macOS, `Shift` on Windows/Linux).
  case shift
  /// Explicit OS meta/super key (`⌘` on macOS, `Win` on Windows, `Super` on Linux).
  case command
  /// Primary cross-platform command modifier (`⌘` on macOS, `Ctrl` on Windows/Linux).
  case primary

  /// Platform-formatted symbol for this modifier key.
  public func symbol(for platform: KeyCapPlatform = .current) -> String {
    switch platform {
    case .macOS:
      switch self {
      case .control: return "⌃"
      case .option: return "⌥"
      case .shift: return "⇧"
      case .command, .primary: return "⌘"
      }
    case .windows:
      switch self {
      case .control, .primary: return "Ctrl"
      case .option: return "Alt"
      case .shift: return "Shift"
      case .command: return "Win"
      }
    case .linux:
      switch self {
      case .control, .primary: return "Ctrl"
      case .option: return "Alt"
      case .shift: return "Shift"
      case .command: return "Super"
      }
    }
  }
}

/// Formats keyboard shortcuts and modifier symbols according to the active
/// desktop platform reported by `NativeAPI.DeviceInfo`.
///
/// - On macOS: prints compact Apple glyphs (`⌘C`, `⌘⇧E`, `⌥ Space`, `⌘↩`).
/// - On Windows and Linux: prints `+`-joined key names (`Ctrl+C`,
///   `Ctrl+Shift+E`, `Alt+Space`, `Ctrl+Enter`).
public enum KeyCapFormatter {
  /// Returns the formatted symbol for a single modifier on `platform`.
  public static func modifierSymbol(
    _ modifier: KeyCapModifier,
    platform: KeyCapPlatform = .current
  ) -> String {
    modifier.symbol(for: platform)
  }

  /// Formats a list of modifiers and a key label for `platform`.
  public static func format(
    modifiers: [KeyCapModifier],
    key: String,
    platform: KeyCapPlatform = .current
  ) -> String {
    let orderedModifiers = orderedModifierSymbols(modifiers, platform: platform)
    let formattedKey = formatKeyToken(key, platform: platform)

    if orderedModifiers.isEmpty {
      return formattedKey
    }
    if formattedKey.isEmpty {
      return platform.usesAppleSymbols
        ? orderedModifiers.joined()
        : orderedModifiers.joined(separator: "+")
    }
    if platform.usesAppleSymbols {
      let prefix = orderedModifiers.joined()
      return formattedKey.count > 1 ? "\(prefix) \(formattedKey)" : "\(prefix)\(formattedKey)"
    }
    return (orderedModifiers + [formattedKey]).joined(separator: "+")
  }

  /// Parses and reformats a shortcut string for `platform`.
  ///
  /// Accepts both canonical `+`-delimited strings (such as
  /// `"CmdOrCtrl+Shift+E"`, `"Option+Enter"`, `"Ctrl+Alt+Delete"`) and compact
  /// macOS glyph chords (such as `"⌘C"`, `"⌘⇧E"`, `"⌥⏎"`).
  public static func format(
    _ shortcut: String,
    platform: KeyCapPlatform = .current
  ) -> String {
    let parsed = parseShortcut(shortcut)
    guard !parsed.modifiers.isEmpty || !parsed.key.isEmpty else { return "" }
    return format(modifiers: parsed.modifiers, key: parsed.key, platform: platform)
  }

  /// Formats a ``ShortcutEvent`` for `platform`.
  public static func format(
    _ event: ShortcutEvent,
    platform: KeyCapPlatform = .current
  ) -> String? {
    guard let canonical = formatShortcut(event) else { return nil }
    return format(canonical, platform: platform)
  }

  /// Splits a shortcut string into individual platform-formatted keycap tokens
  /// (e.g. `["⌘", "⇧", "E"]` on macOS or `["Ctrl", "Shift", "E"]` on Windows/Linux).
  public static func tokens(
    _ shortcut: String,
    platform: KeyCapPlatform = .current
  ) -> [String] {
    let parsed = parseShortcut(shortcut)
    var result = orderedModifierSymbols(parsed.modifiers, platform: platform)
    let formattedKey = formatKeyToken(parsed.key, platform: platform)
    if !formattedKey.isEmpty {
      result.append(formattedKey)
    }
    return result
  }

  private static func orderedModifierSymbols(
    _ modifiers: [KeyCapModifier],
    platform: KeyCapPlatform
  ) -> [String] {
    let canonicalOrder: [KeyCapModifier] =
      platform.usesAppleSymbols
      ? [.control, .option, .shift, .primary, .command]
      : [.primary, .control, .option, .shift, .command]

    var seen = Set<String>()
    var result: [String] = []
    for candidate in canonicalOrder where modifiers.contains(candidate) {
      let symbol = candidate.symbol(for: platform)
      if seen.insert(symbol).inserted {
        result.append(symbol)
      }
    }
    return result
  }

  private static func parseShortcut(
    _ raw: String
  ) -> (modifiers: [KeyCapModifier], key: String) {
    let trimmed = raw.trimmedWhitespace
    guard !trimmed.isEmpty else { return ([], "") }

    // If the input contains `+` (and is not just a literal `+` key), split on
    // `+` while preserving a literal `+` key at the end (e.g. `"CmdOrCtrl++"`).
    if trimmed.contains("+"), trimmed != "+" {
      let parts = splitPlusTokens(trimmed)
      var modifiers: [KeyCapModifier] = []
      var key = ""
      for part in parts {
        if let mod = parseModifierName(part) {
          modifiers.append(mod)
        } else {
          key = part
        }
      }
      return (modifiers, key)
    }

    // Parse compact Apple glyph prefix chords (e.g. `"⌘⇧E"`, `"⌥ Space"`, `"⌘\u{2009}⏎"`).
    var modifiers: [KeyCapModifier] = []
    var rest = Substring(trimmed)
    while let first = rest.first {
      if let mod = parseModifierGlyph(first) {
        modifiers.append(mod)
        rest = rest.dropFirst()
      } else if first.isWhitespace {
        rest = rest.dropFirst()
      } else {
        break
      }
    }
    let remaining = String(rest).trimmedWhitespace
    if modifiers.isEmpty, let singleMod = parseModifierName(remaining) {
      return ([singleMod], "")
    }
    return (modifiers, remaining)
  }

  private static func splitPlusTokens(_ text: String) -> [String] {
    var tokens: [String] = []
    var current = ""
    let chars = Array(text)
    var index = 0
    while index < chars.count {
      let ch = chars[index]
      if ch == "+" {
        let token = current.trimmedWhitespace
        if !token.isEmpty {
          tokens.append(token)
          current = ""
        } else if index == chars.count - 1 {
          tokens.append("+")
        }
      } else {
        current.append(ch)
      }
      index += 1
    }
    let tail = current.trimmedWhitespace
    if !tail.isEmpty {
      tokens.append(tail)
    }
    return tokens
  }

  private static func parseModifierGlyph(_ ch: Character) -> KeyCapModifier? {
    switch ch {
    case "⌃": return .control
    case "⌥": return .option
    case "⇧": return .shift
    case "⌘": return .primary
    default: return nil
    }
  }

  private static func parseModifierName(_ token: String) -> KeyCapModifier? {
    switch token.trimmedWhitespace.lowercased() {
    case "ctrl", "control", "⌃":
      return .control
    case "alt", "option", "opt", "⌥":
      return .option
    case "shift", "⇧":
      return .shift
    case "cmdorctrl", "commandorcontrol", "primary", "cmd", "command", "⌘":
      return .primary
    case "meta", "super", "win", "windows":
      return .command
    default:
      return nil
    }
  }

  private static func formatKeyToken(
    _ rawKey: String,
    platform: KeyCapPlatform
  ) -> String {
    let trimmed = rawKey.trimmedWhitespace
    guard !trimmed.isEmpty else { return "" }

    switch trimmed.lowercased() {
    case "return", "enter", "↩", "⏎":
      return platform.usesAppleSymbols ? "↩" : "Enter"
    case "keypadenter", "numpadenter", "⌤":
      return platform.usesAppleSymbols ? "⌤" : "Enter"
    case "tab", "⇥":
      return platform.usesAppleSymbols ? "⇥" : "Tab"
    case "escape", "esc", "⎋":
      return platform.usesAppleSymbols ? "⎋" : "Esc"
    case "backspace", "⌫":
      return platform.usesAppleSymbols ? "⌫" : "Backspace"
    case "delete", "del", "forwarddelete", "deleteforward", "⌦":
      return platform.usesAppleSymbols ? "⌦" : "Del"
    case "space":
      return "Space"
    case "up", "arrowup", "uparrow", "↑":
      return "↑"
    case "down", "arrowdown", "downarrow", "↓":
      return "↓"
    case "left", "arrowleft", "leftarrow", "←":
      return "←"
    case "right", "arrowright", "rightarrow", "→":
      return "→"
    case "home", "↖":
      return platform.usesAppleSymbols ? "↖" : "Home"
    case "end", "↘":
      return platform.usesAppleSymbols ? "↘" : "End"
    case "pageup", "pgup", "⇞":
      return platform.usesAppleSymbols ? "⇞" : "PgUp"
    case "pagedown", "pgdn", "⇟":
      return platform.usesAppleSymbols ? "⇟" : "PgDn"
    case "plus":
      return "+"
    case "minus":
      return "-"
    case "comma":
      return ","
    case "period":
      return "."
    case "slash":
      return "/"
    default:
      if trimmed.utf8.count == 1, let byte = trimmed.utf8.first, byte >= 0x61 && byte <= 0x7A {
        return trimmed.uppercased()
      }
      if trimmed.utf8.count >= 2,
        let first = trimmed.utf8.first,
        first == 0x46 || first == 0x66,
        trimmed.utf8.dropFirst().allSatisfy({ $0 >= 0x30 && $0 <= 0x39 })
      {
        return trimmed.uppercased()
      }
      return trimmed
    }
  }
}

/// A key hint keeps its own three sizes: it annotates a row rather than
/// standing in one, so it never reaches control height.
public enum KeyCapSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large
}

/// `hint` is bare faint text — the default, because most keys shown in an
/// interface are asides. `strong` darkens it a step. `key` alone draws the
/// recessed cap.
public enum KeyCapVariant: String, CaseIterable, Sendable {
  case hint
  case strong
  case key
}

/// One key hint or cap. A chord is several of these, composed by the caller.
///
/// Three renderings of a key, quietest first. `hint` is the `⌘F` beside an
/// empty search field; `strong` is the same a step darker, for a hint that has
/// to survive on a busy row; `key` draws the cap — a recessed chip-cornered
/// fill with no border, because a key is pressed *into* the surface rather
/// than raised off it.
///
/// Its colours are already in the token graph, so it takes no tint, and it is
/// not interactive, so it stays out of the shared state machine.
public struct KeyCap<Label: View>: View {
  public var size: KeyCapSize
  public var variant: KeyCapVariant
  @ViewBuilder public var label: () -> Label

  @Environment(\.theme) private var theme

  public init(
    size: KeyCapSize = .medium,
    variant: KeyCapVariant = .hint,
    @ViewBuilder label: @escaping () -> Label
  ) {
    self.size = size
    self.variant = variant
    self.label = label
  }

  public var body: some View {
    let vars = theme.vars

    label()
      // The display cut whatever the variant — a key is a glyph, not copy.
      .font(.system(size: fontSize, weight: weight))
      .lineLimit(1)
      .foregroundStyle(content)
      .padding(.horizontal, variant == .key ? vars.spacing25 : 0)
      .frame(height: variant == .key ? capHeight : fontSize)
      .background(variant == .key ? vars.colorSurfaceInset : .clear)
      .clipShape(RoundedRectangle(cornerRadius: capRadius, style: .circular))
  }

  private var fontSize: CGFloat {
    size == .large ? theme.vars.labelMedium.size : theme.vars.labelTiny.size
  }

  private var weight: Font.Weight {
    variant == .key ? .bold : theme.vars.labelMedium.weight
  }

  private var capHeight: CGFloat {
    theme.vars.spacing5 + theme.vars.spacing05
  }

  private var capRadius: CGFloat {
    variant == .key ? theme.vars.radiusTiny : theme.vars.radiusNone
  }

  private var content: Color {
    switch variant {
    case .hint: return theme.vars.colorContentFaint
    case .strong: return theme.vars.colorContentSubtle
    case .key: return theme.vars.colorContent
    }
  }
}

public extension KeyCap where Label == Text {
  /// A key whose label is a plain string — `⌘`, `F`, `Space`.
  init(_ keys: String, size: KeyCapSize = .medium, variant: KeyCapVariant = .hint) {
    self.init(size: size, variant: variant, label: { Text(keys) })
  }

  /// A shortcut string formatted for the active (or specified) desktop platform
  /// via ``KeyCapFormatter`` and `NativeAPI.DeviceInfo`.
  init(
    shortcut: String,
    platform: KeyCapPlatform = .current,
    size: KeyCapSize = .medium,
    variant: KeyCapVariant = .hint
  ) {
    self.init(
      KeyCapFormatter.format(shortcut, platform: platform),
      size: size,
      variant: variant
    )
  }

  /// A key chord built from typed modifiers and a key label, formatted for the
  /// active (or specified) desktop platform.
  init(
    modifiers: [KeyCapModifier],
    key: String,
    platform: KeyCapPlatform = .current,
    size: KeyCapSize = .medium,
    variant: KeyCapVariant = .hint
  ) {
    self.init(
      KeyCapFormatter.format(modifiers: modifiers, key: key, platform: platform),
      size: size,
      variant: variant
    )
  }
}
