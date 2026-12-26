import SwiftUI
import XCTest
import DazzUIMobile
@testable import DazzUIMobileExample

@MainActor
final class ExampleTests: XCTestCase {
  func testSharedTabsAndSelection() {
    let model = UnifiedGalleryModel()
    for index in 0..<4 {
      let tree = buildUnifiedGallery(model)
      guard case .themeScope(_, _, _, _, let content) = tree,
            case .tabs(let selected, let select, let tabs) = content.first else {
        return XCTFail("Expected the shared tab bar at the root of the gallery")
      }
      XCTAssertEqual(tabs.map(\.id), ["catalog", "flows", "adaptive", "themes"])
      XCTAssertEqual(tabs.map(\.title), ["Catalog", "Flows", "Adaptive", "Themes"])
      XCTAssertEqual(selected, index)
      select((index + 1) % 4)
    }
    XCTAssertEqual(model.selectedTab, 0)
  }

  func testSharedCatalogSearchAndNavigation() throws {
    let model = UnifiedGalleryModel()
    func catalog() throws -> [DazzMobileNode] {
      guard case .themeScope(_, _, _, _, let content) = buildUnifiedGallery(model),
            case .tabs(_, _, let tabs) = content.first else {
        XCTFail("Missing tab bar")
        return []
      }
      return try XCTUnwrap(tabs.first).content.flatMap { $0.flattenedNodes() }
    }
    func rows() throws -> [(title: String, open: () -> Void)] {
      try catalog().compactMap { node in
        guard case .listItem(let title, _, _, _, _, let open?) = node else { return nil }
        return (title, open)
      }
    }
    XCTAssertEqual(try rows().map(\.title), [
      "Buttons", "Menus & Links", "Toggles & Radio", "Segmented & Chips", "Slider & Progress",
      "Stepper & Color", "Select & Date", "Text Input", "Sheets & Dialogs", "Disclosure & Type",
    ])
    let search = try XCTUnwrap(catalog().compactMap { node -> ((String) -> Void)? in
      guard case .searchField(_, _, _, let change, _) = node else { return nil }
      return change
    }.first)
    search("  MULTILINE  ")
    XCTAssertEqual(try rows().map(\.title), ["Text Input"])
    try XCTUnwrap(rows().first).open()
    XCTAssertEqual(model.activeCatalogPage, .textInput)
    guard case .screen("Text Input", true, let back?, _, _, _, _) = try catalog().first else {
      return XCTFail("Expected the text input detail page with a back action")
    }
    back()
    XCTAssertNil(model.activeCatalogPage)
    XCTAssertEqual(try rows().map(\.title), ["Text Input"])
    search("")
    XCTAssertEqual(try rows().count, UnifiedCatalogPage.allCases.count)
  }

  func testCatalogRetainsFilteredRootAndInspectorState() throws {
    let model = UnifiedGalleryModel()
    model.setSearchQuery("multiline")
    model.openCatalogPage(.textInput)
    model.setInspectorDisabled(true)
    guard case .themeScope(_, _, _, _, let content) = buildUnifiedGallery(model),
          case .tabs(_, _, let tabs) = content.first,
          let catalog = tabs.first,
          case .screen("Catalog", _, _, _, _, _, let children) = catalog.root.first,
          case .list(_, "catalog", let rows) = children.first,
          case .searchField("multiline", _, _, _, _) = rows.first else {
      return XCTFail("The filtered list must remain under the detail page")
    }
    let nodes = try XCTUnwrap(catalog.destination).flattenedNodes()
    let toggle = try XCTUnwrap(nodes.compactMap { node -> ((Bool) -> Void)? in
      guard case .disclosure("Interactive Inspector", true, _, let change, _) = node else { return nil }
      return change
    }.first)
    toggle(false)
    XCTAssertFalse(model.inspectorExpanded)
    XCTAssertTrue(model.inspectorDisabled)
    model.closeCatalogPage()
    XCTAssertEqual(model.searchQuery, "multiline")
    XCTAssertFalse(model.inspectorExpanded)
  }

  func testSwitchingTabsClearsOnlyTransientState() {
    let model = UnifiedGalleryModel()
    model.openCatalogPage(.textInput)
    model.setDetails("Keep this text")
    model.setEditingDetails(true)
    model.setRegionSelectExpanded(true)
    model.presentAlert()
    model.showToast("Saved")
    let messages = buildUnifiedGallery(model).flattenedNodes().compactMap { node -> String? in
      guard case .screen(_, _, _, _, let message, _, _) = node else { return nil }
      return message
    }
    XCTAssertEqual(messages, ["Saved"])
    model.setTab(1)
    XCTAssertFalse(model.editingDetails)
    XCTAssertFalse(model.isRegionSelectExpanded)
    XCTAssertFalse(model.isAlertPresented)
    XCTAssertNil(model.toastMessage)
    model.confirmAlert()
    XCTAssertEqual(model.tapCount, 0)
    model.setChannelSelectExpanded(true)
    model.setTab(0)
    XCTAssertFalse(model.isChannelSelectExpanded)
    XCTAssertEqual(model.activeCatalogPage, .textInput)
    XCTAssertEqual(model.details, "Keep this text")
    model.presentSheet()
    model.closeCatalogPage()
    XCTAssertFalse(model.isSheetPresented)
    model.openCatalogPage(.presentations)
    model.presentActionSheet()
    model.setInspectorDisabled(true)
    model.selectActionSheet(0)
    XCTAssertNil(model.toastMessage)
    XCTAssertFalse(model.isActionSheetPresented)
  }

  func testCatalogControlStateSurvivesNavigation() throws {
    let model = UnifiedGalleryModel()
    model.openCatalogPage(.adjustments)
    for node in buildUnifiedGallery(model).flattenedNodes() {
      switch node {
      case .stepper(_, _, _, _, let change): change(4)
      case .colorPicker(_, _, _, let change): change(0xFF228855)
      default: break
      }
    }
    model.closeCatalogPage()
    model.openCatalogPage(.disclosure)
    for node in buildUnifiedGallery(model).flattenedNodes() {
      if case .disclosure(_, _, _, let change, _) = node { change(true) }
    }
    model.setTab(2)
    model.setTab(0)
    XCTAssertTrue(model.showsTextStyles)
    XCTAssertEqual(model.quantity, 4)
    XCTAssertEqual(model.sampleColor, 0xFF228855)
    XCTAssertEqual(model.family, .lime)
  }

  func testSharedThemesAndIconPacks() {
    let model = UnifiedGalleryModel()
    model.setTab(3)
    for family in ThemeFamily.drawn {
      model.setFamily(family)
      for pack in DazzMobileIconPack.allCases {
        model.setIconPack(pack)
        for variant in ThemeVariant.allCases {
          model.setVariant(variant)
          for dark in [false, true] {
            model.setDark(dark)
            guard case .themeScope(let actual, let isDark, let style, let icons, _) = buildUnifiedGallery(model) else {
              return XCTFail("Missing theme scope")
            }
            XCTAssertEqual(actual, family)
            XCTAssertEqual(isDark, dark)
            XCTAssertEqual(style, variant)
            XCTAssertEqual(icons, pack)
          }
        }
      }
    }
  }

  func testClosingEditorPreservesNotesAndClearsFocus() {
    let model = UnifiedGalleryModel()
    model.openCatalogPage(.textInput)
    model.setDetails("One\nTwo")
    model.setEditingDetails(true)
    model.closeCatalogPage()
    model.openCatalogPage(.textInput)
    XCTAssertEqual(model.details, "One\nTwo")
    XCTAssertFalse(model.editingDetails)
  }

  func testUnifiedGalleryModelAndSwiftUIRendering() throws {
    let model = UnifiedGalleryModel()
    var changeCount = 0
    model.onChange = { changeCount += 1 }

    // Tab 0: Catalog root
    let initialTree = buildUnifiedGallery(model)
    XCTAssertGreaterThan(initialTree.flattenedNodes().count, 20)
    let initialImage = try renderImage(for: DazzMobileSwiftUIView(node: initialTree).frame(width: 390, height: 844))
    XCTAssertGreaterThan(initialImage.width, 0)
    XCTAssertGreaterThan(initialImage.height, 0)

    // Catalog detail pages with Inspector states
    for page in UnifiedCatalogPage.allCases {
      model.openCatalogPage(page)
      let detailTree = buildUnifiedGallery(model)
      let detailImage = try renderImage(for: DazzMobileSwiftUIView(node: detailTree).frame(width: 390, height: 844))
      XCTAssertGreaterThan(detailImage.width, 0, "Invalid width for catalog page \(page.rawValue)")
      XCTAssertGreaterThan(detailImage.height, 0, "Invalid height for catalog page \(page.rawValue)")
    }
    model.setInspectorDisabled(true)
    model.setInspectorLoading(true)
    model.setInspectorDisabled(false)
    model.setInspectorLoading(false)
    model.closeCatalogPage()
    XCTAssertNil(model.activeCatalogPage)

    // Exercise interactive controls & modal flows
    model.recordButtonTap("Filled")
    model.setNotifications(false)
    model.setAutoSync(true)
    model.setVolume(0.85)
    model.setRadioIndex(2)
    model.setRegionIndex(1)
    model.setCatalogDate("2026-07-01")
    model.toggleChip("Vectors")
    model.presentSheet()
    XCTAssertTrue(model.isSheetPresented)
    model.dismissSheet()
    model.presentAlert()
    model.confirmAlert()
    XCTAssertEqual(model.tapCount, 2)
    model.presentActionSheet()
    model.selectActionSheet(1)
    XCTAssertEqual(model.lastAction, "Action: Share")

    // Tab 1: Flows (Validated release form + interactive queue state machine)
    model.setTab(1)
    XCTAssertFalse(model.submitReleaseForm())
    XCTAssertNotNil(model.releaseNameError)
    XCTAssertNotNil(model.releaseEmailError)

    model.setReleaseName("v2.6.0 Unified")
    model.setReleaseOwnerEmail("team@dazzlabs.dev")
    model.setReleaseChannel(1)
    model.setReleaseDate("2026-08-01")
    XCTAssertTrue(model.submitReleaseForm())
    XCTAssertEqual(model.queueItems.first?.title, "v2.6.0 Unified")
    XCTAssertGreaterThan(model.toastRevision, 0)

    if let firstId = model.queueItems.first?.id {
      model.approveQueueItem(id: firstId)
      XCTAssertEqual(model.queueItems.first?.status, "Approved")
      model.archiveQueueItem(id: firstId)
    }
    model.refreshQueue()
    XCTAssertEqual(model.refreshCount, 1)

    for state in UnifiedQueueState.allCases {
      model.setQueueState(state)
      let flowsTree = buildUnifiedGallery(model)
      let flowsImage = try renderImage(for: DazzMobileSwiftUIView(node: flowsTree).frame(width: 390, height: 844))
      XCTAssertGreaterThan(flowsImage.width, 0)
      XCTAssertGreaterThan(flowsImage.height, 0)
    }

    // Tab 2: Adaptive (density 120 / 160 / 220 + live token strip)
    model.setTab(2)
    for densityIndex in 0...2 {
      model.setAdaptiveDensity(densityIndex)
      let adaptiveTree = buildUnifiedGallery(model)
      let adaptiveImage = try renderImage(for: DazzMobileSwiftUIView(node: adaptiveTree).frame(width: 390, height: 844))
      XCTAssertGreaterThan(adaptiveImage.width, 0)
      XCTAssertGreaterThan(adaptiveImage.height, 0)
    }
    XCTAssertEqual(model.adaptiveMinColumnWidth, 220)

    // Tab 3: Themes -> Cobalt + Minimal + Dark + Lucide
    model.setTab(3)
    model.setFamily(.cobalt)
    model.setVariant(.minimal)
    model.setDark(true)
    model.setIconPack(.lucide)
    XCTAssertGreaterThan(changeCount, 20)

    let themedTree = buildUnifiedGallery(model)
    let themedImage = try renderImage(for: DazzMobileSwiftUIView(node: themedTree).frame(width: 390, height: 844))
    XCTAssertGreaterThan(themedImage.width, 0)
    XCTAssertGreaterThan(themedImage.height, 0)
  }

  private func renderImage<V: View>(
    for view: V,
    size: CGSize = CGSize(width: 390, height: 844)
  ) throws -> CGImage {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 1.0
    renderer.proposedSize = ProposedViewSize(width: size.width, height: size.height)
    return try XCTUnwrap(renderer.cgImage, "ImageRenderer failed to produce a CGImage")
  }
}
