import SwiftUI
import DazzUIMobile

struct ExampleContentView: View {
  @Environment(\.displayScale) private var displayScale
  private var tabPack: DazzMobileIconPack { iconPack == .phosphor ? .phosphor : .lucide }

  @State private var family: ThemeFamily = .lime
  @State private var mode: AppearanceMode = .system
  @State private var variant: ThemeVariant = .tinted
  @State private var iconPack: IconPack = .phosphor

  var body: some View {
    TabView {
      ComponentsTabView(
        family: $family,
        mode: $mode,
        variant: $variant,
        iconPack: $iconPack
      )
      .tabItem {
        Text("Components")
        DazzMobileIconName.grid.tabImage(pack: tabPack, scale: displayScale)
      }

      ThemesTabView(
        family: $family,
        mode: $mode,
        variant: $variant,
        iconPack: $iconPack
      )
      .tabItem {
        Text("Themes")
        DazzMobileIconName.palette.tabImage(pack: tabPack, scale: displayScale)
      }
    }
    .mobileTheme(family, mode: mode, variant: variant)
    .exampleIconPack(iconPack)
  }
}

private struct ComponentsTabView: View {
  @Environment(\.mobilePalette) private var palette
  @Binding var family: ThemeFamily
  @Binding var mode: AppearanceMode
  @Binding var variant: ThemeVariant
  @Binding var iconPack: IconPack
  @State private var searchText = ""

  private var trimmedQuery: String {
    searchText.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private var filteredSections: [(category: String, entries: [MobileExampleEntry])] {
    let query = trimmedQuery.lowercased()
    return MobileExampleRegistry.categories.compactMap { category in
      let allInCategory = MobileExampleRegistry.examples(in: category)
      let matches: [MobileExampleEntry]
      if query.isEmpty {
        matches = allInCategory
      } else {
        matches = allInCategory.filter { entry in
          entry.name.lowercased().contains(query)
            || entry.summary.lowercased().contains(query)
            || entry.category.lowercased().contains(query)
        }
      }
      return matches.isEmpty ? nil : (category, matches)
    }
  }

  var body: some View {
    NavigationStack {
      List {
        if trimmedQuery.isEmpty {
          Section {
            HeroSummaryCard(
              family: family,
              mode: mode,
              variant: variant,
              iconPack: iconPack
            )
            .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
          }
        }

        if filteredSections.isEmpty {
          Section {
            VStack(spacing: 8) {
              Icon(.search, size: 28)
                .foregroundStyle(palette.colorContentSubtle)
              Text("No matching components")
                .font(.headline)
                .foregroundStyle(palette.colorContent)
              Text("Try searching by component name or category.")
                .font(.subheadline)
                .foregroundStyle(palette.colorContentSecondary)
                .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
          }
        } else {
          ForEach(filteredSections, id: \.category) { section in
            Section(section.category) {
              ForEach(section.entries) { entry in
                NavigationLink {
                  ExampleDetailView(
                    entry: entry,
                    family: $family,
                    mode: $mode,
                    variant: $variant,
                    iconPack: $iconPack
                  )
                } label: {
                  ExampleEntryRow(entry: entry)
                }
              }
            }
          }
        }
      }
      #if os(iOS)
      .listStyle(.insetGrouped)
      #endif
      .navigationTitle("Components")
      .searchable(text: $searchText, prompt: "Search components")
      .toolbar {
        ThemeToolbarItem(
          family: $family,
          mode: $mode,
          variant: $variant,
          iconPack: $iconPack
        )
      }
    }
  }
}

private struct HeroSummaryCard: View {
  let family: ThemeFamily
  let mode: AppearanceMode
  let variant: ThemeVariant
  let iconPack: IconPack

  var body: some View {
    VStack(alignment: .leading) {
      LabeledContent("DazzUI Mobile") {
        Text(family.displayName).foregroundStyle(.tint)
      }
      .font(.headline)
      Text("\(MobileExampleRegistry.all.count) examples · \(mode.displayName) · \(variant.displayName) · \(iconPack.title)")
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
  }
}

private struct ExampleEntryRow: View {
  let entry: MobileExampleEntry

  var body: some View {
    Label {
      VStack(alignment: .leading) {
        Text(entry.name)
        if !entry.summary.isEmpty {
          Text(entry.summary)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .lineLimit(2)
        }
      }
    } icon: {
      ExampleIconView(entry.icon, size: 20).foregroundStyle(.tint)
    }
  }
}

private struct ExampleDetailView: View {
  let entry: MobileExampleEntry
  @Binding var family: ThemeFamily
  @Binding var mode: AppearanceMode
  @Binding var variant: ThemeVariant
  @Binding var iconPack: IconPack

  var body: some View {
    entry.makeView()
      .navigationTitle(entry.name)
      #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
      #endif
      .toolbar {
        ThemeToolbarItem(
          family: $family,
          mode: $mode,
          variant: $variant,
          iconPack: $iconPack
        )
      }
  }
}

private struct ThemeToolbarItem: ToolbarContent {
  @Binding var family: ThemeFamily
  @Binding var mode: AppearanceMode
  @Binding var variant: ThemeVariant
  @Binding var iconPack: IconPack

  private var importedFamilies: [ThemeFamily] {
    ThemeFamily.allCases.filter { !$0.isDrawn }
  }

  var body: some ToolbarContent {
    ToolbarItem(placement: toolbarPlacement) {
      Menu {
        Picker("Appearance", selection: $mode) {
          ForEach(AppearanceMode.allCases) { item in
            Text(item.displayName).tag(item)
          }
        }

        Picker("Variant", selection: $variant) {
          ForEach(ThemeVariant.allCases) { item in
            Text(item.displayName).tag(item)
          }
        }

        Divider()

        Menu("Icons") {
          Picker("Icons", selection: $iconPack) {
            ForEach(IconPack.allCases) { pack in
              Text(pack.title).tag(pack)
            }
          }
        }

        Menu("Drawn Themes") {
          Picker("Drawn Themes", selection: $family) {
            ForEach(ThemeFamily.drawn) { item in
              Text(item.displayName).tag(item)
            }
          }
        }

        Menu("Imported Themes") {
          Picker("Imported Themes", selection: $family) {
            ForEach(importedFamilies) { item in
              Text(item.displayName).tag(item)
            }
          }
        }
      } label: {
        ExampleLabel("Theme", icon: .palette, size: 16)
      }
      .accessibilityLabel("Theme settings")
    }
  }

  private var toolbarPlacement: ToolbarItemPlacement {
    #if os(iOS)
    return .navigationBarTrailing
    #else
    return .automatic
    #endif
  }
}

private struct ThemesTabView: View {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.colorScheme) private var systemColorScheme
  @Binding var family: ThemeFamily
  @Binding var mode: AppearanceMode
  @Binding var variant: ThemeVariant
  @Binding var iconPack: IconPack

  var body: some View {
    NavigationStack {
      Form {
        Section("Appearance") {
          Picker("Mode", selection: $mode) {
            ForEach(AppearanceMode.allCases) { item in
              Text(item.displayName).tag(item)
            }
          }
          Picker("Palette", selection: $variant) {
            ForEach(ThemeVariant.allCases) { item in
              Text(item.displayName).tag(item)
            }
          }
          Picker("Icons", selection: $iconPack) {
            ForEach(IconPack.allCases) { pack in
              Text(pack.title).tag(pack)
            }
          }
        }

        familySection("Drawn Themes", families: ThemeFamily.drawn)
        familySection("Imported Themes", families: ThemeFamily.allCases.filter { !$0.isDrawn })

        Section("Semantic Tones") {
          ForEach(MobileTone.allCases, id: \.self) { tone in
            LabeledContent(tone.displayName) {
              Text("Filled")
                .foregroundStyle(palette.onFill(for: tone))
                .padding(6)
                .background(palette.fill(for: tone), in: Capsule())
              Text("Tinted")
                .foregroundStyle(palette.ink(for: tone))
                .padding(6)
                .background(palette.surface(for: tone), in: Capsule())
            }
            .font(.subheadline)
          }
        }
      }
      .navigationTitle("Themes")
    }
  }

  private func familySection(_ title: String, families: [ThemeFamily]) -> some View {
    Section(title) {
      ForEach(families) { candidate in
        let swatch = candidate.swatchColors(
          for: mode, systemColorScheme: systemColorScheme, variant: variant)
        Button {
          family = candidate
        } label: {
          HStack {
            Text(candidate.displayName)
              .foregroundStyle(.primary)
            Spacer()
            if family == candidate {
              ExampleIconView(.checkCircleFilled).foregroundStyle(.tint)
            }
            HStack(spacing: 0) {
              swatch.canvas
              swatch.surface
              swatch.inset
              swatch.content
              swatch.accent
              swatch.onAccent
            }
            .frame(width: 96, height: 22)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(swatch.border))
            .accessibilityHidden(true)
          }
        }
        .accessibilityAddTraits(candidate == family ? .isSelected : [])
      }
    }
  }
}

private extension AppearanceMode {
  var displayName: String {
    switch self {
    case .system: return "System"
    case .light: return "Light"
    case .dark: return "Dark"
    }
  }
}

private extension MobileTone {
  var displayName: String {
    switch self {
    case .neutral: return "Neutral"
    case .accent: return "Accent"
    case .info: return "Info"
    case .success: return "Success"
    case .warning: return "Warning"
    case .danger: return "Danger"
    }
  }
}
