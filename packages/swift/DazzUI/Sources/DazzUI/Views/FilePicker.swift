import class NativeAPI.FileDialog
import enum NativeAPI.FileDialogMode
import class NativeAPI.HostWindowAnchor
import class NativeAPI.Window
import SwiftUI

/// Selects files or folders through the host file dialog.
public struct FilePicker {
  public var multiple: Bool
  public var directory: Bool
  public var extensions: [String] {
    didSet { extensions = Self.normalized(extensions) }
  }

  public init(multiple: Bool = false, directory: Bool = false, extensions: [String] = []) {
    self.multiple = multiple
    self.directory = directory
    self.extensions = Self.normalized(extensions)
  }

  private static func normalized(_ extensions: [String]) -> [String] {
    extensions.compactMap { value in
      guard let start = value.firstIndex(where: { $0 != "." }),
        let end = value.lastIndex(where: { $0 != "." })
      else { return nil }
      return value[start...end].lowercased()
    }
  }

  var mode: FileDialogMode {
    if directory { return multiple ? .selectFolders : .selectFolder }
    return multiple ? .openFiles : .openFile
  }

  public var isSupported: Bool { FileDialog.isModeSupported(mode) }

  var fileTypes: [String] {
    directory ? [] : extensions.map { "." + $0 }
  }

  /// Drops and native selections use the same extension and count limits.
  func acceptedPaths(_ paths: [String]) -> [String] {
    let types = fileTypes
    let matches = types.isEmpty ? paths : paths.filter { path in
      let name = path.lowercased()
      return types.contains { name.hasSuffix($0) }
    }
    return multiple ? matches : Array(matches.prefix(1))
  }

  /// Some hosts supply file contents without granting access to a local path.
  public enum Selection: Equatable, Sendable {
    case path(String)
    case file(name: String, mimeType: String?, dataBase64: String)

    var path: String? {
      if case .path(let value) = self { return value }
      return nil
    }
  }

  /// Returns local paths and URIs only. Use pickFiles() for in-memory selections.
  @MainActor public func pick() async -> [String] {
    await pickFiles().compactMap(\.path)
  }

  @MainActor public func pickFiles(in window: NativeAPI.Window? = nil) async -> [Selection] {
    guard !Task.isCancelled else { return [] }
    let files: [Selection] = await withCheckedContinuation { continuation in
      select(in: window) { continuation.resume(returning: $0) }
    }
    return Task.isCancelled ? [] : files
  }

  /// Open directly from the button action so browser user activation is still valid.
  @MainActor func select(in window: NativeAPI.Window?, completion: @escaping ([Selection]) -> Void) {
    guard isSupported, let dialog = FileDialog.create(mode) else { completion([]); return }
    if let window { _ = dialog.setParentWindow(window) }
    guard fileTypes.isEmpty || dialog.setFileTypes(fileTypes) else {
      dialog.dispose()
      completion([])
      return
    }
    dialog.openAsync { accepted in
      Task { @MainActor in
        defer { dialog.dispose() }
        guard accepted, dialog.result == .accepted else { completion([]); return }
        let paths = dialog.paths
        if !paths.isEmpty {
          completion(acceptedPaths(paths).map(Selection.path))
          return
        }
        let files = embeddedFiles(
          count: dialog.selectedFileCount, name: dialog.getSelectedFileName,
          mimeType: dialog.getSelectedFileMimeType, data: dialog.getSelectedFileDataBase64)
        completion(files)
      }
    }
  }

  func embeddedFiles(
    count: UInt, name: (UInt) -> String?, mimeType: (UInt) -> String?, data: (UInt) -> String?
  ) -> [Selection] {
    guard !directory else { return [] }
    var files: [Selection] = []
    for index in 0..<count {
      guard let filename = name(index), !filename.isEmpty, !acceptedPaths([filename]).isEmpty,
        let payload = data(index)
      else { continue }
      files.append(.file(name: filename, mimeType: mimeType(index), dataBase64: payload))
      if !multiple { break }
    }
    return files
  }
}

public struct FileTrigger: View {
  private let label: String
  private let picker: FilePicker
  private let enabled: Bool
  private let onSelect: ([FilePicker.Selection]) async -> Void
  @Environment(\.dazzWindow) private var window
  @StateObject private var host = HostWindowAnchor()

  public init(
    _ label: String, picker: FilePicker = FilePicker(), enabled: Bool = true,
    onSelect: @escaping ([String]) async -> Void
  ) {
    self.init(files: label, picker: picker, enabled: enabled) { files in
      let paths = files.compactMap(\.path)
      if !paths.isEmpty { await onSelect(paths) }
    }
  }

  /// Receive both file contents and path-based selections.
  public init(
    files label: String, picker: FilePicker = FilePicker(), enabled: Bool = true,
    onSelect: @escaping ([FilePicker.Selection]) async -> Void
  ) {
    self.label = label
    self.picker = picker
    self.enabled = enabled
    self.onSelect = onSelect
  }

  public var body: some View {
    Button(
      enabled: enabled && picker.isSupported,
      action: {
        picker.select(in: window ?? host.window) { files in
          if !files.isEmpty { Task { await onSelect(files) } }
        }
      }
    ) { Text(label) }
    .nativeWindowAnchor(host)
  }
}
