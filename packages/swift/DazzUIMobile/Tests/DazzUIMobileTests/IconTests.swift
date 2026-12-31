import SwiftUI
import XCTest
@testable import DazzUIMobile

final class IconTests: XCTestCase {
  func testEverySystemIconResolvesToNonEmptyPhosphorDefaultVector() {
    XCTAssertEqual(SystemIcon.allCases.count, 26)
    let bounds = CGRect(x: 0, y: 0, width: 24, height: 24)

    for icon in SystemIcon.allCases {
      let glyph = IconSet.default.glyph(for: icon)
      guard case .vector(let viewBox, let commands) = glyph.storage else {
        XCTFail("Expected .vector default glyph for \(icon.rawValue)")
        continue
      }
      XCTAssertEqual(viewBox, 256, icon.rawValue)
      XCTAssertFalse(commands.isEmpty, icon.rawValue)

      let path = VectorGlyphShape(viewBox: viewBox, commands: commands).path(in: bounds)
      XCTAssertFalse(path.isEmpty, "Rendered path was empty for \(icon.rawValue)")
    }
  }

  func testIconSetOverridesAndResolverFallback() {
    let customSearch = IconGlyph.stroke(viewBox: 24, lineWidth: 2, commands: [
      .move(4, 4),
      .line(20, 20),
    ])
    let customClose = IconGlyph.vector(viewBox: 24, commands: [
      .move(2, 2),
      .line(22, 2),
      .line(22, 22),
      .close,
    ])

    let dictSet = IconSet(id: "dict", [.search: customSearch])
    XCTAssertEqual(dictSet.glyph(for: .search), customSearch)
    XCTAssertEqual(dictSet.glyph(for: .close), IconSet.default.glyph(for: .close))

    let resolverSet = IconSet(id: "resolver") { icon in
      icon == .close ? customClose : nil
    }
    XCTAssertEqual(resolverSet.glyph(for: .close), customClose)
    XCTAssertEqual(resolverSet.glyph(for: .search), IconSet.default.glyph(for: .search))

    let merged = resolverSet.merging(dictSet)
    XCTAssertEqual(merged.id, "resolver+dict")
    XCTAssertEqual(merged.glyph(for: .search), customSearch)
    XCTAssertEqual(merged.glyph(for: .close), customClose)
    XCTAssertEqual(merged.glyph(for: .check), IconSet.default.glyph(for: .check))
  }

  func testNestedIconSetMergingChildWinsOverParent() {
    let parentGlyph = IconGlyph.stroke(commands: [.move(0, 0), .line(12, 12)])
    let childGlyph = IconGlyph.stroke(commands: [.move(0, 12), .line(12, 0)])

    let parent = IconSet(id: "parent", [.search: parentGlyph])
    let child = IconSet(id: "child", [.search: childGlyph])

    let merged = parent.merging(child)
    XCTAssertEqual(merged.glyph(for: .search), childGlyph)
    XCTAssertEqual(parent.merging(IconSet()), parent)
  }

  func testIconSetAndGlyphEquality() {
    let a = IconGlyph.semantic(.search)
    let b = IconGlyph.semantic(.search)
    let c = IconGlyph.semantic(.close)
    XCTAssertEqual(a, b)
    XCTAssertNotEqual(a, c)

    let customA = IconGlyph.view(id: "custom-a") { Circle() }
    let customA2 = IconGlyph.view(id: "custom-a") { Circle() }
    let customAnon = IconGlyph.view { Circle() }
    XCTAssertEqual(customA, customA2)
    XCTAssertNotEqual(customA, customAnon)

    let r1 = IconSet(id: "same") { _ in nil }
    let r2 = IconSet(id: "same") { _ in nil }
    let r3 = IconSet(id: "other") { _ in nil }
    let rAnon = IconSet { _ in nil }
    XCTAssertEqual(r1, r2)
    XCTAssertNotEqual(r1, r3)
    XCTAssertNotEqual(r1, rAnon)
  }

  func testDefaultEnvironmentValues() {
    let env = EnvironmentValues()
    XCTAssertEqual(env.iconSet, .default)
    XCTAssertEqual(env.iconSize, 16)
    XCTAssertEqual(IconSizeKey.defaultValue, 16)
  }

  func testIconAndModifierConstructionCompiles() {
    let semanticIcon = Icon(SystemIcon.search)
    let sizedIcon = Icon(SystemIcon.calendar, size: 20)
    let vectorIcon = Icon(.search)
    let vectorGlyph = IconGlyph.vector(commands: [.move(0, 0), .line(10, 10), .close])
    let strokeGlyph = IconGlyph.stroke(commands: [.move(2, 2), .line(22, 22)])
    let glyphIcon = Icon(vectorGlyph, size: 18)
    let customViewIcon = Icon(.view(id: "dot") { Circle() }, size: 12)

    let dictScoped = semanticIcon.icons([.search: strokeGlyph])
    let setScoped = sizedIcon.icons(IconSet(id: "custom", [.calendar: vectorGlyph]))
    let resolverScoped = glyphIcon.icons { _ in strokeGlyph }
    let providerScoped = IconProvider([.close: strokeGlyph]) {
      Icon(SystemIcon.close)
    }

    XCTAssertEqual(vectorIcon.name, .search)
    XCTAssertNil(semanticIcon.name)
    XCTAssertNotNil(semanticIcon)
    XCTAssertNotNil(sizedIcon)
    XCTAssertNotNil(glyphIcon)
    XCTAssertNotNil(customViewIcon)
    XCTAssertNotNil(dictScoped)
    XCTAssertNotNil(setScoped)
    XCTAssertNotNil(resolverScoped)
    XCTAssertNotNil(providerScoped)
  }

  func testVectorGlyphShapeEmptyOnInvalidRectOrViewBox() {
    let shape = VectorGlyphShape(viewBox: 24, commands: [.move(0, 0), .line(24, 24)])
    XCTAssertTrue(shape.path(in: .zero).isEmpty)

    let zeroBox = VectorGlyphShape(viewBox: 0, commands: [.move(0, 0), .line(24, 24)])
    XCTAssertTrue(zeroBox.path(in: CGRect(x: 0, y: 0, width: 16, height: 16)).isEmpty)
  }

  func testIconGlyphTemplateImageCachingAndCases() throws {
    TemplateImageRasterizer.clearCache()

    let filled = IconGlyph.vector(viewBox: 24, commands: [
      .move(4, 4), .line(20, 4), .line(20, 20), .line(4, 20), .close,
    ])
    let stroked = IconGlyph.stroke(viewBox: 24, lineWidth: 2, commands: [
      .move(3, 12), .line(9, 18), .line(21, 6),
    ])

    XCTAssertNotNil(filled.templateImage(pointSize: 18, scale: 2))
    let filledCG1 = try XCTUnwrap(filled.templateCGImage(pointSize: 18, scale: 2))
    let filledCG2 = try XCTUnwrap(filled.templateCGImage(pointSize: 18, scale: 2))
    XCTAssertTrue(filledCG1 === filledCG2, "Expected cached CGImage instance reuse")
    XCTAssertEqual(filledCG1.width, 36)
    XCTAssertEqual(filledCG1.height, 36)

    let filledCG3x = try XCTUnwrap(filled.templateCGImage(pointSize: 18, scale: 3))
    XCTAssertFalse(filledCG1 === filledCG3x)
    XCTAssertEqual(filledCG3x.width, 54)

    XCTAssertNotNil(stroked.templateImage(pointSize: 22, scale: 2))
    let strokedCG = try XCTUnwrap(stroked.templateCGImage(pointSize: 22, scale: 2))
    XCTAssertEqual(strokedCG.width, 44)

    // Semantic glyphs resolve through default and custom IconSets, including self-cycle fallback.
    let semantic = IconGlyph.semantic(.search)
    XCTAssertNotNil(semantic.templateImage(pointSize: 20, scale: 2))
    let customSet = IconSet(id: "custom", [.search: stroked])
    let overriddenCG = try XCTUnwrap(semantic.templateCGImage(pointSize: 22, scale: 2, iconSet: customSet))
    XCTAssertTrue(overriddenCG === strokedCG)
    let cyclicSet = IconSet(id: "cycle", [.search: .semantic(.search)])
    XCTAssertNotNil(semantic.templateImage(pointSize: 20, scale: 2, iconSet: cyclicSet))

    // Image glyphs wrap in template mode; arbitrary SwiftUI custom views return nil.
    let baseImage = try XCTUnwrap(filled.templateImage(pointSize: 18, scale: 2))
    XCTAssertNotNil(IconGlyph.image(baseImage).templateImage(pointSize: 18, scale: 2))
    XCTAssertNil(IconGlyph.view(id: "custom") { Circle() }.templateImage(pointSize: 18, scale: 2))

    // Invalid geometry / sizes return nil cleanly.
    XCTAssertNil(filled.templateImage(pointSize: 0, scale: 2))
    XCTAssertNil(filled.templateImage(pointSize: -10, scale: 2))
    XCTAssertNil(filled.templateImage(pointSize: .nan, scale: 2))
    XCTAssertNil(filled.templateImage(pointSize: 18, scale: .infinity))
    XCTAssertNil(IconGlyph.vector(viewBox: 0, commands: [.move(0, 0), .line(10, 10)]).templateImage(pointSize: 18, scale: 2))
    XCTAssertNil(IconGlyph.vector(viewBox: 24, commands: []).templateImage(pointSize: 18, scale: 2))
  }
}
