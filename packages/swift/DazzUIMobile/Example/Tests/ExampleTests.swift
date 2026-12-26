import SwiftUI
import XCTest
import DazzUIMobile
@testable import DazzUIMobileExample

@MainActor
final class ExampleTests: XCTestCase {
  func testRegistryEntriesAndCategoriesAreValid() {
    let entries = MobileExampleRegistry.all
    XCTAssertEqual(entries.count, 27, "Expected all 27 native component examples")
    XCTAssertEqual(MobileExampleRegistry.categories.count, 6, "Expected 6 example categories")

    let ids = entries.map(\.id)
    XCTAssertEqual(Set(ids).count, ids.count, "Example IDs must be unique")

    for category in MobileExampleRegistry.categories {
      let items = MobileExampleRegistry.examples(in: category)
      XCTAssertFalse(items.isEmpty, "Category \(category) should contain at least one example")
    }

    for entry in entries {
      XCTAssertFalse(entry.name.isEmpty)
      XCTAssertTrue(ExampleIcon.allCases.contains(entry.icon))
      XCTAssertEqual(MobileExampleRegistry.example(id: entry.id)?.id, entry.id)
    }
  }

  func testRenderAllExamplesInDefaultTheme() throws {
    for entry in MobileExampleRegistry.all {
      let view = entry.makeView()
        .frame(width: 390, height: 844)
        .mobileTheme(.lime, colorScheme: .light, variant: .tinted)
        .exampleIconPack(.phosphor)
        .environment(\.colorScheme, .light)

      let image = try renderImage(for: view)
      XCTAssertGreaterThan(image.width, 0, "Rendered width must be positive for \(entry.id)")
      XCTAssertGreaterThan(image.height, 0, "Rendered height must be positive for \(entry.id)")
    }
  }

  func testRenderExamplesAcrossIconPacks() throws {
    let entries = MobileExampleRegistry.all
    for pack in IconPack.allCases {
      for entry in entries {
        let view = entry.makeView()
          .frame(width: 390, height: 844)
          .mobileTheme(.lime, colorScheme: .light, variant: .tinted)
          .exampleIconPack(pack)
          .environment(\.colorScheme, .light)

        let image = try renderImage(for: view)
        XCTAssertGreaterThan(
          image.width,
          0,
          "Invalid width for \(entry.id) with icon pack \(pack.rawValue)"
        )
        XCTAssertGreaterThan(
          image.height,
          0,
          "Invalid height for \(entry.id) with icon pack \(pack.rawValue)"
        )
      }
    }
  }

  func testIconPacksUseDistinctVectorGlyphsAndRenderAllIcons() throws {
    XCTAssertEqual(IconPack.allCases, [.phosphor, .lucide])

    let phosphorSet = IconPack.phosphor.systemIconSet
    let lucideSet = IconPack.lucide.systemIconSet

    for icon in SystemIcon.allCases {
      let phosphorGlyph = phosphorSet.glyph(for: icon)
      let lucideGlyph = lucideSet.glyph(for: icon)
      XCTAssertNotEqual(
        phosphorGlyph,
        lucideGlyph,
        "Expected distinct Phosphor and Lucide glyphs for \(icon.rawValue)"
      )

      for pack in IconPack.allCases {
        let view = Icon(icon, size: 20)
          .foregroundStyle(Color.primary)
          .exampleIconPack(pack)
          .frame(width: 24, height: 24)
        let image = try renderImage(for: view, size: CGSize(width: 24, height: 24))
        XCTAssertGreaterThan(image.width, 0)
        XCTAssertGreaterThan(image.height, 0)
      }
    }

    for icon in ExampleIcon.allCases {
      for pack in IconPack.allCases {
        let view = ExampleIconView(icon, size: 20)
          .foregroundStyle(Color.primary)
          .exampleIconPack(pack)
          .frame(width: 24, height: 24)
        let image = try renderImage(for: view, size: CGSize(width: 24, height: 24))
        XCTAssertGreaterThan(image.width, 0)
        XCTAssertGreaterThan(image.height, 0)
      }
    }
  }

  func testRenderAcrossDrawnFamiliesColorSchemesAndVariants() throws {
    let entry = try XCTUnwrap(
      MobileExampleRegistry.example(id: "buttons") ?? MobileExampleRegistry.all.first
    )
    let schemes: [ColorScheme] = [.light, .dark]

    for family in ThemeFamily.drawn {
      for scheme in schemes {
        for variant in ThemeVariant.allCases {
          let view = entry.makeView()
            .frame(width: 390, height: 844)
            .mobileTheme(family, colorScheme: scheme, variant: variant)
            .exampleIconPack(.phosphor)
            .environment(\.colorScheme, scheme)

          let image = try renderImage(for: view)
          XCTAssertGreaterThan(
            image.width,
            0,
            "Invalid width for \(family.rawValue)/\(scheme)/\(variant.rawValue)"
          )
          XCTAssertGreaterThan(
            image.height,
            0,
            "Invalid height for \(family.rawValue)/\(scheme)/\(variant.rawValue)"
          )
        }
      }
    }
  }

  func testRenderRootExampleContentView() throws {
    for pack in IconPack.allCases {
      let rootView = ExampleContentView()
        .exampleIconPack(pack)
        .frame(width: 390, height: 844)
        .environment(\.colorScheme, .dark)

      let rootImage = try renderImage(for: rootView)
      XCTAssertGreaterThan(rootImage.width, 0)
      XCTAssertGreaterThan(rootImage.height, 0)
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
