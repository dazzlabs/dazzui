import DazzUI
import DazzUIDock
import SwiftUI

extension NativeStories {
  // MARK: - ActivityBar

  static let activityBar = GalleryStory(
    id: "activity-bar",
    name: "ActivityBar",
    summary: "A slim icon rail for switching top-level workspace sections.",
    preview: { ActivityBarDemo() },
    examples: [
      GalleryExample(title: "Unread") {
        ActivityBarDemo(selection: "Mail", unread: 3)
      },
      GalleryExample(title: "Large count and disabled search") {
        ActivityBarDemo(selection: "Settings", unread: 120, searchDisabled: true)
      },
      GalleryExample(title: "With a sidebar") {
        ActivityBarDemo(unread: 3, sidebar: true)
      },
    ]
  )

  // MARK: - Aside

  static let aside = GalleryStory(
    id: "aside",
    name: "Aside",
    summary: "A collapsible trailing information column anchored to the window's opposite edge.",
    preview: { AsideDemo(initiallyOpen: true) },
    examples: [
      GalleryExample(title: "Collapsible trailing column") {
        AsideDemo(initiallyOpen: true)
      },
      GalleryExample(title: "Starting collapsed") {
        AsideDemo(initiallyOpen: false)
      },
    ]
  )

  // MARK: - Breadcrumb

  static let breadcrumb = GalleryStory(
    id: "breadcrumb",
    name: "Breadcrumb",
    summary: "A collapsible trail of ancestors with an overflow menu and editable path mode.",
    preview: { BreadcrumbDemo() },
    examples: [
      GalleryExample(title: "Collapsed parents") { BreadcrumbDemo(compact: true) },
      GalleryExample(title: "Custom separator") { BreadcrumbDemo(custom: true) },
      GalleryExample(title: "Click the empty space to edit") { BreadcrumbDemo() },
    ]
  )

  // MARK: - DockArea

  static let dockArea = GalleryStory(
    id: "dock-area",
    name: "DockArea",
    summary: "Drag the active tab to an edge to split, or to the center to merge.",
    preview: { DockAreaDemo(split: false, vertical: false, bottomOpen: false) },
    examples: [
      GalleryExample(title: "Side by side") {
        DockAreaDemo(split: true, vertical: false, bottomOpen: false)
      },
      GalleryExample(title: "Stacked") {
        DockAreaDemo(split: true, vertical: true, bottomOpen: false)
      },
      GalleryExample(title: "Terminal") {
        DockAreaDemo(split: true, vertical: false, bottomOpen: true)
      },
    ]
  )

  // MARK: - Inspector

  static let inspector = GalleryStory(
    id: "inspector",
    name: "Inspector",
    summary: "A resizable trailing sidebar for properties of the current selection.",
    preview: { InspectorDemo() },
    examples: [
      GalleryExample(title: "Multiple layers") { InspectorDemo(mixed: true) },
      GalleryExample(title: "Folded section") { InspectorDemo(folded: true) },
      GalleryExample(title: "Wide") { InspectorDemo(width: 340) },
      GalleryExample(title: "Toggle and resize") { InspectorDemo(resizable: true) },
    ]
  )

  // MARK: - StatusBar

  static let statusBar = GalleryStory(
    id: "status-bar",
    name: "StatusBar",
    summary: "A compact bottom strip for branch, task progress and environment state.",
    preview: { EditorFooter() },
    examples: [
      GalleryExample(title: "Summary") {
        StatusBar {
          StatusBarSection { StatusBarItem("Up to date", dot: .success) }
          StatusBarSection(.trailing) { StatusBarItem("24 files") }
        }
      },
      GalleryExample(title: "Editor footer") { EditorFooter() },
      GalleryExample(title: "Long messages") {
        StatusBar {
          StatusBarSection { StatusBarItem("Reconnecting to the workspace server", dot: .warning) }
          StatusBarSection(.trailing) { StatusBarItem("Offline") }
        }
      },
    ]
  )

  // MARK: - Tabs

  static let tabs = GalleryStory(
    id: "tabs",
    name: "Tabs",
    summary: "The navigation of a view or a toolbar: names in a row, the one showing over a rule.",
    preview: { TabsSectionsDemo(width: 520) },
    examples: [
      GalleryExample(title: "Sections") {
        TabsSectionsDemo(width: 560)
      },
      GalleryExample(
        title: "Compact",
        note: "Not enough room for every name: inactive tabs keep their icons while the active one stays whole."
      ) {
        TabsSectionsDemo(width: 340)
      },
      GalleryExample(
        title: "Overflowing",
        note: "When icons alone no longer fit, the remaining tabs move behind a more button."
      ) {
        TabsSectionsDemo(width: 200)
      },
      GalleryExample(
        title: "Documents",
        note: "Status dots, closable tabs, and a trailing button to open another."
      ) {
        TabsDocumentsDemo()
      },
    ]
  )

  // MARK: - Toolbar

  static let toolbar = GalleryStory(
    id: "toolbar",
    name: "Toolbar",
    summary: "A roving-focus row or column of actions with grouping and overflow.",
    preview: { ToolbarDemo() },
    examples: [
      GalleryExample(title: "Groups and toggles") { ToolbarDemo() },
      GalleryExample(title: "Overflow") { ToolbarDemo().frame(width: 202) },
      GalleryExample(title: "Vertical") {
        ToolbarDemo(axis: .vertical).frame(width: 96, height: 190)
      },
      GalleryExample(title: "Text entry") { ToolbarDemo(search: true) },
    ]
  )

  // MARK: - WindowFrame

  static let windowFrame = GalleryStory(
    id: "window-frame",
    name: "WindowFrame",
    summary: "Desktop window titlebars, toolbars, footers and platform caption buttons.",
    preview: { WindowChromeDemo(platformStyle: .mac) },
    examples: [
      GalleryExample(title: "Titlebar and footer") {
        WindowChromeDemo(platformStyle: .mac)
      },
      GalleryExample(title: "Toolbar with Windows caption buttons") {
        WindowChromeDemo(platformStyle: .windows)
      },
      GalleryExample(title: "Toolbar with Linux CSD buttons") {
        WindowChromeDemo(platformStyle: .linux)
      },
    ]
  )
}

// MARK: - Demo Views

private struct ActivityBarDemo: View {
  @State var selection = "Files"
  var unread = 0
  var searchDisabled = false
  var sidebar = false

  private var destination: String {
    switch selection {
    case "Files": return "Workspace"
    case "Search": return "Recent searches"
    case "Mail": return "Inbox"
    default: return "General"
    }
  }

  var body: some View {
    HStack(spacing: 0) {
      ActivityBar(
        selection: $selection,
        items: [
          ActivityBarItem("Files", label: "Files", icon: ExampleIcon.folder.glyph),
          ActivityBarItem("Search", label: "Search", icon: ExampleIcon.search.glyph, enabled: !searchDisabled),
          ActivityBarItem("Mail", label: "Mail", icon: ExampleIcon.mail.glyph, unread: unread),
        ],
        bottom: [ActivityBarItem("Settings", label: "Settings", icon: ExampleIcon.settings.glyph)]
      )
      if sidebar {
        Sidebar(collapsible: .none, defaultWidth: 212) {
          SidebarHeader { SwiftUI.Text(selection) }
          SidebarMenu {
            SidebarMenuItem {
              SidebarMenuButton(active: true, action: {}) { SwiftUI.Text(destination) }
            }
          }
        }
      }
    }
    .frame(width: sidebar ? 260 : 48, height: 224)
  }
}

private struct AsideDemo: View {
  @State private var open: Bool

  init(initiallyOpen: Bool) {
    _open = State(initialValue: initiallyOpen)
  }

  var body: some View {
    HStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 10) {
        SwiftUI.Text("Main document")
          .fontWeight(.semibold)
        DazzUI.Button(size: .small) {
          withAnimation(.easeInOut(duration: 0.2)) { open.toggle() }
        } label: {
          SwiftUI.Text(open ? "Hide aside" : "Show aside")
        }
      }
      .padding(16)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

      Aside(width: 180, collapsed: !open) {
        SwiftUI.Text("Details").fontWeight(.semibold)
      } content: {
        VStack(alignment: .leading, spacing: 8) {
          SwiftUI.Text("Owner: Design Systems")
          SwiftUI.Text("Updated: Today")
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .frame(width: 440, height: 180)
    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.secondary.opacity(0.25)))
  }
}

private struct BreadcrumbDemo: View {
  var compact = false
  var custom = false
  @State private var path = "Projects/DazzUI/Sources/Views/Button.swift"

  var body: some View {
    let parts = path.split(separator: "/")
    Breadcrumb(
      items: parts.indices.map { index in
        BreadcrumbItem(
          id: parts[...index].joined(separator: "/"),
          label: String(parts[index]),
          icon: index == 0 ? ExampleIcon.folder.glyph : nil
        )
      },
      path: path,
      separator: custom ? SwiftUI.Text("/") : nil,
      onNavigate: { path = $0.id },
      onPathSubmit: { path = $0 }
    )
    .frame(maxWidth: compact ? 268 : 512)
  }
}

private struct DockAreaDemo: View {
  @State private var layout: DockLayout
  @State private var savedData: Data?

  private let panels: [String: DockPanel] = [
    "index": DockPanel("index.ts") {
      SwiftUI.Text("export { App } from \"./app\"")
    },
    "app": DockPanel("app.ts") {
      SwiftUI.Text("export function App() {\n  return \"Hello\"\n}")
    },
    "readme": DockPanel("README") {
      SwiftUI.Text("Workspace\n\nRun pnpm dev to start.")
    },
  ]

  init(split: Bool, vertical: Bool, bottomOpen: Bool) {
    let base: DockNode = .tabs(["index", "app", "readme"], active: "app")
    let root =
      split
      ? base.moving("app", to: "index", edge: vertical ? .bottom : .right)
      : base
    _layout = State(
      initialValue: DockLayout(root: root, bottomOpen: bottomOpen, bottomPercent: 30)
    )
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      DockArea(
        layout: $layout,
        panels: panels,
        bottom: DockPanel("Terminal") {
          SwiftUI.Text("$ pnpm dev\nReady in 180 ms")
        }
      )
      .frame(width: 530, height: 320)

      HStack(spacing: 8) {
        DazzUI.Button("Save layout", size: .small) {
          savedData = try? JSONEncoder().encode(layout)
        }
        DazzUI.Button("Restore layout", size: .small, enabled: savedData != nil) {
          if let savedData,
            let restored = try? DockLayout.restore(savedData, panels: Set(panels.keys))
          {
            layout = restored
          }
        }
      }
    }
  }
}

private struct InspectorDemo: View {
  var mixed = false
  var folded = false
  @State var width: CGFloat = 260
  var resizable = false
  @State private var open = true
  @State private var layerWidth = "320"
  @State private var layerHeight = "180"
  @State private var opacity = "100%"

  var body: some View {
    HStack(spacing: 0) {
      if resizable {
        DazzUI.Button("Inspector") { open.toggle() }
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      }
      Inspector(open: $open, width: $width, resizable: resizable) {
        InspectorHeader { SwiftUI.Text(mixed ? "2 layers" : "Layer") }
        InspectorSection("Layout", initiallyOpen: !folded) {
          InspectorRow("Width", mixed: mixed) {
            DazzUI.TextField(text: $layerWidth, size: .small).accessibilityLabel("Width")
          }
          InspectorRow("Height") {
            DazzUI.TextField(text: $layerHeight, size: .small).accessibilityLabel("Height")
          }
        }
        InspectorSection("Appearance") {
          InspectorRow("Opacity", mixed: mixed) {
            DazzUI.TextField(text: $opacity, size: .small).accessibilityLabel("Opacity")
          }
        }
      }
    }
    .frame(width: resizable ? 460 : width, height: 230)
    .clipped()
  }
}

private struct EditorFooter: View {
  @State private var encoding = "UTF-8"
  @State private var line = 12

  var body: some View {
    WindowFooter {
      StatusBar(interactive: true) {
        StatusBarSection { StatusBarItem("Connected", dot: .success) }
        StatusBarSection(.center) { StatusBarItem("Indexing", progress: 65) }
        StatusBarSection(.trailing) {
          StatusBarItem("Ln \(line)", help: "Go to first line") { line = 1 }
          StatusBarSeparator()
          DazzUI.Menu(
            items: ["UTF-8", "UTF-16"].map { label in
              MenuItem(label, checked: label == encoding, onSelect: { encoding = label })
            },
            side: .top
          ) { trigger in
            StatusBarItem(encoding, action: trigger.toggle)
          }
        }
      }
      .accessibilityLabel("Editor status")
    }
  }
}

private struct TabsSectionsDemo: View {
  let width: CGFloat
  @State private var selected = "pulls"
  @Environment(\.theme) private var theme

  private let items: [TabItem<String>] = [
    TabItem(value: "pulls", label: "Pull Requests", icon: ExampleIcon.board.glyph, count: 2),
    TabItem(value: "issues", label: "Issues", icon: ExampleIcon.book.glyph, count: 4),
    TabItem(value: "actions", label: "Actions", icon: ExampleIcon.timeline.glyph),
    TabItem(value: "releases", label: "Releases", icon: ExampleIcon.document.glyph, count: 12),
    TabItem(value: "settings", label: "Settings", icon: ExampleIcon.settings.glyph),
  ]

  var body: some View {
    let vars = theme.vars
    Tabs(
      items: items,
      value: selected,
      onValueChange: { selected = $0 },
      accessibilityLabel: "Sections"
    )
    .padding(.horizontal, vars.spacing3)
    .frame(maxWidth: width).frame(height: 36)
    .background(vars.colorSurfaceChrome)
    .overlay(alignment: .bottom) {
      Rectangle().fill(vars.colorBorder).frame(height: vars.strokeHairline)
    }
  }
}

private struct TabsDocumentsDemo: View {
  @State private var items: [TabItem<String>] = [
    TabItem(value: "a", label: "Query 1", status: .success, closable: true),
    TabItem(value: "b", label: "sessions", status: .primary, busy: true, closable: true),
    TabItem(value: "c", label: "events", status: .danger, closable: true),
    TabItem(value: "d", label: "bench", status: .warning, detail: "Mac Studio", closable: true),
  ]
  @State private var selected: String? = "a"
  @State private var counter = 2
  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars
    Tabs(
      items: items,
      value: selected,
      onValueChange: { selected = $0 },
      onClose: { id in
        items.removeAll { $0.value == id }
        if selected == id { selected = items.first?.value }
      },
      accessibilityLabel: "Open documents"
    ) {
      IconButton(label: "New tab", icon: ExampleIcon.add.glyph, size: .small) {
        let next = "q\(counter)"
        items.append(TabItem(value: next, label: "Query \(counter)", closable: true))
        selected = next
        counter += 1
      }
    }
    .padding(.horizontal, vars.spacing3)
    .frame(maxWidth: 520).frame(height: 36)
    .background(vars.colorSurfaceChrome)
    .overlay(alignment: .bottom) {
      Rectangle().fill(vars.colorBorder).frame(height: vars.strokeHairline)
    }
  }
}

private struct ToolbarDemo: View {
  var axis: Axis = .horizontal
  var search = false
  @State private var bold = true
  @State private var italic = false
  @State private var underline = false
  @State private var wrap = false
  @State private var query = ""

  private func reset() {
    bold = false
    italic = false
    underline = false
  }

  var body: some View {
    DazzUI.Toolbar(
      axis,
      secondary: search ? [] : [
        ToolbarAction("Clear styles", action: reset),
        ToolbarAction(wrap ? "Unwrap" : "Wrap text") { wrap.toggle() },
      ]
    ) {
      DazzUI.ToolbarGroup {
        DazzUI.Toggle(ExampleIcon.textBold.glyph, label: "Bold", pressed: bold) { bold.toggle() }
          .toolbarControl()
        DazzUI.Toggle(ExampleIcon.textItalic.glyph, label: "Italic", pressed: italic) { italic.toggle() }
          .toolbarControl()
        DazzUI.Toggle(ExampleIcon.textUnderline.glyph, label: "Underline", pressed: underline) {
          underline.toggle()
        }
        .toolbarControl()
      }
      ToolbarSeparator()
      if search {
        DazzUI.TextField(text: $query, placeholder: "Find")
          .frame(width: 168)
          .accessibilityLabel("Find")
          .toolbarControl()
      }
      DazzUI.Button("Reset", variant: .plain, tint: .neutral, action: reset).toolbarControl()
    }
    .accessibilityLabel("Formatting")
  }
}

private struct WindowChromeDemo: View {
  enum PlatformChrome { case mac, windows, linux }
  let platformStyle: PlatformChrome
  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars
    VStack(spacing: 0) {
      switch platformStyle {
      case .mac:
        WindowTitlebar(title: "Release Notes", subtitle: "main", draggable: false) {
          Spacer()
          IconButton(label: "Settings", icon: ExampleIcon.settings.glyph, size: .small) {}
        }
      case .windows:
        WindowToolbar(title: "Workspace", subtitle: "Windows 11", draggable: false) {
          Spacer()
        } trailing: {
          WindowsCaptionButtons(
            isMaximized: false,
            isFocused: true,
            isFullScreen: false,
            onMinimize: {},
            onToggleMaximize: {},
            onClose: {}
          )
        }
      case .linux:
        WindowToolbar(title: "Workspace", subtitle: "Linux CSD", draggable: false) {
          Spacer()
        } trailing: {
          LinuxWindowControlButtons(
            style: .gnome,
            isMaximized: false,
            isFocused: true,
            isFullScreen: false,
            onMinimize: {},
            onToggleMaximize: {},
            onClose: {}
          )
        }
      }
      SwiftUI.Text("Window content area")
        .foregroundStyle(vars.colorContentSecondary)
        .frame(maxWidth: .infinity, minHeight: 84)
        .background(vars.colorSurface)
      WindowFooter {
        SwiftUI.Text("3 files changed")
          .font(vars.bodySmall.font)
          .foregroundStyle(vars.colorContentSecondary)
        Spacer()
        DazzUI.Button("Save", size: .small, variant: .filled) {}
      }
    }
    .frame(width: 480)
    .clipShape(RoundedRectangle(cornerRadius: vars.frameWindowRadius))
    .overlay(
      RoundedRectangle(cornerRadius: vars.frameWindowRadius)
        .strokeBorder(vars.colorBorder, lineWidth: vars.strokeHairline)
    )
  }
}

struct UnifiedSidebarHeaderDemo: View {
  @Environment(\.theme) private var theme
  @State private var open = true
  @State private var selected = "Inbox"

  var body: some View {
    let vars = theme.vars
    SidebarProvider(open: $open) {
      Sidebar(
        collapsible: .icon,
        headerHeight: 40,
        headerDraggable: false,
        header: {
          Icon(.folder, size: 16)
          if open {
            Spacer().frame(width: 6)
            SwiftUI.Text("Workspace")
              .font(vars.labelSmall.font)
              .lineLimit(1)
            Spacer(minLength: 4)
            SidebarTrigger(size: .small)
          }
        },
        content: {
          SidebarContent {
            SidebarMenu {
              SidebarMenuItem {
                SidebarMenuButton(
                  active: selected == "Inbox",
                  tooltip: "Inbox",
                  action: { selected = "Inbox" },
                  icon: { Icon(.file) },
                  label: { SwiftUI.Text("Inbox") }
                )
              }
              SidebarMenuItem {
                SidebarMenuButton(
                  active: selected == "Archive",
                  tooltip: "Archive",
                  action: { selected = "Archive" },
                  icon: { Icon(.folder) },
                  label: { SwiftUI.Text("Archive") }
                )
              }
            }
          }
        }
      )
      SidebarInset {
        WindowToolbar(title: selected, height: 40, draggable: false) {
          if !open {
            SidebarTrigger(size: .small)
          }
        } content: {
          Spacer()
        } trailing: {
          EmptyView()
        }
        SwiftUI.Text("Selected: \(selected)")
          .font(vars.bodySmall.font)
          .foregroundStyle(vars.colorContentSubtle)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .frame(width: 440, height: 180)
    .clipShape(RoundedRectangle(cornerRadius: vars.radiusMedium))
    .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.radiusMedium)
  }
}
