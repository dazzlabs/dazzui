import NativeAPI

/// Prefer the staged state directory over legacy themes in the config directory.
private struct OmarchySource: Sendable {
  let candidates: [String]
  let userConfig: String?

  init(directory: String?, config: String?) {
    let files = NativeAPI.FileManager.shared
    if let directory {
      candidates = [directory]
      userConfig = config
    } else {
      let base = files.getUserConfigDirectory().map { "\($0)/omarchy" }
      userConfig = config ?? base
      candidates = [
        files.getUserStateDirectory().map { "\($0)/omarchy/current" },
        base.map { "\($0)/current" },
      ].compactMap { $0 }
    }
  }

  private func text(_ path: String) -> String? {
    let result = NativeAPI.FileManager.shared.readUtf8TextFile(path, maxBytes: 0)
    return result.status == .ok ? result.content ?? "" : nil
  }

  func read() -> OmarchyPalette? {
    for current in candidates {
      let theme = "\(current)/theme"
      guard let colors = text("\(theme)/colors.toml") else { continue }
      let name = text("\(current)/theme.name").flatMap { value -> String? in
        guard let start = value.firstIndex(where: { !$0.isWhitespace }),
          let end = value.lastIndex(where: { !$0.isWhitespace })
        else { return nil }
        return String(value[start...end])
      }
      let sources = [
        text("\(theme)/shell.toml"), userConfig.flatMap { text("\($0)/shell.toml") },
      ].compactMap { $0 }
      if let palette = OmarchyPalette.parse(
        colors, name: name, colorScheme: text("\(theme)/light.mode") == nil ? nil : .light,
        shellStyle: OmarchyShellStyle.fromShellToml(sources)
      ) {
        return palette
      }
    }
    return nil
  }

  /// Watch both the directory swapped by Omarchy and edits within the current theme.
  func changes() -> AsyncStream<Void> {
    let files = NativeAPI.FileManager.shared
    let paths = candidates + candidates.map { "\($0)/theme" } + [userConfig].compactMap { $0 }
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

/// Reads the active Omarchy palette, applying user shell settings after the theme defaults.
public func readOmarchyPalette(
  directory: String? = nil, config: String? = nil
) -> OmarchyPalette? {
  OmarchySource(directory: directory, config: config).read()
}

/// Emit the initial palette and subsequent distinct snapshots. NativeAPI coalesces
/// directory notifications and keeps watches alive across atomic replacements.
public func watchOmarchyPalette(
  directory: String? = nil, config: String? = nil
) -> AsyncStream<OmarchyPalette?> {
  let source = OmarchySource(directory: directory, config: config)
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
