import SwiftUI
import DazzUIMobile

// MARK: - NavigationExampleView

struct NavigationExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var syncedCounter = 3
  @State private var syncedNote = "Editable from pushed detail"
  @State private var linksEnabled = true
  @State private var inboxBadge = 4
  @State private var showProgrammaticStack = false
  @State private var initialStackDepth = 0

  var body: some View {
    List {
      Section {
        NavigationLink {
          NavigationLevelOneDetail(depth: 1)
        } label: {
          Label {
            VStack(alignment: .leading, spacing: 2) {
              Text("Multi-Level Push")
                .foregroundStyle(palette.colorContent)
              Text("Push through nested detail screens")
                .font(.caption)
                .foregroundStyle(palette.colorContentSecondary)
            }
          } icon: {
            ExampleIconView(.arrowRightSquare, size: 18)
              .foregroundStyle(palette.accent)
          }
        }
        .disabled(!linksEnabled)
        .listRowBackground(palette.cell)

        NavigationLink {
          NavigationToolbarDetail()
        } label: {
          Label {
            VStack(alignment: .leading, spacing: 2) {
              Text("Detail with Toolbar Actions")
                .foregroundStyle(palette.colorContent)
              Text("Interactive trailing controls and status pill")
                .font(.caption)
                .foregroundStyle(palette.colorContentSecondary)
            }
          } icon: {
            ExampleIconView(.toolbar, size: 18)
              .foregroundStyle(palette.info)
          }
        }
        .disabled(!linksEnabled)
        .listRowBackground(palette.cell)

        NavigationLink {
          NavigationBoundStateDetail(
            counter: $syncedCounter,
            note: $syncedNote
          )
        } label: {
          HStack {
            Label {
              VStack(alignment: .leading, spacing: 2) {
                Text("Bound State Detail")
                  .foregroundStyle(palette.colorContent)
                Text(syncedNote)
                  .font(.caption)
                  .foregroundStyle(palette.colorContentSecondary)
                  .lineLimit(1)
              }
            } icon: {
              ExampleIconView(.sync, size: 18)
                .foregroundStyle(palette.success)
            }
            Spacer()
            Text("\(syncedCounter)")
              .font(.caption.weight(.semibold))
              .monospacedDigit()
              .foregroundStyle(palette.accentText)
              .padding(.horizontal, 8)
              .padding(.vertical, 3)
              .background(palette.accentSurface, in: Capsule())
          }
        }
        .disabled(!linksEnabled)
        .listRowBackground(palette.cell)
      } header: {
        Text("Push Navigation")
      } footer: {
        Text("NavigationLink pushes destinations directly onto the active NavigationStack.")
      }

      Section {
        VStack(alignment: .leading, spacing: 10) {
          Text("Launch a standalone NavigationStack driven by a NavigationPath binding.")
            .font(.subheadline)
            .foregroundStyle(palette.colorContentSecondary)

          HStack(spacing: 10) {
            Button {
              initialStackDepth = 0
              showProgrammaticStack = true
            } label: {
              ExampleLabel("Start at Root", icon: .stack)
            }
            .buttonStyle(.borderedProminent)

            Button {
              initialStackDepth = 3
              showProgrammaticStack = true
            } label: {
              ExampleLabel("Deep Link (3)", icon: .externalLink)
            }
            .buttonStyle(.bordered)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      } header: {
        Text("Programmatic NavigationPath")
      }

      Section {
        NavigationLink {
          NavigationBadgeDestination(title: "Updates", count: inboxBadge)
        } label: {
          ExampleLabel("Updates", icon: .bellBadge)
        }
        .badge(inboxBadge)
        .disabled(!linksEnabled)
        .listRowBackground(palette.cell)

        NavigationLink {
          NavigationBadgeDestination(title: "Releases", count: 1)
        } label: {
          ExampleLabel("Releases", icon: .tag)
        }
        .badge("New")
        .disabled(!linksEnabled)
        .listRowBackground(palette.cell)

        Stepper("Updates Badge: \(inboxBadge)", value: $inboxBadge, in: 0...25)
          .listRowBackground(palette.cell)

        Toggle("Enable Navigation Links", isOn: $linksEnabled)
          .listRowBackground(palette.cell)
      } header: {
        Text("Navigation Rows & Badges")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
    .sheet(isPresented: $showProgrammaticStack) {
      ProgrammaticNavigationStackSheet(initialDepth: initialStackDepth)
    }
  }
}

private struct NavigationLevelOneDetail: View {
  @Environment(\.mobilePalette) private var palette
  let depth: Int

  var body: some View {
    List {
      Section {
        VStack(alignment: .leading, spacing: 8) {
          Text("Stack Depth \(depth)")
            .font(.headline)
            .foregroundStyle(palette.colorContent)
          Text("Each push inherits the active DazzUIMobile palette and native back navigation.")
            .font(.subheadline)
            .foregroundStyle(palette.colorContentSecondary)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        if depth < 4 {
          NavigationLink {
            NavigationLevelOneDetail(depth: depth + 1)
          } label: {
            ExampleLabel("Push to Depth \(depth + 1)", icon: .chevronRightCircle)
          }
          .listRowBackground(palette.cell)
        } else {
          ExampleLabel("Reached sample depth limit", icon: .badgeCheck)
            .foregroundStyle(palette.successText)
            .listRowBackground(palette.cell)
        }
      } header: {
        Text("Hierarchy")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    .navigationBarTitleDisplayMode(.inline)
    #endif
    .mobileBackground()
    .navigationTitle("Depth \(depth)")
  }
}

private struct NavigationToolbarDetail: View {
  @Environment(\.mobilePalette) private var palette
  @State private var isPinned = false
  @State private var isBookmarked = true
  @State private var tapCount = 0

  var body: some View {
    List {
      Section {
        HStack {
          Text("Pinned")
          Spacer()
          Text(isPinned ? "Yes" : "No")
            .foregroundStyle(isPinned ? palette.accentText : palette.colorContentSecondary)
        }
        .listRowBackground(palette.cell)

        HStack {
          Text("Bookmarked")
          Spacer()
          Text(isBookmarked ? "Yes" : "No")
            .foregroundStyle(isBookmarked ? palette.successText : palette.colorContentSecondary)
        }
        .listRowBackground(palette.cell)

        HStack {
          Text("Toolbar Actions Triggered")
          Spacer()
          Text("\(tapCount)")
            .monospacedDigit()
            .foregroundStyle(palette.colorContentSecondary)
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Toolbar State")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    .navigationBarTitleDisplayMode(.inline)
    #endif
    .mobileBackground()
    .navigationTitle("Toolbar Detail")
    .toolbar {
      ToolbarItemGroup(placement: .primaryAction) {
        Button {
          isPinned.toggle()
          tapCount += 1
        } label: {
          ExampleLabel("Pin", icon: isPinned ? .pinFilled : .pin)
        }

        Button {
          isBookmarked.toggle()
          tapCount += 1
        } label: {
          ExampleLabel("Bookmark", icon: isBookmarked ? .bookmarkFilled : .bookmark)
        }
      }
    }
  }
}

private struct NavigationBoundStateDetail: View {
  @Environment(\.mobilePalette) private var palette
  @Binding var counter: Int
  @Binding var note: String

  var body: some View {
    List {
      Section {
        Stepper("Counter: \(counter)", value: $counter, in: 0...99)
          .listRowBackground(palette.cell)
        TextField("Note", text: $note)
          .listRowBackground(palette.cell)
      } header: {
        Text("Synced with Parent")
      } footer: {
        Text("Changes update the parent list immediately when you navigate back.")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    .navigationBarTitleDisplayMode(.inline)
    #endif
    .mobileBackground()
    .navigationTitle("Bound State")
  }
}

private struct NavigationBadgeDestination: View {
  @Environment(\.mobilePalette) private var palette
  let title: String
  let count: Int

  var body: some View {
    List {
      Section {
        LabeledContent("Destination", value: title)
          .listRowBackground(palette.cell)
        LabeledContent("Badge Count", value: "\(count)")
          .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    .navigationBarTitleDisplayMode(.inline)
    #endif
    .mobileBackground()
    .navigationTitle(title)
  }
}

private struct ProgrammaticNavigationStackSheet: View {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.dismiss) private var dismiss
  let initialDepth: Int
  @State private var path: [Int] = []
  @State private var didSeed = false

  var body: some View {
    NavigationStack(path: $path) {
      List {
        Section {
          Text("Current depth: \(path.count)")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(palette.colorContent)
            .listRowBackground(palette.cell)

          Button {
            path.append(1)
          } label: {
            ExampleLabel("Push Step 1", icon: .arrowRight)
          }
          .listRowBackground(palette.cell)

          Button {
            path = [1, 2, 3]
          } label: {
            ExampleLabel("Push Steps 1 -> 2 -> 3", icon: .forward)
          }
          .listRowBackground(palette.cell)
        } header: {
          Text("Stack Root")
        }
      }
      #if os(iOS)
      .listStyle(.insetGrouped)
      #endif
      .mobileBackground()
      .navigationTitle("Path Root")
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }
        }
      }
      .navigationDestination(for: Int.self) { step in
        List {
          Section {
            LabeledContent("Step", value: "\(step)")
              .listRowBackground(palette.cell)
            LabeledContent("Trail", value: path.map(String.init).joined(separator: " / "))
              .listRowBackground(palette.cell)
          }

          Section {
            Button {
              path.append(step + 1)
            } label: {
              ExampleLabel("Push Step \(step + 1)", icon: .plusCircle)
            }
            .listRowBackground(palette.cell)

            Button {
              if !path.isEmpty { path.removeLast() }
            } label: {
              ExampleLabel("Pop One Level", icon: .undo)
            }
            .listRowBackground(palette.cell)

            Button(role: .destructive) {
              path.removeAll()
            } label: {
              ExampleLabel("Pop to Root", icon: .skipBack)
            }
            .listRowBackground(palette.cell)
          }
        }
        #if os(iOS)
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .mobileBackground()
        .navigationTitle("Step \(step)")
        .toolbar {
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { dismiss() }
          }
        }
      }
    }
    .onAppear {
      guard !didSeed else { return }
      didSeed = true
      if initialDepth > 0 {
        path = Array(1...initialDepth)
      }
    }
  }
}

// MARK: - TabViewExampleView

struct TabViewExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var selectedTab: PreviewTab = .overview
  @State private var activityBadge = 3
  @State private var showNewBadge = true
  @State private var selectedPage = 0

  private let pageItems: [(title: String, subtitle: String, icon: ExampleIcon, tone: MobileTone)] = [
    ("Adaptive Colour", "Surface and ink roles follow light, dark, and variant changes live.", .palette, .accent),
    ("Semantic Tones", "Info, success, warning, and danger map consistently across controls.", .sparkles, .info),
    ("Native Motion", "Paging and tab switching keep standard platform gestures intact.", .handDraw, .success),
  ]

  var body: some View {
    List {
      Section {
        TabView(selection: $selectedTab) {
          TabPreviewPane(
            title: "Overview",
            detail: "Primary tab pane with accent emphasis.",
            icon: .grid,
            tone: .accent
          )
          .tag(PreviewTab.overview)
          .tabItem {
            ExampleLabel("Overview", icon: .grid)
          }

          TabPreviewPane(
            title: "Activity",
            detail: activityBadge > 0
              ? "\(activityBadge) unread items shown on the tab badge."
              : "Badge hidden when count reaches zero.",
            icon: .bellBadge,
            tone: .info
          )
          .tag(PreviewTab.activity)
          .badge(activityBadge)
          .tabItem {
            ExampleLabel("Activity", icon: .bell)
          }

          TabPreviewPane(
            title: "Favorites",
            detail: showNewBadge
              ? "String badge \"New\" highlights fresh items."
              : "String badge is currently cleared.",
            icon: .starFilled,
            tone: .warning
          )
          .tag(PreviewTab.favorites)
          .badge(showNewBadge ? "New" : nil)
          .tabItem {
            ExampleLabel("Favorites", icon: .star)
          }

          TabPreviewPane(
            title: "Settings",
            detail: "Secondary configuration tab.",
            icon: .sliders,
            tone: .neutral
          )
          .tag(PreviewTab.settings)
          .tabItem {
            ExampleLabel("Settings", icon: .settings)
          }
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 12, style: .continuous)
            .strokeBorder(palette.separator, lineWidth: 1)
        )
        .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
        .listRowBackground(palette.cell)
      } header: {
        Text("Interactive TabView")
      }

      Section {
        Picker("Selected Tab", selection: $selectedTab) {
          ForEach(PreviewTab.allCases) { tab in
            Text(tab.title).tag(tab)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        Stepper("Activity Badge: \(activityBadge)", value: $activityBadge, in: 0...99)
          .listRowBackground(palette.cell)

        Toggle("Show \"New\" Badge", isOn: $showNewBadge)
          .listRowBackground(palette.cell)

        Button("Reset Tab State") {
          selectedTab = .overview
          activityBadge = 3
          showNewBadge = true
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Selection & Badges")
      }

      Section {
        VStack(spacing: 12) {
          TabView(selection: $selectedPage) {
            ForEach(Array(pageItems.enumerated()), id: \.offset) { index, item in
              VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                  ExampleIconView(item.icon, size: 20)
                    .foregroundStyle(palette.onFill(for: item.tone))
                    .frame(width: 36, height: 36)
                    .background(palette.fill(for: item.tone), in: RoundedRectangle(cornerRadius: 10))

                  VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                      .font(.headline)
                      .foregroundStyle(palette.colorContent)
                    Text("Page \(index + 1) of \(pageItems.count)")
                      .font(.caption)
                      .foregroundStyle(palette.ink(for: item.tone))
                  }
                  Spacer()
                }

                Text(item.subtitle)
                  .font(.subheadline)
                  .foregroundStyle(palette.colorContentSecondary)
              }
              .padding(14)
              .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
              .background(palette.surface(for: item.tone), in: RoundedRectangle(cornerRadius: 12))
              .overlay(
                RoundedRectangle(cornerRadius: 12)
                  .strokeBorder(palette.hairline(for: item.tone), lineWidth: 1)
              )
              .padding(.horizontal, 2)
              .tag(index)
            }
          }
          #if os(iOS)
          .tabViewStyle(.page(indexDisplayMode: .never))
          #endif
          .frame(height: 136)

          HStack {
            Button {
              withAnimation {
                selectedPage = max(0, selectedPage - 1)
              }
            } label: {
              ExampleLabel("Previous", icon: .chevronLeft, size: 12)
            }
            .buttonStyle(.bordered)
            .disabled(selectedPage == 0)

            Spacer()

            HStack(spacing: 6) {
              ForEach(0..<pageItems.count, id: \.self) { index in
                Circle()
                  .fill(index == selectedPage ? palette.accent : palette.colorBorderStrong)
                  .frame(width: 7, height: 7)
              }
            }

            Spacer()

            Button {
              withAnimation {
                selectedPage = min(pageItems.count - 1, selectedPage + 1)
              }
            } label: {
              ExampleLabel("Next", icon: .chevronRight, size: 12)
            }
            .buttonStyle(.bordered)
            .disabled(selectedPage == pageItems.count - 1)
          }
          .font(.caption.weight(.medium))
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      } header: {
        Text("Paged Carousel")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

private enum PreviewTab: String, CaseIterable, Identifiable {
  case overview
  case activity
  case favorites
  case settings

  var id: String { rawValue }

  var title: String {
    switch self {
    case .overview: return "Overview"
    case .activity: return "Activity"
    case .favorites: return "Favorites"
    case .settings: return "Settings"
    }
  }
}

private struct TabPreviewPane: View {
  @Environment(\.mobilePalette) private var palette
  let title: String
  let detail: String
  let icon: ExampleIcon
  let tone: MobileTone

  var body: some View {
    VStack(spacing: 8) {
      ExampleIconView(icon, size: 22)
        .foregroundStyle(palette.ink(for: tone))
        .frame(width: 44, height: 44)
        .background(palette.surface(for: tone), in: Circle())
        .overlay(Circle().strokeBorder(palette.hairline(for: tone), lineWidth: 1))

      Text(title)
        .font(.headline)
        .foregroundStyle(palette.colorContent)

      Text(detail)
        .font(.caption)
        .foregroundStyle(palette.colorContentSecondary)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 16)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(palette.colorSurfaceInset)
  }
}

// MARK: - DisclosureExampleView

struct DisclosureExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var isGeneralExpanded = true
  @State private var isDisplayExpanded = false
  @State private var isAdvancedExpanded = false
  @State private var isRootGroupExpanded = true
  @State private var isSurfaceGroupExpanded = true
  @State private var isToneGroupExpanded = false
  @State private var autoSync = true
  @State private var compactDensity = false
  @State private var telemetryEnabled = false

  private let outlineTree: [DisclosureOutlineItem] = [
    DisclosureOutlineItem(
      title: "Foundation",
      icon: .cube,
      children: [
        DisclosureOutlineItem(title: "Palette Tokens", icon: .palette, children: nil),
        DisclosureOutlineItem(title: "Appearance Modes", icon: .contrast, children: nil),
        DisclosureOutlineItem(title: "Theme Variants", icon: .sparkles, children: nil),
      ]
    ),
    DisclosureOutlineItem(
      title: "Components",
      icon: .grid,
      children: [
        DisclosureOutlineItem(
          title: "Navigation",
          icon: .directions,
          children: [
            DisclosureOutlineItem(title: "NavigationStack", icon: .stack, children: nil),
            DisclosureOutlineItem(title: "TabView", icon: .tabs, children: nil),
          ]
        ),
        DisclosureOutlineItem(
          title: "Presentation",
          icon: .stack,
          children: [
            DisclosureOutlineItem(title: "Sheet", icon: .sheetMedium, children: nil),
            DisclosureOutlineItem(title: "Popover", icon: .popover, children: nil),
          ]
        ),
      ]
    ),
  ]

  var body: some View {
    List {
      Section {
        HStack(spacing: 10) {
          Button("Expand All") {
            withAnimation {
              isGeneralExpanded = true
              isDisplayExpanded = true
              isAdvancedExpanded = true
            }
          }
          .buttonStyle(.bordered)

          Button("Collapse All") {
            withAnimation {
              isGeneralExpanded = false
              isDisplayExpanded = false
              isAdvancedExpanded = false
            }
          }
          .buttonStyle(.bordered)
        }
        .listRowBackground(palette.cell)

        DisclosureGroup(isExpanded: $isGeneralExpanded) {
          Toggle("Auto Sync", isOn: $autoSync)
          LabeledContent("Status", value: autoSync ? "Enabled" : "Paused")
        } label: {
          ExampleLabel("General Options", icon: .settings)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)

        DisclosureGroup(isExpanded: $isDisplayExpanded) {
          Toggle("Compact Rows", isOn: $compactDensity)
          Text("DisclosureGroup animates height changes using standard platform transitions.")
            .font(.caption)
            .foregroundStyle(palette.colorContentSecondary)
        } label: {
          ExampleLabel("Display Preferences", icon: .textSize)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)

        DisclosureGroup(isExpanded: $isAdvancedExpanded) {
          Toggle("Diagnostic Logging", isOn: $telemetryEnabled)
          Text("Only active during local debugging sessions.")
            .font(.caption)
            .foregroundStyle(palette.colorContentSecondary)
        } label: {
          ExampleLabel("Advanced", icon: .wrench)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Disclosure Groups")
      }

      Section {
        DisclosureGroup("Design Tokens", isExpanded: $isRootGroupExpanded) {
          DisclosureGroup("Surfaces", isExpanded: $isSurfaceGroupExpanded) {
            TokenSwatchRow(name: "Surface", color: palette.colorSurface)
            TokenSwatchRow(name: "Cell", color: palette.cell)
            TokenSwatchRow(name: "Inset", color: palette.colorSurfaceInset)
          }

          DisclosureGroup("Semantic Tones", isExpanded: $isToneGroupExpanded) {
            TokenSwatchRow(name: "Accent", color: palette.accent)
            TokenSwatchRow(name: "Success", color: palette.success)
            TokenSwatchRow(name: "Warning", color: palette.warn)
            TokenSwatchRow(name: "Danger", color: palette.danger)
          }
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Nested Disclosure")
      }

      Section {
        #if os(iOS) || os(macOS)
        OutlineGroup(outlineTree, children: \.children) { item in
          ExampleLabel(item.title, icon: item.icon)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)
        #else
        ForEach(outlineTree) { item in
          DisclosureOutlineNodeRow(item: item)
            .listRowBackground(palette.cell)
        }
        #endif
      } header: {
        Text("OutlineGroup Hierarchy")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

private struct DisclosureOutlineItem: Identifiable {
  let id = UUID()
  let title: String
  let icon: ExampleIcon
  let children: [DisclosureOutlineItem]?
}

#if !(os(iOS) || os(macOS))
private struct DisclosureOutlineNodeRow: View {
  @Environment(\.mobilePalette) private var palette
  let item: DisclosureOutlineItem

  var body: some View {
    if let children = item.children {
      DisclosureGroup {
        ForEach(children) { child in
          AnyView(DisclosureOutlineNodeRow(item: child))
        }
      } label: {
        ExampleLabel(item.title, icon: item.icon)
          .foregroundStyle(palette.colorContent)
      }
    } else {
      ExampleLabel(item.title, icon: item.icon)
        .foregroundStyle(palette.colorContent)
    }
  }
}
#endif

private struct TokenSwatchRow: View {
  @Environment(\.mobilePalette) private var palette
  let name: String
  let color: Color

  var body: some View {
    HStack(spacing: 10) {
      Circle()
        .fill(color)
        .frame(width: 14, height: 14)
        .overlay(Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1))
      Text(name)
        .font(.subheadline)
        .foregroundStyle(palette.colorContent)
      Spacer()
    }
  }
}
