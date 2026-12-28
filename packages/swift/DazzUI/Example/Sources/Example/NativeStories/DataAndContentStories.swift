import DazzUI
import DazzUIExtras
import SwiftUI

extension NativeStories {
  // MARK: - Extras (DazzUIExtras)

  static let extras = GalleryStory(
    id: "extras",
    name: "Extras",
    summary: "Render Markdown, compare changes with DiffViewer and track trends with Stat and Sparkline.",
    preview: {
      Markdown(
        "# Release notes\nWorkspace 2.0\n> Ready for review\n```ts\nconst theme = \"cobalt\"\n```"
      )
      .frame(maxWidth: 360)
    },
    examples: [
      GalleryExample(title: "Tables and tasks") {
        Markdown(
          "|Package|Status|\n|---|---|\n|React|Ready|\n|SwiftUI|Ready|\n\n- [x] Build\n- [ ] Publish"
        )
        .frame(maxWidth: 360)
      },
      GalleryExample(title: "Unified") {
        DiffViewer(sampleDiffRows).frame(maxWidth: 460)
      },
      GalleryExample(title: "Split") {
        DiffViewer(sampleDiffRows, layout: .split).frame(maxWidth: 460)
      },
      GalleryExample(title: "Timeline") {
        Timeline([
          Timeline.Item("09:00", "Build started"),
          Timeline.Item("09:12", "Tests passed", .success),
          Timeline.Item("09:14", "Deployment failed", .danger),
        ])
        .frame(maxWidth: 300)
      },
      GalleryExample(title: "Requests") {
        Stat("Requests", value: "12,480", change: 18, samples: [3, 8, 5, 12, 10, 13, 19])
          .frame(width: 220)
      },
      GalleryExample(title: "Latency") {
        Stat("Latency", value: "86 ms", change: -12, samples: [18, 17, 20, 12, 15, 11, 9])
          .frame(width: 220)
      },
      GalleryExample(title: "Workers") {
        Stat("Workers", value: "16", change: 0, samples: [16, 16, 16, 16])
          .frame(width: 220)
      },
      GalleryExample(title: "Rich GFM Markdown") {
        Markdown(
          [
            "## Release Overview",
            "",
            "Supports **bold *nested italic***, ~~strikethrough~~, `inline code`, [reference links][docs], bare https://dazzui.dev, entities (&mdash; &amp; &#x2713;), and footnotes[^1].",
            "",
            "> [!TIP]",
            "> Nested lists and alerts render with theme semantics.",
            "",
            "1. First item with<br>explicit break",
            "   - Nested bullet",
            "2. Second item",
            "",
            "| Column | Align | Right |",
            "|-|:-:|---:|",
            "| Alpha | Center | 42 |",
            "",
            "[docs]: https://dazzui.dev \"DazzUI Docs\"",
            "[^1]: Zero external parser dependencies.",
          ].joined(separator: "\n")
        )
        .frame(maxWidth: 460)
      },
    ]
  )

  // MARK: - ScrollArea

  static let scrollArea = GalleryStory(
    id: "scroll-area",
    name: "ScrollArea",
    summary: "Native scrolling with overlay tracks and optional edge fades.",
    preview: { ScrollAreaDemo(alwaysShow: true) },
    examples: [
      GalleryExample(title: "Automatic tracks") {
        ScrollAreaDemo()
      },
      GalleryExample(title: "Horizontal") {
        ScrollAreaDemo(axes: .horizontal, alwaysShow: true)
      },
      GalleryExample(title: "Both axes with fades") {
        ScrollAreaDemo(axes: [.vertical, .horizontal], alwaysShow: true, fadeEdges: true)
      },
      GalleryExample(title: "Fade edges") {
        ScrollAreaDemo(fadeEdges: true)
      },
      GalleryExample(title: "Always visible track") {
        ScrollAreaDemo(alwaysShow: true)
      },
    ]
  )

  #if os(macOS) || os(Windows) || os(Linux)
    // MARK: - DataGrid

    static let dataGrid = GalleryStory(
      id: "data-grid",
      name: "DataGrid",
      summary: "Sort, compare and select rows in a large dataset.",
      preview: { DataGridDemo() },
      examples: [
        GalleryExample(
          title: "10,000 builds",
          note: "Click a heading to sort. Drag a divider to resize. Shift selects a range and Command toggles a row."
        ) {
          DataGridDemo()
        },
        GalleryExample(title: "Scrolling header") {
          DataGridDemo(sticky: false)
        },
        GalleryExample(title: "Empty") {
          DataGridDemo(empty: true)
        },
      ]
    )

    // MARK: - DescriptionList

    static let descriptionList = GalleryStory(
      id: "description-list",
      name: "DescriptionList",
      summary: "Read and copy metadata from a detail pane.",
      preview: {
        DescriptionList(items: projectMetadata, bordered: true).frame(maxWidth: 280)
      },
      examples: [
        GalleryExample(title: "Unframed") {
          DescriptionList(items: projectMetadata).frame(maxWidth: 280)
        },
        GalleryExample(title: "Stacked labels in two columns") {
          DescriptionList(items: projectMetadata, columns: 2, vertical: true, bordered: true)
            .frame(maxWidth: 320)
        },
        GalleryExample(title: "Two-column bordered metadata") {
          DescriptionList(items: projectMetadata, columns: 2, bordered: true)
            .frame(maxWidth: 440)
        },
      ]
    )

    // MARK: - ListView & GridList

    static let listView = GalleryStory(
      id: "list-view",
      name: "ListView & GridList",
      summary: "Browse and select from 10,000 frames in a list or grid.",
      preview: { FramesDemo() },
      examples: [
        GalleryExample(title: "Single selection") {
          FramesDemo()
        },
        GalleryExample(title: "Multiple selection", note: "Shift extends. Command toggles.") {
          FramesDemo(grid: true)
        },
        GalleryExample(title: "Pinned section") {
          FramesDemo(grouped: true)
        },
        GalleryExample(title: "Grouped grid") {
          FramesDemo(grid: true, grouped: true)
        },
        GalleryExample(title: "Empty") {
          FramesDemo(empty: true)
        },
        GalleryExample(title: "Loading more") {
          FramesDemo(loading: true)
        },
        GalleryExample(title: "Follow the tail") {
          FramesDemo(followTail: true)
        },
      ]
    )

    // MARK: - Pagination

    static let pagination = GalleryStory(
      id: "pagination",
      name: "Pagination",
      summary: "Move through a paged query result.",
      preview: { PaginationDemo() },
      examples: [
        GalleryExample(title: "First page") {
          Pagination(pageCount: 18)
        },
        GalleryExample(title: "Last page") {
          Pagination(pageCount: 18, defaultPage: 18)
        },
        GalleryExample(title: "Compact") {
          Pagination(pageCount: 18, defaultPage: 7, compact: true)
        },
        GalleryExample(title: "Short result") {
          Pagination(pageCount: 4)
        },
        GalleryExample(title: "Empty result") {
          Pagination(pageCount: 0, total: 0)
        },
        GalleryExample(title: "Full pagination with total") {
          PaginationDemo()
        },
      ]
    )

    // MARK: - TreeDataGrid

    static let treeDataGrid = GalleryStory(
      id: "tree-data-grid",
      name: "TreeDataGrid",
      summary: "Explore a hierarchy while comparing aligned columns.",
      preview: { DocumentsDemo() },
      examples: [
        GalleryExample(
          title: "Outline",
          note: "Sort a column, drag its divider, or use the arrows to explore. F2 renames a file on macOS 14 or later. Drag onto a folder or between siblings."
        ) {
          DocumentsDemo()
        },
        GalleryExample(
          title: "Tree with checkboxes",
          note: "Check a folder to include its children. Expand Archive to fetch a file."
        ) {
          DocumentsDemo(tree: true)
        },
        GalleryExample(title: "10,000 documents") {
          DocumentsDemo(large: true)
        },
      ]
    )

    // MARK: - Typography

    static let typography = GalleryStory(
      id: "typography",
      name: "Typography",
      summary: "Use the theme’s body and headline styles.",
      preview: { Typography.Heading("Workspace") },
      examples: [
        GalleryExample(title: "Body sizes and tones") {
          VStack(alignment: .leading, spacing: 4) {
            Typography.Text("Local changes", size: .large)
            Typography.Text("Last saved today", tone: .secondary)
            Typography.Text("Pending sync", size: .small, tone: .muted)
            Typography.Text("Connection lost", tone: .danger)
          }
        },
        GalleryExample(title: "Tabular numbers") {
          Typography.Text("01:34:27 • 12,480", tabularNums: true)
        },
        GalleryExample(title: "Mixed scripts and accents") {
          VStack(alignment: .leading, spacing: 4) {
            Typography.Text("Agypqj · Đặng Ứng dụng · Café ÉÅç ŷ")
            Typography.Text("同步导出设置 · 导出PNG图片 · 编辑器 Emoji 😄")
            Typography.Text("Il1 rn m 01:24 · 128\u{a0}GB")
          }
        },
        GalleryExample(title: "Three baselines") {
          Typography.Text("Agypqj\nAgypqj\nAgypqj")
        },
        GalleryExample(title: "Tabular alignment") {
          Typography.Text("11:11│\n00:00│", tabularNums: true)
        },
        GalleryExample(title: "Truncate") {
          Typography.Text(syncMessage, truncate: true).frame(width: 160, alignment: .leading)
        },
        GalleryExample(title: "Two lines") {
          Typography.Text(syncMessage, lineClamp: 2).frame(width: 160, alignment: .leading)
        },
        GalleryExample(title: "Large heading") {
          Typography.Heading("Workspace", size: .large).accessibilityHeading(.h1)
        },
        GalleryExample(title: "Small heading") {
          Typography.Heading("Workspace", size: .small).accessibilityHeading(.h3)
        },
        GalleryExample(title: "Headings") {
          VStack(alignment: .leading, spacing: 8) {
            Typography.Heading("Large heading", size: .large)
            Typography.Heading("Medium heading", size: .medium)
            Typography.Heading("Small heading", size: .small)
          }
        },
      ]
    )
  #endif
}

private let sampleDiffRows: [DiffViewer.Row] = [
  DiffViewer.Row("let config = {", "let config = {"),
  DiffViewer.Row("  dark: false", "  dark: true"),
  DiffViewer.Row(nil, "  scale: 2"),
  DiffViewer.Row("}", "}"),
]

private struct ScrollAreaDemo: View {
  var axes: Axis.Set = .vertical
  var alwaysShow = false
  var fadeEdges = false

  private let files = [
    "App.swift", "Assets.xcassets", "ContentView.swift", "Document.swift",
    "Editor.swift", "Navigator.swift", "Settings.swift", "Workspace.swift",
  ]

  var body: some View {
    ScrollArea(axes, alwaysShow: alwaysShow, fadeEdges: fadeEdges) {
      if axes == .horizontal {
        HStack(spacing: 8) {
          ForEach(files, id: \.self) { file in Text(file) }
        }
        .padding(12)
      } else {
        VStack(alignment: .leading, spacing: 8) {
          ForEach(files, id: \.self) { file in
            Text(axes == .vertical ? file : "Workspace / Sources / Editor / " + file)
          }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .frame(maxWidth: 240)
    .frame(height: axes == .horizontal ? 48 : 128)
    .accessibilityLabel("Project files")
  }
}

#if os(macOS) || os(Windows) || os(Linux)
  private let syncMessage = "Changes are saved locally until the connection is restored."

  private let projectMetadata: [DescriptionItem] = [
    DescriptionItem("Project", "Atlas"),
    DescriptionItem("Branch", "main", mono: true),
    DescriptionItem("Revision", "8df2b03", mono: true, copyable: true),
    DescriptionItem("Author", "Mira Chen"),
  ]

  private struct DataGridDemo: View {
    var sticky = true
    var empty = false

    private struct Build: Identifiable {
      let id: Int
      var job: String { "Build \(10001 + id)" }
      var region: String { ["Tokyo", "London", "Berlin", "Oslo"][id % 4] }
      var seconds: Int { (id * 17 + 8) % 101 }
    }

    private static let builds = (0..<10000).map(Build.init)

    var body: some View {
      DataGrid(
        empty ? [] : Self.builds,
        columns: [
          DataGridColumn("Job", id: "job", width: 164, before: { $0.id < $1.id }) {
            Text($0.job)
          },
          DataGridColumn("Region", id: "region", width: 132, before: { $0.region < $1.region }) {
            Text($0.region)
          },
          DataGridColumn(
            "Duration", id: "duration", width: 116, align: .end, before: { $0.seconds < $1.seconds }
          ) {
            Text(String($0.seconds) + " s")
          },
        ],
        stickyHeader: sticky
      )
      .frame(maxWidth: 454)
      .frame(height: 194)
      .accessibilityLabel("Build history")
    }
  }

  private struct FramesDemo: View {
    var grid = false
    var grouped = false
    var empty = false
    var loading = false
    var followTail = false

    private struct Frame: Identifiable {
      let id: Int
      var label: String { "Frame \(10001 + id)" }
    }

    private static let frames = (0..<10000).map(Frame.init)
    private var section: ((Frame) -> String)? {
      guard grouped else { return nil }
      return { "Sequence \(1 + $0.id / 100)" }
    }

    var body: some View {
      Group {
        if grid {
          GridList(Self.frames, columns: 3, multiple: true, section: section) { Text($0.label) }
        } else {
          let items = empty ? [] : loading ? Array(Self.frames.prefix(3)) : Self.frames
          ListView(
            items, section: section, empty: "No frames",
            loading: loading ? "Loading frames…" : nil, followTail: followTail
          ) { Text($0.label) }
        }
      }
      .frame(maxWidth: grid ? 380 : 260)
      .frame(height: grouped ? 190 : 162)
      .accessibilityLabel("Frames")
    }
  }

  private struct PaginationDemo: View {
    @State private var page = 7

    var body: some View {
      ViewThatFits(in: .horizontal) {
        Pagination(pageCount: 18, page: $page, total: 356)
        Pagination(pageCount: 18, page: $page, total: 356, compact: true)
      }
    }
  }

  private struct DocumentsDemo: View {
    let tree: Bool
    @State private var items: [TreeNode]
    @State private var checked: Set<String> = ["tokens"]
    private enum ArchiveState { case idle, loading, loaded }
    @State private var archiveState: ArchiveState = .idle

    private static let files = [
      TreeNode(
        id: "design", label: "Design",
        children: [
          TreeNode(id: "tokens", label: "Tokens.json", meta: "12 KB"),
          TreeNode(id: "colors", label: "Colors.css", meta: "4 KB"),
        ]
      ),
      TreeNode(id: "notes", label: "Notes.md", meta: "8 KB"),
      TreeNode(id: "archive", label: "Archive", children: []),
    ]
    private static let documents = (0..<10000).map {
      TreeNode(id: String($0), label: "Document \($0 + 10001)", meta: "1 KB")
    }

    init(tree: Bool = false, large: Bool = false) {
      self.tree = tree
      _items = State(initialValue: large ? Self.documents : Self.files)
    }

    private func size(_ node: TreeNode) -> Int {
      Int((node.meta ?? "").prefix(while: \.isNumber)) ?? 0
    }

    private var columns: [TreeDataGridColumn] {
      [
        TreeDataGridColumn("Name", id: "name", width: 200, before: { $0.label < $1.label }),
        TreeDataGridColumn("Kind", id: "kind", width: 104, cell: { $0.isBranch ? "Folder" : "File" }),
        TreeDataGridColumn(
          "Size", id: "size", width: 88, align: .end,
          before: { size($0) < size($1) }, cell: { $0.meta ?? "—" }
        ),
      ]
    }

    var body: some View {
      let interactions = TreeInteractions(
        multiple: true, checked: tree ? $checked : nil,
        onRename: { id, label in
          items.editNode(id) { nodes, index in nodes[index].label = label }
        },
        onMove: move
      )
      Group {
        if tree {
          Tree(
            items: items, interactions: interactions, initiallyExpanded: ["design"],
            onExpandedChange: expand
          )
        } else {
          TreeDataGrid(
            items: items, columns: columns, interactions: interactions, initiallyExpanded: ["design"],
            onExpandedChange: expand
          )
        }
      }
      .frame(maxWidth: tree ? 270 : 394)
      .frame(height: tree ? 140 : 174)
      .accessibilityLabel("Documents")
      .task(id: archiveState) {
        guard archiveState == .loading else { return }
        do { try await Task.sleep(for: .milliseconds(1500)) } catch { return }
        items.editNode("archive") { nodes, index in
          nodes[index].loading = false
          nodes[index].children?.append(TreeNode(id: "old", label: "Notes.bak", meta: "3 KB"))
        }
        archiveState = .loaded
      }
    }

    private func expand(_ ids: [String]) {
      guard ids.contains("archive"), archiveState == .idle else { return }
      items.editNode("archive") { nodes, index in
        guard nodes[index].children?.isEmpty == true else { return }
        nodes[index].loading = true
        archiveState = .loading
      }
    }

    private func move(_ id: String, _ target: String, _ position: TreeDropPosition) {
      var updated = items
      var source: TreeNode?
      updated.editNode(id) { nodes, index in source = nodes.remove(at: index) }
      guard let source else { return }
      var inserted = false
      updated.editNode(target) { nodes, index in
        switch position {
        case .inside:
          guard nodes[index].isBranch else { return }
          nodes[index].children?.append(source)
        case .before: nodes.insert(source, at: index)
        case .after: nodes.insert(source, at: index + 1)
        }
        inserted = true
      }
      if inserted { items = updated }
    }
  }

  private extension Array where Element == TreeNode {
    /// Edit the current sibling array even if the node has moved to a new folder.
    @discardableResult
    mutating func editNode(_ id: String, _ edit: (inout [TreeNode], Int) -> Void) -> Bool {
      for index in indices {
        if self[index].id == id {
          edit(&self, index)
          return true
        }
        if self[index].children?.editNode(id, edit) == true { return true }
      }
      return false
    }
  }
#endif
