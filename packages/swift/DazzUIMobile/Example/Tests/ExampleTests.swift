import SwiftUI
import XCTest
import DazzUIMobile
@testable import DazzUIMobileExample

@MainActor
final class ExampleTests: XCTestCase {
  func testSharedTabsAndSelection() {
    var state = UnifiedGalleryState()
    for index in 0..<4 {
      XCTAssertEqual(state.selectedTab, index)
      state.setTab((index + 1) % 4)
    }
    XCTAssertEqual(state.selectedTab, 0)
    state.setTab(99)
    XCTAssertEqual(state.selectedTab, 3)
    state.setTab(-5)
    XCTAssertEqual(state.selectedTab, 0)
  }

  func testSharedCatalogSearchAndNavigation() {
    var state = UnifiedGalleryState()
    let allTitles = state.matchingCatalogPages().map(\.title)
    XCTAssertEqual(allTitles.count, UnifiedCatalogPage.allCases.count)
    XCTAssertEqual(Set(allTitles), Set([
      "Buttons", "Menus & Links", "Toggles & Radio", "Segmented & Chips", "Slider & Progress",
      "Stepper & Color", "Select & Date", "Text Input", "Sheets & Dialogs", "Disclosure & Type",
    ]))

    state.setSearchQuery("  MULTILINE  ")
    XCTAssertEqual(state.matchingCatalogPages().map(\.title), ["Text Input"])

    state.openCatalogPage(.textInput)
    XCTAssertEqual(state.activeCatalogPage, .textInput)

    state.closeCatalogPage()
    XCTAssertNil(state.activeCatalogPage)
    XCTAssertEqual(state.matchingCatalogPages().map(\.title), ["Text Input"])

    state.setSearchQuery("")
    XCTAssertEqual(state.matchingCatalogPages().count, UnifiedCatalogPage.allCases.count)
  }

  func testCatalogRetainsFilteredRootAndInspectorState() {
    var state = UnifiedGalleryState()
    state.setSearchQuery("multiline")
    state.openCatalogPage(.textInput)
    state.setInspectorDisabled(true)
    state.setInspectorExpanded(false)
    XCTAssertFalse(state.inspectorExpanded)
    XCTAssertTrue(state.inspectorDisabled)

    state.closeCatalogPage()
    XCTAssertEqual(state.searchQuery, "multiline")
    XCTAssertFalse(state.inspectorExpanded)
  }

  func testSwitchingTabsClearsOnlyTransientState() {
    var state = UnifiedGalleryState()
    state.openCatalogPage(.textInput)
    state.setDetails("Keep this text")
    state.setEditingDetails(true)
    state.presentAlert()
    state.showToast("Saved")
    XCTAssertEqual(state.toastMessage, "Saved")

    state.setTab(1)
    XCTAssertFalse(state.editingDetails)
    XCTAssertFalse(state.isAlertPresented)
    XCTAssertNil(state.toastMessage)

    state.confirmAlert()
    XCTAssertEqual(state.tapCount, 0)

    state.setTab(0)
    XCTAssertEqual(state.activeCatalogPage, .textInput)
    XCTAssertEqual(state.details, "Keep this text")

    state.presentSheet()
    state.closeCatalogPage()
    XCTAssertFalse(state.isSheetPresented)

    state.openCatalogPage(.presentations)
    state.presentActionSheet()
    state.setInspectorDisabled(true)
    state.selectActionSheet(0)
    XCTAssertNil(state.toastMessage)
    XCTAssertFalse(state.isActionSheetPresented)
  }

  func testCatalogControlStateSurvivesNavigation() {
    var state = UnifiedGalleryState()
    state.openCatalogPage(.adjustments)
    state.setQuantity(4)
    state.setSampleColor(0xFF228855)
    state.closeCatalogPage()

    state.openCatalogPage(.disclosure)
    state.setShowsTextStyles(true)
    state.setTab(2)
    state.setTab(0)

    XCTAssertTrue(state.showsTextStyles)
    XCTAssertEqual(state.quantity, 4)
    XCTAssertEqual(state.sampleColor, 0xFF228855)
    XCTAssertEqual(state.family, .lime)
  }

  func testSharedThemesAndIconPacks() {
    var state = UnifiedGalleryState()
    state.setTab(3)
    for family in ThemeFamily.drawn {
      state.setFamily(family)
      for pack in MobileIconPack.allCases {
        state.setIconPack(pack)
        for variant in ThemeVariant.allCases {
          state.setVariant(variant)
          for dark in [false, true] {
            state.setDark(dark)
            XCTAssertEqual(state.family, family)
            XCTAssertEqual(state.isDark, dark)
            XCTAssertEqual(state.variant, variant)
            XCTAssertEqual(state.iconPack, pack)
          }
        }
      }
    }
  }

  func testClosingEditorPreservesNotesAndClearsFocus() {
    var state = UnifiedGalleryState()
    state.openCatalogPage(.textInput)
    state.setDetails("One\nTwo")
    state.setEditingDetails(true)
    state.closeCatalogPage()
    state.openCatalogPage(.textInput)
    XCTAssertEqual(state.details, "One\nTwo")
    XCTAssertFalse(state.editingDetails)
  }

  func testUnifiedGalleryStateAndSwiftUIRendering() throws {
    var state = UnifiedGalleryState()

    // Tab 0: Catalog root
    let initialImage = try renderImage(for: UnifiedGallery(initialState: state))
    XCTAssertGreaterThan(initialImage.width, 0)
    XCTAssertGreaterThan(initialImage.height, 0)

    // Catalog detail pages with Inspector states
    for page in UnifiedCatalogPage.allCases {
      state.openCatalogPage(page)
      let detailImage = try renderImage(for: UnifiedGallery(initialState: state))
      XCTAssertGreaterThan(detailImage.width, 0, "Invalid width for catalog page \(page.rawValue)")
      XCTAssertGreaterThan(detailImage.height, 0, "Invalid height for catalog page \(page.rawValue)")
    }
    state.setInspectorDisabled(true)
    state.setInspectorLoading(true)
    state.setInspectorDisabled(false)
    state.setInspectorLoading(false)
    state.closeCatalogPage()
    XCTAssertNil(state.activeCatalogPage)

    // Exercise interactive controls & modal flows
    state.recordButtonTap("Filled")
    state.setNotifications(false)
    state.setAutoSync(true)
    state.setVolume(0.85)
    state.setRadioIndex(2)
    state.setRegionIndex(1)
    state.setCatalogDate("2026-07-01")
    state.toggleChip("Vectors")
    state.presentSheet()
    XCTAssertTrue(state.isSheetPresented)
    state.dismissSheet()
    state.presentAlert()
    state.confirmAlert()
    XCTAssertEqual(state.tapCount, 2)
    state.presentActionSheet()
    state.selectActionSheet(1)
    XCTAssertEqual(state.lastAction, "Action: Share")

    // Tab 1: Flows (Validated release form + interactive queue state machine)
    state.setTab(1)
    XCTAssertFalse(state.submitReleaseForm())
    XCTAssertNotNil(state.releaseNameError)
    XCTAssertNotNil(state.releaseEmailError)

    state.setReleaseName("v2.6.0 Unified")
    state.setReleaseOwnerEmail("team@dazzlabs.dev")
    state.setReleaseChannel(1)
    state.setReleaseDate("2026-08-01")
    XCTAssertTrue(state.submitReleaseForm())
    XCTAssertEqual(state.queueItems.first?.title, "v2.6.0 Unified")
    XCTAssertGreaterThan(state.toastRevision, 0)

    if let firstId = state.queueItems.first?.id {
      state.approveQueueItem(id: firstId)
      XCTAssertEqual(state.queueItems.first?.status, "Approved")
      state.archiveQueueItem(id: firstId)
    }
    state.refreshQueue()
    XCTAssertEqual(state.refreshCount, 1)

    for queueState in UnifiedQueueState.allCases {
      state.setQueueState(queueState)
      let flowsImage = try renderImage(for: UnifiedGallery(initialState: state))
      XCTAssertGreaterThan(flowsImage.width, 0)
      XCTAssertGreaterThan(flowsImage.height, 0)
    }

    // Tab 2: Adaptive (density 120 / 160 / 220 + live token strip)
    state.setTab(2)
    for densityIndex in 0...2 {
      state.setAdaptiveDensity(densityIndex)
      let adaptiveImage = try renderImage(for: UnifiedGallery(initialState: state))
      XCTAssertGreaterThan(adaptiveImage.width, 0)
      XCTAssertGreaterThan(adaptiveImage.height, 0)
    }
    XCTAssertEqual(state.adaptiveMinColumnWidth, 220)

    // Tab 3: Themes -> Cobalt + Minimal + Dark + Lucide
    state.setTab(3)
    state.setFamily(.cobalt)
    state.setVariant(.minimal)
    state.setDark(true)
    state.setIconPack(.lucide)

    let themedImage = try renderImage(for: UnifiedGallery(initialState: state))
    XCTAssertGreaterThan(themedImage.width, 0)
    XCTAssertGreaterThan(themedImage.height, 0)
  }

  private func renderImage<V: SwiftUI.View>(
    for view: V,
    size: CGSize = CGSize(width: 390, height: 844)
  ) throws -> CGImage {
    let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
    renderer.scale = 1.0
    renderer.proposedSize = ProposedViewSize(width: size.width, height: size.height)
    return try XCTUnwrap(renderer.cgImage, "ImageRenderer failed to produce a CGImage")
  }
}
