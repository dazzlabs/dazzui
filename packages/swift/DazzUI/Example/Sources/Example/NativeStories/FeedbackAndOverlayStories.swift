import DazzUI
import SwiftUI

extension NativeStories {
  // MARK: - Banner

  static let banner = GalleryStory(
    id: "banner",
    name: "Banner",
    summary: "A dismissible notice spanning the top of a panel.",
    preview: { SyncBannerDemo() },
    examples: [
      GalleryExample(title: "Neutral") {
        Banner("Viewing a read-only copy.")
      },
      GalleryExample(title: "Update available") {
        Banner(
          "Restart to finish installing updates.", tint: .primary, icon: ExampleIcon.info.glyph,
          dismissible: true)
      },
      GalleryExample(title: "Success") {
        Banner("All changes synced.", tint: .success, icon: ExampleIcon.checkmarkCircle.glyph)
      },
      GalleryExample(title: "Warning") {
        Banner(
          "Storage is almost full.", tint: .warning, icon: ExampleIcon.warning.glyph, dismissible: true)
      },
      GalleryExample(title: "Retry or dismiss") {
        SyncBannerDemo()
      },
    ]
  )

  // MARK: - CommandPalette

  static let commandPalette = GalleryStory(
    id: "command-palette",
    name: "CommandPalette",
    summary: "Search and execute grouped or nested commands from the keyboard.",
    preview: { CommandPaletteDemo() },
    examples: [
      GalleryExample(title: "Groups and recent files") { CommandPaletteDemo() },
      GalleryExample(title: "Loading") { CommandPaletteDemo(loading: true) },
      GalleryExample(title: "No matches") { CommandPaletteDemo(empty: true) },
    ]
  )

  // MARK: - Desktop controls

  static let desktopControls = GalleryStory(
    id: "desktop-controls",
    name: "Desktop controls",
    summary: "Menu structure, pinned documents, marked scales and text editing.",
    preview: { DesktopMenuDemo(surface: .menu) },
    examples: [
      GalleryExample(title: "Context menu") {
        DesktopMenuDemo(surface: .context)
      },
      GalleryExample(title: "Menubar") {
        DesktopMenuDemo(surface: .bar)
      },
      GalleryExample(title: "Pinned files and movable drafts") {
        DesktopTabsDemo()
      },
      GalleryExample(title: "Marked scale") {
        DesktopSliderDemo(vertical: false)
      },
      GalleryExample(title: "Vertical scale") {
        DesktopSliderDemo(vertical: true)
      },
      GalleryExample(title: "Clear input") {
        DesktopClearableFieldDemo()
      },
      GalleryExample(title: "Growing notes") {
        DesktopMultilineFieldDemo()
      },
      GalleryExample(
        title: "Right to left with a style nonce",
        note:
          "SwiftUI uses the layout direction environment. A style nonce applies only to the web."
      ) {
        DesktopRTLSliderDemo()
      },
      GalleryExample(
        title: "Generic layout primitives",
        note: "WrappingLayout flows tags across lines, MaxWidthLayout hugs short text before wrapping, and FillHeightLayout fills scroll view height."
      ) {
        GenericLayoutsDemo()
      },
      GalleryExample(
        title: "Reorderable list with ReorderHandle",
        note: "Focus a handle and press Up/Down arrows or drag vertically to reorder items without platform drag-and-drop dependencies."
      ) {
        ReorderableListDemo()
      },
    ]
  )

  // MARK: - Guidance

  static let guidance = GalleryStory(
    id: "guidance",
    name: "Guidance",
    summary: "Confirm an action, tour a feature and guide setup.",
    preview: { GuidancePopconfirmDemo() },
    examples: [
      GalleryExample(title: "Popconfirm") { GuidancePopconfirmDemo() },
      GalleryExample(title: "TeachingTip") {
        TeachingTip(steps: [
          (title: "Pin a project", description: "Keep a project in the sidebar."),
          (title: "Open quickly", description: "Press ⌘ K to search your projects."),
        ]) { trigger in
          DazzUI.Button("Tour", action: trigger.toggle)
        }
      },
      GalleryExample(title: "Wizard") { GuidanceWizardDemo() },
      GalleryExample(title: "LoadingOverlay") { GuidanceLoadingOverlayDemo(busy: true) },
      GalleryExample(title: "Ready") { GuidanceLoadingOverlayDemo(busy: false) },
      GalleryExample(title: "ShortcutsDialog") { GuidanceShortcutsDemo() },
    ]
  )

  // MARK: - StatusDot

  static let statusDot = GalleryStory(
    id: "status-dot",
    name: "StatusDot",
    summary: "Use a dot alone or place an Indicator over an avatar without resizing it.",
    preview: {
      Indicator(.success, label: "Online") { Avatar("Mira Chen") }
    },
    examples: [
      GalleryExample(title: "Semantic colors") {
        HStack(spacing: 12) {
          StatusDot(.neutral, label: "neutral")
          StatusDot(.primary, label: "primary")
          StatusDot(.success, label: "success")
          StatusDot(.warning, label: "warning")
          StatusDot(.danger, label: "danger")
        }
      },
      GalleryExample(title: "Busy") {
        Indicator(.primary, busy: true, label: "Busy") { Avatar("Mira Chen") }
      },
    ]
  )

  #if os(macOS) || os(Windows) || os(Linux)
    // MARK: - FindReplaceBar

    static let findReplaceBar = GalleryStory(
      id: "find-replace-bar",
      name: "FindReplaceBar",
      summary: "A floating search panel with optional replacement actions.",
      preview: { FindReplaceDemo() },
      examples: [
        GalleryExample(title: "Start a search") { FindReplaceDemo(query: "") },
        GalleryExample(title: "No results") { FindReplaceDemo(query: "absent") },
        GalleryExample(title: "Matching options") { FindReplaceDemo(options: true) },
        GalleryExample(title: "Replace") { FindReplaceDemo(expanded: true) },
        GalleryExample(title: "Replace without matches") {
          FindReplaceDemo(query: "absent", expanded: true)
        },
      ]
    )

    // MARK: - NotificationCenter

    static let notificationCenter = GalleryStory(
      id: "notification-center",
      name: "NotificationCenter",
      summary: "Keep alerts and tasks in NotificationPanel after a toast disappears.",
      preview: { NotificationPanelDemo() },
      examples: [
        GalleryExample(title: "Cancel, retry and clear") { NotificationPanelDemo() },
        GalleryExample(title: "Retain an import receipt when its toast closes") {
          NotificationPanelDemo(anchored: true)
        },
        GalleryExample(title: "Scrollable history") { NotificationPanelDemo(long: true) },
      ]
    )
  #endif
}

private struct SyncBannerDemo: View {
  @State private var synced = false
  @State private var open = true

  var body: some View {
    if synced {
      Banner("All changes synced.", tint: .success, icon: ExampleIcon.checkmarkCircle.glyph)
    } else if open {
      Banner(
        "Your edits are saved on this device.", title: "Sync failed", tint: .danger,
        icon: ExampleIcon.cloudOff.glyph,
        action: DazzUI.Button("Retry", size: .small, variant: .tinted, tint: .danger) {
          synced = true
        },
        dismissible: true, open: $open)
    } else {
      DazzUI.Button("Show banner again", size: .small) { open = true }
    }
  }
}

private struct CommandPaletteDemo: View {
  var loading = false
  var empty = false
  @State private var open = false
  @State private var result = "Run command"

  private var items: [CommandItem] {
    [
      CommandItem(
        id: "new", label: "New file", group: "Workspace", icon: ExampleIcon.document.glyph,
        shortcut: "⌘N", onSelect: { result = "Created file" }),
      CommandItem(
        id: "open", label: "Open recent", group: "Workspace", icon: ExampleIcon.folder.glyph,
        items: [
          CommandItem(
            id: "app", label: "App.swift", detail: "Sources",
            onSelect: { result = "Opened App.swift" }),
          CommandItem(
            id: "view", label: "Editor.swift", detail: "Sources / Views",
            onSelect: { result = "Opened Editor.swift" }),
        ]),
      CommandItem(
        id: "settings", label: "Settings", group: "Application", icon: ExampleIcon.settings.glyph,
        shortcut: "⌘,", onSelect: { result = "Opened settings" }),
    ]
  }

  var body: some View {
    DazzUI.Button(result) { open = true }
      .commandPalette(isPresented: $open) {
        CommandPalette(
          items: empty ? [] : items, loading: loading, footer: "↑↓ Select  ·  ↵ Run  ·  Esc Close")
      }
  }
}

private struct DesktopMenuDemo: View {
  enum Surface { case menu, context, bar }
  let surface: Surface
  @State private var checked = true

  private var items: [MenuItem] {
    [
      .group("Workspace"),
      MenuItem("Sidebar", checked: checked, onSelect: { checked.toggle() }),
      MenuItem(
        "Export",
        items: [
          MenuItem("PDF"),
          MenuItem("Text"),
        ]
      ),
      .separator(),
      MenuItem("Delete", tone: .danger),
    ]
  }

  var body: some View {
    switch surface {
    case .menu:
      DazzUI.Menu(items: items) { trigger in
        DazzUI.Button("Actions", action: trigger.toggle)
      }
    case .context:
      ContextMenu(items: items) {
        DazzUI.Button("Actions") {}
      }
    case .bar:
      Menubar(menus: [
        MenubarMenu("File", items: items)
      ])
    }
  }
}

private struct DesktopTabsDemo: View {
  @State private var docs = ["Notes", "Draft", "Files"]
  @State private var selected = "Notes"

  var body: some View {
    Tabs(
      items: docs.map {
        TabItem(value: $0, label: $0, closable: true, pinned: $0 == "Files")
      },
      value: selected,
      onValueChange: { selected = $0 },
      onClose: { name in
        docs.removeAll { $0 == name }
        if selected == name { selected = docs.first ?? "Files" }
      },
      onReorder: { source, target in
        guard let from = docs.firstIndex(of: source), let to = docs.firstIndex(of: target) else {
          return
        }
        let item = docs.remove(at: from)
        docs.insert(item, at: to)
      }
    )
    .frame(width: 360, height: 36)
  }
}

private struct DesktopSliderDemo: View {
  let vertical: Bool
  @State private var value: Double = 50

  var body: some View {
    DazzUI.Slider(
      value: $value,
      minimum: 0,
      maximum: 100,
      step: 1,
      marks: [0, 25, 50, 75, 100],
      vertical: vertical,
      valueTooltip: true
    )
    .frame(width: vertical ? 44 : 240, height: vertical ? 160 : 32)
  }
}

private struct DesktopClearableFieldDemo: View {
  @State private var value = "Design guide"

  var body: some View {
    DazzUI.TextField(text: $value, placeholder: "Search", clearable: true)
      .frame(width: 260)
  }
}

private struct DesktopMultilineFieldDemo: View {
  @State private var value = "Three notes"

  var body: some View {
    DazzUI.TextField(
      text: $value,
      multiline: true,
      showCount: true,
      autoGrow: true,
      rows: 2
    )
    .frame(width: 260)
  }
}

private struct DesktopRTLSliderDemo: View {
  @State private var value: Double = 25

  var body: some View {
    DazzUI.Slider(value: $value, minimum: 0, maximum: 100)
      .environment(\.layoutDirection, .rightToLeft)
      .frame(width: 240)
  }
}

private struct GuidancePopconfirmDemo: View {
  @State private var deleted = false

  var body: some View {
    Popconfirm(
      "Delete draft?", description: "This cannot be undone.", confirmLabel: "Delete",
      onConfirm: { deleted = true }
    ) { trigger in
      DazzUI.Button(deleted ? "Deleted" : "Delete", enabled: !deleted, action: trigger.toggle)
    }
  }
}

private struct GuidanceWizardDemo: View {
  @State private var name = ""
  @State private var finished = false

  var body: some View {
    if finished {
      SwiftUI.Text("Workspace created")
    } else {
      Wizard(
        steps: ["Name", "Review"],
        validate: { step in
          step == 0 && name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Enter a workspace name." : nil
        },
        onFinish: { finished = true }
      ) { step in
        if step == 0 {
          DazzUI.TextField(text: $name, placeholder: "Workspace name")
        } else {
          SwiftUI.Text("Create \(name)?")
        }
      }
      .frame(width: 320)
    }
  }
}

private struct GuidanceLoadingOverlayDemo: View {
  let busy: Bool
  @Environment(\.theme) private var theme

  var body: some View {
    LoadingOverlay(busy: busy, label: "Syncing") {
      DazzUI.Button("Sync now") {}
        .frame(width: 260, height: 96)
        .background(theme.vars.colorSurfaceMuted)
    }
  }
}

private struct GuidanceShortcutsDemo: View {
  @State private var open = false

  private let groups = [
    ShortcutGroup(
      "Workspace",
      items: [
        (label: "Open project", keys: ["⌘", "O"]),
        (label: "Search", keys: ["⌘", "K"]),
      ]),
    ShortcutGroup("Help", items: [(label: "Keyboard shortcuts", keys: ["⌘", "?"])]),
  ]

  var body: some View {
    DazzUI.Button("Shortcuts") { open = true }
      .background {
        SwiftUI.Button("") { open = true }
          .keyboardShortcut("/", modifiers: [.command, .shift])
          .hidden()
      }
      .windowDialog(isPresented: $open) {
        ShortcutsDialog(groups: groups) { open = false }
      }
  }
}

#if os(macOS) || os(Windows) || os(Linux)
  private struct FindReplaceDemo: View {
    @State private var state: FindReplaceState
    @State private var open = true
    @State private var current = 2
    @State private var total: Int

    init(query: String = "color", expanded: Bool = false, options: Bool = false) {
      _state = State(
        initialValue: FindReplaceState(
          query: query, replacement: "tint", expanded: expanded,
          matchCase: options, wholeWord: options, regex: options))
      _total = State(initialValue: Self.matchCount(query))
    }

    private static func matchCount(_ query: String) -> Int {
      query.isEmpty || query == "absent" ? 0 : 14
    }

    var body: some View {
      if open {
        FindReplaceBar(state: $state, current: current, total: total) { action in
          switch action {
          case .previous:
            current = current > 1 ? current - 1 : total
          case .next:
            current = current < total ? current + 1 : 1
          case .replace:
            total = max(total - 1, 0)
            current = min(current, total)
          case .replaceAll:
            total = 0
          case .close:
            open = false
          }
        }
        .onChange(of: state.query) { query in
          total = Self.matchCount(query)
          current = 1
        }
        .frame(maxWidth: 496)
      } else {
        DazzUI.Button("Find") { open = true }
      }
    }
  }

  @MainActor
  private final class NotificationHistory: ObservableObject {
    @Published var items: [NotificationItem] = []

    init(long: Bool) {
      items = [
        NotificationItem(
          id: "sync", title: "Syncing library", timestamp: "10:42", severity: "In progress",
          progress: 62,
          onCancel: { [weak self] in
            self?.finish("sync", title: "Sync stopped", canceled: true)
          }),
        NotificationItem(
          id: "export", title: "Export failed", timestamp: "10:40", severity: "Error",
          tint: .danger, detail: "Couldn’t write to Downloads.",
          action: ("Retry", { [weak self] in self?.finish("export", title: "Export saved") })),
        NotificationItem(
          id: "storage", title: "Disk space is low", timestamp: "10:36", severity: "Warning",
          tint: .warning, detail: "1.8 GB remaining on Macintosh HD.", unread: false),
      ]
      if long {
        for index in 0..<12 {
          items.append(
            NotificationItem(
              id: "build-\(index)", title: "Build \(12 - index) finished",
              timestamp: "10:\(34 - index)", severity: "Complete", tint: .success, unread: false))
        }
      }
    }

    private func finish(_ id: String, title: String, canceled: Bool = false) {
      guard let index = items.firstIndex(where: { $0.id == id }) else { return }
      items[index] = NotificationItem(
        id: id, title: title, timestamp: "10:42", severity: canceled ? "Canceled" : "Complete",
        tint: canceled ? .neutral : .success)
    }

    func sync() async {
      while !Task.isCancelled {
        do { try await Task.sleep(for: .seconds(1)) } catch { return }
        guard let index = items.firstIndex(where: { $0.id == "sync" }),
          let progress = items[index].progress
        else { return }
        if progress >= 99 {
          finish("sync", title: "Library synced")
          return
        }
        items[index].progress = progress + 1
      }
    }

    func retainReceipt() {
      items.removeAll { $0.id == "import" }
      items.insert(
        NotificationItem(
          id: "import", title: "Import finished",
          timestamp: Date.now.formatted(date: .omitted, time: .standard),
          severity: "Complete", tint: .success),
        at: 0)
    }
  }

  private struct NotificationPanelDemo: View {
    let anchored: Bool
    @StateObject private var history: NotificationHistory
    @StateObject private var toaster = Toaster()
    @State private var pendingReceipts: Set<Int> = []

    init(anchored: Bool = false, long: Bool = false) {
      self.anchored = anchored
      _history = StateObject(wrappedValue: NotificationHistory(long: long))
    }

    var body: some View {
      if anchored {
        HStack {
          DazzUI.Button("Import") {
            let id = toaster.add(ToastOptions(title: "Import finished", tint: .success))
            pendingReceipts.insert(id)
          }
          DazzUI.Popover { trigger in
            DazzUI.Button("History", action: trigger.toggle)
          } content: {
            NotificationPanel(items: $history.items).frame(width: 344)
          }
        }
        .background { ToasterViewport().environment(\.toaster, toaster) }
        .onChange(of: toaster.toasts.map(\.id)) { ids in
          // Both automatic timeout and explicit dismissal remove the toast.
          if !pendingReceipts.isSubset(of: ids) {
            pendingReceipts.formIntersection(ids)
            history.retainReceipt()
          }
        }
        .task { await history.sync() }
      } else {
        NotificationPanel(items: $history.items).frame(maxWidth: 344)
      }
    }
  }
#endif

struct MultilineToastDemo: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Toast(
        "Accessibility permission is required to monitor global keyboard shortcuts. Open System Settings to grant access.",
        tint: .warning,
        multiline: true,
        maxWidth: 360,
        onDismiss: {}
      )
      Toast(
        tint: .danger,
        multiline: true,
        maxWidth: 360,
        onDismiss: {},
        leading: { Icon(.warning) },
        message: {
          SwiftUI.Text(
            "The request timed out after 30 seconds. Check your network proxy or retry with a smaller payload."
          )
        },
        trailing: {
          DazzUI.Button("Retry", size: .small, variant: .plain, tint: .danger) {}
        }
      )
    }
  }
}

struct WindowToastHostDemo: View {
  @StateObject private var toaster = Toaster()

  var body: some View {
    HStack(spacing: 8) {
      DazzUI.Button("Short notice", size: .small, variant: .normal) {
        toaster.add(ToastOptions(title: "Saved changes", tint: .success, icon: .semantic(.check)))
      }
      DazzUI.Button("Multiline warning", size: .small, variant: .tinted, tint: .warning) {
        toaster.add(
          ToastOptions(
            title: "Screen capture permission is not enabled for this host window. Grant permission and try again.",
            tint: .warning,
            icon: .semantic(.warning),
            multiline: true
          )
        )
      }
      DazzUI.Button("Clear", size: .small, variant: .plain) {
        toaster.close(nil)
      }
    }
    .windowToastHost(toaster: toaster)
  }
}

struct DeclarativeDialogHostDemo: View {
  private struct SheetItem: Identifiable {
    let id: String
    let title: String
    let detail: String
  }

  @State private var activeItem: SheetItem?

  var body: some View {
    HStack(spacing: 8) {
      DazzUI.Button("Open declarative dialog", size: .small) {
        activeItem = SheetItem(
          id: "archive",
          title: "Archive workspace",
          detail: "Press Escape or click the scrim to dismiss and restore focus."
        )
      }
    }
    .frame(width: 420, height: 220)
    .dialogSheet(item: $activeItem) { item in
      Dialog(width: 320, onDismiss: { activeItem = nil }) {
        DialogHeader(item.title, subtitle: item.detail)
        DialogFooter {
          DazzUI.Button("Cancel", size: .small, variant: .normal) {
            activeItem = nil
          }
          DazzUI.Button("Archive", size: .small, variant: .filled) {
            activeItem = nil
          }
        }
      }
    }
    .dialogHost()
  }
}

private struct GenericLayoutsDemo: View {
  @Environment(\.theme) private var theme
  private let tags = ["SwiftUI", "NativeAPI", "WrappingLayout", "MaxWidthLayout", "FillHeightLayout"]

  var body: some View {
    let vars = theme.vars
    VStack(alignment: .leading, spacing: 12) {
      WrappingLayout(spacing: 6, lineSpacing: 6, alignment: .center) {
        ForEach(tags, id: \.self) { label in
          Tag(label)
        }
      }
      .frame(width: 260, alignment: .leading)

      MaxWidthLayout(maxWidth: 240) {
        SwiftUI.Text("Short notice hugs content")
          .font(vars.bodySmall.font)
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
          .background(vars.colorSurfaceMuted, in: RoundedRectangle(cornerRadius: vars.radiusSmall))
      }

      ScrollView {
        FillHeightLayout(minHeight: 72) {
          VStack(alignment: .leading) {
            SwiftUI.Text("Fills scroll viewport")
              .font(vars.bodySmall.font)
            Spacer(minLength: 0)
            SwiftUI.Text("Pinned footer line")
              .font(vars.captionSmall.font)
              .foregroundStyle(vars.colorContentSubtle)
          }
          .padding(8)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(vars.colorSurfaceMuted, in: RoundedRectangle(cornerRadius: vars.radiusSmall))
        }
      }
      .frame(width: 260, height: 72)
    }
  }
}

private struct ReorderableListDemo: View {
  private struct Entry: Identifiable {
    let id: String
    let name: String
  }

  @Environment(\.theme) private var theme
  @State private var entries = [
    Entry(id: "primary", name: "Primary endpoint"),
    Entry(id: "backup", name: "Fallback endpoint"),
    Entry(id: "local", name: "Local runtime"),
  ]

  var body: some View {
    let vars = theme.vars
    ReorderableList(items: $entries, spacing: 6, rowHeight: 34) { entry, row in
      HStack(spacing: 8) {
        row.handle(label: "Reorder \(entry.name)")
        SwiftUI.Text(entry.name)
          .font(vars.bodySmall.font)
        Spacer()
        SwiftUI.Text("#\(row.index + 1)")
          .font(vars.captionSmall.font)
          .foregroundStyle(vars.colorContentSubtle)
      }
      .padding(.horizontal, 10)
      .frame(height: 34)
      .background(vars.colorSurface, in: RoundedRectangle(cornerRadius: vars.radiusSmall))
      .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.radiusSmall)
    }
    .frame(width: 260)
  }
}
