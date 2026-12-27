import DazzUIMobile

/// Catalog detail destination pushed from the Catalog tab directory.
public enum UnifiedCatalogPage: String, CaseIterable, Equatable, Hashable, Sendable, Identifiable {
  case buttons
  case actions
  case adjustments
  case disclosure
  case selection
  case sliderProgress
  case segmentedChips
  case selectDate
  case textInput
  case presentations

  public var id: String { rawValue }

  public var title: String {
    switch self {
    case .actions: return "Menus & Links"
    case .adjustments: return "Stepper & Color"
    case .disclosure: return "Disclosure & Type"
    case .buttons: return "Buttons"
    case .selection: return "Toggles & Radio"
    case .sliderProgress: return "Slider & Progress"
    case .segmentedChips: return "Segmented & Chips"
    case .selectDate: return "Select & Date"
    case .textInput: return "Text Input"
    case .presentations: return "Sheets & Dialogs"
    }
  }

  public var category: String {
    switch self {
    case .buttons, .actions: return "Actions"
    case .adjustments: return "Inputs & Pickers"
    case .disclosure: return "Display"
    case .selection, .segmentedChips: return "Selection"
    case .sliderProgress: return "Feedback & Ranges"
    case .selectDate, .textInput: return "Inputs & Pickers"
    case .presentations: return "Presentations"
    }
  }

  public var subtitle: String {
    switch self {
    case .actions: return "Action menus, context menus, links and system sharing"
    case .adjustments: return "Bounded steps and an RGB color picker"
    case .disclosure: return "Expandable content and native typography"
    case .buttons: return "Filled, tonal, outlined, plain, and destructive roles"
    case .selection: return "Switches, checkboxes, and single-choice radio groups"
    case .sliderProgress: return "Range slider, determinate linear bar, and spinner"
    case .segmentedChips: return "Segmented control and multi-select filter chips"
    case .selectDate: return "Native menu select and calendar date picker"
    case .textInput: return "Multiline notes, validation and IME submit"
    case .presentations: return "Modal bottom sheets, alerts, and action sheets"
    }
  }

  public var icon: MobileIconName {
    switch self {
    case .actions: return .list
    case .adjustments: return .palette
    case .disclosure: return .info
    case .buttons: return .star
    case .selection: return .checkCircle
    case .sliderProgress: return .sliders
    case .segmentedChips: return .tag
    case .selectDate: return .calendar
    case .textInput: return .list
    case .presentations: return .bell
    }
  }

  public var keywords: String {
    switch self {
    case .actions: return "menu context long press share url web link"
    case .adjustments: return "stepper counter increment decrement color picker rgb"
    case .disclosure: return "disclosure typography expand collapse text style"
    case .buttons: return "buttons actions filled tonal outlined plain destructive tap counter"
    case .selection: return "switches toggle checkbox radio group selection cadence"
    case .sliderProgress: return "gauge slider range progress determinate indeterminate spinner bar"
    case .segmentedChips: return "segmented control chips filter multi choice"
    case .selectDate: return "select dropdown menu picker date calendar iso"
    case .textInput: return "text input field multiline notes editor focus secure password validation error supporting ime submit"
    case .presentations: return "popover popup sheet modal alert dialog action sheet confirmation"
    }
  }
}

/// Interactive state machine for the Flows queue section.
public enum UnifiedQueueState: Int, CaseIterable, Equatable, Hashable, Sendable {
  case loaded = 0
  case loading = 1
  case empty = 2
  case error = 3

  public var label: String {
    switch self {
    case .loaded: return "Loaded"
    case .loading: return "Loading"
    case .empty: return "Empty"
    case .error: return "Error"
    }
  }
}

/// A single item inside the interactive Flows release queue.
public struct UnifiedQueueItem: Equatable, Hashable, Sendable, Identifiable {
  public let id: String
  public let title: String
  public let subtitle: String
  public var status: String

  public init(id: String, title: String, subtitle: String, status: String) {
    self.id = id
    self.title = title
    self.subtitle = subtitle
    self.status = status
  }
}

/// Shared value-type state for the DazzUIMobile unified gallery.
/// Owned by ``UnifiedGallery`` via `@State` and passed down through `@Binding`,
/// with zero platform conditionals or framework imports beyond `DazzUIMobile`.
public struct UnifiedGalleryState: Equatable, Sendable {
  public var selectedTab: Int = 0
  public var family: ThemeFamily = .lime
  public var useSystemColors = MobileSystemTheme.supportsDynamicColor
  public var appearance: AppearanceMode = MobileSystemTheme.isDark == nil ? .light : .system
  public var isDark: Bool {
    get { appearance == .system ? MobileSystemTheme.isDark ?? false : appearance == .dark }
    set { appearance = newValue ? .dark : .light }
  }
  public var colorName: String { useSystemColors ? "System" : family.displayName }
  public let showsThemeVariants: Bool
  public var variant: ThemeVariant = .tinted
  public var iconPack: MobileIconPack = .phosphor

  // Navigation & Toast / Snackbar state
  public var activeCatalogPage: UnifiedCatalogPage? = nil
  public var toastMessage: String? = nil
  public var toastRevision: Int = 0

  // Catalog Inspector state
  public var inspectorExpanded: Bool = true
  public var inspectorDisabled: Bool = false
  public var inspectorLoading: Bool = false

  // Catalog interactive controls state
  public var searchQuery: String = ""
  public var quantity: Int = 2
  public var sampleColor: UInt32 = 0xFF496EDB
  public var showsTextStyles: Bool = false
  public var tapCount: Int = 0
  public var lastAction: String = "Ready"
  public var notificationsEnabled: Bool = true
  public var autoSyncEnabled: Bool = false
  public var volume: Double = 0.65
  public var useNativeControls: Bool = true
  public var selectedRadioIndex: Int = 0
  public var selectedRegionIndex: Int = 0
  public var selectedChips: Set<String> = ["Native", "Themed"]
  public var selectedSegment: Int = 0
  public var details: String = ""
  public var editingDetails: Bool = false
  public var noteText: String = ""
  public var secretTokenText: String = ""
  public var catalogDate: String = "2026-06-15"

  // Modal presentations state
  public var isSheetPresented: Bool = false
  public var sheetPresentationToken: Int = 0
  public var isAlertPresented: Bool = false
  public var alertPresentationToken: Int = 0
  public var isActionSheetPresented: Bool = false
  public var actionSheetPresentationToken: Int = 0

  // Flows tab: Validated Release Form + Interactive Queue state
  public var releaseName: String = ""
  public var releaseOwnerEmail: String = ""
  public var releaseChannelIndex: Int = 0
  public var releaseDate: String = "2026-06-20"
  public var hasAttemptedReleaseSubmit: Bool = false

  public var queueState: UnifiedQueueState = .loaded
  public var isQueueRefreshing: Bool = false
  public var refreshCount: Int = 0
  public var queueItems: [UnifiedQueueItem] = UnifiedGalleryState.defaultQueueItems()

  // Adaptive tab state
  public var adaptiveDensityIndex: Int = 1 // 0 -> 120, 1 -> 160, 2 -> 220
  public var selectedAdaptiveCardIndex: Int = 0

  public static let quantityRange = 1...10

  public init(showsThemeVariants: Bool = true) {
    self.showsThemeVariants = showsThemeVariants
  }

  public static func defaultQueueItems() -> [UnifiedQueueItem] {
    [
      UnifiedQueueItem(
        id: "rel-240",
        title: "v2.4.0 Mobile Core",
        subtitle: "Production · 2026-06-20",
        status: "Ready"
      ),
      UnifiedQueueItem(
        id: "rel-241",
        title: "v2.4.1 Token Parity",
        subtitle: "Beta · 2026-06-24",
        status: "Review"
      ),
      UnifiedQueueItem(
        id: "rel-250",
        title: "v2.5.0 Adaptive Grid",
        subtitle: "Canary · 2026-07-02",
        status: "Queued"
      ),
    ]
  }

  public var themeSummary: String {
    let summary = "\(colorName) · \(isDark ? "Dark" : "Light")"
    return showsThemeVariants ? summary + " · " + variant.displayName : summary
  }

  public var adaptiveMinColumnWidth: Double {
    switch adaptiveDensityIndex {
    case 0: return 120
    case 2: return 220
    default: return 160
    }
  }

  public var releaseNameError: String? {
    let trimmed = releaseName.trimmingWhitespace()
    if !hasAttemptedReleaseSubmit && trimmed.isEmpty {
      return nil
    }
    if trimmed.count < 3 {
      return "Enter at least 3 characters for the release name."
    }
    return nil
  }

  public var releaseEmailError: String? {
    let trimmed = releaseOwnerEmail.trimmingWhitespace()
    if !hasAttemptedReleaseSubmit && trimmed.isEmpty {
      return nil
    }
    if !trimmed.containsSubstring("@") || !trimmed.containsSubstring(".") {
      return "Enter a valid owner email address."
    }
    return nil
  }

  public var noteError: String? {
    let trimmed = noteText.trimmingWhitespace()
    if !trimmed.isEmpty && trimmed.count < 4 {
      return "Note must be at least 4 characters."
    }
    return nil
  }

  public mutating func showToast(_ message: String) {
    toastRevision += 1
    toastMessage = message
    lastAction = message
  }

  public mutating func clearToast() {
    guard toastMessage != nil else { return }
    toastMessage = nil
  }

  private mutating func resetTransientState() {
    editingDetails = false
    isSheetPresented = false
    isAlertPresented = false
    isActionSheetPresented = false
    toastMessage = nil
  }

  public mutating func setTab(_ index: Int) {
    let clamped = min(max(index, 0), 3)
    guard selectedTab != clamped else { return }
    resetTransientState()
    selectedTab = clamped
  }

  public mutating func openCatalogPage(_ page: UnifiedCatalogPage) {
    resetTransientState()
    activeCatalogPage = page
    lastAction = "Opened \(page.title)"
  }

  public mutating func closeCatalogPage() {
    guard activeCatalogPage != nil else { return }
    resetTransientState()
    activeCatalogPage = nil
    lastAction = "Back to Catalog"
  }

  public mutating func setInspectorExpanded(_ expanded: Bool) {
    guard inspectorExpanded != expanded else { return }
    inspectorExpanded = expanded
  }

  public mutating func setInspectorDisabled(_ disabled: Bool) {
    guard inspectorDisabled != disabled else { return }
    inspectorDisabled = disabled
    if disabled { resetTransientState() }
    lastAction = disabled ? "Inspector: Disabled" : "Inspector: Enabled"
  }

  public mutating func setInspectorLoading(_ loading: Bool) {
    guard inspectorLoading != loading else { return }
    inspectorLoading = loading
    lastAction = loading ? "Inspector: Loading" : "Inspector: Idle"
  }

  public mutating func setFamily(_ next: ThemeFamily) {
    guard useSystemColors || family != next else { return }
    useSystemColors = false
    family = next
    showToast("Theme: \(next.displayName)")
  }

  public mutating func setDark(_ dark: Bool) {
    setAppearance(dark ? .dark : .light)
  }

  public mutating func setAppearance(_ mode: AppearanceMode) {
    guard appearance != mode else { return }
    appearance = mode
    lastAction = "Appearance: " + mode.displayName
  }

  public mutating func setSystemColors(_ enabled: Bool) {
    guard enabled != useSystemColors else { return }
    useSystemColors = enabled
    showToast("Theme: \(colorName)")
  }

  public mutating func setVariant(_ next: ThemeVariant) {
    guard variant != next else { return }
    variant = next
    lastAction = "Variant: \(next.displayName)"
  }

  public mutating func setIconPack(_ next: MobileIconPack) {
    guard iconPack != next else { return }
    iconPack = next
    lastAction = "Icons: \(next.displayName)"
  }

  public mutating func setSearchQuery(_ query: String) {
    guard searchQuery != query else { return }
    searchQuery = query
  }

  public mutating func recordButtonTap(_ label: String) {
    tapCount += 1
    showToast("\(label) tapped (\(tapCount))")
  }

  public mutating func resetCounter() {
    tapCount = 0
    showToast("Counter reset")
  }

  public mutating func setNotifications(_ enabled: Bool) {
    guard notificationsEnabled != enabled else { return }
    notificationsEnabled = enabled
    lastAction = enabled ? "Notifications on" : "Notifications off"
  }

  public mutating func setAutoSync(_ enabled: Bool) {
    guard autoSyncEnabled != enabled else { return }
    autoSyncEnabled = enabled
    lastAction = enabled ? "Auto-Sync on" : "Auto-Sync off"
  }

  public mutating func setVolume(_ value: Double) {
    let clamped = min(max(value, 0), 1)
    volume = clamped
    lastAction = "Volume \(Int(clamped * 100))%"
  }

  public mutating func setUseNativeControls(_ checked: Bool) {
    guard useNativeControls != checked else { return }
    useNativeControls = checked
    lastAction = checked ? "Native controls checked" : "Native controls unchecked"
  }

  public mutating func setRadioIndex(_ index: Int) {
    let clamped = min(max(index, 0), 2)
    guard selectedRadioIndex != clamped else { return }
    selectedRadioIndex = clamped
    let labels = ["Immediate", "Hourly Digest", "Daily Summary"]
    lastAction = "Cadence: \(labels[clamped])"
  }

  public mutating func setRegionIndex(_ index: Int) {
    let regions = ["San Francisco", "London", "Tokyo", "Singapore"]
    let clamped = min(max(index, 0), regions.count - 1)
    selectedRegionIndex = clamped
    showToast("Region: \(regions[clamped])")
  }

  public mutating func setCatalogDate(_ isoDate: String) {
    guard catalogDate != isoDate else { return }
    catalogDate = isoDate
    lastAction = "Date: \(isoDate)"
  }

  public mutating func toggleChip(_ label: String) {
    if selectedChips.contains(label) {
      selectedChips.remove(label)
      lastAction = "Deselected \(label)"
    } else {
      selectedChips.insert(label)
      lastAction = "Selected \(label)"
    }
  }

  public mutating func setSegment(_ index: Int) {
    let clamped = min(max(index, 0), 2)
    guard selectedSegment != clamped else { return }
    selectedSegment = clamped
    let names = ["All", "Active", "Pinned"]
    lastAction = "Filter: \(names[clamped])"
  }

  public mutating func setQuantity(_ value: Int) {
    guard Self.quantityRange.contains(value), quantity != value else { return }
    quantity = value
  }

  public mutating func setSampleColor(_ color: UInt32) {
    let opaque = color | 0xFF00_0000
    guard sampleColor != opaque else { return }
    sampleColor = opaque
  }

  public mutating func setShowsTextStyles(_ expanded: Bool) {
    guard showsTextStyles != expanded else { return }
    showsTextStyles = expanded
  }

  public mutating func setDetails(_ value: String) {
    guard details != value else { return }
    details = value
  }

  public mutating func setEditingDetails(_ focused: Bool) {
    guard editingDetails != focused else { return }
    editingDetails = focused
  }

  public mutating func setNoteText(_ text: String) {
    guard noteText != text else { return }
    noteText = text
  }

  public mutating func setSecretTokenText(_ text: String) {
    guard secretTokenText != text else { return }
    secretTokenText = text
  }

  public mutating func submitQuickNote() {
    if let err = noteError {
      showToast(err)
      return
    }
    let trimmed = noteText.trimmingWhitespace()
    showToast(trimmed.isEmpty ? "Enter a note before submitting" : "Saved note: \(trimmed)")
  }

  public mutating func presentSheet() {
    sheetPresentationToken += 1
    isSheetPresented = true
    lastAction = "Sheet opened"
  }

  public mutating func dismissSheet() {
    guard isSheetPresented else { return }
    isSheetPresented = false
    lastAction = "Sheet closed"
  }

  public mutating func presentAlert() {
    alertPresentationToken += 1
    isAlertPresented = true
    lastAction = "Alert opened"
  }

  public mutating func confirmAlert() {
    guard isAlertPresented else { return }
    isAlertPresented = false
    tapCount += 1
    showToast("Alert confirmed")
  }

  public mutating func dismissAlert() {
    guard isAlertPresented else { return }
    isAlertPresented = false
    lastAction = "Alert dismissed"
  }

  public mutating func presentActionSheet() {
    actionSheetPresentationToken += 1
    isActionSheetPresented = true
    lastAction = "Action sheet opened"
  }

  public mutating func selectActionSheet(_ index: Int) {
    let choices = ["Duplicate", "Share", "Delete"]
    guard isActionSheetPresented, choices.indices.contains(index) else { return }
    isActionSheetPresented = false
    showToast("Action: \(choices[index])")
  }

  public mutating func dismissActionSheet() {
    guard isActionSheetPresented else { return }
    isActionSheetPresented = false
    lastAction = "Action sheet cancelled"
  }

  // MARK: - Flows: Validated Release Form & Queue

  public mutating func setReleaseName(_ name: String) {
    guard releaseName != name else { return }
    releaseName = name
  }

  public mutating func setReleaseOwnerEmail(_ email: String) {
    guard releaseOwnerEmail != email else { return }
    releaseOwnerEmail = email
  }

  public mutating func setReleaseChannel(_ index: Int) {
    let channels = ["Production", "Beta", "Canary"]
    let clamped = min(max(index, 0), channels.count - 1)
    releaseChannelIndex = clamped
    lastAction = "Channel: \(channels[clamped])"
  }

  public mutating func setReleaseDate(_ isoDate: String) {
    guard releaseDate != isoDate else { return }
    releaseDate = isoDate
    lastAction = "Ship date: \(isoDate)"
  }

  @discardableResult
  public mutating func submitReleaseForm() -> Bool {
    hasAttemptedReleaseSubmit = true
    if releaseNameError != nil || releaseEmailError != nil {
      showToast("Fix highlighted release form fields")
      return false
    }
    let channels = ["Production", "Beta", "Canary"]
    let channel = channels[min(max(releaseChannelIndex, 0), channels.count - 1)]
    let name = releaseName.trimmingWhitespace()
    let item = UnifiedQueueItem(
      id: "rel-custom-\(toastRevision + 1)",
      title: name,
      subtitle: "\(channel) · \(releaseDate)",
      status: "Scheduled"
    )
    queueItems.insert(item, at: 0)
    queueState = .loaded
    releaseName = ""
    releaseOwnerEmail = ""
    hasAttemptedReleaseSubmit = false
    showToast("Scheduled \(name) (\(channel))")
    return true
  }

  public mutating func setQueueState(_ state: UnifiedQueueState) {
    guard queueState != state else { return }
    queueState = state
    if state == .loaded && queueItems.isEmpty {
      queueItems = UnifiedGalleryState.defaultQueueItems()
    }
    lastAction = "Queue state: \(state.label)"
  }

  public mutating func refreshQueue() {
    isQueueRefreshing = true
    refreshCount += 1
    if queueItems.isEmpty {
      queueItems = UnifiedGalleryState.defaultQueueItems()
    }
    queueState = .loaded
    isQueueRefreshing = false
    showToast("Queue synced (#\(refreshCount))")
  }

  public mutating func approveQueueItem(id: String) {
    guard let idx = queueItems.firstIndex(where: { $0.id == id }) else { return }
    queueItems[idx].status = "Approved"
    showToast("Approved \(queueItems[idx].title)")
  }

  public mutating func archiveQueueItem(id: String) {
    guard let idx = queueItems.firstIndex(where: { $0.id == id }) else { return }
    let removed = queueItems.remove(at: idx)
    if queueItems.isEmpty {
      queueState = .empty
    }
    showToast("Archived \(removed.title)")
  }

  public mutating func restoreSampleQueue() {
    queueItems = UnifiedGalleryState.defaultQueueItems()
    queueState = .loaded
    showToast("Restored sample release queue")
  }

  // MARK: - Adaptive tab

  public mutating func setAdaptiveDensity(_ index: Int) {
    let clamped = min(max(index, 0), 2)
    guard adaptiveDensityIndex != clamped else { return }
    adaptiveDensityIndex = clamped
    showToast("Adaptive min column: \(Int(adaptiveMinColumnWidth)) pt")
  }

  public mutating func selectAdaptiveCard(_ index: Int, title: String) {
    selectedAdaptiveCardIndex = index
    showToast("Selected \(title)")
  }

  public func matchingCatalogPages() -> [UnifiedCatalogPage] {
    UnifiedCatalogPage.allCases.filter { page in
      matchesQuery(searchQuery, keywords: "\(page.title) \(page.category) \(page.subtitle) \(page.keywords)")
    }
  }
}

/// Complete 4-tab cross-platform DazzUIMobile gallery root view.
/// Compiled verbatim on iOS (SwiftUI), Android (Jetpack Compose), and HarmonyOS (ArkUI).
public struct UnifiedGallery: View {
  @State private var state: UnifiedGalleryState

  public init(initialState: UnifiedGalleryState = UnifiedGalleryState()) {
    _state = State(initialValue: initialState)
  }

  public var body: some View {
    let tabBinding = Binding<Int>(
      get: { state.selectedTab },
      set: { state.setTab($0) }
    )
    let catalogDestination = state.activeCatalogPage.map { page in
      MobileTabDestination(
        id: page.rawValue,
        title: page.title,
        largeTitle: false,
        toastMessage: state.selectedTab == 0 ? state.toastMessage : nil,
        toastRevision: state.toastRevision,
        onBack: { state.closeCatalogPage() }
      ) {
        CatalogDetailPage(page: page, state: $state)
      }
    }

    MobileTabs(selection: tabBinding) {
      MobileTab(
        id: "catalog",
        title: "Catalog",
        icon: .grid,
        largeTitle: true,
        toastMessage: state.selectedTab == 0 ? state.toastMessage : nil,
        toastRevision: state.toastRevision,
        destination: catalogDestination
      ) {
        CatalogTabView(state: $state)
      }

      MobileTab(
        id: "flows",
        title: "Flows",
        icon: .checklist,
        largeTitle: true,
        toastMessage: state.selectedTab == 1 ? state.toastMessage : nil,
        toastRevision: state.toastRevision
      ) {
        FlowsTabView(state: $state)
      }

      MobileTab(
        id: "adaptive",
        title: "Adaptive",
        icon: .sliders,
        largeTitle: true,
        toastMessage: state.selectedTab == 2 ? state.toastMessage : nil,
        toastRevision: state.toastRevision
      ) {
        AdaptiveTabView(state: $state)
      }

      MobileTab(
        id: "themes",
        title: "Themes",
        icon: .palette,
        largeTitle: true,
        toastMessage: state.selectedTab == 3 ? state.toastMessage : nil,
        toastRevision: state.toastRevision
      ) {
        ThemesTabView(state: $state)
      }
    }
    .mobileTheme(
      state.family,
      isDark: state.isDark,
      variant: state.variant,
      iconPack: state.iconPack,
      useSystemColors: state.useSystemColors
    )
  }
}

// MARK: - Tab 1: Catalog

private struct CatalogCategoryGroup: Identifiable {
  let id: String
  let pages: [UnifiedCatalogPage]
}

private struct CatalogTabView: View {
  @Binding var state: UnifiedGalleryState

  private static let categoryOrder = [
    "Actions",
    "Selection",
    "Feedback & Ranges",
    "Inputs & Pickers",
    "Presentations",
    "Display",
  ]

  var body: some View {
    let matchingPages = state.matchingCatalogPages()
    let groups: [CatalogCategoryGroup] = Self.categoryOrder.compactMap { category in
      let entries = matchingPages.filter { $0.category == category }
      return entries.isEmpty ? nil : CatalogCategoryGroup(id: category, pages: entries)
    }
    let queryBinding = Binding<String>(
      get: { state.searchQuery },
      set: { state.setSearchQuery($0) }
    )

    SearchableList(
      text: queryBinding,
      placeholder: "Search components",
      spacing: 14,
      scrollKey: "catalog"
    ) {
      if state.searchQuery.trimmingWhitespace().isEmpty {
        Card(variant: .filled) {
          HStack(spacing: 8) {
            MobileIcon(.palette, size: 18, tone: .accent)
            Text("DazzUI Mobile").mobileStyle(.headline)
            Spacer()
            Badge(state.colorName, tone: .accent)
          }
          Text(state.themeSummary).mobileStyle(.subheadline)
          Text("Icons: \(state.iconPack.displayName) · \(state.lastAction)").mobileStyle(.caption)
          HStack(spacing: 8) {
            Badge("\(UnifiedCatalogPage.allCases.count) Modules", tone: .info)
            Badge("Taps: \(state.tapCount)", tone: .success)
          }
        }
      }

      if groups.isEmpty {
        Section("No Results") {
          Card(variant: .outlined) {
            HStack(spacing: 8) {
              MobileIcon(.search, size: 18, tone: .neutral)
              Text("No matching components").mobileStyle(.headline)
            }
            Text("Clear the query to browse all native component modules.")
              .mobileStyle(.subheadline)
            Button("Clear Search") {
              state.setSearchQuery("")
            }
            .mobileButtonStyle(.outlined)
          }
        }
      } else {
        ForEach(groups) { group in
          Section(group.id) {
            ForEach(group.pages) { page in
              ListRow(
                title: page.title,
                subtitle: page.subtitle,
                leadingIcon: page.icon,
                onTap: { state.openCatalogPage(page) }
              )
            }
          }
        }
      }
    }
    .mobileGroupedList()
  }
}

private struct CatalogDetailPage: View {
  let page: UnifiedCatalogPage
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let enabled = !state.inspectorDisabled
    let sheetPresented = Binding<Bool>(
      get: { state.selectedTab == 0 && state.isSheetPresented },
      set: { if !$0 && state.selectedTab == 0 { state.dismissSheet() } }
    )
    let alertPresented = Binding<Bool>(
      get: { state.isAlertPresented },
      set: { if !$0 { state.dismissAlert() } }
    )
    let actionSheetPresented = Binding<Bool>(
      get: { state.isActionSheetPresented },
      set: { if !$0 { state.dismissActionSheet() } }
    )

    List(spacing: 14) {
      InspectorSection(state: $state)

      if state.inspectorLoading {
        Section("Loading State") {
          ProgressIndicator(
            "Simulating native loading state...",
            value: nil,
            tone: .accent
          )
        }
      }

      CatalogModuleContent(page: page, state: $state)
        .disabled(!enabled)
    }
    .mobileGroupedList()
    .mobileSheet(
      isPresented: sheetPresented,
      presentationToken: state.sheetPresentationToken,
      title: "Unified Native Sheet",
      detent: .medium,
      onDismiss: { if state.selectedTab == 0 { state.dismissSheet() } }
    ) {
      Text("Rendered by the host OS native sheet with live ds tokens.")
        .mobileStyle(.body)
      Text("Active theme: \(state.themeSummary)")
        .mobileStyle(.subheadline)
        .mobileTone(.accent)
      Button("Close Sheet") {
        state.dismissSheet()
      }
      .mobileButtonStyle(.filled)
    }
    .mobileAlert(
      "Confirm Native Action",
      isPresented: alertPresented,
      presentationToken: state.alertPresentationToken,
      message: "This dialog is presented directly by SwiftUI, Jetpack Compose Material 3, or ArkUI.",
      confirmLabel: "Confirm",
      dismissLabel: "Cancel",
      onConfirm: { state.confirmAlert() },
      onDismiss: { state.dismissAlert() }
    )
    .mobileActionSheet(
      "Choose Action",
      isPresented: actionSheetPresented,
      presentationToken: state.actionSheetPresentationToken,
      message: "Select an action rendered by the host platform.",
      items: ["Duplicate", "Share", "Delete"],
      destructiveIndex: 2,
      cancelLabel: "Cancel",
      onSelect: { state.selectActionSheet($0) },
      onDismiss: { state.dismissActionSheet() }
    )
  }
}

private struct InspectorSection: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let expandedBinding = Binding<Bool>(
      get: { state.inspectorExpanded },
      set: { state.setInspectorExpanded($0) }
    )
    let disabledBinding = Binding<Bool>(
      get: { state.inspectorDisabled },
      set: { state.setInspectorDisabled($0) }
    )
    let loadingBinding = Binding<Bool>(
      get: { state.inspectorLoading },
      set: { state.setInspectorLoading($0) }
    )
    let packBinding = Binding<Int>(
      get: { state.iconPack == .lucide ? 1 : 0 },
      set: { state.setIconPack($0 == 1 ? .lucide : .phosphor) }
    )

    Section {
      DisclosureGroup("Interactive Inspector", isExpanded: expandedBinding) {
        Toggle("Disabled", isOn: disabledBinding)
        Toggle("Loading", isOn: loadingBinding)
        SegmentedPicker(options: ["Phosphor", "Lucide"], selection: packBinding)
      }
    }
  }
}

private struct CatalogModuleContent: View {
  let page: UnifiedCatalogPage
  @Binding var state: UnifiedGalleryState

  var body: some View {
    switch page {
    case .buttons:
      ButtonsModule(state: $state)
    case .actions:
      ActionsModule(state: $state)
    case .adjustments:
      AdjustmentsModule(state: $state)
    case .disclosure:
      DisclosureModule(state: $state)
    case .selection:
      SelectionModule(state: $state)
    case .sliderProgress:
      SliderProgressModule(state: $state)
    case .segmentedChips:
      SegmentedChipsModule(state: $state)
    case .selectDate:
      SelectDateModule(state: $state)
    case .textInput:
      TextInputModule(state: $state)
    case .presentations:
      PresentationsModule(state: $state)
    }
  }
}

private struct ButtonsModule: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    Section("Button Roles", footer: "Taps: \(state.tapCount) · \(state.lastAction)") {
      Flow {
        Button("Filled +1") { state.recordButtonTap("Filled") }
          .mobileButtonStyle(.filled)
        Button("Tonal") { state.recordButtonTap("Tonal") }
          .mobileButtonStyle(.tonal)
        Button("Outlined") { state.recordButtonTap("Outlined") }
          .mobileButtonStyle(.outlined)
        Button("Plain") { state.recordButtonTap("Plain") }
          .mobileButtonStyle(.plain)
        Button("Reset", role: .destructive) { state.resetCounter() }
          .mobileButtonStyle(.outlined)
      }
    }
  }
}

private struct ActionsModule: View {
  @Binding var state: UnifiedGalleryState

  private static let items = ["Pin", "Duplicate", "Archive"]
  private static let repoURL = "https://github.com/dazzlabs/dazzui"

  var body: some View {
    Section("Actions", footer: state.lastAction) {
      ActionMenu("Choose action", items: Self.items) { index in
        state.showToast("Menu: \(Self.items[index])")
      }
      ActionMenu("Long press for actions", items: Self.items, contextual: true) { index in
        state.showToast("Context: \(Self.items[index])")
      }
    }
    Section("Links & Share", footer: "github.com/dazzlabs/dazzui") {
      WebLink("Open DazzUI", url: Self.repoURL)
      WebLink("Share DazzUI", url: Self.repoURL, share: true)
    }
  }
}

private struct AdjustmentsModule: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let quantityBinding = Binding<Int>(
      get: { state.quantity },
      set: { state.setQuantity($0) }
    )
    let colorBinding = Binding<UInt32>(
      get: { state.sampleColor },
      set: { state.setSampleColor($0) }
    )

    Section("Stepper") {
      Stepper(
        "Quantity: \(state.quantity)",
        value: quantityBinding,
        in: UnifiedGalleryState.quantityRange
      )
    }
    Section("Color Picker", footer: "This sample leaves your theme unchanged.") {
      MobileColorPicker("Sample", selection: colorBinding)
    }
  }
}

private struct DisclosureModule: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let expandedBinding = Binding<Bool>(
      get: { state.showsTextStyles },
      set: { state.setShowsTextStyles($0) }
    )

    Section("Typography") {
      DisclosureGroup("Text styles", isExpanded: expandedBinding) {
        Text("Title").mobileStyle(.title)
        Text("Headline").mobileStyle(.headline)
        Text("Subheadline").mobileStyle(.subheadline)
        Text("Body").mobileStyle(.body)
        Text("Caption").mobileStyle(.caption)
      }
    }
  }
}

private struct SelectionModule: View {
  @Binding var state: UnifiedGalleryState

  private static let cadenceOptions = ["Immediate", "Hourly Digest", "Daily Summary"]

  var body: some View {
    let notificationsBinding = Binding<Bool>(
      get: { state.notificationsEnabled },
      set: { state.setNotifications($0) }
    )
    let autoSyncBinding = Binding<Bool>(
      get: { state.autoSyncEnabled },
      set: { state.setAutoSync($0) }
    )
    let nativeControlsBinding = Binding<Bool>(
      get: { state.useNativeControls },
      set: { state.setUseNativeControls($0) }
    )
    let radioBinding = Binding<Int>(
      get: { state.selectedRadioIndex },
      set: { state.setRadioIndex($0) }
    )

    Section("Switches & Checkbox") {
      Toggle("Notifications", isOn: notificationsBinding)
      Toggle("Auto-Sync", isOn: autoSyncBinding)
      Checkbox("Use native platform controls", isChecked: nativeControlsBinding)
    }

    Section("Radio Group") {
      RadioGroup("Delivery Cadence", options: Self.cadenceOptions, selection: radioBinding)
    }
  }
}

private struct SliderProgressModule: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let volumeBinding = Binding<Double>(
      get: { state.volume },
      set: { state.setVolume($0) }
    )
    let percent = Int(state.volume * 100)

    Section("Slider & Determinate Progress") {
      VStack(alignment: .leading, spacing: 6) {
        Text("Volume (\(percent)%)").mobileStyle(.subheadline)
        Slider(value: volumeBinding, in: 0...1)
      }
      ProgressIndicator(
        "Completion \(percent)%",
        value: state.volume,
        total: 1.0,
        style: .linear,
        tone: .accent
      )
    }

    Section("Gauge") {
      ProgressIndicator(
        "Volume \(percent)%",
        value: state.volume,
        total: 1.0,
        style: .circular,
        tone: .accent
      )
    }

    Section("Indeterminate Spinner") {
      ProgressIndicator("Syncing native token state...", value: nil, tone: .info)
    }
  }
}

private struct SegmentedChipsModule: View {
  @Binding var state: UnifiedGalleryState

  private static let segmentOptions = ["All", "Active", "Pinned"]
  private static let chipNames = ["Native", "Themed", "Vectors", "Dynamic type", "Accessibility"]

  var body: some View {
    let segmentBinding = Binding<Int>(
      get: { state.selectedSegment },
      set: { state.setSegment($0) }
    )

    Section("Segmented & Filter Chips") {
      SegmentedPicker(options: Self.segmentOptions, selection: segmentBinding)
      Flow {
        ForEach(Self.chipNames, id: \.self) { chipLabel in
          let selected = state.selectedChips.contains(chipLabel)
          FilterChip(
            chipLabel,
            isSelected: selected,
            icon: selected ? .check : nil
          ) {
            state.toggleChip(chipLabel)
          }
        }
      }
    }
  }
}

private struct SelectDateModule: View {
  @Binding var state: UnifiedGalleryState

  private static let regionOptions = ["San Francisco", "London", "Tokyo", "Singapore"]

  var body: some View {
    let regionBinding = Binding<Int>(
      get: { state.selectedRegionIndex },
      set: { state.setRegionIndex($0) }
    )
    let dateBinding = Binding<String>(
      get: { state.catalogDate },
      set: { state.setCatalogDate($0) }
    )

    Section("Select & Date Picker") {
      Select("Target Region", options: Self.regionOptions, selection: regionBinding)
      MobileDatePicker("Target Date", isoDate: dateBinding)
    }
  }
}

private struct TextInputModule: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let detailsBinding = Binding<String>(
      get: { state.details },
      set: { state.setDetails($0) }
    )
    let noteBinding = Binding<String>(
      get: { state.noteText },
      set: { state.setNoteText($0) }
    )
    let tokenBinding = Binding<String>(
      get: { state.secretTokenText },
      set: { state.setSecretTokenText($0) }
    )

    Section("Multiline Notes") {
      TextArea("Details", text: detailsBinding) { focused in
        state.setEditingDetails(focused)
      }
      Text("\(state.editingDetails ? "Editing" : "Notes") · \(state.details.count) characters")
        .mobileStyle(.caption)
    }

    Section("Validated Text Input") {
      TextInput(
        "Quick Note",
        text: noteBinding,
        placeholder: "Write at least 4 characters...",
        errorText: state.noteError,
        supportingText: "Press return to trigger the native submit action.",
        submitAction: .done,
        onSubmit: { state.submitQuickNote() }
      )
      TextInput(
        "Access Token",
        text: tokenBinding,
        placeholder: "Optional secret token",
        isSecure: true,
        supportingText: "Masked natively by SwiftUI, Material 3, or ArkUI.",
        submitAction: .send,
        onSubmit: { state.showToast("Token submitted") }
      )
      Button("Submit Note") { state.submitQuickNote() }
        .mobileButtonStyle(.filled)
    }
  }
}

private struct PresentationsModule: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    Section("Popover") {
      InfoPopover("Show tip", message: "Tap outside this tip to dismiss it.")
    }
    Section("Native Modals") {
      Flow {
        Button("Open Sheet") { state.presentSheet() }
          .mobileButtonStyle(.filled)
        Button("Open Alert") { state.presentAlert() }
          .mobileButtonStyle(.tonal)
        Button("Action Sheet") { state.presentActionSheet() }
          .mobileButtonStyle(.outlined)
      }
    }
  }
}

// MARK: - Tab 2: Flows

private struct FlowsTabView: View {
  @Binding var state: UnifiedGalleryState

  private static let channels = ["Production", "Beta", "Canary"]
  private static let queueStates = UnifiedQueueState.allCases.map(\.label)

  var body: some View {
    let releaseNameBinding = Binding<String>(
      get: { state.releaseName },
      set: { state.setReleaseName($0) }
    )
    let ownerEmailBinding = Binding<String>(
      get: { state.releaseOwnerEmail },
      set: { state.setReleaseOwnerEmail($0) }
    )
    let channelBinding = Binding<Int>(
      get: { state.releaseChannelIndex },
      set: { state.setReleaseChannel($0) }
    )
    let shipDateBinding = Binding<String>(
      get: { state.releaseDate },
      set: { state.setReleaseDate($0) }
    )
    let queueStateBinding = Binding<Int>(
      get: { state.queueState.rawValue },
      set: { idx in
        if let next = UnifiedQueueState(rawValue: idx) {
          state.setQueueState(next)
        }
      }
    )

    PullToRefresh(isRefreshing: state.isQueueRefreshing, onRefresh: { state.refreshQueue() }) {
      List(spacing: 14) {
        Section(
          "Validated Release Form",
          footer: "Submit validates inline errors and fires a native toast or snackbar."
        ) {
          TextInput(
            "Release Name",
            text: releaseNameBinding,
            placeholder: "e.g. v2.6.0",
            errorText: state.releaseNameError,
            supportingText: "Use semantic release format (min 3 chars).",
            submitAction: .next
          )

          TextInput(
            "Owner Email",
            text: ownerEmailBinding,
            placeholder: "release@dazzlabs.dev",
            errorText: state.releaseEmailError,
            supportingText: "Status alerts will be delivered here.",
            submitAction: .send,
            onSubmit: { _ = state.submitReleaseForm() }
          )

          Select("Release Channel", options: Self.channels, selection: channelBinding)

          MobileDatePicker("Ship Date", isoDate: shipDateBinding, compact: true)

          Button("Schedule Release") {
            _ = state.submitReleaseForm()
          }
          .mobileButtonStyle(.filled)
        }

        Section(
          "Interactive Queue",
          footer: "Pull down to refresh or swipe rows to Approve / Archive."
        ) {
          SegmentedPicker(options: Self.queueStates, selection: queueStateBinding)

          QueueBodyView(state: $state)
        }
      }
      .mobileGroupedList()
    }
  }
}

private struct QueueBodyView: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    switch state.queueState {
    case .loaded:
      if state.queueItems.isEmpty {
        Card(variant: .outlined) {
          Text("No queued items").mobileStyle(.headline)
          Button("Restore Sample Queue") { state.restoreSampleQueue() }
            .mobileButtonStyle(.outlined)
        }
      } else {
        ForEach(state.queueItems) { item in
          SwipeRow(
            startLabel: "Approve",
            endLabel: "Archive",
            onStart: { state.approveQueueItem(id: item.id) },
            onEnd: { state.archiveQueueItem(id: item.id) }
          ) {
            ListRow(
              title: item.title,
              subtitle: item.subtitle,
              leadingIcon: item.status == "Approved" ? .checkCircle : .sync,
              trailingBadge: item.status
            )
          }
        }
      }

    case .loading:
      ProgressIndicator("Loading release queue...", value: nil, tone: .accent)

    case .empty:
      Card(variant: .filled) {
        HStack(spacing: 8) {
          MobileIcon(.folder, size: 18, tone: .neutral)
          Text("Queue is clear").mobileStyle(.headline)
        }
        Text("Schedule a release above or restore the sample items.").mobileStyle(.subheadline)
        Button("Restore Sample Items") { state.restoreSampleQueue() }
          .mobileButtonStyle(.tonal)
      }

    case .error:
      Card(variant: .outlined) {
        HStack(spacing: 8) {
          MobileIcon(.danger, size: 18, tone: .danger)
          Text("Queue sync failed").mobileStyle(.headline).mobileTone(.danger)
        }
        Text("The release service timed out. Pull to refresh or retry.").mobileStyle(.subheadline)
        Button("Retry Sync") { state.refreshQueue() }
          .mobileButtonStyle(.filled)
      }
    }
  }
}

// MARK: - Tab 3: Adaptive

private struct AdaptiveShowcaseCard: Identifiable {
  let id: Int
  let title: String
  let detail: String
  let role: String
  let icon: MobileIconName
  let tone: MobileTone
}

private struct AdaptiveTabView: View {
  @Binding var state: UnifiedGalleryState

  private static let cards: [AdaptiveShowcaseCard] = [
    AdaptiveShowcaseCard(id: 0, title: "Primary", detail: "Action fill & active selection", role: "Accent", icon: .palette, tone: .accent),
    AdaptiveShowcaseCard(id: 1, title: "Surfaces", detail: "Paper, cell & container hierarchy", role: "Neutral", icon: .folder, tone: .neutral),
    AdaptiveShowcaseCard(id: 2, title: "Confirm", detail: "Positive completion & checks", role: "Success", icon: .checkCircle, tone: .success),
    AdaptiveShowcaseCard(id: 3, title: "Notice", detail: "Informational hints & metadata", role: "Info", icon: .info, tone: .info),
    AdaptiveShowcaseCard(id: 4, title: "Caution", detail: "Attention states & throttles", role: "Warning", icon: .warning, tone: .warning),
    AdaptiveShowcaseCard(id: 5, title: "Critical", detail: "Validation errors & destructive", role: "Danger", icon: .danger, tone: .danger),
  ]

  var body: some View {
    let densityBinding = Binding<Int>(
      get: { state.adaptiveDensityIndex },
      set: { state.setAdaptiveDensity($0) }
    )

    VStack(alignment: .leading, spacing: 12) {
      Card(variant: .filled) {
        HStack(spacing: 8) {
          Text("Column Density").mobileStyle(.headline)
          Spacer()
          Badge("\(Int(state.adaptiveMinColumnWidth)) pt", tone: .accent)
        }
        SegmentedPicker(options: ["120", "160", "220"], selection: densityBinding)
        Text(state.themeSummary).mobileStyle(.caption)
        StatusBadgesView()
      }

      AdaptiveGrid(minColumnWidth: state.adaptiveMinColumnWidth, spacing: 12) {
        ForEach(Self.cards) { item in
          let isSelected = item.id == state.selectedAdaptiveCardIndex
          Card(
            variant: .outlined,
            selected: isSelected,
            accent: .tone(item.tone),
            onTap: { state.selectAdaptiveCard(item.id, title: item.title) }
          ) {
            HStack(spacing: 6) {
              MobileIcon(item.icon, size: 16, tone: item.tone)
              Text(item.title).mobileStyle(.headline).lineLimit(1)
            }
            Text(item.detail).mobileStyle(.caption).lineLimit(2)
            Badge(item.role, tone: item.tone)
          }
        }
      }
    }
  }
}

// MARK: - Tab 4: Themes

private struct ThemesTabView: View {
  @Binding var state: UnifiedGalleryState

  var body: some View {
    let modes: [AppearanceMode] = MobileSystemTheme.isDark == nil ? [.light, .dark] : [.system, .light, .dark]
    let appearanceBinding = Binding<Int>(
      get: { modes.firstIndex(of: state.appearance) ?? 0 },
      set: { if modes.indices.contains($0) { state.setAppearance(modes[$0]) } }
    )
    let variantBinding = Binding<Int>(
      get: { state.variant == .minimal ? 1 : 0 },
      set: { state.setVariant($0 == 1 ? .minimal : .tinted) }
    )
    let iconPackBinding = Binding<Int>(
      get: { state.iconPack == .lucide ? 1 : 0 },
      set: { state.setIconPack($0 == 1 ? .lucide : .phosphor) }
    )

    List(spacing: 14) {
      Section("Appearance") {
        SegmentedPicker(
          options: modes.map(\.displayName),
          selection: appearanceBinding
        )
        if MobileSystemTheme.supportsDynamicColor {
          Toggle("Use system colors", isOn: Binding(
            get: { state.useSystemColors },
            set: { state.setSystemColors($0) }
          ))
        }
      }

      if state.showsThemeVariants {
        Section(
          "Variant",
          footer: state.variant == .tinted
            ? "Tinted brings the theme color into backgrounds and controls."
            : "Minimal pairs the accent with neutral backgrounds."
        ) {
          SegmentedPicker(options: ["Tinted", "Minimal"], selection: variantBinding)
        }
      }

      Section("Color Schemes") {
        ColumnGrid(columns: 2, spacing: 10) {
          ForEach(ThemeFamily.drawn) { candidate in
            let isSelected = !state.useSystemColors && candidate == state.family
            Card(
              variant: .outlined,
              selected: isSelected,
              accent: .family(candidate),
              onTap: { state.setFamily(candidate) }
            ) {
              HStack(spacing: 6) {
                MobileIcon(
                  .palette,
                  size: 16,
                  tone: isSelected ? .accent : .neutral
                )
                Text(candidate.displayName).mobileStyle(.headline).lineLimit(1)
              }
              Text(isSelected ? "Selected" : candidate.themeDescription)
                .mobileStyle(.caption)
                .mobileTone(isSelected ? .accent : .neutral)
            }
          }
        }
      }

      Section("Icon Pack") {
        SegmentedPicker(options: ["Phosphor", "Lucide"], selection: iconPackBinding)
      }

      Section("Theme Preview") {
        Text(state.themeSummary).mobileStyle(.headline)
        StatusBadgesView()
        Button("Preview Theme Sheet") {
          state.presentSheet()
        }
        .mobileButtonStyle(.tonal)
      }
    }
    .mobileGroupedList()
    .mobileSheet(
      isPresented: Binding(
        get: { state.selectedTab == 3 && state.isSheetPresented },
        set: { if !$0 && state.selectedTab == 3 { state.dismissSheet() } }
      ),
      presentationToken: state.sheetPresentationToken,
      title: state.themeSummary,
      detent: .medium,
      onDismiss: { if state.selectedTab == 3 { state.dismissSheet() } }
    ) {
      Text("Theme Preview").mobileStyle(.headline)
      StatusBadgesView()
      Button("Done") { state.dismissSheet() }
        .mobileButtonStyle(.filled)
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

private extension ThemeFamily {
  var themeDescription: String {
    switch self {
    case .lime: return "Citrus & ink"
    case .cobalt: return "Cool blue"
    case .frost: return "Glacial teal"
    case .graphite: return "Soft charcoal"
    case .ember: return "Warm clay"
    case .nocturne: return "Twilight violet"
    default: return displayName
    }
  }
}

private struct StatusBadgesView: View {
  var body: some View {
    Flow(horizontalSpacing: 6, verticalSpacing: 6) {
      Badge("Accent", tone: .accent)
      Badge("Info", tone: .info)
      Badge("Success", tone: .success)
      Badge("Warning", tone: .warning)
      Badge("Danger", tone: .danger)
    }
  }
}

// MARK: - Pure-Swift String Helpers

private func matchesQuery(_ query: String, keywords: String) -> Bool {
  let trimmed = query.trimmingWhitespace().lowercased()
  if trimmed.isEmpty { return true }
  return keywords.lowercased().containsSubstring(trimmed)
}

private extension String {
  func trimmingWhitespace() -> String {
    var start = startIndex
    var end = endIndex
    while start < end && (self[start] == " " || self[start] == "\t" || self[start] == "\n") {
      start = index(after: start)
    }
    while end > start {
      let prev = index(before: end)
      if self[prev] == " " || self[prev] == "\t" || self[prev] == "\n" {
        end = prev
      } else {
        break
      }
    }
    return String(self[start..<end])
  }

  func containsSubstring(_ needle: String) -> Bool {
    if needle.isEmpty { return true }
    let hayChars = Array(self)
    let needleChars = Array(needle)
    guard needleChars.count <= hayChars.count else { return false }
    for start in 0...(hayChars.count - needleChars.count) {
      var matched = true
      for offset in 0..<needleChars.count {
        if hayChars[start + offset] != needleChars[offset] {
          matched = false
          break
        }
      }
      if matched { return true }
    }
    return false
  }
}
