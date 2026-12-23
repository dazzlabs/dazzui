import FluentIcons
import NativeAPI
import SwiftUI

public struct FileDropzone: SwiftUI.View {
  @Environment(\.theme) private var theme
  @Environment(\.dazzWindow) private var window
  @StateObject private var host = HostWindowAnchor()
  @State private var targeted = false
  private let picker: FilePicker
  private let label: String?
  private let detail: String?
  private let enabled: Bool
  private let onSelect: ([FilePicker.Selection]) async -> Void

  public init(
    _ label: String? = nil, detail: String? = nil,
    picker: FilePicker = FilePicker(), enabled: Bool = true,
    onSelect: @escaping ([String]) async -> Void
  ) {
    self.init(files: label, detail: detail, picker: picker, enabled: enabled) { files in
      let paths = files.compactMap(\.path)
      if !paths.isEmpty { await onSelect(paths) }
    }
  }

  /// Also deliver selections from hosts that provide contents without a local path.
  public init(
    files label: String?, detail: String? = nil,
    picker: FilePicker = FilePicker(), enabled: Bool = true,
    onSelect: @escaping ([FilePicker.Selection]) async -> Void
  ) {
    self.label = label
    self.detail = detail
    self.picker = picker
    self.enabled = enabled
    self.onSelect = onSelect
  }

  public var body: some SwiftUI.View {
    let kind = picker.directory ? "folders" : "files"
    #if os(macOS)
      // Window-level DropTarget cannot distinguish files from folders yet.
      trigger("Drop " + kind + (picker.isSupported ? " or click to choose" : ""))
        .dropDestination(for: URL.self) { urls, _ in
          guard enabled else { return false }
          let paths = urls.compactMap { url -> String? in
            guard url.isFileURL,
              let folder = try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory,
              folder == picker.directory
            else { return nil }
            return url.path
          }
          let results = picker.acceptedPaths(paths)
          guard !results.isEmpty else { return false }
          Task { await onSelect(results.map(FilePicker.Selection.path)) }
          return true
        } isTargeted: {
          targeted = $0
        }
    #else
      trigger("Choose " + kind)
    #endif
  }

  private func trigger(_ prompt: String) -> some SwiftUI.View {
    let v = theme.vars
    let active = targeted && enabled
    let shape = RoundedRectangle(cornerRadius: v.radiusLarge, style: .circular)
    return SwiftUI.Button {
      picker.select(in: window ?? host.window) { files in
        if !files.isEmpty { Task { await onSelect(files) } }
      }
    } label: {
      VStack(spacing: v.spacing1) {
        Icon(.folder20Regular, size: v.iconLarge)
        Text(label ?? prompt)
          .font(v.labelMedium.font)
        if let detail { Text(detail).font(v.bodySmall.font).foregroundStyle(v.colorContentMuted) }
      }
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
    .disabled(!enabled || !picker.isSupported)
  }
}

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
      Icon(.document20Regular, size: v.iconMedium)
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
          label: "Remove " + name, icon: .dismiss12Regular, size: .small, action: onRemove)
      }
    }
    .font(v.bodySmall.font)
    .padding(v.spacing2)
    .background(v.colorSurfaceMuted)
    .clipShape(RoundedRectangle(cornerRadius: v.radiusMedium, style: .circular))
  }
}
