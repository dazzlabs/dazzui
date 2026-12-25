import SwiftUI
import DazzUIMobile

// MARK: - ListAndFormExampleView

struct ListAndFormExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var items: [SwipeListItem] = SwipeListItem.defaults
  @State private var showFormSheet = false
  @State private var formName = "Standard Profile"
  @State private var formNotifications = true
  @State private var formInterval = 15

  var body: some View {
    List {
      Section {
        ForEach(items) { item in
          HStack(spacing: 12) {
            ExampleIconView(item.icon, size: 16)
              .foregroundStyle(palette.ink(for: item.tone))
              .frame(width: 28, height: 28)
              .background(palette.surface(for: item.tone), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
              HStack(spacing: 6) {
                Text(item.title)
                  .font(.body.weight(.medium))
                  .foregroundStyle(palette.colorContent)
                if item.isPinned {
                  ExampleIconView(.pinFilled, size: 11)
                    .foregroundStyle(palette.accent)
                }
                if item.isFlagged {
                  ExampleIconView(.flagFilled, size: 11)
                    .foregroundStyle(palette.warn)
                }
              }
              Text(item.subtitle)
                .font(.caption)
                .foregroundStyle(palette.colorContentSecondary)
            }

            Spacer()
          }
          .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
              togglePin(item.id)
            } label: {
              ExampleLabel(item.isPinned ? "Unpin" : "Pin", icon: item.isPinned ? .pinOff : .pin)
            }
            .tint(palette.accent)

            Button {
              toggleFlag(item.id)
            } label: {
              ExampleLabel(item.isFlagged ? "Unflag" : "Flag", icon: item.isFlagged ? .flagOff : .flag)
            }
            .tint(palette.warn)
          }
          .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
              withAnimation {
                items.removeAll { $0.id == item.id }
              }
            } label: {
              ExampleLabel("Delete", icon: .trash)
            }
            .tint(palette.danger)
          }
          .listRowBackground(palette.cell)
        }

        if items.count < SwipeListItem.defaults.count {
          Button("Restore Sample Rows") {
            withAnimation {
              items = SwipeListItem.defaults
            }
          }
          .listRowBackground(palette.cell)
        }
      } header: {
        Text("Swipe Actions")
      } footer: {
        Text("Swipe right to pin or flag; swipe left to delete.")
      }

      Section {
        LabeledContent {
          Text("Active")
            .foregroundStyle(palette.successText)
        } label: {
          ExampleLabel("Status", icon: .checkCircle)
        }
        .listRowBackground(palette.cell)

        LabeledContent("Version", value: "2.4.0")
          .listRowBackground(palette.cell)

        ExampleLabel("Unread Updates", icon: .tray)
          .badge(7)
          .listRowBackground(palette.cell)
      } header: {
        Text("Labeled Rows & Badges")
      }

      Section {
        LabeledContent("Profile", value: formName)
          .listRowBackground(palette.cell)
        LabeledContent("Alerts", value: formNotifications ? "On" : "Off")
          .listRowBackground(palette.cell)
        LabeledContent("Refresh Interval", value: "\(formInterval) min")
          .listRowBackground(palette.cell)

        Button {
          showFormSheet = true
        } label: {
          ExampleLabel("Edit in Native Form", icon: .list)
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Grouped Form")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
    .sheet(isPresented: $showFormSheet) {
      NativeFormSheet(
        name: $formName,
        notifications: $formNotifications,
        interval: $formInterval
      )
    }
  }

  private func togglePin(_ id: String) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    withAnimation {
      items[index].isPinned.toggle()
    }
  }

  private func toggleFlag(_ id: String) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    withAnimation {
      items[index].isFlagged.toggle()
    }
  }
}

private struct SwipeListItem: Identifiable {
  let id: String
  let title: String
  let subtitle: String
  let icon: ExampleIcon
  let tone: MobileTone
  var isPinned: Bool
  var isFlagged: Bool

  static let defaults: [SwipeListItem] = [
    SwipeListItem(
      id: "row-1",
      title: "Typography Tokens",
      subtitle: "Scale, weights, and contrast hierarchy",
      icon: .textFormat,
      tone: .accent,
      isPinned: true,
      isFlagged: false
    ),
    SwipeListItem(
      id: "row-2",
      title: "Surface Roles",
      subtitle: "Canvas, grouped cells, and inset wells",
      icon: .layers,
      tone: .info,
      isPinned: false,
      isFlagged: false
    ),
    SwipeListItem(
      id: "row-3",
      title: "Semantic Accents",
      subtitle: "Info, success, warning, and danger states",
      icon: .swatches,
      tone: .success,
      isPinned: false,
      isFlagged: true
    ),
  ]
}

private struct NativeFormSheet: View {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.dismiss) private var dismiss
  @Binding var name: String
  @Binding var notifications: Bool
  @Binding var interval: Int

  var body: some View {
    NavigationStack {
      Form {
        Section("Identity") {
          TextField("Profile Name", text: $name)
            .listRowBackground(palette.cell)
        }

        Section("Preferences") {
          Toggle("Enable Notifications", isOn: $notifications)
            .listRowBackground(palette.cell)
          Stepper("Refresh: \(interval) min", value: $interval, in: 5...60, step: 5)
            .listRowBackground(palette.cell)
        }
      }
      .mobileBackground()
      .navigationTitle("Native Form")
      #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
      #endif
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }
        }
      }
    }
  }
}

// MARK: - ProgressAndGaugeExampleView

struct ProgressAndGaugeExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var progress: Double = 0.64
  @State private var gaugeValue: Double = 0.72
  @State private var isLoading = true

  var body: some View {
    List {
      Section {
        VStack(alignment: .leading, spacing: 12) {
          ProgressView(value: progress) {
            HStack {
              Text("Accent Progress")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(palette.colorContent)
              Spacer()
              Text("\(Int(progress * 100))%")
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(palette.accentText)
            }
          }

          ProgressView(value: progress) {
            Text("Success Tone")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          }
          .tint(palette.success)

          ProgressView(value: min(1.0, progress + 0.15)) {
            Text("Warning Tone")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          }
          .tint(palette.warn)

          ProgressView(value: max(0.0, progress - 0.15)) {
            Text("Danger Tone")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          }
          .tint(palette.danger)

          Slider(value: $progress, in: 0...1)

          HStack(spacing: 8) {
            ForEach([0.0, 0.25, 0.5, 0.75, 1.0], id: \.self) { step in
              Button("\(Int(step * 100))%") {
                withAnimation {
                  progress = step
                }
              }
              .buttonStyle(.bordered)
              .font(.caption)
            }
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      } header: {
        Text("Determinate Progress")
      }

      Section {
        Toggle("Show Activity Indicators", isOn: $isLoading)
          .listRowBackground(palette.cell)

        if isLoading {
          HStack(spacing: 20) {
            VStack(spacing: 6) {
              ProgressView()
                .controlSize(.small)
              Text("Small")
                .font(.caption2)
                .foregroundStyle(palette.colorContentSecondary)
            }

            VStack(spacing: 6) {
              ProgressView()
                .controlSize(.regular)
              Text("Regular")
                .font(.caption2)
                .foregroundStyle(palette.colorContentSecondary)
            }

            VStack(spacing: 6) {
              ProgressView()
                .controlSize(.large)
              Text("Large")
                .font(.caption2)
                .foregroundStyle(palette.colorContentSecondary)
            }

            Spacer()

            ProgressView("Loading…")
              .font(.caption)
          }
          .padding(.vertical, 6)
          .listRowBackground(palette.cell)
        } else {
          ExampleLabel("Idle — no background work active", icon: .checkCircleFilled)
            .foregroundStyle(palette.successText)
            .listRowBackground(palette.cell)
        }
      } header: {
        Text("Indeterminate Activity")
      }

      Section {
        VStack(alignment: .leading, spacing: 16) {
          HStack(spacing: 24) {
            Gauge(value: gaugeValue, in: 0...1) {
              Text("Load")
            } currentValueLabel: {
              Text("\(Int(gaugeValue * 100))")
                .monospacedDigit()
            }
            .gaugeStyle(.accessoryCircular)
            .tint(palette.accent)

            Gauge(value: gaugeValue, in: 0...1) {
              Text("Cap")
            } currentValueLabel: {
              Text("\(Int(gaugeValue * 100))%")
                .monospacedDigit()
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(gaugeToneColor)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
              Text("\(Int(gaugeValue * 100))%")
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(palette.colorContent)
              Text(gaugeStatusLabel)
                .font(.caption)
                .foregroundStyle(gaugeToneColor)
            }
          }

          Gauge(value: gaugeValue, in: 0...1) {
            Text("Linear Capacity")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          } currentValueLabel: {
            Text("\(Int(gaugeValue * 100))%")
              .font(.caption)
              .monospacedDigit()
          }
          .gaugeStyle(.linearCapacity)
          .tint(gaugeToneColor)

          Gauge(value: gaugeValue, in: 0...1) {
            Text("Range")
          } currentValueLabel: {
            Text("\(Int(gaugeValue * 100))")
              .monospacedDigit()
          } minimumValueLabel: {
            Text("0")
              .font(.caption2)
          } maximumValueLabel: {
            Text("100")
              .font(.caption2)
          }
          .gaugeStyle(.accessoryLinear)
          #if os(iOS) || os(macOS)
          .tint(
            Gradient(colors: [palette.success, palette.warn, palette.danger])
          )
          #else
          .tint(gaugeToneColor)
          #endif

          Slider(value: $gaugeValue, in: 0...1)
        }
        .padding(.vertical, 6)
        .listRowBackground(palette.cell)
      } header: {
        Text("Native Gauges")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }

  private var gaugeToneColor: Color {
    if gaugeValue >= 0.85 { return palette.danger }
    if gaugeValue >= 0.65 { return palette.warn }
    return palette.success
  }

  private var gaugeStatusLabel: String {
    if gaugeValue >= 0.85 { return "High" }
    if gaugeValue >= 0.65 { return "Elevated" }
    return "Normal"
  }
}

// MARK: - TypographyExampleView

struct TypographyExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var designChoice: FontDesignChoice = .defaultDesign
  @State private var weightChoice: FontWeightChoice = .regular
  @State private var useMonospacedDigits = true

  private let textStyles: [(name: String, font: Font)] = [
    ("Large Title", .largeTitle),
    ("Title", .title),
    ("Title 2", .title2),
    ("Title 3", .title3),
    ("Headline", .headline),
    ("Subheadline", .subheadline),
    ("Body", .body),
    ("Callout", .callout),
    ("Footnote", .footnote),
    ("Caption", .caption),
    ("Caption 2", .caption2),
  ]

  var body: some View {
    List {
      Section {
        VStack(alignment: .leading, spacing: 10) {
          Text("The quick brown fox jumps over the lazy dog.")
            .font(.system(.title3, design: designChoice.design).weight(weightChoice.weight))
            .foregroundStyle(palette.colorContent)

          let digits = Text("0123456789 · 42.8% · 12:30:45")
            .font(.system(.body, design: designChoice.design).weight(weightChoice.weight))
            .foregroundStyle(palette.colorContentSecondary)

          if useMonospacedDigits {
            digits.monospacedDigit()
          } else {
            digits
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        Picker("Design", selection: $designChoice) {
          ForEach(FontDesignChoice.allCases) { item in
            Text(item.label).tag(item)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        Picker("Weight", selection: $weightChoice) {
          ForEach(FontWeightChoice.allCases) { item in
            Text(item.label).tag(item)
          }
        }
        .listRowBackground(palette.cell)

        Toggle("Monospaced Digits", isOn: $useMonospacedDigits)
          .listRowBackground(palette.cell)
      } header: {
        Text("Interactive Specimen")
      }

      Section {
        ForEach(textStyles, id: \.name) { style in
          VStack(alignment: .leading, spacing: 2) {
            Text(style.name)
              .font(style.font)
              .foregroundStyle(palette.colorContent)
            Text("Dynamic Type · \(style.name)")
              .font(.caption2)
              .foregroundStyle(palette.colorContentSubtle)
          }
          .padding(.vertical, 2)
          .listRowBackground(palette.cell)
        }
      } header: {
        Text("Text Style Ramp")
      }

      Section {
        VStack(alignment: .leading, spacing: 8) {
          Text("Primary Content — headings and body copy")
            .foregroundStyle(palette.colorContent)
          Divider()
          Text("Secondary Content — subtitles and supporting labels")
            .foregroundStyle(palette.colorContentSecondary)
          Divider()
          Text("Muted Content — metadata and helper captions")
            .foregroundStyle(palette.colorContentMuted)
          Divider()
          Text("Subtle Content — placeholders and timestamps")
            .foregroundStyle(palette.colorContentSubtle)
          Divider()
          Text("Faint Content — de-emphasized hints")
            .foregroundStyle(palette.colorContentFaint)
        }
        .font(.subheadline)
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      } header: {
        Text("Content Hierarchy")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

private enum FontDesignChoice: String, CaseIterable, Identifiable {
  case defaultDesign
  case rounded
  case serif
  case monospaced

  var id: String { rawValue }

  var label: String {
    switch self {
    case .defaultDesign: return "Default"
    case .rounded: return "Rounded"
    case .serif: return "Serif"
    case .monospaced: return "Mono"
    }
  }

  var design: Font.Design {
    switch self {
    case .defaultDesign: return .default
    case .rounded: return .rounded
    case .serif: return .serif
    case .monospaced: return .monospaced
    }
  }
}

private enum FontWeightChoice: String, CaseIterable, Identifiable {
  case light
  case regular
  case medium
  case semibold
  case bold

  var id: String { rawValue }

  var label: String { rawValue.capitalized }

  var weight: Font.Weight {
    switch self {
    case .light: return .light
    case .regular: return .regular
    case .medium: return .medium
    case .semibold: return .semibold
    case .bold: return .bold
    }
  }
}

// MARK: - BadgeAndStatusExampleView

struct BadgeAndStatusExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var selectedStatus: StatusOption = .online
  @State private var unreadCount = 5
  @State private var showIcons = true

  var body: some View {
    List {
      Section {
        Toggle("Show Tone Icons", isOn: $showIcons)
          .listRowBackground(palette.cell)

        ForEach(MobileTone.allCases, id: \.self) { tone in
          HStack(spacing: 10) {
            Text(tone.rawValue.capitalized)
              .font(.subheadline.weight(.medium))
              .foregroundStyle(palette.colorContent)
              .frame(width: 72, alignment: .leading)

            HStack(spacing: 4) {
              if showIcons {
                ExampleIconView(icon(for: tone), size: 11)
              }
              Text("Filled")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(palette.onFill(for: tone))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(palette.fill(for: tone), in: Capsule())

            HStack(spacing: 4) {
              if showIcons {
                ExampleIconView(icon(for: tone), size: 11)
              }
              Text("Tinted")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(palette.ink(for: tone))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(palette.surface(for: tone), in: Capsule())
            .overlay(
              Capsule().strokeBorder(palette.hairline(for: tone), lineWidth: 1)
            )

            Spacer(minLength: 0)
          }
          .listRowBackground(palette.cell)
        }
      } header: {
        Text("Semantic Tone Badges")
      }

      Section {
        Picker("Presence", selection: $selectedStatus) {
          ForEach(StatusOption.allCases) { option in
            Text(option.label).tag(option)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        HStack(spacing: 12) {
          Circle()
            .fill(statusColor(for: selectedStatus))
            .frame(width: 12, height: 12)
          VStack(alignment: .leading, spacing: 2) {
            Text(selectedStatus.label)
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(palette.colorContent)
            Text(selectedStatus.description)
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          }
          Spacer()
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      } header: {
        Text("Status Indicators")
      }

      Section {
        ExampleLabel("Unread Messages", icon: .mailBadge)
          .badge(unreadCount)
          .listRowBackground(palette.cell)

        ExampleLabel("Preview Channel", icon: .sparkles)
          .badge("Beta")
          .listRowBackground(palette.cell)

        Stepper("Unread Count: \(unreadCount)", value: $unreadCount, in: 0...99)
          .listRowBackground(palette.cell)
      } header: {
        Text("Native List Badges")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }

  private func icon(for tone: MobileTone) -> ExampleIcon {
    switch tone {
    case .neutral: return .circleFilled
    case .accent: return .sparkles
    case .info: return .infoCircle
    case .success: return .checkCircleFilled
    case .warning: return .alertTriangle
    case .danger: return .xOctagon
    }
  }

  private func statusColor(for option: StatusOption) -> Color {
    switch option {
    case .online: return palette.colorStatusSuccess
    case .away: return palette.colorStatusWarning
    case .busy: return palette.danger
    case .offline: return palette.colorContentSubtle
    }
  }
}

private enum StatusOption: String, CaseIterable, Identifiable {
  case online
  case away
  case busy
  case offline

  var id: String { rawValue }

  var label: String { rawValue.capitalized }

  var description: String {
    switch self {
    case .online: return "Connected and receiving updates"
    case .away: return "Idle — notifications deferred"
    case .busy: return "Do not disturb active"
    case .offline: return "Disconnected from network"
    }
  }
}

// MARK: - EmptyStateExampleView

struct EmptyStateExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var preset: EmptyStatePreset = .noResults
  @State private var showAction = true
  @State private var actionCount = 0
  @State private var inlineItems: [String] = []

  var body: some View {
    List {
      Section {
        Picker("Preset", selection: $preset) {
          ForEach(EmptyStatePreset.allCases) { item in
            Text(item.shortTitle).tag(item)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        Toggle("Show Primary Action", isOn: $showAction)
          .listRowBackground(palette.cell)

        AdaptiveEmptyStatePreview(
          title: preset.title,
          icon: preset.icon,
          description: preset.description,
          actionTitle: showAction ? preset.actionTitle : nil
        ) {
          actionCount += 1
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .listRowBackground(palette.cell)

        if actionCount > 0 {
          LabeledContent("Action Triggered", value: "\(actionCount)x")
            .listRowBackground(palette.cell)
        }
      } header: {
        Text("Content Unavailable")
      } footer: {
        Text("Uses native ContentUnavailableView on iOS 17+ / macOS 14+ with a SwiftUI fallback on iOS 16 / macOS 13.")
      }

      Section {
        if inlineItems.isEmpty {
          VStack(spacing: 10) {
            ExampleIconView(.tray, size: 24)
              .foregroundStyle(palette.colorContentSubtle)
            Text("No Pinned Items")
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(palette.colorContent)
            Text("Add sample items to see the populated list state.")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
              .multilineTextAlignment(.center)
            Button("Populate Sample Items") {
              withAnimation {
                inlineItems = ["Surface Tokens", "Semantic Tones", "Adaptive Layouts"]
              }
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 2)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 16)
          .listRowBackground(palette.cell)
        } else {
          ForEach(inlineItems, id: \.self) { item in
            ExampleLabel(item, icon: .pinFilled)
              .foregroundStyle(palette.colorContent)
              .listRowBackground(palette.cell)
          }
          Button("Clear Items", role: .destructive) {
            withAnimation {
              inlineItems.removeAll()
            }
          }
          .listRowBackground(palette.cell)
        }
      } header: {
        Text("Inline Empty / Populated Toggle")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

private enum EmptyStatePreset: String, CaseIterable, Identifiable {
  case noResults
  case emptyFolder
  case offline
  case muted

  var id: String { rawValue }

  var shortTitle: String {
    switch self {
    case .noResults: return "Search"
    case .emptyFolder: return "Empty"
    case .offline: return "Offline"
    case .muted: return "Alerts"
    }
  }

  var title: String {
    switch self {
    case .noResults: return "No Results"
    case .emptyFolder: return "Nothing Here Yet"
    case .offline: return "You're Offline"
    case .muted: return "All Caught Up"
    }
  }

  var icon: ExampleIcon {
    switch self {
    case .noResults: return .search
    case .emptyFolder: return .tray
    case .offline: return .wifiOff
    case .muted: return .bellOff
    }
  }

  var description: String {
    switch self {
    case .noResults: return "Check the spelling or try a broader search term."
    case .emptyFolder: return "Items you create or import will appear in this collection."
    case .offline: return "Reconnect to refresh synced data and previews."
    case .muted: return "New updates will appear here when they arrive."
    }
  }

  var actionTitle: String {
    switch self {
    case .noResults: return "Clear Search"
    case .emptyFolder: return "Create Item"
    case .offline: return "Retry Connection"
    case .muted: return "Refresh"
    }
  }
}

private struct AdaptiveEmptyStatePreview: View {
  @Environment(\.mobilePalette) private var palette
  let title: String
  let icon: ExampleIcon
  let description: String
  let actionTitle: String?
  let action: () -> Void

  var body: some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      ContentUnavailableView {
        Label {
          Text(title)
        } icon: {
          ExampleIconView(icon, size: 32)
        }
      } description: {
        Text(description)
      } actions: {
        if let actionTitle {
          Button(actionTitle, action: action)
            .buttonStyle(.borderedProminent)
        }
      }
    } else {
      VStack(spacing: 10) {
        ExampleIconView(icon, size: 34)
          .foregroundStyle(palette.colorContentSubtle)

        Text(title)
          .font(.headline)
          .foregroundStyle(palette.colorContent)

        Text(description)
          .font(.subheadline)
          .foregroundStyle(palette.colorContentSecondary)
          .multilineTextAlignment(.center)
          .padding(.horizontal, 12)

        if let actionTitle {
          Button(actionTitle, action: action)
            .buttonStyle(.borderedProminent)
            .padding(.top, 4)
        }
      }
      .padding(.vertical, 8)
    }
  }
}

// MARK: - GridAndCardExampleView

struct GridAndCardExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var layoutMode: GridLayoutMode = .twoColumn
  @State private var selectedCardIDs: Set<String> = ["accent"]

  private let cards: [GridSpecimenCard] = [
    GridSpecimenCard(id: "accent", title: "Accent", metric: "Primary", icon: .sparkles, tone: .accent),
    GridSpecimenCard(id: "info", title: "Info", metric: "24 ms", icon: .infoCircle, tone: .info),
    GridSpecimenCard(id: "success", title: "Success", metric: "99.9%", icon: .badgeCheck, tone: .success),
    GridSpecimenCard(id: "warning", title: "Warning", metric: "3 items", icon: .alertTriangle, tone: .warning),
    GridSpecimenCard(id: "danger", title: "Danger", metric: "1 alert", icon: .xOctagon, tone: .danger),
    GridSpecimenCard(id: "neutral", title: "Neutral", metric: "Default", icon: .grid, tone: .neutral),
  ]

  private var gridColumns: [GridItem] {
    switch layoutMode {
    case .twoColumn:
      return [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
      ]
    case .threeColumn:
      return [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
      ]
    case .adaptive:
      return [GridItem(.adaptive(minimum: 145), spacing: 12)]
    }
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        VStack(alignment: .leading, spacing: 12) {
          HStack {
            Text("Selectable Card Grid")
              .font(.headline)
              .foregroundStyle(palette.colorContent)
            Spacer()
            Text("\(selectedCardIDs.count) selected")
              .font(.caption.weight(.semibold))
              .monospacedDigit()
              .foregroundStyle(palette.accentText)
          }

          Picker("Columns", selection: $layoutMode) {
            ForEach(GridLayoutMode.allCases) { mode in
              Text(mode.label).tag(mode)
            }
          }
          .pickerStyle(.segmented)

          LazyVGrid(columns: gridColumns, spacing: 12) {
            ForEach(cards) { card in
              let isSelected = selectedCardIDs.contains(card.id)
              Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                  if isSelected {
                    selectedCardIDs.remove(card.id)
                  } else {
                    selectedCardIDs.insert(card.id)
                  }
                }
              } label: {
                VStack(alignment: .leading, spacing: 10) {
                  HStack {
                    ExampleIconView(card.icon, size: 16)
                      .foregroundStyle(palette.ink(for: card.tone))
                      .frame(width: 30, height: 30)
                      .background(palette.surface(for: card.tone), in: RoundedRectangle(cornerRadius: 8))
                      .overlay(
                        RoundedRectangle(cornerRadius: 8)
                          .strokeBorder(palette.hairline(for: card.tone), lineWidth: 1)
                      )

                    Spacer()

                    if isSelected {
                      ExampleIconView(.checkCircleFilled, size: 16)
                        .foregroundStyle(palette.accent)
                    }
                  }

                  VStack(alignment: .leading, spacing: 2) {
                    Text(card.title)
                      .font(.subheadline.weight(.semibold))
                      .foregroundStyle(palette.colorContent)
                      .lineLimit(1)
                    Text(card.metric)
                      .font(.caption)
                      .monospacedDigit()
                      .foregroundStyle(palette.colorContentSecondary)
                      .lineLimit(1)
                  }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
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
            }
          }
        }

        VStack(alignment: .leading, spacing: 10) {
          Text("Structured 2D Grid")
            .font(.headline)
            .foregroundStyle(palette.colorContent)

          Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 10) {
            GridRow {
              Text("Role")
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.colorContentSubtle)
              Text("Category")
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.colorContentSubtle)
              Text("Status")
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.colorContentSubtle)
                .gridColumnAlignment(.trailing)
            }

            Divider()
              .gridCellUnsizedAxes(.horizontal)

            metricGridRow(role: "Surface", category: "Ground", badge: "Active", tone: .accent)
            Divider().gridCellUnsizedAxes(.horizontal)
            metricGridRow(role: "Cell", category: "Grouped", badge: "Synced", tone: .success)
            Divider().gridCellUnsizedAxes(.horizontal)
            metricGridRow(role: "Inset", category: "Well", badge: "Tinted", tone: .info)
            Divider().gridCellUnsizedAxes(.horizontal)
            metricGridRow(role: "Hairline", category: "Stroke", badge: "1 pt", tone: .neutral)
          }
          .padding(14)
          .background(palette.cell, in: RoundedRectangle(cornerRadius: 12))
          .overlay(
            RoundedRectangle(cornerRadius: 12)
              .strokeBorder(palette.separator, lineWidth: 1)
          )
        }

        VStack(alignment: .leading, spacing: 10) {
          Text("Surface Layers")
            .font(.headline)
            .foregroundStyle(palette.colorContent)

          HStack(spacing: 10) {
            SurfaceLayerTile(name: "Canvas", color: palette.colorCanvas)
            SurfaceLayerTile(name: "Surface", color: palette.colorSurface)
            SurfaceLayerTile(name: "Cell", color: palette.cell)
            SurfaceLayerTile(name: "Inset", color: palette.colorSurfaceInset)
          }
        }
      }
      .padding(16)
    }
    .mobileBackground()
  }

  @ViewBuilder
  private func metricGridRow(
    role: String,
    category: String,
    badge: String,
    tone: MobileTone
  ) -> some View {
    GridRow {
      Text(role)
        .font(.subheadline.weight(.medium))
        .foregroundStyle(palette.colorContent)
      Text(category)
        .font(.subheadline)
        .foregroundStyle(palette.colorContentSecondary)
      Text(badge)
        .font(.caption.weight(.semibold))
        .foregroundStyle(palette.ink(for: tone))
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(palette.surface(for: tone), in: Capsule())
    }
  }
}

private enum GridLayoutMode: String, CaseIterable, Identifiable {
  case twoColumn
  case threeColumn
  case adaptive

  var id: String { rawValue }

  var label: String {
    switch self {
    case .twoColumn: return "2 Columns"
    case .threeColumn: return "3 Columns"
    case .adaptive: return "Adaptive"
    }
  }
}

private struct GridSpecimenCard: Identifiable {
  let id: String
  let title: String
  let metric: String
  let icon: ExampleIcon
  let tone: MobileTone
}

private struct SurfaceLayerTile: View {
  @Environment(\.mobilePalette) private var palette
  let name: String
  let color: Color

  var body: some View {
    VStack(spacing: 6) {
      RoundedRectangle(cornerRadius: 8)
        .fill(color)
        .frame(height: 44)
        .overlay(
          RoundedRectangle(cornerRadius: 8)
            .strokeBorder(palette.hairlineStrong, lineWidth: 1)
        )
      Text(name)
        .font(.caption2.weight(.medium))
        .foregroundStyle(palette.colorContentSecondary)
    }
    .frame(maxWidth: .infinity)
  }
}
