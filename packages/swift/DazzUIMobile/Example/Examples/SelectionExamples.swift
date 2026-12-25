import SwiftUI
import DazzUIMobile

// MARK: - Toggle

struct ToggleExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var notificationsEnabled = true
  @State private var autoSyncEnabled = false
  @State private var isBold = true
  @State private var isItalic = false
  @State private var isUnderlined = false
  @State private var successToggle = true
  @State private var warningToggle = true
  @State private var dangerToggle = false
  @State private var channels: [ToggleChannelItem] = ToggleChannelItem.defaults

  var body: some View {
    List {
      Section("Switch Style") {
        Toggle("Notifications", isOn: $notificationsEnabled)
          .toggleStyle(.switch)
          .listRowBackground(palette.cell)

        Toggle(isOn: $autoSyncEnabled) {
          Label {
            VStack(alignment: .leading, spacing: 2) {
              Text("Background Refresh")
                .foregroundStyle(palette.colorContent)
              Text("Keep cached palettes up to date automatically.")
                .font(.caption)
                .foregroundStyle(palette.colorContentSecondary)
            }
          } icon: {
            ExampleIconView(.sync, size: 18)
              .foregroundStyle(palette.accentText)
          }
        }
        .toggleStyle(.switch)
        .listRowBackground(palette.cell)
      }

      Section("Button Style & ControlGroup") {
        VStack(alignment: .leading, spacing: 12) {
          ControlGroup {
            Toggle(isOn: $isBold) {
              ExampleLabel("Bold", icon: .bold)
            }
            Toggle(isOn: $isItalic) {
              ExampleLabel("Italic", icon: .italic)
            }
            Toggle(isOn: $isUnderlined) {
              ExampleLabel("Underline", icon: .underline)
            }
          }
          .toggleStyle(.button)

          Text("Interactive formatted text preview")
            .font(.body.weight(isBold ? .semibold : .regular))
            .italic(isItalic)
            .underline(isUnderlined)
            .foregroundStyle(palette.colorContent)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.colorSurfaceInset, in: RoundedRectangle(cornerRadius: 8))
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Mixed-State Group") {
        #if os(iOS) || os(macOS)
        Toggle("Enable All Channels", sources: $channels, isOn: \.isEnabled)
          .font(.subheadline.weight(.semibold))
          .listRowBackground(palette.cell)
        #else
        Toggle(
          "Enable All Channels",
          isOn: Binding(
            get: { !channels.isEmpty && channels.allSatisfy(\.isEnabled) },
            set: { newValue in
              for index in channels.indices {
                channels[index].isEnabled = newValue
              }
            }
          )
        )
        .font(.subheadline.weight(.semibold))
        .listRowBackground(palette.cell)
        #endif

        ForEach($channels) { $channel in
          Toggle(isOn: $channel.isEnabled) {
            ExampleLabel(channel.title, icon: channel.icon)
              .foregroundStyle(palette.colorContent)
          }
          .listRowBackground(palette.cell)
        }
      }

      Section("Semantic Tints") {
        Toggle("Success Tint", isOn: $successToggle)
          .tint(palette.success)
          .listRowBackground(palette.cell)

        Toggle("Warning Tint", isOn: $warningToggle)
          .tint(palette.warn)
          .listRowBackground(palette.cell)

        Toggle("Danger Tint", isOn: $dangerToggle)
          .tint(palette.danger)
          .listRowBackground(palette.cell)
      }

      Section("Disabled States") {
        Toggle("Disabled (On)", isOn: .constant(true))
          .disabled(true)
          .listRowBackground(palette.cell)

        Toggle("Disabled (Off)", isOn: .constant(false))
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

private struct ToggleChannelItem: Identifiable {
  let id: String
  let title: String
  let icon: ExampleIcon
  var isEnabled: Bool

  static let defaults: [ToggleChannelItem] = [
    ToggleChannelItem(id: "alerts", title: "Banner Alerts", icon: .bellBadge, isEnabled: true),
    ToggleChannelItem(id: "sounds", title: "Sounds", icon: .speakerMedium, isEnabled: false),
    ToggleChannelItem(id: "badges", title: "App Icon Badges", icon: .appBadge, isEnabled: true),
  ]
}

// MARK: - Picker

struct PickerExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var density: PickerDensity = .regular
  @State private var interval: PickerInterval = .thirtyMinutes
  @State private var priority: PickerPriority = .medium
  @State private var delivery: PickerDelivery = .push
  #if os(iOS)
  @State private var wheelSelection: PickerInterval = .oneHour
  #endif

  var body: some View {
    List {
      Section("Segmented Style") {
        Picker("Density", selection: $density) {
          ForEach(PickerDensity.allCases) { option in
            Text(option.title).tag(option)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        LabeledContent("Active Spacing", value: density.summary)
          .listRowBackground(palette.cell)
      }

      Section("Menu Style") {
        Picker("Refresh Interval", selection: $interval) {
          ForEach(PickerInterval.allCases) { item in
            Text(item.title).tag(item)
          }
        }
        .pickerStyle(.menu)
        .listRowBackground(palette.cell)

        HStack {
          Picker(selection: $priority) {
            ForEach(PickerPriority.allCases) { level in
              ExampleLabel(level.title, icon: level.icon).tag(level)
            }
          } label: {
            ExampleLabel("Priority", icon: .flag)
          }
          .pickerStyle(.menu)

          Text(priority.title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(palette.ink(for: priority.tone))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(palette.surface(for: priority.tone), in: Capsule())
        }
        .listRowBackground(palette.cell)
      }

      Section("Inline Style") {
        Picker("Delivery Method", selection: $delivery) {
          ForEach(PickerDelivery.allCases) { method in
            ExampleLabel(method.title, icon: method.icon).tag(method)
          }
        }
        .pickerStyle(.inline)
        .listRowBackground(palette.cell)
      }

      #if os(iOS)
      Section("Platform Styles (iOS)") {
        Picker("Navigation Link Picker", selection: $interval) {
          ForEach(PickerInterval.allCases) { item in
            Text(item.title).tag(item)
          }
        }
        .pickerStyle(.navigationLink)
        .listRowBackground(palette.cell)

        Picker("Wheel Interval", selection: $wheelSelection) {
          ForEach(PickerInterval.allCases) { item in
            Text(item.title).tag(item)
          }
        }
        .pickerStyle(.wheel)
        .frame(height: 120)
        .listRowBackground(palette.cell)
      }
      #endif

      Section("Disabled States") {
        Picker("Disabled Segmented", selection: .constant(PickerDensity.regular)) {
          ForEach(PickerDensity.allCases) { option in
            Text(option.title).tag(option)
          }
        }
        .pickerStyle(.segmented)
        .disabled(true)
        .listRowBackground(palette.cell)

        Picker("Disabled Menu", selection: .constant(PickerInterval.fifteenMinutes)) {
          ForEach(PickerInterval.allCases) { item in
            Text(item.title).tag(item)
          }
        }
        .pickerStyle(.menu)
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

private enum PickerDensity: String, CaseIterable, Identifiable {
  case compact
  case regular
  case comfortable

  var id: String { rawValue }

  var title: String {
    switch self {
    case .compact: return "Compact"
    case .regular: return "Regular"
    case .comfortable: return "Comfortable"
    }
  }

  var summary: String {
    switch self {
    case .compact: return "Dense rows for high information volume"
    case .regular: return "Default system row padding"
    case .comfortable: return "Generous touch targets and breathing room"
    }
  }
}

private enum PickerInterval: String, CaseIterable, Identifiable {
  case fifteenMinutes
  case thirtyMinutes
  case oneHour
  case daily

  var id: String { rawValue }

  var title: String {
    switch self {
    case .fifteenMinutes: return "Every 15 Minutes"
    case .thirtyMinutes: return "Every 30 Minutes"
    case .oneHour: return "Hourly"
    case .daily: return "Daily"
    }
  }
}

private enum PickerPriority: String, CaseIterable, Identifiable {
  case low
  case medium
  case high
  case critical

  var id: String { rawValue }

  var title: String {
    switch self {
    case .low: return "Low"
    case .medium: return "Medium"
    case .high: return "High"
    case .critical: return "Critical"
    }
  }

  var icon: ExampleIcon {
    switch self {
    case .low: return .arrowDownCircle
    case .medium: return .minusCircle
    case .high: return .arrowUpCircle
    case .critical: return .alertOctagon
    }
  }

  var tone: MobileTone {
    switch self {
    case .low: return .neutral
    case .medium: return .info
    case .high: return .warning
    case .critical: return .danger
    }
  }
}

private enum PickerDelivery: String, CaseIterable, Identifiable {
  case push
  case email
  case digest
  case silent

  var id: String { rawValue }

  var title: String {
    switch self {
    case .push: return "Push Notification"
    case .email: return "Email"
    case .digest: return "Daily Digest"
    case .silent: return "Silent"
    }
  }

  var icon: ExampleIcon {
    switch self {
    case .push: return .bell
    case .email: return .mail
    case .digest: return .newspaper
    case .silent: return .bellOff
    }
  }
}

// MARK: - Multi-Selection

struct MultiSelectionExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var selectedRowIds: Set<String> = ["typography", "palettes"]
  @State private var selectedTagIds: Set<String> = ["ios", "swiftui"]
  @State private var categories: [MultiSelectCategory] = MultiSelectCategory.defaults

  private let chipColumns = [
    GridItem(.adaptive(minimum: 112), spacing: 8),
  ]

  var body: some View {
    List {
      Section("List Multi-Selection") {
        HStack {
          Text("\(selectedRowIds.count) of \(MultiSelectRowOption.all.count) selected")
            .font(.caption.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(palette.accentText)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(palette.accentSurface, in: Capsule())

          Spacer()

          Button("Select All") {
            selectedRowIds = Set(MultiSelectRowOption.all.map(\.id))
          }
          .buttonStyle(.borderless)
          .font(.caption.weight(.semibold))

          Button("Clear") {
            selectedRowIds.removeAll()
          }
          .buttonStyle(.borderless)
          .font(.caption.weight(.semibold))
          .disabled(selectedRowIds.isEmpty)
        }
        .listRowBackground(palette.cell)

        ForEach(MultiSelectRowOption.all) { option in
          let isSelected = selectedRowIds.contains(option.id)
          Button {
            if isSelected {
              selectedRowIds.remove(option.id)
            } else {
              selectedRowIds.insert(option.id)
            }
          } label: {
            HStack(spacing: 12) {
              ExampleIconView(isSelected ? .checkCircleFilled : .circle, size: 20)
                .foregroundStyle(isSelected ? palette.accent : palette.colorContentSubtle)

              VStack(alignment: .leading, spacing: 2) {
                Text(option.title)
                  .font(.body.weight(.medium))
                  .foregroundStyle(palette.colorContent)
                Text(option.subtitle)
                  .font(.caption)
                  .foregroundStyle(palette.colorContentSecondary)
              }

              Spacer()
            }
            .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .listRowBackground(isSelected ? palette.accentSurface : palette.cell)
        }
      }

      Section("Filter Chips (Button Toggles)") {
        LazyVGrid(columns: chipColumns, spacing: 8) {
          ForEach(MultiSelectTag.all) { tag in
            Toggle(isOn: chipBinding(for: tag.id)) {
              ExampleLabel(tag.title, icon: tag.icon, size: 14)
                .font(.caption.weight(.medium))
                .frame(maxWidth: .infinity)
            }
            .toggleStyle(.button)
            #if os(iOS)
            .buttonBorderShape(.capsule)
            #endif
            .controlSize(.small)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        LabeledContent("Active Tags", value: activeTagSummary)
          .listRowBackground(palette.cell)
      }

      Section("Hierarchical Group Selection") {
        #if os(iOS) || os(macOS)
        Toggle("All Scopes", sources: $categories, isOn: \.isSelected)
          .font(.subheadline.weight(.semibold))
          .listRowBackground(palette.cell)
        #else
        Toggle(
          "All Scopes",
          isOn: Binding(
            get: { !categories.isEmpty && categories.allSatisfy(\.isSelected) },
            set: { newValue in
              for index in categories.indices {
                categories[index].isSelected = newValue
              }
            }
          )
        )
        .font(.subheadline.weight(.semibold))
        .listRowBackground(palette.cell)
        #endif

        ForEach($categories) { $category in
          Toggle(isOn: $category.isSelected) {
            HStack {
              Text(category.title)
                .foregroundStyle(palette.colorContent)
              Spacer()
              Text(category.isSelected ? "Included" : "Excluded")
                .font(.caption)
                .foregroundStyle(
                  category.isSelected ? palette.accentText : palette.colorContentSubtle
                )
            }
          }
          .listRowBackground(palette.cell)
        }
      }

      Section("Disabled Option") {
        HStack(spacing: 12) {
          ExampleIconView(.checkCircleFilled, size: 20)
            .foregroundStyle(palette.colorContentFaint)
          Text("Core System Tokens (Required)")
            .foregroundStyle(palette.colorContentSubtle)
        }
        .disabled(true)
        .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }

  private var activeTagSummary: String {
    let names = MultiSelectTag.all
      .filter { selectedTagIds.contains($0.id) }
      .map(\.title)
    return names.isEmpty ? "None" : names.joined(separator: ", ")
  }

  private func chipBinding(for id: String) -> Binding<Bool> {
    Binding(
      get: { selectedTagIds.contains(id) },
      set: { isOn in
        if isOn {
          selectedTagIds.insert(id)
        } else {
          selectedTagIds.remove(id)
        }
      }
    )
  }
}

private struct MultiSelectRowOption: Identifiable {
  let id: String
  let title: String
  let subtitle: String

  static let all: [MultiSelectRowOption] = [
    MultiSelectRowOption(id: "palettes", title: "Colour Palettes", subtitle: "Tinted and minimal adaptive surfaces"),
    MultiSelectRowOption(id: "typography", title: "Dynamic Type", subtitle: "System font hierarchy and tabular digits"),
    MultiSelectRowOption(id: "controls", title: "Native Controls", subtitle: "Platform switches, sliders, and menus"),
    MultiSelectRowOption(id: "accessibility", title: "Contrast Checks", subtitle: "Legible inks across light and dark modes"),
  ]
}

private struct MultiSelectTag: Identifiable {
  let id: String
  let title: String
  let icon: ExampleIcon

  static let all: [MultiSelectTag] = [
    MultiSelectTag(id: "ios", title: "iOS", icon: .phone),
    MultiSelectTag(id: "swiftui", title: "SwiftUI", icon: .swift),
    MultiSelectTag(id: "tinted", title: "Tinted", icon: .paintbrush),
    MultiSelectTag(id: "minimal", title: "Minimal", icon: .circleDashed),
    MultiSelectTag(id: "light", title: "Light", icon: .sun),
    MultiSelectTag(id: "dark", title: "Dark", icon: .moon),
  ]
}

private struct MultiSelectCategory: Identifiable {
  let id: String
  let title: String
  var isSelected: Bool

  static let defaults: [MultiSelectCategory] = [
    MultiSelectCategory(id: "actions", title: "Actions", isSelected: true),
    MultiSelectCategory(id: "inputs", title: "Inputs", isSelected: true),
    MultiSelectCategory(id: "selection", title: "Selection", isSelected: false),
  ]
}
