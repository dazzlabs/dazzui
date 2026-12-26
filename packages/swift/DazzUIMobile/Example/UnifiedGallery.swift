import DazzUIMobile

/// Catalog detail destination pushed from the Catalog tab directory.
public enum UnifiedCatalogPage: String, CaseIterable, Equatable, Hashable, Sendable {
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

  public var icon: DazzMobileIconName {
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
public struct UnifiedQueueItem: Equatable, Hashable, Sendable {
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

/// Shared cross-platform state model for the DazzUIMobile unified gallery.
/// Compiled verbatim on iOS (SwiftUI), Android (Jetpack Compose Material 3),
/// and HarmonyOS (ArkUI) with zero platform conditionals or SwiftUI imports.
public final class UnifiedGalleryModel {
  public var selectedTab: Int = 0
  public var family: ThemeFamily = .lime
  public var isDark: Bool = false
  public var variant: ThemeVariant = .tinted
  public var iconPack: DazzMobileIconPack = .phosphor

  // Navigation & Toast / Snackbar state
  public var activeCatalogPage: UnifiedCatalogPage? = nil
  public var toastMessage: String? = nil
  public var toastRevision: Int = 0

  // Catalog Inspector state
  public var inspectorDisabled: Bool = false
  public var inspectorLoading: Bool = false

  // Catalog interactive controls state
  public var searchQuery: String = ""
  public private(set) var quantity = 2
  public private(set) var sampleColor: UInt32 = 0xFF496EDB
  public private(set) var showsTextStyles = false
  public var tapCount: Int = 0
  public var lastAction: String = "Ready"
  public var notificationsEnabled: Bool = true
  public var autoSyncEnabled: Bool = false
  public var volume: Double = 0.65
  public var useNativeControls: Bool = true
  public var selectedRadioIndex: Int = 0
  public var selectedRegionIndex: Int = 0
  public var isRegionSelectExpanded: Bool = false
  public var selectedChips: Set<String> = ["Native", "Themed"]
  public var selectedSegment: Int = 0
  public private(set) var details = ""
  public private(set) var editingDetails = false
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
  public var isChannelSelectExpanded: Bool = false
  public var releaseDate: String = "2026-06-20"
  public var hasAttemptedReleaseSubmit: Bool = false

  public var queueState: UnifiedQueueState = .loaded
  public var isQueueRefreshing: Bool = false
  public var refreshCount: Int = 0
  public var queueItems: [UnifiedQueueItem] = UnifiedGalleryModel.defaultQueueItems()

  // Adaptive tab state
  public var adaptiveDensityIndex: Int = 1 // 0 -> 120, 1 -> 160, 2 -> 220
  public var selectedAdaptiveCardIndex: Int = 0

  /// Invoked after every state change so the host renderer can re-render.
  public var onChange: (() -> Void)?

  public init() {}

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

  private func notify() {
    onChange?()
  }

  public func showToast(_ message: String) {
    toastRevision += 1
    toastMessage = message
    lastAction = message
    notify()
  }

  public func clearToast() {
    guard toastMessage != nil else { return }
    toastMessage = nil
    notify()
  }

  private func resetTransientState() {
    editingDetails = false
    isRegionSelectExpanded = false
    isChannelSelectExpanded = false
    isSheetPresented = false
    isAlertPresented = false
    isActionSheetPresented = false
    toastMessage = nil
  }

  public func setTab(_ index: Int) {
    let clamped = min(max(index, 0), 3)
    guard selectedTab != clamped else { return }
    resetTransientState()
    selectedTab = clamped
    notify()
  }

  public func openCatalogPage(_ page: UnifiedCatalogPage) {
    resetTransientState()
    activeCatalogPage = page
    lastAction = "Opened \(page.title)"
    notify()
  }

  public func closeCatalogPage() {
    guard activeCatalogPage != nil else { return }
    resetTransientState()
    activeCatalogPage = nil
    lastAction = "Back to Catalog"
    notify()
  }

  public func setInspectorDisabled(_ disabled: Bool) {
    guard inspectorDisabled != disabled else { return }
    inspectorDisabled = disabled
    if disabled { resetTransientState() }
    lastAction = disabled ? "Inspector: Disabled" : "Inspector: Enabled"
    notify()
  }

  public func setInspectorLoading(_ loading: Bool) {
    guard inspectorLoading != loading else { return }
    inspectorLoading = loading
    lastAction = loading ? "Inspector: Loading" : "Inspector: Idle"
    notify()
  }

  public func setFamily(_ next: ThemeFamily) {
    guard family != next else { return }
    family = next
    showToast("Theme: \(next.displayName)")
  }

  public func setDark(_ dark: Bool) {
    guard isDark != dark else { return }
    isDark = dark
    lastAction = dark ? "Appearance: Dark" : "Appearance: Light"
    notify()
  }

  public func setVariant(_ next: ThemeVariant) {
    guard variant != next else { return }
    variant = next
    lastAction = "Variant: \(next.displayName)"
    notify()
  }

  public func setIconPack(_ next: DazzMobileIconPack) {
    guard iconPack != next else { return }
    iconPack = next
    lastAction = "Icons: \(next.displayName)"
    notify()
  }

  public func setSearchQuery(_ query: String) {
    guard searchQuery != query else { return }
    searchQuery = query
    notify()
  }

  public func recordButtonTap(_ label: String) {
    tapCount += 1
    showToast("\(label) tapped (\(tapCount))")
  }

  public func resetCounter() {
    tapCount = 0
    showToast("Counter reset")
  }

  public func setNotifications(_ enabled: Bool) {
    guard notificationsEnabled != enabled else { return }
    notificationsEnabled = enabled
    lastAction = enabled ? "Notifications on" : "Notifications off"
    notify()
  }

  public func setAutoSync(_ enabled: Bool) {
    guard autoSyncEnabled != enabled else { return }
    autoSyncEnabled = enabled
    lastAction = enabled ? "Auto-Sync on" : "Auto-Sync off"
    notify()
  }

  public func setVolume(_ value: Double) {
    let clamped = min(max(value, 0), 1)
    volume = clamped
    lastAction = "Volume \(Int(clamped * 100))%"
    notify()
  }

  public func setUseNativeControls(_ checked: Bool) {
    guard useNativeControls != checked else { return }
    useNativeControls = checked
    lastAction = checked ? "Native controls checked" : "Native controls unchecked"
    notify()
  }

  public func setRadioIndex(_ index: Int) {
    let clamped = min(max(index, 0), 2)
    guard selectedRadioIndex != clamped else { return }
    selectedRadioIndex = clamped
    let labels = ["Immediate", "Hourly Digest", "Daily Summary"]
    lastAction = "Cadence: \(labels[clamped])"
    notify()
  }

  public func setRegionIndex(_ index: Int) {
    let regions = ["San Francisco", "London", "Tokyo", "Singapore"]
    let clamped = min(max(index, 0), regions.count - 1)
    selectedRegionIndex = clamped
    isRegionSelectExpanded = false
    showToast("Region: \(regions[clamped])")
  }

  public func setRegionSelectExpanded(_ expanded: Bool) {
    guard isRegionSelectExpanded != expanded else { return }
    isRegionSelectExpanded = expanded
    notify()
  }

  public func setCatalogDate(_ isoDate: String) {
    guard catalogDate != isoDate else { return }
    catalogDate = isoDate
    lastAction = "Date: \(isoDate)"
    notify()
  }

  public func toggleChip(_ label: String) {
    if selectedChips.contains(label) {
      selectedChips.remove(label)
      lastAction = "Deselected \(label)"
    } else {
      selectedChips.insert(label)
      lastAction = "Selected \(label)"
    }
    notify()
  }

  public func setSegment(_ index: Int) {
    let clamped = min(max(index, 0), 2)
    guard selectedSegment != clamped else { return }
    selectedSegment = clamped
    let names = ["All", "Active", "Pinned"]
    lastAction = "Filter: \(names[clamped])"
    notify()
  }

  public static let quantityRange = 1...10

  public func setQuantity(_ value: Int) {
    guard Self.quantityRange.contains(value), quantity != value else { return }
    quantity = value
    notify()
  }

  public func setSampleColor(_ color: UInt32) {
    guard sampleColor != color else { return }
    sampleColor = color
    notify()
  }

  public func setShowsTextStyles(_ expanded: Bool) {
    guard showsTextStyles != expanded else { return }
    showsTextStyles = expanded
    notify()
  }

  public func setDetails(_ value: String) {
    guard details != value else { return }
    details = value
    notify()
  }

  public func setEditingDetails(_ focused: Bool) {
    guard editingDetails != focused else { return }
    editingDetails = focused
    notify()
  }

  public func setNoteText(_ text: String) {
    guard noteText != text else { return }
    noteText = text
    notify()
  }

  public func setSecretTokenText(_ text: String) {
    guard secretTokenText != text else { return }
    secretTokenText = text
    notify()
  }

  public func submitQuickNote() {
    if let err = noteError {
      showToast(err)
      return
    }
    let trimmed = noteText.trimmingWhitespace()
    showToast(trimmed.isEmpty ? "Enter a note before submitting" : "Saved note: \(trimmed)")
  }

  public func presentSheet() {
    sheetPresentationToken += 1
    isSheetPresented = true
    lastAction = "Sheet opened"
    notify()
  }

  public func dismissSheet() {
    guard isSheetPresented else { return }
    isSheetPresented = false
    lastAction = "Sheet closed"
    notify()
  }

  public func presentAlert() {
    alertPresentationToken += 1
    isAlertPresented = true
    lastAction = "Alert opened"
    notify()
  }

  public func confirmAlert() {
    guard isAlertPresented else { return }
    isAlertPresented = false
    tapCount += 1
    showToast("Alert confirmed")
  }

  public func dismissAlert() {
    guard isAlertPresented else { return }
    isAlertPresented = false
    lastAction = "Alert dismissed"
    notify()
  }

  public func presentActionSheet() {
    actionSheetPresentationToken += 1
    isActionSheetPresented = true
    lastAction = "Action sheet opened"
    notify()
  }

  public func selectActionSheet(_ index: Int) {
    let choices = ["Duplicate", "Share", "Delete"]
    guard isActionSheetPresented, choices.indices.contains(index) else { return }
    isActionSheetPresented = false
    showToast("Action: \(choices[index])")
  }

  public func dismissActionSheet() {
    guard isActionSheetPresented else { return }
    isActionSheetPresented = false
    lastAction = "Action sheet cancelled"
    notify()
  }

  // MARK: - Flows: Validated Release Form & Queue

  public func setReleaseName(_ name: String) {
    guard releaseName != name else { return }
    releaseName = name
    notify()
  }

  public func setReleaseOwnerEmail(_ email: String) {
    guard releaseOwnerEmail != email else { return }
    releaseOwnerEmail = email
    notify()
  }

  public func setReleaseChannel(_ index: Int) {
    let channels = ["Production", "Beta", "Canary"]
    let clamped = min(max(index, 0), channels.count - 1)
    releaseChannelIndex = clamped
    isChannelSelectExpanded = false
    lastAction = "Channel: \(channels[clamped])"
    notify()
  }

  public func setChannelSelectExpanded(_ expanded: Bool) {
    guard isChannelSelectExpanded != expanded else { return }
    isChannelSelectExpanded = expanded
    notify()
  }

  public func setReleaseDate(_ isoDate: String) {
    guard releaseDate != isoDate else { return }
    releaseDate = isoDate
    lastAction = "Ship date: \(isoDate)"
    notify()
  }

  @discardableResult
  public func submitReleaseForm() -> Bool {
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

  public func setQueueState(_ state: UnifiedQueueState) {
    guard queueState != state else { return }
    queueState = state
    if state == .loaded && queueItems.isEmpty {
      queueItems = UnifiedGalleryModel.defaultQueueItems()
    }
    lastAction = "Queue state: \(state.label)"
    notify()
  }

  public func refreshQueue() {
    isQueueRefreshing = true
    refreshCount += 1
    if queueItems.isEmpty {
      queueItems = UnifiedGalleryModel.defaultQueueItems()
    }
    queueState = .loaded
    isQueueRefreshing = false
    showToast("Queue synced (#\(refreshCount))")
  }

  public func approveQueueItem(id: String) {
    guard let idx = queueItems.firstIndex(where: { $0.id == id }) else { return }
    queueItems[idx].status = "Approved"
    showToast("Approved \(queueItems[idx].title)")
  }

  public func archiveQueueItem(id: String) {
    guard let idx = queueItems.firstIndex(where: { $0.id == id }) else { return }
    let removed = queueItems.remove(at: idx)
    if queueItems.isEmpty {
      queueState = .empty
    }
    showToast("Archived \(removed.title)")
  }

  public func restoreSampleQueue() {
    queueItems = UnifiedGalleryModel.defaultQueueItems()
    queueState = .loaded
    showToast("Restored sample release queue")
  }

  // MARK: - Adaptive tab

  public func setAdaptiveDensity(_ index: Int) {
    let clamped = min(max(index, 0), 2)
    guard adaptiveDensityIndex != clamped else { return }
    adaptiveDensityIndex = clamped
    showToast("Adaptive min column: \(Int(adaptiveMinColumnWidth)) pt")
  }

  public func selectAdaptiveCard(_ index: Int, title: String) {
    selectedAdaptiveCardIndex = index
    showToast("Selected \(title)")
  }
}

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

/// Builds the complete 4-tab cross-platform DazzUIMobile gallery tree from `model`.
public func buildUnifiedGallery(_ model: UnifiedGalleryModel) -> DazzMobileNode {
  let themeSummary = "\(model.family.displayName) · \(model.isDark ? "Dark" : "Light") · \(model.variant.displayName)"

  return DazzMobileThemeScope(
    family: model.family,
    dark: model.isDark,
    variant: model.variant,
    iconPack: model.iconPack
  ) {
    DazzMobileTabs(
      selectedIndex: model.selectedTab,
      onSelect: { model.setTab($0) }
    ) {
      DazzMobileTab(id: "catalog", title: "Catalog", icon: .grid) {
        buildCatalogTab(model, themeSummary: themeSummary)
      }

      DazzMobileTab(id: "flows", title: "Flows", icon: .checklist) {
        buildFlowsTab(model)
      }

      DazzMobileTab(id: "adaptive", title: "Adaptive", icon: .sliders) {
        buildAdaptiveTab(model, themeSummary: themeSummary)
      }

      DazzMobileTab(id: "themes", title: "Themes", icon: .palette) {
        buildThemesTab(model, themeSummary: themeSummary)
      }
    }
  }
}

// MARK: - Tab 1: Catalog

private func buildCatalogTab(
  _ model: UnifiedGalleryModel,
  themeSummary: String
) -> DazzMobileNode {
  if let activePage = model.activeCatalogPage {
    return buildCatalogDetailPage(activePage, model: model, themeSummary: themeSummary)
  }

  let categories = ["Actions", "Selection", "Feedback & Ranges", "Inputs & Pickers", "Presentations", "Display"]
  let matchingPages = UnifiedCatalogPage.allCases.filter { page in
    matchesQuery(model.searchQuery, keywords: "\(page.title) \(page.category) \(page.subtitle) \(page.keywords)")
  }

  return DazzMobileNavigationPage(
    title: "Catalog",
    showBack: false,
    largeTitle: true,
    toastMessage: model.selectedTab == 0 ? model.toastMessage : nil,
    toastRevision: model.toastRevision
  ) {
    DazzMobileList(spacing: 14) {
      DazzMobileSearchField(
        query: model.searchQuery,
        placeholder: "Search components",
        onQueryChange: { model.setSearchQuery($0) }
      )

      DazzMobileCard(variant: .filled) {
        DazzMobileRow(spacing: 8) {
          DazzMobileIcon(.palette, size: 18, tone: .accent)
          DazzMobileText("DazzUI Mobile", role: .headline)
          DazzMobileSpacer()
          DazzMobileBadge(model.family.displayName, tone: .accent)
        }
        DazzMobileText(themeSummary, role: .subheadline)
        DazzMobileText(
          "Icons: \(model.iconPack.displayName) · \(model.lastAction)",
          role: .caption
        )
        DazzMobileRow(spacing: 8) {
          DazzMobileBadge("\(UnifiedCatalogPage.allCases.count) Modules", tone: .info)
          DazzMobileBadge("Taps: \(model.tapCount)", tone: .success)
        }
      }

      if matchingPages.isEmpty {
        DazzMobileSection(header: "No Results") {
          DazzMobileCard(variant: .outlined) {
            DazzMobileRow(spacing: 8) {
              DazzMobileIcon(.search, size: 18, tone: .neutral)
              DazzMobileText("No matching components", role: .headline)
            }
            DazzMobileText("Clear the query to browse all native component modules.", role: .subheadline)
            DazzMobileButton("Clear Search", role: .outlined) {
              model.setSearchQuery("")
            }
          }
        }
      } else {
        for category in categories {
          let entries = matchingPages.filter { $0.category == category }
          if !entries.isEmpty {
            DazzMobileSection(header: category) {
              for page in entries {
                DazzMobileListItem(
                  title: page.title,
                  subtitle: page.subtitle,
                  leadingIcon: page.icon,
                  trailingText: "Open",
                  onTap: { model.openCatalogPage(page) }
                )
              }
            }
          }
        }
      }
    }
  }
}

private func buildCatalogDetailPage(
  _ page: UnifiedCatalogPage,
  model: UnifiedGalleryModel,
  themeSummary: String
) -> DazzMobileNode {
  let enabled = !model.inspectorDisabled
  let chipNames = ["Native", "Themed", "Vectors", "Dynamic type", "Accessibility"]
  let segmentOptions = ["All", "Active", "Pinned"]
  let cadenceOptions = ["Immediate", "Hourly Digest", "Daily Summary"]
  let regionOptions = ["San Francisco", "London", "Tokyo", "Singapore"]

  return DazzMobileNavigationPage(
    title: page.title,
    showBack: true,
    onBack: { model.closeCatalogPage() },
    largeTitle: false,
    toastMessage: model.selectedTab == 0 ? model.toastMessage : nil,
    toastRevision: model.toastRevision
  ) {
    DazzMobileList(spacing: 14) {
      DazzMobileSection(
        header: "Interactive Inspector",
        footer: "Toggle control states and live icon pack without leaving this module."
      ) {
        DazzMobileSwitch("Disabled", isOn: model.inspectorDisabled) {
          model.setInspectorDisabled($0)
        }
        DazzMobileSwitch("Loading", isOn: model.inspectorLoading) {
          model.setInspectorLoading($0)
        }
        DazzMobileSegmented(
          options: ["Phosphor", "Lucide"],
          selectedIndex: model.iconPack == .lucide ? 1 : 0
        ) {
          model.setIconPack($0 == 1 ? .lucide : .phosphor)
        }
      }

      if model.inspectorLoading {
        DazzMobileSection(header: "Loading State") {
          DazzMobileProgress(value: nil, label: "Simulating native loading state...", tone: .accent)
        }
      }

      switch page {
      case .buttons:
        DazzMobileSection(
          header: "Button Roles",
          footer: "Taps: \(model.tapCount) · \(model.lastAction)"
        ) {
          DazzMobileFlow {
            DazzMobileButton("Filled +1", role: .filled, enabled: enabled) {
              model.recordButtonTap("Filled")
            }
            DazzMobileButton("Tonal", role: .tonal, enabled: enabled) {
              model.recordButtonTap("Tonal")
            }
            DazzMobileButton("Outlined", role: .outlined, enabled: enabled) {
              model.recordButtonTap("Outlined")
            }
            DazzMobileButton("Plain", role: .plain, enabled: enabled) {
              model.recordButtonTap("Plain")
            }
            DazzMobileButton("Reset", role: .destructive, enabled: enabled) {
              model.resetCounter()
            }
          }
        }

      case .actions:
        DazzMobileSection(header: "Actions", footer: model.lastAction) {
          let items = ["Pin", "Duplicate", "Archive"]
          DazzMobileActionMenu("Choose action", items: items, enabled: enabled) { index in
            model.showToast("Menu: \(items[index])")
          }
          DazzMobileActionMenu("Long press for actions", items: items, contextual: true, enabled: enabled) { index in
            model.showToast("Context: \(items[index])")
          }
        }
        DazzMobileSection(header: "Links & Share", footer: "github.com/dazzlabs/dazzui") {
          let url = "https://github.com/dazzlabs/dazzui"
          DazzMobileWebLink("Open DazzUI", url: url, enabled: enabled)
          DazzMobileWebLink("Share DazzUI", url: url, share: true, enabled: enabled)
        }

      case .adjustments:
        DazzMobileSection(header: "Stepper") {
          DazzMobileStepper("Quantity", value: model.quantity, in: UnifiedGalleryModel.quantityRange,
            enabled: enabled, onChange: model.setQuantity)
        }
        DazzMobileSection(header: "Color Picker", footer: "This sample leaves your theme unchanged.") {
          DazzMobileColorPicker("Sample", color: model.sampleColor, enabled: enabled, onChange: model.setSampleColor)
        }

      case .disclosure:
        DazzMobileSection(header: "Typography") {
          DazzMobileDisclosure("Text styles", expanded: model.showsTextStyles, enabled: enabled,
            onChange: model.setShowsTextStyles) {
            DazzMobileText("Title", role: .title)
            DazzMobileText("Headline", role: .headline)
            DazzMobileText("Subheadline", role: .subheadline)
            DazzMobileText("Body", role: .body)
            DazzMobileText("Caption", role: .caption)
          }
        }

      case .selection:
        DazzMobileSection(header: "Switches & Checkbox") {
          DazzMobileSwitch("Notifications", isOn: model.notificationsEnabled, enabled: enabled) {
            model.setNotifications($0)
          }
          DazzMobileSwitch("Auto-Sync", isOn: model.autoSyncEnabled, enabled: enabled) {
            model.setAutoSync($0)
          }
          DazzMobileCheckbox("Use native platform controls", isChecked: model.useNativeControls, enabled: enabled) {
            model.setUseNativeControls($0)
          }
        }

        DazzMobileSection(header: "Radio Group") {
          DazzMobileRadioGroup(
            "Delivery Cadence",
            options: cadenceOptions,
            selectedIndex: model.selectedRadioIndex,
            enabled: enabled
          ) {
            model.setRadioIndex($0)
          }
        }

      case .sliderProgress:
        DazzMobileSection(header: "Slider & Determinate Progress") {
          DazzMobileSlider(
            value: model.volume,
            range: 0...1,
            label: "Volume (\(Int(model.volume * 100))%)",
            enabled: enabled
          ) {
            model.setVolume($0)
          }
          DazzMobileProgress(
            value: model.volume,
            total: 1.0,
            label: "Completion \(Int(model.volume * 100))%",
            style: .linear,
            tone: .accent
          )
        }

        DazzMobileSection(header: "Gauge") {
          DazzMobileProgress(value: model.volume, total: 1,
            label: "Volume \(Int(model.volume * 100))%", style: .circular, tone: .accent)
        }

        DazzMobileSection(header: "Indeterminate Spinner") {
          DazzMobileProgress(
            value: nil,
            label: "Syncing native token state...",
            tone: .info
          )
        }

      case .segmentedChips:
        DazzMobileSection(header: "Segmented & Filter Chips") {
          DazzMobileSegmented(
            options: segmentOptions,
            selectedIndex: model.selectedSegment
          ) {
            model.setSegment($0)
          }
          DazzMobileFlow {
            for chipLabel in chipNames {
              DazzMobileChip(
                chipLabel,
                selected: model.selectedChips.contains(chipLabel),
                enabled: enabled,
                icon: model.selectedChips.contains(chipLabel) ? .check : nil
              ) {
                model.toggleChip(chipLabel)
              }
            }
          }
        }

      case .selectDate:
        DazzMobileSection(header: "Select & Date Picker") {
          DazzMobileSelect(
            label: "Target Region",
            options: regionOptions,
            selectedIndex: model.selectedRegionIndex,
            enabled: enabled,
            isExpanded: model.isRegionSelectExpanded,
            onExpandedChange: { model.setRegionSelectExpanded($0) }
          ) {
            model.setRegionIndex($0)
          }
          DazzMobileDatePicker(
            label: "Target Date",
            isoDate: model.catalogDate,
            enabled: enabled
          ) {
            model.setCatalogDate($0)
          }
        }

      case .textInput:
        DazzMobileSection(header: "Multiline Notes") {
          DazzMobileTextEditor(
            "Details", value: model.details, enabled: enabled,
            onFocusChange: { model.setEditingDetails($0) }
          ) { model.setDetails($0) }
          DazzMobileText(
            "\(model.editingDetails ? "Editing" : "Notes") · \(model.details.count) characters",
            role: .caption
          )
        }
        DazzMobileSection(header: "Validated Text Input") {
          DazzMobileTextInput(
            "Quick Note",
            value: model.noteText,
            placeholder: "Write at least 4 characters...",
            errorText: model.noteError,
            supportingText: "Press return to trigger the native submit action.",
            enabled: enabled,
            submitAction: .done,
            onSubmit: { model.submitQuickNote() }
          ) {
            model.setNoteText($0)
          }
          DazzMobileTextInput(
            "Access Token",
            value: model.secretTokenText,
            placeholder: "Optional secret token",
            isSecure: true,
            supportingText: "Masked natively by SwiftUI, Material 3, or ArkUI.",
            enabled: enabled,
            submitAction: .send,
            onSubmit: { model.showToast("Token submitted") }
          ) {
            model.setSecretTokenText($0)
          }
          DazzMobileButton("Submit Note", role: .filled, enabled: enabled) {
            model.submitQuickNote()
          }
        }

      case .presentations:
        DazzMobileSection(header: "Popover") {
          DazzMobileInfoPopover("Show tip", message: "Tap outside this tip to dismiss it.", enabled: enabled)
        }
        DazzMobileSection(header: "Native Modals") {
          DazzMobileFlow {
            DazzMobileButton("Open Sheet", role: .filled, enabled: enabled) {
              model.presentSheet()
            }
            DazzMobileButton("Open Alert", role: .tonal, enabled: enabled) {
              model.presentAlert()
            }
            DazzMobileButton("Action Sheet", role: .outlined, enabled: enabled) {
              model.presentActionSheet()
            }
          }
        }
      }

      DazzMobileSheet(
        isPresented: model.isSheetPresented,
        presentationToken: model.sheetPresentationToken,
        title: "Unified Native Sheet",
        detent: .medium,
        onDismiss: { model.dismissSheet() }
      ) {
        DazzMobileText(
          "Rendered by the host OS native sheet with live ds tokens.",
          role: .body
        )
        DazzMobileText("Active theme: \(themeSummary)", role: .subheadline, tone: .accent)
        DazzMobileButton("Close Sheet", role: .filled) {
          model.dismissSheet()
        }
      }

      DazzMobileAlert(
        isPresented: model.isAlertPresented,
        presentationToken: model.alertPresentationToken,
        title: "Confirm Native Action",
        message: "This dialog is presented directly by SwiftUI, Jetpack Compose Material 3, or ArkUI.",
        confirmLabel: "Confirm",
        dismissLabel: "Cancel",
        onConfirm: { model.confirmAlert() },
        onDismiss: { model.dismissAlert() }
      )

      DazzMobileActionSheet(
        isPresented: model.isActionSheetPresented,
        presentationToken: model.actionSheetPresentationToken,
        title: "Choose Action",
        message: "Select an action rendered by the host platform.",
        items: ["Duplicate", "Share", "Delete"],
        destructiveIndex: 2,
        cancelLabel: "Cancel",
        onSelect: { model.selectActionSheet($0) },
        onDismiss: { model.dismissActionSheet() }
      )
    }
  }
}

// MARK: - Tab 2: Flows

private func buildFlowsTab(_ model: UnifiedGalleryModel) -> DazzMobileNode {
  let channels = ["Production", "Beta", "Canary"]
  let queueStates = UnifiedQueueState.allCases.map(\.label)

  return DazzMobileNavigationPage(
    title: "Flows",
    showBack: false,
    largeTitle: true,
    toastMessage: model.selectedTab == 1 ? model.toastMessage : nil,
    toastRevision: model.toastRevision
  ) {
    DazzMobilePullToRefresh(
      isRefreshing: model.isQueueRefreshing,
      onRefresh: { model.refreshQueue() }
    ) {
      DazzMobileList(spacing: 14) {
        DazzMobileSection(
          header: "Validated Release Form",
          footer: "Submit validates inline errors and fires a native toast or snackbar."
        ) {
          DazzMobileTextInput(
            "Release Name",
            value: model.releaseName,
            placeholder: "e.g. v2.6.0",
            errorText: model.releaseNameError,
            supportingText: "Use semantic release format (min 3 chars).",
            submitAction: .next
          ) {
            model.setReleaseName($0)
          }

          DazzMobileTextInput(
            "Owner Email",
            value: model.releaseOwnerEmail,
            placeholder: "release@dazzlabs.dev",
            errorText: model.releaseEmailError,
            supportingText: "Status alerts will be delivered here.",
            submitAction: .send,
            onSubmit: { _ = model.submitReleaseForm() }
          ) {
            model.setReleaseOwnerEmail($0)
          }

          DazzMobileSelect(
            label: "Release Channel",
            options: channels,
            selectedIndex: model.releaseChannelIndex,
            isExpanded: model.isChannelSelectExpanded,
            onExpandedChange: { model.setChannelSelectExpanded($0) }
          ) {
            model.setReleaseChannel($0)
          }

          DazzMobileDatePicker(
            label: "Ship Date",
            isoDate: model.releaseDate
          ) {
            model.setReleaseDate($0)
          }

          DazzMobileButton("Schedule Release", role: .filled) {
            _ = model.submitReleaseForm()
          }
        }

        DazzMobileSection(
          header: "Interactive Queue",
          footer: "Pull down to refresh or swipe rows to Approve / Archive."
        ) {
          DazzMobileSegmented(
            options: queueStates,
            selectedIndex: model.queueState.rawValue
          ) { idx in
            if let next = UnifiedQueueState(rawValue: idx) {
              model.setQueueState(next)
            }
          }

          switch model.queueState {
          case .loaded:
            if model.queueItems.isEmpty {
              DazzMobileCard(variant: .outlined) {
                DazzMobileText("No queued items", role: .headline)
                DazzMobileButton("Restore Sample Queue", role: .outlined) {
                  model.restoreSampleQueue()
                }
              }
            } else {
              for item in model.queueItems {
                DazzMobileSwipeRow(
                  startLabel: "Approve",
                  endLabel: "Archive",
                  onStart: { model.approveQueueItem(id: item.id) },
                  onEnd: { model.archiveQueueItem(id: item.id) }
                ) {
                  DazzMobileListItem(
                    title: item.title,
                    subtitle: item.subtitle,
                    leadingIcon: item.status == "Approved" ? .checkCircle : .sync,
                    trailingBadge: item.status
                  )
                }
              }
            }

          case .loading:
            DazzMobileProgress(value: nil, label: "Loading release queue...", tone: .accent)

          case .empty:
            DazzMobileCard(variant: .filled) {
              DazzMobileRow(spacing: 8) {
                DazzMobileIcon(.folder, size: 18, tone: .neutral)
                DazzMobileText("Queue is clear", role: .headline)
              }
              DazzMobileText("Schedule a release above or restore the sample items.", role: .subheadline)
              DazzMobileButton("Restore Sample Items", role: .tonal) {
                model.restoreSampleQueue()
              }
            }

          case .error:
            DazzMobileCard(variant: .outlined) {
              DazzMobileRow(spacing: 8) {
                DazzMobileIcon(.danger, size: 18, tone: .danger)
                DazzMobileText("Queue sync failed", role: .headline, tone: .danger)
              }
              DazzMobileText("The release service timed out. Pull to refresh or retry.", role: .subheadline)
              DazzMobileButton("Retry Sync", role: .filled) {
                model.refreshQueue()
              }
            }
          }
        }
      }
    }
  }
}

// MARK: - Tab 3: Adaptive

private struct AdaptiveShowcaseCard {
  let title: String
  let detail: String
  let role: String
  let icon: DazzMobileIconName
  let tone: DazzMobileTone
}

private func buildAdaptiveTab(
  _ model: UnifiedGalleryModel,
  themeSummary: String
) -> DazzMobileNode {
  let scheme = model.family.materialColorScheme(isDark: model.isDark, variant: model.variant)
  let cards: [AdaptiveShowcaseCard] = [
    AdaptiveShowcaseCard(title: "Primary", detail: "Action fill & active selection", role: "Accent", icon: .palette, tone: .accent),
    AdaptiveShowcaseCard(title: "Surfaces", detail: "Paper, cell & container hierarchy", role: "Neutral", icon: .folder, tone: .neutral),
    AdaptiveShowcaseCard(title: "Confirm", detail: "Positive completion & checks", role: "Success", icon: .checkCircle, tone: .success),
    AdaptiveShowcaseCard(title: "Notice", detail: "Informational hints & metadata", role: "Info", icon: .info, tone: .info),
    AdaptiveShowcaseCard(title: "Caution", detail: "Attention states & throttles", role: "Warning", icon: .warning, tone: .warning),
    AdaptiveShowcaseCard(title: "Critical", detail: "Validation errors & destructive", role: "Danger", icon: .danger, tone: .danger),
  ]

  let cardAccents: [UInt32] = [
    scheme.primary,
    scheme.secondary,
    scheme.primaryContainer,
    scheme.tertiary,
    scheme.tertiaryContainer,
    scheme.error,
  ]

  return DazzMobileNavigationPage(
    title: "Adaptive",
    showBack: false,
    largeTitle: true,
    toastMessage: model.selectedTab == 2 ? model.toastMessage : nil,
    toastRevision: model.toastRevision
  ) {
    DazzMobileColumn(spacing: 12) {
      DazzMobileCard(variant: .filled) {
        DazzMobileRow(spacing: 8) {
          DazzMobileText("Column Density", role: .headline)
          DazzMobileSpacer()
          DazzMobileBadge("\(Int(model.adaptiveMinColumnWidth)) pt", tone: .accent)
        }
        DazzMobileSegmented(
          options: ["120", "160", "220"],
          selectedIndex: model.adaptiveDensityIndex
        ) {
          model.setAdaptiveDensity($0)
        }
        DazzMobileText(themeSummary, role: .caption)
        statusBadges()
      }

      DazzMobileAdaptiveGrid(
        minColumnWidth: model.adaptiveMinColumnWidth,
        spacing: 12
      ) {
        for (index, item) in cards.enumerated() {
          let isSelected = index == model.selectedAdaptiveCardIndex
          DazzMobileCard(
            variant: .outlined,
            selected: isSelected,
            accentColor: cardAccents[index],
            onTap: { model.selectAdaptiveCard(index, title: item.title) }
          ) {
            DazzMobileRow(spacing: 6) {
              DazzMobileIcon(item.icon, size: 16, tone: item.tone)
              DazzMobileText(item.title, role: .headline, maxLines: 1)
            }
            DazzMobileText(item.detail, role: .caption, maxLines: 2)
            DazzMobileBadge(item.role, tone: item.tone)
          }
        }
      }
    }
  }
}

// MARK: - Tab 4: Themes

private func buildThemesTab(
  _ model: UnifiedGalleryModel,
  themeSummary: String
) -> DazzMobileNode {
  DazzMobileNavigationPage(
    title: "Themes",
    showBack: false,
    largeTitle: true,
    toastMessage: model.selectedTab == 3 ? model.toastMessage : nil,
    toastRevision: model.toastRevision
  ) {
    DazzMobileList(spacing: 14) {
      DazzMobileSection(header: "Appearance") {
        DazzMobileSegmented(
          options: ["Light", "Dark"],
          selectedIndex: model.isDark ? 1 : 0
        ) {
          model.setDark($0 == 1)
        }
      }

      DazzMobileSection(
        header: "Variant",
        footer: model.variant == .tinted
          ? "Tinted preserves each family's surface washes and ink ladder."
          : "Minimal keeps neutral surfaces while keeping each family's accent."
      ) {
        DazzMobileSegmented(
          options: ["Tinted", "Minimal"],
          selectedIndex: model.variant == .minimal ? 1 : 0
        ) {
          model.setVariant($0 == 1 ? .minimal : .tinted)
        }
      }

      DazzMobileSection(header: "Icon Pack") {
        DazzMobileSegmented(
          options: ["Phosphor", "Lucide"],
          selectedIndex: model.iconPack == .lucide ? 1 : 0
        ) {
          model.setIconPack($0 == 1 ? .lucide : .phosphor)
        }
      }

      DazzMobileSection(header: "Drawn Theme Families") {
        DazzMobileGrid(columns: 2, spacing: 10) {
          for candidate in ThemeFamily.drawn {
            let isSelected = candidate == model.family
            let accentArgb = candidate.materialColorScheme(
              isDark: model.isDark,
              variant: model.variant
            ).primary
            DazzMobileCard(
              variant: .outlined,
              selected: isSelected,
              accentColor: accentArgb,
              onTap: { model.setFamily(candidate) }
            ) {
              DazzMobileRow(spacing: 6) {
                DazzMobileIcon(
                  isSelected ? .checkCircle : .palette,
                  size: 16,
                  tone: isSelected ? .accent : .neutral
                )
                DazzMobileText(candidate.displayName, role: .headline, maxLines: 1)
              }
              DazzMobileText(
                isSelected ? "Active" : "Tap to apply",
                role: .caption,
                tone: isSelected ? .accent : .neutral
              )
            }
          }
        }
      }

      DazzMobileSection(header: "Active Theme Summary") {
        DazzMobileCard(variant: .filled) {
          DazzMobileText(themeSummary, role: .headline)
          DazzMobileText(
            "Icon pack: \(model.iconPack.displayName)",
            role: .subheadline
          )
          statusBadges()
        }
      }
    }
  }
}

private func statusBadges() -> DazzMobileNode {
  DazzMobileFlow(horizontalSpacing: 6, verticalSpacing: 6) {
    DazzMobileBadge("Accent", tone: .accent)
    DazzMobileBadge("Info", tone: .info)
    DazzMobileBadge("Success", tone: .success)
    DazzMobileBadge("Warning", tone: .warning)
    DazzMobileBadge("Danger", tone: .danger)
  }
}
