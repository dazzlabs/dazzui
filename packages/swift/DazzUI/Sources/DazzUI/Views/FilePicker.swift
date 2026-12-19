import class NativeAPI.FileDialog
import enum NativeAPI.FileDialogMode
import SwiftUI

/// Selects files or folders and returns the paths supplied by NativeAPI.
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

  var mode: FileDialogMode? {
    if directory { return multiple ? nil : .selectFolder }
    return multiple ? .openFiles : .openFile
  }

  /// NativeAPI currently supports selecting only one directory at a time.
  public var isSupported: Bool { mode != nil && FileDialog.isSupported() }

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

  /// Returns an empty list on cancellation, failure or an unsupported mode.
  @MainActor public func pick() async -> [String] {
    guard !Task.isCancelled, let mode, FileDialog.isSupported(),
      let dialog = FileDialog.create(mode)
    else { return [] }
    defer { dialog.dispose() }
    let types = fileTypes
    guard types.isEmpty || dialog.setFileTypes(types) else { return [] }
    guard dialog.open(), dialog.result == .accepted, !Task.isCancelled else { return [] }
    return acceptedPaths(dialog.paths)
  }
}

public struct FileTrigger: View {
  private let label: String
  private let picker: FilePicker
  private let enabled: Bool
  private let onSelect: ([String]) async -> Void
  public init(
    _ label: String, picker: FilePicker = FilePicker(), enabled: Bool = true,
    onSelect: @escaping ([String]) async -> Void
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
        Task {
          let paths = await picker.pick()
          if !paths.isEmpty { await onSelect(paths) }
        }
      }
    ) { Text(label) }
  }
}
