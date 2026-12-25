import SwiftUI
import DazzUIMobile

// MARK: - Button

struct ButtonExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var tapCount = 0
  @State private var lastAction = "Tap any button to inspect its action."
  @State private var isFavorite = false
  @State private var isPlaying = false
  @State private var isBusy = false
  @State private var selectedSize: ButtonSizeOption = .regular

  var body: some View {
    List {
      Section("Status") {
        HStack(spacing: 12) {
          VStack(alignment: .leading, spacing: 2) {
            Text(lastAction)
              .font(.subheadline.weight(.medium))
              .foregroundStyle(palette.colorContent)
            Text("Total activations: \(tapCount)")
              .font(.caption)
              .monospacedDigit()
              .foregroundStyle(palette.colorContentSecondary)
          }

          Spacer()

          if tapCount > 0 {
            Button("Reset") {
              tapCount = 0
              lastAction = "Counter reset."
            }
            .buttonStyle(.borderless)
            .font(.caption.weight(.semibold))
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("Styles") {
        VStack(alignment: .leading, spacing: 12) {
          HStack(spacing: 10) {
            Button("Prominent") { record("Bordered Prominent") }
              .buttonStyle(.borderedProminent)

            Button("Bordered") { record("Bordered") }
              .buttonStyle(.bordered)
          }

          HStack(spacing: 16) {
            Button("Borderless") { record("Borderless") }
              .buttonStyle(.borderless)

            Button("Plain") { record("Plain") }
              .buttonStyle(.plain)
              .foregroundStyle(palette.accentText)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Roles & Semantic Tints") {
        VStack(alignment: .leading, spacing: 12) {
          HStack(spacing: 10) {
            Button("Delete", role: .destructive) { record("Destructive Prominent") }
              .buttonStyle(.borderedProminent)

            Button("Remove", role: .destructive) { record("Destructive Bordered") }
              .buttonStyle(.bordered)

            Button("Cancel", role: .cancel) { record("Cancel") }
              .buttonStyle(.bordered)
          }

          HStack(spacing: 10) {
            Button("Success") { record("Success Tint") }
              .buttonStyle(.borderedProminent)
              .tint(palette.success)

            Button("Warning") { record("Warning Tint") }
              .buttonStyle(.borderedProminent)
              .tint(palette.warn)

            Button("Info") { record("Info Tint") }
              .buttonStyle(.borderedProminent)
              .tint(palette.info)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Control Sizes & Border Shapes") {
        Picker("Interactive Size", selection: $selectedSize) {
          ForEach(ButtonSizeOption.allCases) { option in
            Text(option.title).tag(option)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        VStack(alignment: .leading, spacing: 12) {
          HStack(spacing: 10) {
            Button("Capsule") { record("\(selectedSize.title) Capsule") }
              .buttonStyle(.borderedProminent)
              #if os(iOS)
              .buttonBorderShape(.capsule)
              #endif
              .controlSize(selectedSize.controlSize)

            Button("Rounded") { record("\(selectedSize.title) Rounded") }
              .buttonStyle(.bordered)
              #if os(iOS)
              .buttonBorderShape(.roundedRectangle(radius: 10))
              #endif
              .controlSize(selectedSize.controlSize)
          }

          HStack(spacing: 8) {
            Button("Mini") { record("Mini") }
              .buttonStyle(.bordered)
              .controlSize(.mini)

            Button("Small") { record("Small") }
              .buttonStyle(.bordered)
              .controlSize(.small)

            Button("Regular") { record("Regular") }
              .buttonStyle(.bordered)
              .controlSize(.regular)

            Button("Large") { record("Large") }
              .buttonStyle(.bordered)
              .controlSize(.large)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Icons, Groups & Stateful Actions") {
        HStack(spacing: 12) {
          Button {
            isFavorite.toggle()
            record(isFavorite ? "Marked Favorite" : "Removed Favorite")
          } label: {
            ExampleLabel(
              isFavorite ? "Favorited" : "Favorite",
              icon: isFavorite ? .starFilled : .star
            )
          }
          .buttonStyle(.bordered)

          Button {
            isBusy.toggle()
            record(isBusy ? "Started Loading" : "Stopped Loading")
          } label: {
            HStack(spacing: 6) {
              if isBusy {
                ProgressView()
                  .controlSize(.small)
              }
              Text(isBusy ? "Working…" : "Run Task")
            }
          }
          .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        ControlGroup {
          Button {
            record("Previous Track")
          } label: {
            ExampleLabel("Previous", icon: .backward)
          }

          Button {
            isPlaying.toggle()
            record(isPlaying ? "Playing" : "Paused")
          } label: {
            ExampleLabel(
              isPlaying ? "Pause" : "Play",
              icon: isPlaying ? .pause : .play
            )
          }

          Button {
            record("Next Track")
          } label: {
            ExampleLabel("Next", icon: .forward)
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("Disabled States") {
        HStack(spacing: 10) {
          Button("Prominent") {}
            .buttonStyle(.borderedProminent)
            .disabled(true)

          Button("Bordered") {}
            .buttonStyle(.bordered)
            .disabled(true)

          Button("Delete", role: .destructive) {}
            .buttonStyle(.bordered)
            .disabled(true)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }

  private func record(_ action: String) {
    tapCount += 1
    lastAction = "Triggered \(action)"
  }
}

private enum ButtonSizeOption: String, CaseIterable, Identifiable {
  case mini
  case small
  case regular
  case large

  var id: String { rawValue }

  var title: String {
    switch self {
    case .mini: return "Mini"
    case .small: return "Small"
    case .regular: return "Regular"
    case .large: return "Large"
    }
  }

  var controlSize: ControlSize {
    switch self {
    case .mini: return .mini
    case .small: return .small
    case .regular: return .regular
    case .large: return .large
    }
  }
}

// MARK: - Menu

struct MenuExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var selectedSort: MenuSortField = .name
  @State private var sortAscending = true
  @State private var selectedExportFormat: MenuExportFormat = .pdf
  @State private var showHiddenItems = false
  @State private var includeMetadata = true
  @State private var lastAction = "Choose an item from any menu."

  var body: some View {
    List {
      Section("Current State") {
        LabeledContent("Last Action", value: lastAction)
          .listRowBackground(palette.cell)
        LabeledContent(
          "Sort Order",
          value: "\(selectedSort.title) (\(sortAscending ? "Ascending" : "Descending"))"
        )
        .listRowBackground(palette.cell)
        LabeledContent("Export Format", value: selectedExportFormat.title)
          .listRowBackground(palette.cell)
      }

      Section("Standard Menus") {
        HStack(spacing: 12) {
          Menu {
            Button {
              lastAction = "New Item"
            } label: {
              ExampleLabel("New Item", icon: .plus)
            }

            Button {
              lastAction = "Duplicate"
            } label: {
              ExampleLabel("Duplicate", icon: .duplicate)
            }

            Divider()

            Button(role: .destructive) {
              lastAction = "Delete Selected"
            } label: {
              ExampleLabel("Delete", icon: .trash)
            }
          } label: {
            ExampleLabel("Actions", icon: .ellipsisCircle)
          }
          .buttonStyle(.bordered)

          Menu {
            ForEach(MenuExportFormat.allCases) { format in
              Button {
                selectedExportFormat = format
                lastAction = "Exported as \(format.title)"
              } label: {
                ExampleLabel(format.title, icon: format.icon)
              }
            }
          } label: {
            Text("Quick Export")
          } primaryAction: {
            lastAction = "Quick Export (\(selectedExportFormat.title))"
          }
          .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Nested Submenus & Pickers") {
        Menu {
          Picker("Sort By", selection: $selectedSort) {
            ForEach(MenuSortField.allCases) { field in
              ExampleLabel(field.title, icon: field.icon).tag(field)
            }
          }

          Divider()

          Button {
            sortAscending.toggle()
            lastAction = sortAscending ? "Sorted Ascending" : "Sorted Descending"
          } label: {
            ExampleLabel(
              sortAscending ? "Ascending" : "Descending",
              icon: sortAscending ? .arrowUp : .arrowDown
            )
          }

          Menu("Display Options") {
            Toggle("Show Hidden Items", isOn: $showHiddenItems)
            Toggle("Include Metadata", isOn: $includeMetadata)
          }
        } label: {
          HStack {
            ExampleLabel("View Options", icon: .sliders)
              .foregroundStyle(palette.colorContent)
            Spacer()
            Text(selectedSort.title)
              .font(.subheadline)
              .foregroundStyle(palette.accentText)
            ExampleIconView(.chevronsUpDown, size: 12)
              .foregroundStyle(palette.colorContentSubtle)
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("ControlGroup & Menu Order") {
        HStack(spacing: 12) {
          Menu {
            ControlGroup {
              Button {
                lastAction = "Cut"
              } label: {
                ExampleLabel("Cut", icon: .scissors)
              }
              Button {
                lastAction = "Copy"
              } label: {
                ExampleLabel("Copy", icon: .copy)
              }
              Button {
                lastAction = "Paste"
              } label: {
                ExampleLabel("Paste", icon: .paste)
              }
            }

            Divider()

            Button {
              lastAction = "Select All"
            } label: {
              ExampleLabel("Select All", icon: .selectAll)
            }

            Button {
              lastAction = "Clear Formatting"
            } label: {
              ExampleLabel("Clear Formatting", icon: .eraser)
            }
          } label: {
            ExampleLabel("Edit Menu", icon: .edit)
          }
          .buttonStyle(.bordered)
          .menuOrder(.fixed)

          Menu("Priority Order") {
            Button("Primary Action") { lastAction = "Primary Action" }
            Button("Secondary Action") { lastAction = "Secondary Action" }
            Button("Archive") { lastAction = "Archive" }
          }
          .buttonStyle(.bordered)
          #if os(iOS)
          .menuOrder(.priority)
          #endif
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Disabled State") {
        Menu {
          Button("Unavailable") {}
        } label: {
          ExampleLabel("Disabled Menu", icon: .lock)
        }
        .buttonStyle(.bordered)
        .disabled(true)
        .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

private enum MenuSortField: String, CaseIterable, Identifiable {
  case name
  case modified
  case size
  case kind

  var id: String { rawValue }

  var title: String {
    switch self {
    case .name: return "Name"
    case .modified: return "Date Modified"
    case .size: return "Size"
    case .kind: return "Kind"
    }
  }

  var icon: ExampleIcon {
    switch self {
    case .name: return .textFormat
    case .modified: return .clock
    case .size: return .hardDrive
    case .kind: return .tag
    }
  }
}

private enum MenuExportFormat: String, CaseIterable, Identifiable {
  case pdf
  case png
  case svg

  var id: String { rawValue }

  var title: String {
    switch self {
    case .pdf: return "PDF Document"
    case .png: return "PNG Image"
    case .svg: return "SVG Vector"
    }
  }

  var icon: ExampleIcon {
    switch self {
    case .pdf: return .richDocument
    case .png: return .photo
    case .svg: return .penTool
    }
  }
}

// MARK: - ContextMenu

struct ContextMenuExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var items: [ContextMenuSampleItem] = ContextMenuSampleItem.defaults
  @State private var lastAction = "Touch and hold any card or row below."

  var body: some View {
    List {
      Section("Interaction Log") {
        HStack(spacing: 10) {
          ExampleIconView(.handTap, size: 18)
            .foregroundStyle(palette.accentText)
          Text(lastAction)
            .font(.subheadline)
            .foregroundStyle(palette.colorContent)
          Spacer()
          if items.count < ContextMenuSampleItem.defaults.count {
            Button("Restore") {
              items = ContextMenuSampleItem.defaults
              lastAction = "Restored all items."
            }
            .buttonStyle(.borderless)
            .font(.caption.weight(.semibold))
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("Interactive Cards") {
        ForEach(items) { item in
          cardView(for: item)
            #if os(iOS)
            .contextMenu {
              contextMenuActions(for: item)
            } preview: {
              previewCard(for: item)
            }
            #else
            .contextMenu {
              contextMenuActions(for: item)
            }
            #endif
            .listRowBackground(palette.cell)
        }
      }

      Section("List Rows") {
        ForEach(items) { item in
          HStack(spacing: 12) {
            ExampleIconView(item.icon, size: 18)
              .foregroundStyle(palette.ink(for: item.tone))
              .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
              Text(item.title)
                .font(.body.weight(.medium))
                .foregroundStyle(palette.colorContent)
              Text(item.folder)
                .font(.caption)
                .foregroundStyle(palette.colorContentSecondary)
            }

            Spacer()

            if item.isPinned {
              ExampleIconView(.pinFilled, size: 12)
                .foregroundStyle(palette.accentText)
            }
            if item.isFlagged {
              ExampleIconView(.flagFilled, size: 12)
                .foregroundStyle(palette.warnText)
            }
          }
          .contextMenu {
            contextMenuActions(for: item)
          }
          .listRowBackground(palette.cell)
        }
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }

  private func cardView(for item: ContextMenuSampleItem) -> some View {
    HStack(spacing: 12) {
      ExampleIconView(item.icon, size: 20)
        .foregroundStyle(palette.ink(for: item.tone))
        .frame(width: 40, height: 40)
        .background(palette.surface(for: item.tone), in: RoundedRectangle(cornerRadius: 10))
        .overlay(
          RoundedRectangle(cornerRadius: 10)
            .strokeBorder(palette.hairline(for: item.tone), lineWidth: 1)
        )

      VStack(alignment: .leading, spacing: 4) {
        HStack(spacing: 6) {
          Text(item.title)
            .font(.headline)
            .foregroundStyle(palette.colorContent)
          if item.isPinned {
            ExampleIconView(.pinFilled, size: 12)
              .foregroundStyle(palette.accentText)
          }
          if item.isFlagged {
            ExampleIconView(.flagFilled, size: 12)
              .foregroundStyle(palette.warnText)
          }
        }
        Text(item.subtitle)
          .font(.subheadline)
          .foregroundStyle(palette.colorContentSecondary)
      }

      Spacer()

      Text(item.folder)
        .font(.caption.weight(.medium))
        .foregroundStyle(palette.ink(for: item.tone))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(palette.surface(for: item.tone), in: Capsule())
    }
    .padding(.vertical, 4)
  }

  private func previewCard(for item: ContextMenuSampleItem) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(spacing: 10) {
        ExampleIconView(item.icon, size: 22)
          .foregroundStyle(palette.ink(for: item.tone))
        Text(item.title)
          .font(.headline)
          .foregroundStyle(palette.colorContent)
      }
      Text(item.subtitle)
        .font(.subheadline)
        .foregroundStyle(palette.colorContentSecondary)
      HStack(spacing: 8) {
        ExampleLabel(item.folder, icon: .folder, size: 12)
        if item.isPinned {
          ExampleLabel("Pinned", icon: .pinFilled, size: 12)
        }
        if item.isFlagged {
          ExampleLabel("Flagged", icon: .flagFilled, size: 12)
        }
      }
      .font(.caption)
      .foregroundStyle(palette.accentText)
    }
    .padding(16)
    .frame(width: 280, alignment: .leading)
    .background(palette.colorSurfaceRaised)
  }

  @ViewBuilder
  private func contextMenuActions(for item: ContextMenuSampleItem) -> some View {
    Button {
      togglePin(for: item.id)
    } label: {
      ExampleLabel(
        item.isPinned ? "Unpin" : "Pin to Top",
        icon: item.isPinned ? .pinOff : .pin
      )
    }

    Button {
      toggleFlag(for: item.id)
    } label: {
      ExampleLabel(
        item.isFlagged ? "Remove Flag" : "Flag Item",
        icon: item.isFlagged ? .flagOff : .flag
      )
    }

    Menu {
      ForEach(["Inbox", "Active", "Reference"], id: \.self) { folder in
        Button(folder) {
          move(item.id, to: folder)
        }
      }
    } label: {
      ExampleLabel("Move to Folder", icon: .folder)
    }

    Divider()

    Button(role: .destructive) {
      archive(item.id)
    } label: {
      ExampleLabel("Archive", icon: .archive)
    }
  }

  private func togglePin(for id: String) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    items[index].isPinned.toggle()
    lastAction = "\(items[index].isPinned ? "Pinned" : "Unpinned") \(items[index].title)"
  }

  private func toggleFlag(for id: String) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    items[index].isFlagged.toggle()
    lastAction = "\(items[index].isFlagged ? "Flagged" : "Cleared flag on") \(items[index].title)"
  }

  private func move(_ id: String, to folder: String) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    items[index].folder = folder
    lastAction = "Moved \(items[index].title) to \(folder)"
  }

  private func archive(_ id: String) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    let title = items[index].title
    items.remove(at: index)
    lastAction = "Archived \(title)"
  }
}

private struct ContextMenuSampleItem: Identifiable {
  let id: String
  let title: String
  let subtitle: String
  let icon: ExampleIcon
  let tone: MobileTone
  var folder: String
  var isPinned: Bool
  var isFlagged: Bool

  static let defaults: [ContextMenuSampleItem] = [
    ContextMenuSampleItem(
      id: "tokens",
      title: "Colour Tokens",
      subtitle: "Surface, content, and semantic accent roles.",
      icon: .palette,
      tone: .accent,
      folder: "Active",
      isPinned: true,
      isFlagged: false
    ),
    ContextMenuSampleItem(
      id: "motion",
      title: "Motion Curves",
      subtitle: "Spring transitions and adaptive timing specs.",
      icon: .waveform,
      tone: .info,
      folder: "Reference",
      isPinned: false,
      isFlagged: true
    ),
    ContextMenuSampleItem(
      id: "contrast",
      title: "Contrast Audit",
      subtitle: "Verification across tinted and minimal variants.",
      icon: .shieldCheck,
      tone: .success,
      folder: "Inbox",
      isPinned: false,
      isFlagged: false
    ),
  ]
}

// MARK: - Link & ShareLink

struct LinkAndShareExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var shareNote = "Exploring native SwiftUI controls themed with DazzUIMobile."
  @State private var includeSubject = true
  @State private var copiedFeedback = false

  private let swiftURL = URL(string: "https://swift.org")!
  private let swiftUIURL = URL(string: "https://developer.apple.com/documentation/swiftui")!

  var body: some View {
    List {
      Section("Links") {
        Link("Swift.org", destination: swiftURL)
          .listRowBackground(palette.cell)

        Link(destination: swiftUIURL) {
          ExampleLabel("SwiftUI Documentation", icon: .book)
        }
        .listRowBackground(palette.cell)

        HStack(spacing: 10) {
          Link(destination: swiftURL) {
            ExampleLabel("Open Website", icon: .compass)
          }
          .buttonStyle(.borderedProminent)

          Link(destination: swiftUIURL) {
            ExampleLabel("Docs", icon: .externalLink)
          }
          .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        Link("Disabled Link", destination: swiftURL)
          .disabled(true)
          .listRowBackground(palette.cell)
      }

      Section("ShareLink") {
        TextField("Message to share", text: $shareNote)
          .listRowBackground(palette.cell)

        Toggle("Include Subject", isOn: $includeSubject)
          .listRowBackground(palette.cell)

        HStack(spacing: 10) {
          #if os(iOS) || os(macOS)
          if includeSubject {
            ShareLink(
              item: shareNote,
              subject: Text("DazzUIMobile Note"),
              message: Text(shareNote)
            ) {
              ExampleLabel("Share Note", icon: .share)
            }
            .buttonStyle(.borderedProminent)
          } else {
            ShareLink(item: shareNote) {
              ExampleLabel("Share Note", icon: .share)
            }
            .buttonStyle(.borderedProminent)
          }
          #else
          ShareLink(item: includeSubject ? "DazzUIMobile Note: \(shareNote)" : shareNote) {
            ExampleLabel("Share Note", icon: .share)
          }
          .buttonStyle(.borderedProminent)
          #endif

          ShareLink(item: swiftUIURL) {
            ExampleLabel("Share URL", icon: .link)
          }
          .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        ShareLink("Disabled Share", item: swiftURL)
          .disabled(true)
          .listRowBackground(palette.cell)
      }

      Section("Grouped Actions") {
        ControlGroup {
          Link(destination: swiftUIURL) {
            ExampleLabel("Open", icon: .compass)
          }

          ShareLink(item: swiftUIURL) {
            ExampleLabel("Share", icon: .share)
          }

          Button {
            copiedFeedback.toggle()
          } label: {
            ExampleLabel(
              copiedFeedback ? "Saved" : "Bookmark",
              icon: copiedFeedback ? .bookmarkFilled : .bookmark
            )
          }
        }
        .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}
