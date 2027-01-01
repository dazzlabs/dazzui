import Foundation
import NativeAPI

// MARK: - Reader

/// Where an Omarchy installation keeps its theme: the staged theme directories
/// in the order the shell looks for them, and the user's config directory.
public struct OmarchySourceLocations: Sendable, Hashable {
  public var themeDirectories: [String]
  public var userConfigDirectory: String?

  public init(themeDirectories: [String], userConfigDirectory: String? = nil) {
    self.themeDirectories = themeDirectories
    self.userConfigDirectory = userConfigDirectory
  }
}

/// The files an Omarchy theme is read from, and the changes to them.
///
/// ``readOmarchyPalette(directory:config:reader:)`` and
/// ``watchOmarchyPalette(directory:config:reader:)`` read through one of these
/// so the source can be swapped — a reader backed by a nativeapi theme service
/// in place of the file watcher, or an ``InMemoryOmarchyReader`` in a test —
/// without the derivation knowing where the text came from.
public protocol OmarchySourceReader: Sendable {
  /// The text at `path`, or `nil` when it cannot be read.
  func text(at path: String) -> String?
  /// Emits once per change under any of `paths`, and finishes when watching
  /// ends. A reader that cannot watch finishes the stream at once.
  func changes(to paths: [String]) -> AsyncStream<Void>
  /// Omarchy's default locations on this machine.
  var locations: OmarchySourceLocations { get }
}

/// The paths to watch for a theme: the directories the shell swaps, the theme
/// inside each of them, and the user's config.
func omarchyWatchPaths(candidates: [String], userConfig: String?) -> [String] {
  candidates + candidates.map { "\($0)/theme" } + [userConfig].compactMap { $0 }
}

/// The default reader: NativeAPI's file manager, over the staged state
/// directory and the user's config directory.
public struct NativeAPIFileReader: OmarchySourceReader {
  public init() {}

  public func text(at path: String) -> String? {
    let result = NativeAPI.FileManager.shared.readUtf8TextFile(path, maxBytes: 0)
    return result.status == .ok ? result.content ?? "" : nil
  }

  public var locations: OmarchySourceLocations {
    let files = NativeAPI.FileManager.shared
    let base = files.getUserConfigDirectory().map { "\($0)/omarchy" }
    return OmarchySourceLocations(
      themeDirectories: [
        files.getUserStateDirectory().map { "\($0)/omarchy/current" },
        base.map { "\($0)/current" },
      ].compactMap { $0 },
      userConfigDirectory: base
    )
  }

  /// Watch both the directory swapped by Omarchy and edits within the current theme.
  public func changes(to paths: [String]) -> AsyncStream<Void> {
    let files = NativeAPI.FileManager.shared
    return AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
      guard files.isDirectoryWatchingSupported() else { continuation.finish(); return }
      let watches = Set(Set(paths).map(files.watchDirectory).filter { $0 != 0 })
      guard !watches.isEmpty else { continuation.finish(); return }
      let listener = files.addListener { event in
        if case .changed(let id, _) = event, watches.contains(id) { continuation.yield(()) }
      }
      continuation.onTermination = { _ in
        _ = files.removeListener(listener)
        for id in watches { _ = files.unwatchDirectory(id) }
      }
      if listener == 0 { continuation.finish() }
    }
  }
}

/// A reader over a dictionary of file text, for previews and tests.
///
/// ``set(_:at:)`` rewrites a file and tells every watcher of its directory, the
/// way a native directory watch would.
public final class InMemoryOmarchyReader: OmarchySourceReader, @unchecked Sendable {
  private let lock = NSLock()
  private var files: [String: String]
  private var watchers: [Int: AsyncStream<Void>.Continuation] = [:]
  private var nextWatcher = 0

  public var locations: OmarchySourceLocations

  /// - Parameters:
  ///   - files: file text by path (`/omarchy/current/theme/colors.toml`).
  ///   - locations: what a reader without `directory` would look at.
  public init(
    files: [String: String],
    locations: OmarchySourceLocations = OmarchySourceLocations(themeDirectories: [])
  ) {
    self.files = files
    self.locations = locations
  }

  public func text(at path: String) -> String? {
    lock.lock()
    defer { lock.unlock() }
    return files[path]
  }

  /// Rewrites (or, with `nil`, removes) `path` and tells every watcher, the
  /// way a directory watch would.
  public func set(_ text: String?, at path: String) {
    lock.lock()
    files[path] = text
    let continuations = Array(watchers.values)
    lock.unlock()
    for continuation in continuations { continuation.yield() }
  }

  public func changes(to paths: [String]) -> AsyncStream<Void> {
    lock.lock()
    nextWatcher += 1
    let id = nextWatcher
    lock.unlock()
    return AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
      lock.lock()
      watchers[id] = continuation
      lock.unlock()
      continuation.onTermination = { [weak self] _ in
        guard let self else { return }
        self.lock.lock()
        self.watchers[id] = nil
        self.lock.unlock()
      }
    }
  }
}

/// Omarchy's layout on disk for one theme directory, with the files read in
/// the order the shell reads them.
struct OmarchySource: Sendable {
  let candidates: [String]
  let userConfig: String?
  let reader: OmarchySourceReader

  init(directory: String?, config: String?, reader: OmarchySourceReader) {
    self.reader = reader
    if let directory {
      candidates = [directory]
      userConfig = config
    } else {
      let locations = reader.locations
      userConfig = config ?? locations.userConfigDirectory
      candidates = locations.themeDirectories
    }
  }

  private func text(_ path: String) -> String? {
    reader.text(at: path)
  }

  func read() -> OmarchyPalette? {
    for current in candidates {
      let theme = "\(current)/theme"
      guard let colors = text("\(theme)/colors.toml") else { continue }
      let name = text("\(current)/theme.name")?.trimmedWhitespace
      let sources = [
        text("\(theme)/shell.toml"), userConfig.flatMap { text("\($0)/shell.toml") },
      ].compactMap { $0 }
      if let palette = OmarchyPalette.parse(
        colors, name: name == "" ? nil : name,
        colorScheme: text("\(theme)/light.mode") == nil ? nil : .light,
        shellStyle: OmarchyShellStyle.fromShellToml(sources)
      ) {
        return palette
      }
    }
    return nil
  }

  /// The paths to watch: the directories swapped by Omarchy, the theme inside
  /// them, and the user's config.
  var watchPaths: [String] {
    omarchyWatchPaths(candidates: candidates, userConfig: userConfig)
  }

  func changes() -> AsyncStream<Void> {
    reader.changes(to: watchPaths)
  }
}

/// Reads the active Omarchy palette, applying user shell settings after the theme defaults.
public func readOmarchyPalette(
  directory: String? = nil,
  config: String? = nil,
  reader: OmarchySourceReader = NativeAPIFileReader()
) -> OmarchyPalette? {
  OmarchySource(directory: directory, config: config, reader: reader).read()
}

/// Emit the initial palette and subsequent distinct snapshots. NativeAPI coalesces
/// directory notifications and keeps watches alive across atomic replacements.
public func watchOmarchyPalette(
  directory: String? = nil,
  config: String? = nil,
  reader: OmarchySourceReader = NativeAPIFileReader()
) -> AsyncStream<OmarchyPalette?> {
  let source = OmarchySource(directory: directory, config: config, reader: reader)
  return AsyncStream { continuation in
    let task = Task {
      let changes = source.changes()
      var previous = source.read()
      continuation.yield(previous)
      for await _ in changes {
        let next = source.read()
        if next != previous {
          continuation.yield(next)
          previous = next
        }
      }
      continuation.finish()
    }
    continuation.onTermination = { _ in task.cancel() }
  }
}
