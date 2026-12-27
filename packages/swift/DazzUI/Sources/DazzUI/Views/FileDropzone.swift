import NativeAPI
import SwiftUI

/// Kinds of dropped content a ``FileDropzone`` accepts.
public struct DropAcceptance: OptionSet, Sendable, Equatable {
  public let rawValue: Int

  public init(rawValue: Int) {
    self.rawValue = rawValue
  }

  public static let files = DropAcceptance(rawValue: 1 << 0)
  public static let folders = DropAcceptance(rawValue: 1 << 1)
  public static let text = DropAcceptance(rawValue: 1 << 2)
  public static let urls = DropAcceptance(rawValue: 1 << 3)

  /// Files and folders together.
  public static let items: DropAcceptance = [.files, .folders]
  /// Files, folders, links, and plain text.
  public static let all: DropAcceptance = [.files, .folders, .text, .urls]
}

/// One item accepted from a drag-and-drop operation or the host file picker.
public enum DropPayload: Equatable, Sendable {
  case file(String)
  case folder(String)
  case embeddedFile(name: String, mimeType: String?, dataBase64: String)
  case url(String)
  case text(String)

  /// Local path when the payload refers to a file or folder.
  public var path: String? {
    switch self {
    case .file(let value), .folder(let value): return value
    case .embeddedFile, .url, .text: return nil
    }
  }
}

internal enum DropCandidate: Equatable, Sendable {
  case file(String)
  case folder(String)
  case url(String)
  case text(String)
}

internal enum DropFilter {
  static func defaultAcceptance(for picker: FilePicker) -> DropAcceptance {
    picker.directory ? .folders : .files
  }

  static func acceptedPayloads(
    _ candidates: [DropCandidate],
    accept: DropAcceptance,
    extensions: [String],
    multiple: Bool
  ) -> [DropPayload] {
    let suffixes = extensions.map { "." + $0.lowercased() }
    var results: [DropPayload] = []
    for candidate in candidates {
      guard let payload = acceptCandidate(candidate, accept: accept, suffixes: suffixes) else {
        continue
      }
      results.append(payload)
      if !multiple { break }
    }
    return results
  }

  static func promptDescription(accept: DropAcceptance) -> String {
    var parts: [String] = []
    if accept.contains(.files) { parts.append("files") }
    if accept.contains(.folders) { parts.append("folders") }
    if accept.contains(.urls) { parts.append("links") }
    if accept.contains(.text) { parts.append("text") }
    switch parts.count {
    case 0: return "items"
    case 1: return parts[0]
    case 2: return "\(parts[0]) or \(parts[1])"
    default:
      let head = parts.dropLast().joined(separator: ", ")
      return "\(head), or \(parts.last!)"
    }
  }

  static func isURLString(_ raw: String) -> Bool {
    let value = raw.trimmedWhitespace
    guard !value.isEmpty, !value.contains(where: { $0.isWhitespace || $0.isNewline }) else {
      return false
    }
    guard let schemeRange = value.range(of: "://") else { return false }
    let scheme = value[..<schemeRange.lowerBound]
    let remainder = value[schemeRange.upperBound...]
    guard let first = scheme.first, first.isASCII, first.isLetter else { return false }
    let validScheme = scheme.allSatisfy {
      $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "+" || $0 == "-" || $0 == ".")
    }
    guard validScheme, !remainder.isEmpty else { return false }
    let host = remainder.prefix { $0 != "/" && $0 != "?" && $0 != "#" }
    return !host.isEmpty
  }

  private static func acceptCandidate(
    _ candidate: DropCandidate,
    accept: DropAcceptance,
    suffixes: [String]
  ) -> DropPayload? {
    switch candidate {
    case .file(let path):
      guard accept.contains(.files) else { return nil }
      if !suffixes.isEmpty {
        let lowercased = path.lowercased()
        guard suffixes.contains(where: { lowercased.hasSuffix($0) }) else { return nil }
      }
      return .file(path)
    case .folder(let path):
      guard accept.contains(.folders) else { return nil }
      return .folder(path)
    case .url(let value):
      let trimmed = value.trimmedWhitespace
      guard !trimmed.isEmpty, accept.contains(.urls) else { return nil }
      return .url(trimmed)
    case .text(let value):
      let trimmed = value.trimmedWhitespace
      guard !trimmed.isEmpty else { return nil }
      if accept.contains(.urls), isURLString(trimmed) {
        return .url(trimmed)
      }
      guard accept.contains(.text) else { return nil }
      return .text(value)
    }
  }
}

/// Default dropzone body displaying an icon (optionally swapped while targeted),
/// prompt label, and optional detail line.
public struct FileDropzoneDefaultContent: SwiftUI.View {
  @Environment(\.theme) private var theme
  public let prompt: String
  public let detail: String?
  public let icon: IconGlyph?
  public let targetedIcon: IconGlyph?
  public let isTargeted: Bool

  public init(
    prompt: String,
    detail: String? = nil,
    icon: IconGlyph? = nil,
    targetedIcon: IconGlyph? = nil,
    isTargeted: Bool = false
  ) {
    self.prompt = prompt
    self.detail = detail
    self.icon = icon
    self.targetedIcon = targetedIcon
    self.isTargeted = isTargeted
  }

  public var body: some SwiftUI.View {
    let v = theme.vars
    let glyph = (isTargeted ? targetedIcon : nil) ?? icon ?? .semantic(.folder)
    VStack(spacing: v.spacing1) {
      Icon(glyph, size: v.iconLarge)
      Text(prompt)
        .font(v.labelMedium.font)
      if let detail {
        Text(detail)
          .font(v.bodySmall.font)
          .foregroundStyle(isTargeted ? v.colorContentSecondary : v.colorContentMuted)
      }
    }
  }
}

public struct FileDropzone<Content: SwiftUI.View>: SwiftUI.View {
  @Environment(\.theme) private var theme
  @Environment(\.dazzWindow) private var window
  @StateObject private var host = HostWindowAnchor()
  @State private var targeted = false
  private let picker: FilePicker
  private let accept: DropAcceptance
  private let enabled: Bool
  private let onDrop: ([DropPayload]) async -> Void
  private let content: (Bool) -> Content
  internal var previewTargeted: Bool = false

  /// Creates a dropzone with custom content that responds to drag targeting.
  public init(
    picker: FilePicker = FilePicker(),
    accept: DropAcceptance = .items,
    enabled: Bool = true,
    onDrop: @escaping ([DropPayload]) async -> Void,
    @ViewBuilder content: @escaping (_ isTargeted: Bool) -> Content
  ) {
    self.picker = picker
    self.accept = accept
    self.enabled = enabled
    self.onDrop = onDrop
    self.content = content
  }

  private var canPickWithDialog: Bool {
    (accept.contains(.files) || accept.contains(.folders)) && picker.isSupported
  }

  public var body: some SwiftUI.View {
    #if os(macOS)
      // Window-level DropTarget cannot distinguish files from folders yet.
      trigger()
        .dropDestination(for: DroppedEntry.self) { entries, _ in
          guard enabled else { return false }
          let candidates = entries.map(\.candidate)
          let results = DropFilter.acceptedPayloads(
            candidates,
            accept: accept,
            extensions: picker.extensions,
            multiple: picker.multiple
          )
          guard !results.isEmpty else { return false }
          Task { await onDrop(results) }
          return true
        } isTargeted: {
          targeted = $0
        }
    #else
      trigger()
    #endif
  }

  private func trigger() -> some SwiftUI.View {
    let v = theme.vars
    let active = (targeted || previewTargeted) && enabled
    let shape = RoundedRectangle(cornerRadius: v.radiusLarge, style: .circular)
    return SwiftUI.Button {
      guard enabled, canPickWithDialog else { return }
      picker.select(in: window ?? host.window) { files in
        let payloads = files.map { selection -> DropPayload in
          switch selection {
          case .path(let path):
            return picker.directory ? .folder(path) : .file(path)
          case .file(let name, let mimeType, let dataBase64):
            return .embeddedFile(name: name, mimeType: mimeType, dataBase64: dataBase64)
          }
        }
        if !payloads.isEmpty { Task { await onDrop(payloads) } }
      }
    } label: {
      content(active)
        .frame(maxWidth: .infinity)
        .padding(v.spacing4)
        .foregroundStyle(active ? v.ramp(.primary)[600] : v.colorContent)
        .background(
          shape.fill(
            active
              ? v.controlColor(.tinted, .surface, tint: .primary, state: .normal)
              : v.colorSurfaceMuted)
        )
        .overlay(
          shape.strokeBorder(
            active ? v.ramp(.primary)[600] : v.colorBorderStrong,
            style: StrokeStyle(lineWidth: v.strokeHairline, dash: [v.spacing1]))
        )
        .contentShape(shape)
    }
    .buttonStyle(.plain)
    .nativeWindowAnchor(host)
    .disabled(!enabled)
  }
}

public extension FileDropzone where Content == FileDropzoneDefaultContent {
  init(
    _ label: String? = nil,
    detail: String? = nil,
    picker: FilePicker = FilePicker(),
    enabled: Bool = true,
    onSelect: @escaping ([String]) async -> Void
  ) {
    self.init(files: label, detail: detail, picker: picker, enabled: enabled) { files in
      let paths = files.compactMap(\.path)
      if !paths.isEmpty { await onSelect(paths) }
    }
  }

  /// Also deliver selections from hosts that provide contents without a local path.
  init(
    files label: String?,
    detail: String? = nil,
    picker: FilePicker = FilePicker(),
    enabled: Bool = true,
    onSelect: @escaping ([FilePicker.Selection]) async -> Void
  ) {
    let accept = DropFilter.defaultAcceptance(for: picker)
    let prompt = Self.defaultPrompt(label: label, accept: accept, canPick: picker.isSupported)
    self.init(
      picker: picker,
      accept: accept,
      enabled: enabled,
      onDrop: { payloads in
        let selections = payloads.compactMap { payload -> FilePicker.Selection? in
          switch payload {
          case .file(let path), .folder(let path):
            return .path(path)
          case .embeddedFile(let name, let mimeType, let dataBase64):
            return .file(name: name, mimeType: mimeType, dataBase64: dataBase64)
          case .url, .text:
            return nil
          }
        }
        if !selections.isEmpty { await onSelect(selections) }
      },
      content: { isTargeted in
        FileDropzoneDefaultContent(prompt: prompt, detail: detail, isTargeted: isTargeted)
      }
    )
  }

  /// Creates a dropzone supporting mixed accepted payloads and optional targeted icon swap.
  init(
    _ label: String? = nil,
    detail: String? = nil,
    icon: IconGlyph? = nil,
    targetedIcon: IconGlyph? = nil,
    picker: FilePicker = FilePicker(),
    accept: DropAcceptance,
    enabled: Bool = true,
    onDrop: @escaping ([DropPayload]) async -> Void
  ) {
    let canPick = (accept.contains(.files) || accept.contains(.folders)) && picker.isSupported
    let prompt = Self.defaultPrompt(label: label, accept: accept, canPick: canPick)
    self.init(
      picker: picker,
      accept: accept,
      enabled: enabled,
      onDrop: onDrop,
      content: { isTargeted in
        FileDropzoneDefaultContent(
          prompt: prompt,
          detail: detail,
          icon: icon,
          targetedIcon: targetedIcon,
          isTargeted: isTargeted
        )
      }
    )
  }

  private static func defaultPrompt(
    label: String?,
    accept: DropAcceptance,
    canPick: Bool
  ) -> String {
    if let label { return label }
    let kind = DropFilter.promptDescription(accept: accept)
    #if os(macOS)
      return "Drop " + kind + (canPick ? " or click to choose" : "")
    #else
      return canPick ? "Choose " + kind : "Drop " + kind
    #endif
  }
}

#if os(macOS)
  private enum DroppedEntry: Transferable {
    case url(URL)
    case text(String)

    static var transferRepresentation: some TransferRepresentation {
      ProxyRepresentation(importing: { (url: URL) in DroppedEntry.url(url) })
      ProxyRepresentation(importing: { (text: String) in DroppedEntry.text(text) })
    }

    var candidate: DropCandidate {
      switch self {
      case .url(let url):
        guard url.isFileURL else { return .url(url.absoluteString) }
        let isDirectory = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
        return isDirectory ? .folder(url.path) : .file(url.path)
      case .text(let value):
        return .text(value)
      }
    }
  }
#endif

public struct FileItem: SwiftUI.View {
  @Environment(\.theme) private var theme
  private let name: String
  private let size: String
  private let progress: Double?
  private let onRemove: (() -> Void)?
  public init(
    _ name: String, size: String, progress: Double? = nil, onRemove: (() -> Void)? = nil
  ) {
    self.name = name
    self.size = size
    self.progress = progress
    self.onRemove = onRemove
  }
  public var body: some SwiftUI.View {
    let v = theme.vars
    HStack(spacing: v.spacing2) {
      Icon(.file, size: v.iconMedium)
      VStack(alignment: .leading, spacing: v.spacing1) {
        HStack(spacing: v.spacing2) {
          Text(name).lineLimit(1).truncationMode(.middle)
          Spacer(minLength: 0)
          Text(size).fixedSize().foregroundStyle(v.colorContentMuted)
        }
        if let progress { Progress(value: progress, size: .small).accessibilityLabel(name) }
      }
      if let onRemove {
        IconButton(
          label: "Remove " + name, icon: .close, size: .small, action: onRemove)
      }
    }
    .font(v.bodySmall.font)
    .padding(v.spacing2)
    .background(v.colorSurfaceMuted)
    .clipShape(RoundedRectangle(cornerRadius: v.radiusMedium, style: .circular))
  }
}
