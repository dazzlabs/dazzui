import DazzUIMobile

/// Shared cross-platform state model for the DazzUIMobile unified gallery.
/// Compiled verbatim on iOS (SwiftUI), Android (Jetpack Compose Material 3),
/// and HarmonyOS (ArkUI) with zero platform conditionals or SwiftUI imports.
public final class UnifiedGalleryModel {
  public var selectedTab: Int = 0
  public var family: ThemeFamily = .lime
  public var isDark: Bool = false
  public var variant: ThemeVariant = .tinted
  public var iconPack: DazzMobileIconPack = .phosphor

  public var searchQuery: String = ""
  public var tapCount: Int = 0
  public var lastAction: String = "Ready"
  public var notificationsEnabled: Bool = true
  public var autoSyncEnabled: Bool = false
  public var volume: Double = 0.65
  public var useNativeControls: Bool = true
  public var selectedChips: Set<String> = ["Native", "Themed"]
  public var selectedSegment: Int = 0
  public var noteText: String = ""

  public var isSheetPresented: Bool = false
  public var sheetPresentationToken: Int = 0
  public var isAlertPresented: Bool = false
  public var alertPresentationToken: Int = 0
  public var isActionSheetPresented: Bool = false
  public var actionSheetPresentationToken: Int = 0

  /// Invoked after every state change so the host renderer can re-render.
  public var onChange: (() -> Void)?

  public init() {}

  private func notify() {
    onChange?()
  }

  public func setTab(_ index: Int) {
    let clamped = min(max(index, 0), 1)
    guard selectedTab != clamped else { return }
    selectedTab = clamped
    notify()
  }

  public func setFamily(_ next: ThemeFamily) {
    guard family != next else { return }
    family = next
    lastAction = "Theme: \(next.displayName)"
    notify()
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
    lastAction = "\(label) (\(tapCount))"
    notify()
  }

  public func resetCounter() {
    tapCount = 0
    lastAction = "Counter reset"
    notify()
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

  public func setNoteText(_ text: String) {
    guard noteText != text else { return }
    noteText = text
    notify()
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
    isAlertPresented = false
    tapCount += 1
    lastAction = "Alert confirmed"
    notify()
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
    isActionSheetPresented = false
    let choices = ["Duplicate", "Share", "Delete"]
    let chosen = (index >= 0 && index < choices.count) ? choices[index] : "Item \(index)"
    lastAction = "Action: \(chosen)"
    notify()
  }

  public func dismissActionSheet() {
    guard isActionSheetPresented else { return }
    isActionSheetPresented = false
    lastAction = "Action sheet cancelled"
    notify()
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

/// Builds the complete cross-platform DazzUIMobile gallery tree from `model`.
public func buildUnifiedGallery(_ model: UnifiedGalleryModel) -> DazzMobileNode {
  let themeSummary = "\(model.family.displayName) · \(model.isDark ? "Dark" : "Light") · \(model.variant.displayName)"
  let chipNames = ["Native", "Themed", "Vectors"]
  let segmentOptions = ["All", "Active", "Pinned"]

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
      DazzMobileTab(id: "components", title: "Components", icon: .grid) {
        DazzMobileScreen(title: "Components") {
          DazzMobileList(spacing: 14) {
            DazzMobileSearchField(
              query: model.searchQuery,
              placeholder: "Filter controls",
              onQueryChange: { model.setSearchQuery($0) }
            )

            DazzMobileCard(variant: .filled) {
              DazzMobileRow(spacing: 8) {
                DazzMobileIcon(.palette, size: 18, tone: .accent)
                DazzMobileText("DazzUI Mobile", role: .headline)
                DazzMobileSpacer()
                DazzMobileBadge("\(model.tapCount)", tone: .accent)
              }
              DazzMobileText(themeSummary, role: .subheadline)
              DazzMobileText(
                "Icons: \(model.iconPack.displayName) · \(model.lastAction)",
                role: .caption
              )
            }

            if matchesQuery(model.searchQuery, keywords: "buttons actions filled tonal outlined plain destructive counter") {
              DazzMobileSection(
                header: "Buttons",
                footer: "Taps: \(model.tapCount) · \(model.lastAction)"
              ) {
                DazzMobileRow(spacing: 8) {
                  DazzMobileButton("Filled +1", role: .filled) {
                    model.recordButtonTap("Filled")
                  }
                  DazzMobileButton("Tonal", role: .tonal) {
                    model.recordButtonTap("Tonal")
                  }
                  DazzMobileButton("Outlined", role: .outlined) {
                    model.recordButtonTap("Outlined")
                  }
                }
                DazzMobileRow(spacing: 8) {
                  DazzMobileButton("Plain", role: .plain) {
                    model.recordButtonTap("Plain")
                  }
                  DazzMobileButton("Reset", role: .destructive) {
                    model.resetCounter()
                  }
                }
              }
            }

            if matchesQuery(model.searchQuery, keywords: "switches toggle notifications auto sync checkbox selection") {
              DazzMobileSection(header: "Toggles & Checkbox") {
                DazzMobileSwitch("Notifications", isOn: model.notificationsEnabled) {
                  model.setNotifications($0)
                }
                DazzMobileSwitch("Auto-Sync", isOn: model.autoSyncEnabled) {
                  model.setAutoSync($0)
                }
                DazzMobileCheckbox("Use native platform controls", isChecked: model.useNativeControls) {
                  model.setUseNativeControls($0)
                }
              }
            }

            if matchesQuery(model.searchQuery, keywords: "slider volume progress bar input") {
              DazzMobileSection(header: "Slider & Progress") {
                DazzMobileSlider(
                  "Volume (\(Int(model.volume * 100))%)",
                  value: model.volume,
                  min: 0,
                  max: 1
                ) {
                  model.setVolume($0)
                }
                DazzMobileProgress(
                  value: model.volume,
                  total: 1.0,
                  style: .linear,
                  tone: .accent
                )
              }
            }

            if matchesQuery(model.searchQuery, keywords: "chips filter segmented control picker") {
              DazzMobileSection(header: "Segmented & Chips") {
                DazzMobileSegmented(
                  options: segmentOptions,
                  selectedIndex: model.selectedSegment
                ) {
                  model.setSegment($0)
                }
                DazzMobileRow(spacing: 8) {
                  for chipLabel in chipNames {
                    DazzMobileChip(
                      chipLabel,
                      selected: model.selectedChips.contains(chipLabel),
                      icon: model.selectedChips.contains(chipLabel) ? .check : nil
                    ) {
                      model.toggleChip(chipLabel)
                    }
                  }
                }
              }
            }

            if matchesQuery(model.searchQuery, keywords: "text field note input") {
              DazzMobileSection(header: "Text Input") {
                DazzMobileTextField(
                  "Quick Note",
                  value: model.noteText,
                  placeholder: "Write a short note..."
                ) {
                  model.setNoteText($0)
                }
              }
            }

            if matchesQuery(model.searchQuery, keywords: "list items tokens icons rows") {
              DazzMobileSection(header: "List Items") {
                DazzMobileListItem(
                  title: "Design Tokens",
                  subtitle: "Generated from ds for iOS, Android & HarmonyOS",
                  leadingIcon: .palette,
                  trailingText: model.family.displayName
                )
                DazzMobileDivider()
                DazzMobileListItem(
                  title: "Vector Icons",
                  subtitle: "Zero SF Symbols — live Phosphor & Lucide switching",
                  leadingIcon: .star,
                  trailingText: model.iconPack.displayName
                )
              }
            }

            if matchesQuery(model.searchQuery, keywords: "presentations sheet alert dialog action sheet modal") {
              DazzMobileSection(header: "Presentations") {
                DazzMobileRow(spacing: 8) {
                  DazzMobileButton("Open Sheet", role: .filled) {
                    model.presentSheet()
                  }
                  DazzMobileButton("Open Alert", role: .tonal) {
                    model.presentAlert()
                  }
                }
                DazzMobileRow(spacing: 8) {
                  DazzMobileButton("Action Sheet", role: .outlined) {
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

      DazzMobileTab(id: "themes", title: "Themes", icon: .palette) {
        DazzMobileScreen(title: "Themes") {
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
                DazzMobileRow(spacing: 8) {
                  DazzMobileBadge("Accent", tone: .accent)
                  DazzMobileBadge("Info", tone: .info)
                  DazzMobileBadge("Success", tone: .success)
                  DazzMobileBadge("Danger", tone: .danger)
                }
              }
            }
          }
        }
      }
    }
  }
}
