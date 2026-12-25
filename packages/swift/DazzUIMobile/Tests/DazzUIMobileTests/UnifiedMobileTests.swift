import XCTest
@testable import DazzUIMobile
#if canImport(SwiftUI)
import SwiftUI
#endif

final class UnifiedMobileTests: XCTestCase {
  func testDSLTreeBuildsAndFlattensAllSemanticNodes() {
    var tapped = false
    var switched = false
    var checked = false
    var sliderVal = 0.25
    var textVal = ""
    var queryVal = ""
    var selectedSegment = 0
    var selectedTab = 0

    let tree = DazzMobileThemeScope(
      family: .cobalt,
      dark: true,
      variant: .minimal,
      iconPack: .lucide
    ) {
      DazzMobileTabs(selectedIndex: selectedTab, onSelect: { selectedTab = $0 }) {
        DazzMobileTab(id: "main", title: "Main", icon: .grid) {
          DazzMobileScreen(title: "Main") {
            DazzMobileList {
              DazzMobileSearchField(query: queryVal, onQueryChange: { queryVal = $0 })
              DazzMobileSection(header: "Controls") {
                DazzMobileButton("Tap", role: .filled) { tapped = true }
                DazzMobileSwitch("Alerts", isOn: switched) { switched = $0 }
                DazzMobileCheckbox("Agree", isChecked: checked) { checked = $0 }
                DazzMobileSlider("Level", value: sliderVal) { sliderVal = $0 }
                DazzMobileTextField("Note", value: textVal) { textVal = $0 }
                DazzMobileSegmented(options: ["A", "B"], selectedIndex: selectedSegment) {
                  selectedSegment = $0
                }
                DazzMobileChip("Filter", selected: true, icon: .check) {}
                DazzMobileBadge("New", tone: .accent)
                DazzMobileProgress(value: 0.5)
                DazzMobileListItem(title: "Row", subtitle: "Detail", leadingIcon: .star)
                DazzMobileDivider()
              }
              DazzMobileGrid(columns: 2) {
                DazzMobileCard(selected: true) {
                  DazzMobileText("Card", role: .headline)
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

    let nodes = tree.flattenedNodes()
    XCTAssertGreaterThanOrEqual(nodes.count, 20)

    if case .themeScope(let family, let dark, let variant, let pack, _) = tree {
      XCTAssertEqual(family, .cobalt)
      XCTAssertTrue(dark)
      XCTAssertEqual(variant, .minimal)
      XCTAssertEqual(pack, .lucide)
    } else {
      XCTFail("Expected root node to be .themeScope")
    }

    // Trigger handlers discovered in the tree to prove callbacks are wired cleanly.
    for node in nodes {
      switch node {
      case .button(_, _, _, let onTap): onTap()
      case .toggleSwitch(_, _, _, let onChange): onChange(true)
      case .checkbox(_, _, _, let onChange): onChange(true)
      case .slider(_, _, _, _, _, _, let onChange): onChange(0.8)
      case .textField(_, _, _, _, _, _, let onChange): onChange("Hello")
      case .searchField(_, _, _, let onQuery, _): onQuery("btn")
      case .segmented(_, _, let onSelect): onSelect(1)
      case .tabs(_, let onSelect, _): onSelect(0)
      default: break
      }
    }

    XCTAssertTrue(tapped)
    XCTAssertTrue(switched)
    XCTAssertTrue(checked)
    XCTAssertEqual(sliderVal, 0.8, accuracy: 0.001)
    XCTAssertEqual(textVal, "Hello")
    XCTAssertEqual(queryVal, "btn")
    XCTAssertEqual(selectedSegment, 1)
    XCTAssertEqual(selectedTab, 0)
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
        let m3Light = family.materialColorScheme(isDark: false, variant: variant)
        let m3Dark = family.materialColorScheme(isDark: true, variant: variant)
        XCTAssertNotEqual(m3Light.background, m3Dark.background, "M3 background should differ light vs dark for \(family.rawValue)")

        let arkLight = family.arkUIColorScheme(isDark: false, variant: variant)
        let arkDark = family.arkUIColorScheme(isDark: true, variant: variant)
        XCTAssertNotEqual(arkLight.backgroundPrimary, arkDark.backgroundPrimary, "ArkUI background should differ light vs dark for \(family.rawValue)")
      }
    }
  }

  #if canImport(SwiftUI)
  @MainActor
  func testSwiftUIRendererRendersUnifiedTreeWithoutCrash() {
    let node = DazzMobileThemeScope(family: .cobalt, dark: true, variant: .minimal, iconPack: .lucide) {
      DazzMobileScreen(title: "Preview") {
        DazzMobileColumn {
          DazzMobileText("Unified Mobile", role: .title)
          DazzMobileIcon(.palette, size: 20, tone: .accent)
          DazzMobileButton("Continue", role: .filled) {}
          DazzMobileBadge("Live", tone: .success)
          DazzMobileProgress(value: 0.6)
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
