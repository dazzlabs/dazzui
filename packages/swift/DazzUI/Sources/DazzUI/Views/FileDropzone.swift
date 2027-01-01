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

  static func candidates(
    filePaths: [String],
    text: String?,
    pathKind: (String) -> NativeAPI.FilePathKind = { NativeAPI.FileManager.shared.getPathKind($0) }
  ) -> [DropCandidate] {
    var results: [DropCandidate] = []
    results.reserveCapacity(filePaths.count + (text == nil ? 0 : 1))
    for path in filePaths {
      guard !path.isEmpty else { continue }
      switch pathKind(path) {
      case .file:
        results.append(.file(path))
      case .directory:
        results.append(.folder(path))
      case .unknown:
        continue
      }
    }
    if let text, !text.trimmedWhitespace.isEmpty {
      results.append(.text(text))
    }
    return results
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

@MainActor
internal protocol WindowDropTargetHandle: AnyObject {
  var isActive: Bool { get }
  @discardableResult
  func addListener(_ callback: @escaping (DropTargetEvent) -> Void) -> ListenerId
  @discardableResult
  func removeListener(_ listenerId: ListenerId) -> Bool
  func setEnabled(_ isEnabled: Bool)
  func releaseTemporaryFiles()
}

@MainActor
private final class NativeDropTargetHandle: WindowDropTargetHandle {
  private let target: NativeAPI.DropTarget

  init?(_ window: NativeAPI.Window) {
    guard NativeAPI.DropTarget.isSupported(),
          let target = NativeAPI.DropTarget.create(window)
    else { return nil }
    self.target = target
  }

  var isActive: Bool {
    target.isActive
  }

  @discardableResult
  func addListener(_ callback: @escaping (DropTargetEvent) -> Void) -> ListenerId {
    target.addListener(callback)
  }

  @discardableResult
  func removeListener(_ listenerId: ListenerId) -> Bool {
    target.removeListener(listenerId)
  }

  func setEnabled(_ isEnabled: Bool) {
    target.setEnabled(isEnabled)
  }

  func releaseTemporaryFiles() {
    target.releaseTemporaryFiles()
  }
}

internal struct DropZoneRegistration {
  var bounds: () -> NativeAPI.Rectangle?
  var accept: DropAcceptance
  var extensions: [String]
  var multiple: Bool
  var enabled: Bool
  var setTargeted: (Bool) -> Void
  var onDrop: ([DropPayload]) -> Void
}

@MainActor
internal final class WindowDropRouter {
  static let shared = WindowDropRouter()

  private struct Entry {
    let id: UInt64
    let order: UInt64
    var registration: DropZoneRegistration
  }

  private final class WindowSession {
    let windowId: WindowId
    let target: WindowDropTargetHandle
    var listenerId: ListenerId?
    var entries: [UInt64: Entry] = [:]
    var targetedId: UInt64?

    init(windowId: WindowId, target: WindowDropTargetHandle) {
      self.windowId = windowId
      self.target = target
    }
  }

  private var sessions: [WindowId: WindowSession] = [:]
  private var entryWindows: [UInt64: WindowId] = [:]
  private var nextOrder: UInt64 = 0
  private let targetFactory: @MainActor (NativeAPI.Window) -> WindowDropTargetHandle?
  private let pathKind: (String) -> NativeAPI.FilePathKind

  init(
    targetFactory: (@MainActor (NativeAPI.Window) -> WindowDropTargetHandle?)? = nil,
    pathKind: @escaping (String) -> NativeAPI.FilePathKind = {
      NativeAPI.FileManager.shared.getPathKind($0)
    }
  ) {
    self.targetFactory = targetFactory ?? { NativeDropTargetHandle($0) }
    self.pathKind = pathKind
  }

  var activeWindowCount: Int {
    sessions.count
  }

  func registrationCount(for windowId: WindowId) -> Int {
    sessions[windowId]?.entries.count ?? 0
  }

  static func contains(_ point: NativeAPI.Point, in rect: NativeAPI.Rectangle) -> Bool {
    guard
      point.x.isFinite, point.y.isFinite,
      rect.x.isFinite, rect.y.isFinite,
      rect.width.isFinite, rect.height.isFinite,
      rect.width > 0, rect.height > 0
    else {
      return false
    }
    return point.x >= rect.x
      && point.x <= rect.x + rect.width
      && point.y >= rect.y
      && point.y <= rect.y + rect.height
  }

  func upsert(
    id: UInt64,
    window: NativeAPI.Window,
    registration: DropZoneRegistration
  ) {
    upsert(id: id, windowId: window.id, registration: registration) { [targetFactory] in
      targetFactory(window)
    }
  }

  func upsert(
    id: UInt64,
    windowId: WindowId,
    registration: DropZoneRegistration,
    createTarget: @MainActor () -> WindowDropTargetHandle?
  ) {
    guard registration.enabled else {
      unregister(id: id)
      return
    }

    if let existingWindowId = entryWindows[id], existingWindowId != windowId {
      unregister(id: id)
    }

    let session: WindowSession
    if let existing = sessions[windowId] {
      session = existing
    } else {
      guard let target = createTarget() else { return }
      let listenerId = target.addListener { [weak self] event in
        self?.handle(event)
      }
      guard listenerId != 0 else { return }
      guard target.isActive else {
        _ = target.removeListener(listenerId)
        return
      }
      let created = WindowSession(windowId: windowId, target: target)
      created.listenerId = listenerId
      sessions[windowId] = created
      session = created
    }

    if var existingEntry = session.entries[id] {
      existingEntry.registration = registration
      session.entries[id] = existingEntry
    } else {
      nextOrder += 1
      session.entries[id] = Entry(id: id, order: nextOrder, registration: registration)
    }
    entryWindows[id] = windowId
  }

  func unregister(id: UInt64) {
    guard let windowId = entryWindows.removeValue(forKey: id) else { return }
    guard let session = sessions[windowId] else { return }
    let removed = session.entries.removeValue(forKey: id)
    if session.targetedId == id {
      session.targetedId = nil
      removed?.registration.setTargeted(false)
    }
    if session.entries.isEmpty {
      if let listenerId = session.listenerId {
        _ = session.target.removeListener(listenerId)
        session.listenerId = nil
      }
      sessions.removeValue(forKey: windowId)
    }
  }

  func handle(_ event: DropTargetEvent) {
    switch event {
    case .validating:
      break
    case .entered(let windowId, let position), .moved(let windowId, let position):
      updateHover(windowId: windowId, position: position)
    case .exited(let windowId, _), .failed(let windowId, _, _), .receiving(let windowId, _):
      clearTargeted(windowId: windowId)
    case .dropped(let windowId, let position, let filePaths, let text):
      handleDrop(windowId: windowId, position: position, filePaths: filePaths, text: text)
    }
  }

  private func updateHover(windowId: WindowId, position: NativeAPI.Point) {
    guard let session = sessions[windowId] else { return }
    let winner = hitTest(session: session, position: position)
    guard session.targetedId != winner?.id else { return }
    if let oldId = session.targetedId {
      session.targetedId = nil
      session.entries[oldId]?.registration.setTargeted(false)
    }
    if let winner {
      session.targetedId = winner.id
      winner.registration.setTargeted(true)
    }
  }

  private func clearTargeted(windowId: WindowId) {
    guard let session = sessions[windowId], let oldId = session.targetedId else { return }
    session.targetedId = nil
    session.entries[oldId]?.registration.setTargeted(false)
  }

  private func handleDrop(
    windowId: WindowId,
    position: NativeAPI.Point,
    filePaths: [String],
    text: String?
  ) {
    clearTargeted(windowId: windowId)
    guard let session = sessions[windowId] else { return }
    guard let winner = hitTest(session: session, position: position) else { return }
    let candidates = DropFilter.candidates(
      filePaths: filePaths,
      text: text,
      pathKind: pathKind
    )
    let payloads = DropFilter.acceptedPayloads(
      candidates,
      accept: winner.registration.accept,
      extensions: winner.registration.extensions,
      multiple: winner.registration.multiple
    )
    guard !payloads.isEmpty else { return }
    winner.registration.onDrop(payloads)
  }

  private func hitTest(session: WindowSession, position: NativeAPI.Point) -> Entry? {
    var best: (entry: Entry, area: Double)?
    for entry in session.entries.values {
      guard entry.registration.enabled,
            let rect = entry.registration.bounds(),
            Self.contains(position, in: rect)
      else { continue }
      let area = rect.width * rect.height
      if let current = best {
        if area < current.area || (area == current.area && entry.order > current.entry.order) {
          best = (entry, area)
        }
      } else {
        best = (entry, area)
      }
    }
    return best?.entry
  }
}

@MainActor
internal final class NativeDropRegistration: ObservableObject {
  private static var nextId: UInt64 = 0

  let id: UInt64
  private weak var router: WindowDropRouter?
  private var latestSetTargeted: ((Bool) -> Void)?
  private var latestOnDrop: (([DropPayload]) async -> Void)?

  init() {
    Self.nextId += 1
    self.id = Self.nextId
  }

  func updateCallbacks(
    targeted: Binding<Bool>,
    onDrop: @escaping ([DropPayload]) async -> Void
  ) {
    updateCallbacks(
      setTargeted: { targeted.wrappedValue = $0 },
      onDrop: onDrop
    )
  }

  func updateCallbacks(
    setTargeted: @escaping (Bool) -> Void,
    onDrop: @escaping ([DropPayload]) async -> Void
  ) {
    self.latestSetTargeted = setTargeted
    self.latestOnDrop = onDrop
  }

  func sync(
    window: NativeAPI.Window?,
    host: HostWindowAnchor,
    accept: DropAcceptance,
    extensions: [String],
    multiple: Bool,
    enabled: Bool,
    router: WindowDropRouter? = nil
  ) {
    let resolvedRouter = router ?? .shared
    self.router = resolvedRouter
    guard enabled, let window else {
      resolvedRouter.unregister(id: id)
      latestSetTargeted?(false)
      return
    }
    let registration = makeRegistration(
      bounds: { [weak host] in host?.clientRect() },
      accept: accept,
      extensions: extensions,
      multiple: multiple,
      enabled: enabled
    )
    resolvedRouter.upsert(id: id, window: window, registration: registration)
  }

  func sync(
    windowId: WindowId?,
    bounds: @escaping () -> NativeAPI.Rectangle?,
    accept: DropAcceptance,
    extensions: [String],
    multiple: Bool,
    enabled: Bool,
    router: WindowDropRouter? = nil,
    createTarget: @MainActor () -> WindowDropTargetHandle?
  ) {
    let resolvedRouter = router ?? .shared
    self.router = resolvedRouter
    guard enabled, let windowId else {
      resolvedRouter.unregister(id: id)
      latestSetTargeted?(false)
      return
    }
    let registration = makeRegistration(
      bounds: bounds,
      accept: accept,
      extensions: extensions,
      multiple: multiple,
      enabled: enabled
    )
    resolvedRouter.upsert(
      id: id,
      windowId: windowId,
      registration: registration,
      createTarget: createTarget
    )
  }

  func unregister() {
    router?.unregister(id: id)
    router = nil
  }

  private func makeRegistration(
    bounds: @escaping () -> NativeAPI.Rectangle?,
    accept: DropAcceptance,
    extensions: [String],
    multiple: Bool,
    enabled: Bool
  ) -> DropZoneRegistration {
    DropZoneRegistration(
      bounds: bounds,
      accept: accept,
      extensions: extensions,
      multiple: multiple,
      enabled: enabled,
      setTargeted: { [weak self] isTargeted in
        self?.latestSetTargeted?(isTargeted)
      },
      onDrop: { [weak self] payloads in
        guard let onDrop = self?.latestOnDrop else { return }
        Task { @MainActor in
          await onDrop(payloads)
        }
      }
    )
  }

  deinit {
    let id = self.id
    let router = self.router
    if let router {
      Task { @MainActor in
        router.unregister(id: id)
      }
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
  @StateObject private var nativeDrop = NativeDropRegistration()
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
      // Keep SwiftUI .dropDestination Transferable path on macOS.
      trigger()
        .dropDestination(for: DroppedEntry.self) { entries, _ in
          guard enabled else { return false }
          let candidates = entries.compactMap(\.candidate)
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
      let targetedBinding = $targeted
      let onDrop = self.onDrop
      MainActor.assumeIsolated {
        nativeDrop.updateCallbacks(targeted: targetedBinding, onDrop: onDrop)
      }
      return trigger()
        .onAppear {
          MainActor.assumeIsolated { syncNativeDrop() }
        }
        .onChange(of: (window ?? host.window)?.id) { _ in
          MainActor.assumeIsolated { syncNativeDrop() }
        }
        .onChange(of: enabled) { _ in
          MainActor.assumeIsolated { syncNativeDrop() }
        }
        .onChange(of: accept) { _ in
          MainActor.assumeIsolated { syncNativeDrop() }
        }
        .onChange(of: picker.extensions) { _ in
          MainActor.assumeIsolated { syncNativeDrop() }
        }
        .onChange(of: picker.multiple) { _ in
          MainActor.assumeIsolated { syncNativeDrop() }
        }
        .onDisappear {
          MainActor.assumeIsolated {
            nativeDrop.unregister()
          }
          targetedBinding.wrappedValue = false
        }
    #endif
  }

  @MainActor
  private func syncNativeDrop() {
    nativeDrop.updateCallbacks(targeted: $targeted, onDrop: onDrop)
    nativeDrop.sync(
      window: window ?? host.window,
      host: host,
      accept: accept,
      extensions: picker.extensions,
      multiple: picker.multiple,
      enabled: enabled
    )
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
      if DropTarget.isSupported() {
        return "Drop " + kind + (canPick ? " or click to choose" : "")
      }
      return canPick ? "Choose " + kind : "Drop " + kind
    #endif
  }
}

#if os(macOS)
  extension DropFilter {
    static func candidate(
      for url: URL,
      pathKind: (String) -> NativeAPI.FilePathKind = {
        NativeAPI.FileManager.shared.getPathKind($0)
      }
    ) -> DropCandidate? {
      guard url.isFileURL else { return .url(url.absoluteString) }
      let path = url.path
      guard !path.isEmpty else { return nil }
      switch pathKind(path) {
      case .file:
        return .file(path)
      case .directory:
        return .folder(path)
      case .unknown:
        return nil
      }
    }
  }

  private enum DroppedEntry: Transferable {
    case url(URL)
    case text(String)

    static var transferRepresentation: some TransferRepresentation {
      ProxyRepresentation(importing: { (url: URL) in DroppedEntry.url(url) })
      ProxyRepresentation(importing: { (text: String) in DroppedEntry.text(text) })
    }

    var candidate: DropCandidate? {
      switch self {
      case .url(let url):
        return DropFilter.candidate(for: url)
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
