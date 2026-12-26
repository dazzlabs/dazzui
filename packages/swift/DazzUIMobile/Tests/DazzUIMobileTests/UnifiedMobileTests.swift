import XCTest
@testable import DazzUIMobile
#if canImport(SwiftUI)
import SwiftUI
#endif

final class UnifiedMobileTests: XCTestCase {
  func testMenuAndStepperRejectInvalidChanges() {
    var received: [Int] = []
    for enabled in [false, true] {
      let menu = DazzMobileActionMenu("Edit", items: ["Pin", "Archive"], enabled: enabled) { received.append($0) }
      let stepper = DazzMobileStepper("Count", value: 20, in: 1...4, enabled: enabled) { received.append($0) }
      guard case .actionMenu(_, _, _, _, let select) = menu,
            case .stepper(_, let value, _, _, let change) = stepper else { return XCTFail() }
      XCTAssertEqual(value, 4)
      for index in [-1, 1, 2] { select(index) }
      for next in [0, 3, 4, 5] { change(next) }
    }
    XCTAssertEqual(received, [1, 3])
  }

  func testColorAndDisclosureRespectDisabledState() {
    var colors: [UInt32] = []
    var expansion: [Bool] = []
    for enabled in [false, true] {
      let picker = DazzMobileColorPicker("Sample", color: 0x102030, enabled: enabled) { colors.append($0) }
      let disclosure = DazzMobileDisclosure("Type", expanded: false, enabled: enabled,
        onChange: { expansion.append($0) }) { DazzMobileText("Body") }
      guard case .colorPicker(_, let color, _, let pick) = picker,
            case .disclosure(_, _, _, let expand, _) = disclosure else { return XCTFail() }
      XCTAssertEqual(color, 0xFF102030)
      pick(0x10102030)
      pick(0xAA112233)
      expand(false)
      expand(true)
    }
    XCTAssertEqual(colors, [0xFF112233])
    XCTAssertEqual(expansion, [true])
  }

  func testFlowKeepsOrderAndClampsSpacing() {
    let flow = DazzMobileFlow(horizontalSpacing: -4, verticalSpacing: 6) {
      DazzMobileText("First")
      DazzMobileText("Second")
    }
    let flattened = flow.flattenedNodes()
    guard case .flow(let horizontal, let vertical, _) = flow, flattened.count == 3,
          case .text(let first, _, _, _) = flattened[1],
          case .text(let last, _, _, _) = flattened[2] else {
      return XCTFail("Missing flow or child")
    }
    XCTAssertEqual(horizontal, 0)
    XCTAssertEqual(vertical, 6)
    XCTAssertEqual([first, last], ["First", "Second"])
  }

  #if canImport(SwiftUI)
  @MainActor
  func testFlowWrapsOnlyWhenNeeded() async throws {
    func height(_ width: CGFloat) throws -> Int {
      let content = MobileFlowLayout(horizontal: 6, vertical: 4) {
        Color.red.frame(width: 40, height: 10)
        Color.blue.frame(width: 40, height: 15)
      }.frame(width: width)
      return try XCTUnwrap(ImageRenderer(content: content).cgImage).height
    }
    XCTAssertEqual(try height(86), 15)
    XCTAssertEqual(try height(85), 29)
  }
  #endif

  func testDisabledChoicesAndSliderBounds() {
    let disabled = MobilePickerSelection(count: 2, selected: -1, enabled: false) { _ in XCTFail() }
    XCTAssertEqual(disabled.index, 0)
    disabled.select(1)
    let empty = MobilePickerSelection(count: 0, selected: 0) { _ in XCTFail() }
    XCTAssertNil(empty.index)
    empty.select(0)
    let collapsed = MobileSliderScale(value: 5, min: 10, max: 10, steps: 2, enabled: true) { _ in XCTFail() }
    XCTAssertFalse(collapsed.enabled)
    XCTAssertEqual(collapsed.value, 10)
    collapsed.change(11)
    var values: [Double] = []
    let scale = MobileSliderScale(value: 10, min: 10, max: 20, steps: 2, enabled: true) {
      values.append($0)
    }
    for next in [Double.nan, 0, 14.999, 25] { scale.change(next) }
    XCTAssertEqual(values, [15, 20])
  }

  func testDSLTreeBuildsAndFlattensAllSemanticNodes() {
    var tapped = false
    var switched = false
    var checked = false
    var sliderVal = 0.25
    var textVal = ""
    var submitted = false
    var queryVal = ""
    var selectedSegment = 0
    var selectedRadio = 0
    var selectedMenu = 0
    var selectedDate = "2026-06-15"
    var refreshed = false
    var swipeStart = false
    var swipeEnd = false
    var wentBack = false
    var selectedTab = 0

    let tree = DazzMobileThemeScope(
      family: .cobalt,
      dark: true,
      variant: .minimal,
      iconPack: .lucide
    ) {
      DazzMobileTabs(selectedIndex: selectedTab, onSelect: { selectedTab = $0 }) {
        DazzMobileTab(id: "main", title: "Main", icon: .grid) {
          DazzMobileNavigationPage(
            title: "Main",
            showBack: true,
            onBack: { wentBack = true },
            largeTitle: false,
            toastMessage: "Saved",
            toastRevision: 2
          ) {
            DazzMobilePullToRefresh(isRefreshing: false, onRefresh: { refreshed = true }) {
              DazzMobileList {
                DazzMobileSearchField(query: queryVal, onQueryChange: { queryVal = $0 })
                DazzMobileSection(header: "Controls") {
                  DazzMobileButton("Tap", role: .filled) { tapped = true }
                  DazzMobileSwitch("Alerts", isOn: switched) { switched = $0 }
                  DazzMobileCheckbox("Agree", isChecked: checked) { checked = $0 }
                  DazzMobileRadioGroup("Cadence", options: ["Fast", "Slow"], selectedIndex: selectedRadio) {
                    selectedRadio = $0
                  }
                  DazzMobileSlider(value: sliderVal, range: 0...1, label: "Level") { sliderVal = $0 }
                  DazzMobileTextInput(
                    "Note",
                    value: textVal,
                    placeholder: "Enter note",
                    errorText: "Required",
                    supportingText: "Min 4 chars",
                    submitAction: .send,
                    onSubmit: { submitted = true }
                  ) {
                    textVal = $0
                  }
                  DazzMobileSelect(
                    label: "Channel",
                    options: ["Production", "Beta"],
                    selectedIndex: selectedMenu
                  ) {
                    selectedMenu = $0
                  }
                  DazzMobileDatePicker(label: "Ship Date", isoDate: selectedDate) {
                    selectedDate = $0
                  }
                  DazzMobileSegmented(options: ["A", "B"], selectedIndex: selectedSegment) {
                    selectedSegment = $0
                  }
                  DazzMobileChip("Filter", selected: true, icon: .check) {}
                  DazzMobileBadge("New", tone: .accent)
                  DazzMobileProgress(value: 0.5, label: "Uploading")
                  DazzMobileProgress(value: nil, label: "Syncing")
                  DazzMobileSwipeRow(
                    startLabel: "Approve",
                    endLabel: "Archive",
                    onStart: { swipeStart = true },
                    onEnd: { swipeEnd = true }
                  ) {
                    DazzMobileListItem(title: "Row", subtitle: "Detail", leadingIcon: .star)
                  }
                  DazzMobileDivider()
                }
                DazzMobileGrid(columns: 2) {
                  DazzMobileCard(selected: true) {
                    DazzMobileText("Card", role: .headline)
                  }
                }
                DazzMobileAdaptiveGrid(minColumnWidth: 160, spacing: 12) {
                  DazzMobileCard(variant: .filled) {
                    DazzMobileText("Adaptive", role: .headline)
                  }
                }
                DazzMobileSheet(isPresented: false, onDismiss: {}) {
                  DazzMobileText("Sheet body")
                }
                DazzMobileAlert(
                  isPresented: false,
                  title: "Alert",
                  message: "Message",
                  onConfirm: {},
                  onDismiss: {}
                )
                DazzMobileActionSheet(
                  isPresented: false,
                  title: "Actions",
                  items: ["One", "Two"],
                  onSelect: { _ in },
                  onDismiss: {}
                )
              }
            }
          }
        }
      }
    }

    let nodes = tree.flattenedNodes()
    XCTAssertGreaterThanOrEqual(nodes.count, 30)

    if case .themeScope(let family, let dark, let variant, let pack, _) = tree {
      XCTAssertEqual(family, .cobalt)
      XCTAssertTrue(dark)
      XCTAssertEqual(variant, .minimal)
      XCTAssertEqual(pack, .lucide)
    } else {
      XCTFail("Expected root node to be .themeScope")
    }

    var foundAdaptiveGrid = false
    var foundLinearProgress = false
    var foundSpinnerProgress = false

    // Trigger handlers discovered in the tree to prove callbacks are wired cleanly.
    for node in nodes {
      switch node {
      case .screen(_, let showBack, let onBack, let largeTitle, let toastMessage, let toastRevision, _):
        XCTAssertTrue(showBack)
        XCTAssertFalse(largeTitle)
        XCTAssertEqual(toastMessage, "Saved")
        XCTAssertEqual(toastRevision, 2)
        onBack?()
      case .button(_, _, _, let onTap): onTap()
      case .toggleSwitch(_, _, _, let onChange): onChange(true)
      case .checkbox(_, _, _, let onChange): onChange(true)
      case .radioGroup(_, _, _, _, let onSelect): onSelect(1)
      case .slider(_, _, _, _, _, _, let onChange): onChange(0.8)
      case .textField(_, _, _, _, let err, let sup, _, let action, let onChange, let onSubmit):
        XCTAssertEqual(err, "Required")
        XCTAssertEqual(sup, "Min 4 chars")
        XCTAssertEqual(action, .send)
        onChange("Hello")
        onSubmit?()
      case .select(_, _, _, _, _, _, let onSelect): onSelect(1)
      case .datePicker(_, _, _, _, let onChange): onChange("2026-07-04")
      case .pullToRefresh(_, let onRefresh, _): onRefresh()
      case .swipeRow(let startLabel, let endLabel, let onStart, let onEnd, _):
        XCTAssertEqual(startLabel, "Approve")
        XCTAssertEqual(endLabel, "Archive")
        onStart?()
        onEnd?()
      case .adaptiveGrid(let minCol, let spacing, _):
        XCTAssertEqual(minCol, 160)
        XCTAssertEqual(spacing, 12)
        foundAdaptiveGrid = true
      case .progress(let value, _, let label, let style, _):
        if value != nil {
          XCTAssertEqual(style, .linear)
          XCTAssertEqual(label, "Uploading")
          foundLinearProgress = true
        } else {
          XCTAssertEqual(style, .circular)
          XCTAssertEqual(label, "Syncing")
          foundSpinnerProgress = true
        }
      case .searchField(_, _, _, let onQuery, _): onQuery("btn")
      case .segmented(_, _, let onSelect): onSelect(1)
      case .tabs(_, let onSelect, _): onSelect(0)
      default: break
      }
    }

    XCTAssertTrue(wentBack)
    XCTAssertTrue(tapped)
    XCTAssertTrue(switched)
    XCTAssertTrue(checked)
    XCTAssertEqual(selectedRadio, 1)
    XCTAssertEqual(sliderVal, 0.8, accuracy: 0.001)
    XCTAssertEqual(textVal, "Hello")
    XCTAssertTrue(submitted)
    XCTAssertEqual(selectedMenu, 1)
    XCTAssertEqual(selectedDate, "2026-07-04")
    XCTAssertTrue(refreshed)
    XCTAssertTrue(swipeStart)
    XCTAssertTrue(swipeEnd)
    XCTAssertTrue(foundAdaptiveGrid)
    XCTAssertTrue(foundLinearProgress)
    XCTAssertTrue(foundSpinnerProgress)
    XCTAssertEqual(queryVal, "btn")
    XCTAssertEqual(selectedSegment, 1)
    XCTAssertEqual(selectedTab, 0)
  }

  func testPureSwiftDateCodecRoundTripsLeapYearsAndEpoch() {
    let samples = ["1970-01-01", "2000-02-29", "2024-02-29", "2026-06-15", "2030-12-31"]
    for iso in samples {
      let epoch = DazzMobileDateCodec.epochSeconds(fromISODate: iso)
      let roundTripped = DazzMobileDateCodec.isoDate(fromEpochSeconds: epoch)
      XCTAssertEqual(roundTripped, iso, "Expected exact ISO round-trip for \(iso)")
    }
    XCTAssertEqual(DazzMobileDateCodec.epochSeconds(fromISODate: "1970-01-01"), 0.0, accuracy: 0.001)
  }

  func testVectorIconsResolveDistinctPhosphorAndLucidePaths() {
    for name in DazzMobileIconName.allCases {
      let phosphor = DazzMobileVectorGlyph.resolve(name, pack: .phosphor)
      let lucide = DazzMobileVectorGlyph.resolve(name, pack: .lucide)

      XCTAssertEqual(phosphor.viewBox, 256)
      XCTAssertFalse(phosphor.isStroked)
      XCTAssertFalse(phosphor.svgPath.isEmpty)
      XCTAssertFalse(phosphor.parsePathCommands().isEmpty)

      XCTAssertEqual(lucide.viewBox, 24)
      XCTAssertTrue(lucide.isStroked)
      XCTAssertEqual(lucide.strokeWidth, 2)
      XCTAssertFalse(lucide.svgPath.isEmpty)
      XCTAssertFalse(lucide.parsePathCommands().isEmpty)

      XCTAssertNotEqual(phosphor.svgPath, lucide.svgPath)
    }
  }

  func testFromPathCommandsRoundTrip() {
    let commands: [DazzMobilePathCommand] = [
      .move(4, 4),
      .line(20, 4),
      .curve(20, 12, 12, 20, 4, 20),
      .close,
    ]
    let glyph = DazzMobileVectorGlyph.fromPathCommands(commands, viewBox: 24, isStroked: true, strokeWidth: 2)
    XCTAssertEqual(glyph.parsePathCommands(), commands)
  }

  func testAllThemeFamiliesResolveDistinctSchemesForVariantsAndAppearances() {
    for family in ThemeFamily.allCases {
      for variant in ThemeVariant.allCases {
        let materialLight = family.materialColorScheme(isDark: false, variant: variant)
        let materialDark = family.materialColorScheme(isDark: true, variant: variant)
        XCTAssertNotEqual(materialLight.background, materialDark.background, "Material 3 background should differ light vs dark for \(family.rawValue)")

        let arkUILight = family.arkUIColorScheme(isDark: false, variant: variant)
        let arkUIDark = family.arkUIColorScheme(isDark: true, variant: variant)
        XCTAssertNotEqual(arkUILight.backgroundPrimary, arkUIDark.backgroundPrimary, "ArkUI background should differ light vs dark for \(family.rawValue)")
      }
    }
  }

  #if canImport(SwiftUI)
  @MainActor
  func testPickerHandlesEmptyOptionsAndSelectionAfterFiltering() {
    var selections: [Int] = []
    let empty = MobilePickerSelection(count: 0, selected: 0) { selections.append($0) }
    XCTAssertNil(empty.binding.wrappedValue)
    empty.binding.wrappedValue = 0
    let picker = MobilePickerSelection(count: 3, selected: 7) { selections.append($0) }
    XCTAssertEqual(picker.binding.wrappedValue, 2)
    picker.binding.wrappedValue = nil
    picker.binding.wrappedValue = -1
    picker.binding.wrappedValue = 3
    picker.binding.wrappedValue = 2
    picker.binding.wrappedValue = 1
    XCTAssertEqual(selections, [1])
  }

  @MainActor
  func testDialogChoiceWinsOverAutomaticBindingResetInEitherOrder() async {
    var events: [String] = []
    for resetFirst in [true, false] {
      let response = MobileDialogResponse()
      let binding = response.binding(isPresented: true) { events.append("dismiss") }
      if resetFirst { binding.wrappedValue = false }
      response.choose { events.append("confirm") }
      binding.wrappedValue = false
      response.choose { events.append("cancel") }
    }
    // An interactive dismissal has no button callback.
    let dismissed = expectation(description: "passive dismissal")
    let next = MobileDialogResponse().binding(isPresented: true) {
      events.append("dismiss")
      dismissed.fulfill()
    }
    next.wrappedValue = false
    next.wrappedValue = false
    await fulfillment(of: [dismissed], timeout: 3)
    XCTAssertEqual(events, ["confirm", "confirm", "dismiss"])
  }
  #endif

  #if canImport(SwiftUI)
  @MainActor
  func testSwiftUIRendererRendersAllNewSemanticControlsWithoutCrash() {
    let node = DazzMobileThemeScope(family: .cobalt, dark: true, variant: .minimal, iconPack: .lucide) {
      DazzMobileNavigationPage(
        title: "Preview",
        showBack: true,
        onBack: {},
        largeTitle: false,
        toastMessage: "Release scheduled",
        toastRevision: 1
      ) {
        DazzMobilePullToRefresh(isRefreshing: false, onRefresh: {}) {
          DazzMobileColumn(spacing: 10) {
            DazzMobileText("Unified Mobile", role: .title)
            DazzMobileIcon(.calendar, size: 20, tone: .accent)
            DazzMobileTextInput(
              "Release",
              value: "v2.6",
              errorText: "Check version",
              supportingText: "SemVer required",
              submitAction: .send,
              onSubmit: {}
            ) { _ in }
            DazzMobileSlider(value: 0.6, range: 0...1, label: "Gain") { _ in }
            DazzMobileProgress(value: 0.6, label: "Determinate")
            DazzMobileProgress(value: nil, label: "Indeterminate")
            DazzMobileRadioGroup("Cadence", options: ["Immediate", "Daily"], selectedIndex: 0) { _ in }
            DazzMobileSelect(label: "Channel", options: ["Prod", "Beta"], selectedIndex: 0) { _ in }
            DazzMobileDatePicker(label: "Ship Date", isoDate: "2026-06-15") { _ in }
            DazzMobileSwipeRow(startLabel: "Approve", endLabel: "Archive", onStart: {}, onEnd: {}) {
              DazzMobileListItem(title: "v2.6.0", subtitle: "Ready", leadingIcon: .checkCircle)
            }
            DazzMobileAdaptiveGrid(minColumnWidth: 160, spacing: 10) {
              DazzMobileCard(variant: .filled) {
                DazzMobileText("Cell 1", role: .headline)
              }
              DazzMobileCard(variant: .outlined) {
                DazzMobileText("Cell 2", role: .headline)
              }
            }
          }
        }
      }
    }

    let view = renderDazzMobileToSwiftUI(node)
      .frame(width: 390, height: 844)
    let renderer = ImageRenderer(content: view)
    renderer.scale = 1.0
    renderer.proposedSize = ProposedViewSize(width: 390, height: 844)
    XCTAssertNotNil(renderer.cgImage)
  }

  func testVectorCommandConversionBridge() {
    let glyph = DazzMobileVectorGlyph.fromVectorCommands(
      [.move(0, 0), .line(10, 10), .close],
      viewBox: 24,
      isStroked: true,
      strokeWidth: 2
    )
    XCTAssertEqual(glyph.svgPath, "M 0.0 0.0 L 10.0 10.0 Z")
    XCTAssertEqual(glyph.parsePathCommands().count, 3)
  }
  #endif
}
