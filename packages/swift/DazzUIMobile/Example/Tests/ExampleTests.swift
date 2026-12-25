import SwiftUI
import XCTest
import DazzUIMobile
@testable import DazzUIMobileExample

@MainActor
final class ExampleTests: XCTestCase {
  func testRegistryEntriesAndCategoriesAreValid() {
    let entries = MobileExampleRegistry.all
    XCTAssertEqual(entries.count, 26, "Expected all 26 native component examples")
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
