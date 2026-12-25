import SwiftUI
import DazzUIMobile

struct ExampleContentView: View {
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
        Label {
          Text("Components")
        } icon: {
          ExampleIconView(.grid, size: 20)
        }
      }

      ThemesTabView(
        family: $family,
        mode: $mode,
        variant: $variant,
        iconPack: $iconPack
      )
      .tabItem {
        Label {
          Text("Themes")
        } icon: {
          ExampleIconView(.palette, size: 20)
        }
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
            .listRowBackground(palette.cell)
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
            .listRowBackground(palette.cell)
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
                .listRowBackground(palette.cell)
              }
            }
          }
        }
      }
      #if os(iOS)
      .listStyle(.insetGrouped)
      #endif
      .mobileBackground()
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
  @Environment(\.mobilePalette) private var palette
  let family: ThemeFamily
  let mode: AppearanceMode
  let variant: ThemeVariant
  let iconPack: IconPack

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .firstTextBaseline) {
        Text("DazzUI Mobile")
          .font(.title3.weight(.semibold))
          .foregroundStyle(palette.colorContent)
        Spacer()
        HStack(spacing: 6) {
          Circle()
            .fill(palette.accent)
            .frame(width: 8, height: 8)
          Text(family.displayName)
            .font(.caption.weight(.semibold))
            .foregroundStyle(palette.accentText)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(palette.accentSurface, in: Capsule())
        .overlay(
          Capsule().strokeBorder(palette.accentHairline, lineWidth: 1)
        )
      }

      Text("Native SwiftUI controls themed with ds colour palettes and semantic tones.")
        .font(.subheadline)
        .foregroundStyle(palette.colorContentSecondary)

      HStack(spacing: 8) {
        StatPill(
          label: "\(MobileExampleRegistry.all.count) Components",
          icon: .grid
        )
        StatPill(
          label: "\(MobileExampleRegistry.categories.count) Categories",
          icon: .folder
        )
      }

      HStack(spacing: 6) {
        MetadataTag(title: "Mode", value: mode.displayName)
        MetadataTag(title: "Variant", value: variant.displayName)
        MetadataTag(title: "Icons", value: iconPack.title)
      }
    }
    .padding(.vertical, 4)
  }
}

private struct StatPill: View {
  @Environment(\.mobilePalette) private var palette
  let label: String
  let icon: ExampleIcon

  var body: some View {
    ExampleLabel(label, icon: icon, size: 14)
      .font(.caption.weight(.medium))
      .foregroundStyle(palette.colorContent)
      .padding(.horizontal, 10)
      .padding(.vertical, 5)
      .background(palette.colorSurfaceInset, in: Capsule())
      .overlay(
        Capsule().strokeBorder(palette.separator, lineWidth: 1)
      )
  }
}

private struct MetadataTag: View {
  @Environment(\.mobilePalette) private var palette
  let title: String
  let value: String

  var body: some View {
    HStack(spacing: 4) {
      Text(title)
        .foregroundStyle(palette.colorContentSubtle)
      Text(value)
        .fontWeight(.medium)
        .foregroundStyle(palette.colorContent)
    }
    .font(.caption)
    .padding(.horizontal, 8)
    .padding(.vertical, 4)
    .background(palette.colorSurfaceSubtle, in: RoundedRectangle(cornerRadius: 6))
  }
}

private struct ExampleEntryRow: View {
  @Environment(\.mobilePalette) private var palette
  let entry: MobileExampleEntry

  var body: some View {
    HStack(alignment: .center, spacing: 12) {
      ExampleIconView(entry.icon, size: 18)
        .foregroundStyle(palette.accentText)
        .frame(width: 32, height: 32)
        .background(palette.accentSurface, in: RoundedRectangle(cornerRadius: 8))
        .overlay(
          RoundedRectangle(cornerRadius: 8)
            .strokeBorder(palette.accentHairline, lineWidth: 1)
        )

      VStack(alignment: .leading, spacing: 2) {
        Text(entry.name)
          .font(.body.weight(.medium))
          .foregroundStyle(palette.colorContent)
        if !entry.summary.isEmpty {
          Text(entry.summary)
            .font(.subheadline)
            .foregroundStyle(palette.colorContentSecondary)
            .lineLimit(2)
        }
      }
    }
    .padding(.vertical, 2)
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
      .mobileBackground()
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

  private let columns = [
    GridItem(.adaptive(minimum: 150), spacing: 12),
  ]

  private var importedFamilies: [ThemeFamily] {
    ThemeFamily.allCases.filter { !$0.isDrawn }
  }

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 24) {
          appearanceControlsCard

          familySection(
            title: "Drawn Themes",
            subtitle: "DazzUI's six hand-tuned light and dark families.",
            families: ThemeFamily.drawn
          )

          familySection(
            title: "Imported Themes",
            subtitle: "Omarchy palettes adapted to mobile semantic tokens.",
            families: importedFamilies
          )

          semanticTonesSection
        }
        .padding(16)
      }
      .mobileBackground()
      .navigationTitle("Themes")
    }
  }

  private var appearanceControlsCard: some View {
    VStack(alignment: .leading, spacing: 14) {
      VStack(alignment: .leading, spacing: 6) {
        Text("Appearance")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(palette.colorContent)
        Picker("Appearance", selection: $mode) {
          ForEach(AppearanceMode.allCases) { item in
            Text(item.displayName).tag(item)
          }
        }
        .pickerStyle(.segmented)
      }

      VStack(alignment: .leading, spacing: 6) {
        Text("Variant")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(palette.colorContent)
        Picker("Variant", selection: $variant) {
          ForEach(ThemeVariant.allCases) { item in
            Text(item.displayName).tag(item)
          }
        }
        .pickerStyle(.segmented)
        Text(
          variant == .tinted
            ? "Tinted carries each family's colour wash across surfaces and accents."
            : "Minimal keeps surfaces neutral while reserving hue for accents and tones."
        )
        .font(.caption)
        .foregroundStyle(palette.colorContentSecondary)
      }

      VStack(alignment: .leading, spacing: 6) {
        Text("Icons")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(palette.colorContent)
        Picker("Icons", selection: $iconPack) {
          ForEach(IconPack.allCases) { pack in
            Text(pack.title).tag(pack)
          }
        }
        .pickerStyle(.segmented)
        Text(
          iconPack == .phosphor
            ? "Phosphor regular vectors are embedded as DazzUIMobile's default icon set."
            : "Lucide stroked vectors override DazzUIMobile's chrome and gallery icons live."
        )
        .font(.caption)
        .foregroundStyle(palette.colorContentSecondary)
      }
    }
    .padding(14)
    .background(palette.cell, in: RoundedRectangle(cornerRadius: 14))
    .overlay(
      RoundedRectangle(cornerRadius: 14)
        .strokeBorder(palette.separator, lineWidth: 1)
    )
  }

  private func familySection(
    title: String,
    subtitle: String,
    families: [ThemeFamily]
  ) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      VStack(alignment: .leading, spacing: 2) {
        HStack {
          Text(title)
            .font(.headline)
            .foregroundStyle(palette.colorContent)
          Spacer()
          Text("\(families.count)")
            .font(.caption.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(palette.colorContentSubtle)
        }
        Text(subtitle)
          .font(.caption)
          .foregroundStyle(palette.colorContentSecondary)
      }

      LazyVGrid(columns: columns, spacing: 12) {
        ForEach(families) { candidate in
          ThemeSwatchCard(
            candidate: candidate,
            isSelected: candidate == family,
            swatch: candidate.swatchColors(
              for: mode,
              systemColorScheme: systemColorScheme,
              variant: variant
            )
          ) {
            family = candidate
          }
        }
      }
    }
  }

  private var semanticTonesSection: some View {
    VStack(alignment: .leading, spacing: 10) {
      VStack(alignment: .leading, spacing: 2) {
        Text("Semantic Tones")
          .font(.headline)
          .foregroundStyle(palette.colorContent)
        Text("Active \(family.displayName) · \(mode.displayName) · \(variant.displayName)")
          .font(.caption)
          .foregroundStyle(palette.colorContentSecondary)
      }

      VStack(spacing: 8) {
        ForEach(MobileTone.allCases, id: \.self) { tone in
          HStack(spacing: 12) {
            Text(tone.displayName)
              .font(.subheadline.weight(.medium))
              .foregroundStyle(palette.colorContent)
              .frame(width: 72, alignment: .leading)

            Text("Filled")
              .font(.caption.weight(.semibold))
              .foregroundStyle(palette.onFill(for: tone))
              .padding(.horizontal, 10)
              .padding(.vertical, 5)
              .background(palette.fill(for: tone), in: Capsule())

            Text("Tinted")
              .font(.caption.weight(.semibold))
              .foregroundStyle(palette.ink(for: tone))
              .padding(.horizontal, 10)
              .padding(.vertical, 5)
              .background(palette.surface(for: tone), in: Capsule())
              .overlay(
                Capsule().strokeBorder(palette.hairline(for: tone), lineWidth: 1)
              )

            Spacer(minLength: 0)
          }
          .padding(.horizontal, 12)
          .padding(.vertical, 8)
          .background(palette.cell, in: RoundedRectangle(cornerRadius: 10))
          .overlay(
            RoundedRectangle(cornerRadius: 10)
              .strokeBorder(palette.separator, lineWidth: 1)
          )
        }
      }
    }
  }
}

private struct ThemeSwatchCard: View {
  @Environment(\.mobilePalette) private var palette
  let candidate: ThemeFamily
  let isSelected: Bool
  let swatch: ThemeSwatchColors
  let onSelect: () -> Void

  var body: some View {
    Button(action: onSelect) {
      VStack(alignment: .leading, spacing: 10) {
        VStack(alignment: .leading, spacing: 6) {
          HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 4)
              .fill(swatch.surface)
              .overlay(
                RoundedRectangle(cornerRadius: 4)
                  .strokeBorder(swatch.border, lineWidth: 1)
              )
              .frame(height: 18)

            RoundedRectangle(cornerRadius: 4)
              .fill(swatch.inset)
              .frame(width: 28, height: 18)
          }

          HStack(spacing: 6) {
            Capsule()
              .fill(swatch.content.opacity(0.75))
              .frame(height: 6)

            Capsule()
              .fill(swatch.accent)
              .frame(width: 34, height: 14)
              .overlay(
                Circle()
                  .fill(swatch.onAccent)
                  .frame(width: 5, height: 5)
              )
          }
        }
        .padding(8)
        .background(swatch.canvas, in: RoundedRectangle(cornerRadius: 8))
        .overlay(
          RoundedRectangle(cornerRadius: 8)
            .strokeBorder(swatch.border, lineWidth: 1)
        )

        HStack(spacing: 6) {
          Text(candidate.displayName)
            .font(.subheadline.weight(isSelected ? .semibold : .medium))
            .foregroundStyle(palette.colorContent)
            .lineLimit(1)
          Spacer(minLength: 4)
          if isSelected {
            ExampleIconView(.checkCircleFilled, size: 16)
              .foregroundStyle(palette.accent)
          }
        }
      }
      .padding(10)
      .background(palette.cell, in: RoundedRectangle(cornerRadius: 12))
      .overlay(
        RoundedRectangle(cornerRadius: 12)
          .strokeBorder(
            isSelected ? palette.accent : palette.separator,
            lineWidth: isSelected ? 2 : 1
          )
      )
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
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
