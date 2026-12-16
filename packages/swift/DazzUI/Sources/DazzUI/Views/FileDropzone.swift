#if os(macOS)
  import AppKit
  import SwiftUI
  import UniformTypeIdentifiers
  import FluentIcons

  /// File mode filters both drops and panel results. Directory mode returns folder URLs.
  public struct FilePicker {
    public var multiple: Bool
    public var directory: Bool
    public var extensions: [String]
    public init(multiple: Bool = false, directory: Bool = false, extensions: [String] = []) {
      self.multiple = multiple
      self.directory = directory
      self.extensions = extensions.map {
        $0.trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased()
      }.filter { !$0.isEmpty }
    }

    func accepted(_ urls: [URL]) -> [URL] {
      let matches = urls.filter { url in
        guard url.isFileURL,
          let folder = try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory,
          folder == directory
        else { return false }
        return directory || extensions.isEmpty
          || extensions.contains(url.pathExtension.lowercased())
      }
      return multiple ? matches : Array(matches.prefix(1))
    }

    @MainActor public func pick() async -> [URL] {
      let panel = NSOpenPanel()
      panel.canChooseDirectories = directory
      panel.canChooseFiles = !directory
      panel.allowsMultipleSelection = multiple
      if !directory && !extensions.isEmpty {
        panel.allowedContentTypes = extensions.compactMap { UTType(filenameExtension: $0) }
      }
      guard await panel.begin() == .OK else { return [] }
      return accepted(panel.urls)
    }
  }

  public struct FileTrigger: View {
    private let label: String
    private let picker: FilePicker
    private let enabled: Bool
    private let onSelect: ([URL]) async -> Void
    public init(
      _ label: String, picker: FilePicker = FilePicker(), enabled: Bool = true,
      onSelect: @escaping ([URL]) async -> Void
    ) {
      self.label = label
      self.picker = picker
      self.enabled = enabled
      self.onSelect = onSelect
    }
    public var body: some View {
      Button(
        enabled: enabled,
        action: {
          Task {
            let urls = await picker.pick()
            if !urls.isEmpty { await onSelect(urls) }
          }
        }
      ) { Text(label) }
    }
  }

  public struct FileDropzone: View {
    @Environment(\.theme) private var theme
    @State private var targeted = false
    private let picker: FilePicker
    private let label: String
    private let detail: String?
    private let enabled: Bool
    private let onSelect: ([URL]) async -> Void
    public init(
      _ label: String = "Drop files or click to choose", detail: String? = nil,
      picker: FilePicker = FilePicker(), enabled: Bool = true,
      onSelect: @escaping ([URL]) async -> Void
    ) {
      self.label = label
      self.detail = detail
      self.picker = picker
      self.enabled = enabled
      self.onSelect = onSelect
    }
    public var body: some View {
      let v = theme.vars
      let active = targeted && enabled
      let shape = RoundedRectangle(cornerRadius: v.radiusLarge, style: .circular)
      SwiftUI.Button {
        Task {
          let urls = await picker.pick()
          if !urls.isEmpty { await onSelect(urls) }
        }
      } label: {
        VStack(spacing: v.spacing1) {
          Icon(.folder20Regular, size: v.iconLarge)
          Text(label).font(v.labelMedium.font)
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
      .disabled(!enabled)
      .dropDestination(for: URL.self) { urls, _ in
        guard enabled else { return false }
        let results = picker.accepted(urls)
        guard !results.isEmpty else { return false }
        Task { await onSelect(results) }
        return true
      } isTargeted: {
        targeted = $0
      }
    }
  }

  public struct FileItem: View {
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
    public var body: some View {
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
#endif
