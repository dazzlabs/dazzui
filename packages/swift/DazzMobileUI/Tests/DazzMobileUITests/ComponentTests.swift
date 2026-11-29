import XCTest
import SwiftUI
@testable import DazzMobileUI

final class ComponentTests: XCTestCase {
  func testMobileToneResolutionAcrossAllFamilies() {
    for family in ThemeFamily.drawn {
      for scheme in [ColorScheme.light, ColorScheme.dark] {
        let palette = family.palette(for: scheme)
        XCTAssertEqual(palette.successHairline, palette.success.opacity(0.25))
        XCTAssertEqual(palette.infoHairline, palette.info.opacity(0.25))
        XCTAssertEqual(palette.floatingChrome, palette.colorSurfaceChrome)

        for tone in MobileTone.allCases {
          XCTAssertNotEqual(palette.fill(for: tone), .clear)
          XCTAssertNotEqual(palette.onFill(for: tone), .clear)
          XCTAssertNotEqual(palette.ink(for: tone), .clear)
          XCTAssertNotEqual(palette.surface(for: tone), .clear)
          XCTAssertNotEqual(palette.hairline(for: tone), .clear)
        }
      }
    }
  }

  @MainActor
  func testMobileComponentsCompileAndInstantiate() {
    struct DemoItem: Identifiable { let id: String }

    let card = MobileCard(variant: .outlined(.warning)) {
      Text("Pending approval")
    }
    let header = MobileSectionHeader("Needs Attention") {
      MobileBadge("2", tone: .warning, monospaced: true)
    }
    let dot = MobileStatusDot(tone: .success)
    let badge = MobileBadge("LAN · 6ms", tone: .success, showDot: true)
    let chip = MobileChip("MacBook Pro", isSelected: true, dotTone: .success, badgeCount: 2) {}
    let tabBar = MobileFloatingTabBar(
      items: [
        MobileTabItem(id: "pulse", title: "Pulse", systemImage: "waveform.path.ecg", badgeCount: 2),
        MobileTabItem(id: "hosts", title: "Hosts", systemImage: "server.rack"),
        MobileTabItem(id: "usage", title: "Usage", systemImage: "chart.bar"),
      ],
      selection: .constant("pulse"),
      floatingAction: .init(accessibilityLabel: "New Session") {}
    )
    let iconBtn = MobileIconButton(systemImage: "gearshape", accessibilityLabel: "Settings") {}
    let banner = MobileBanner(tone: .danger, systemImage: "wifi.slash", title: "Offline", subtitle: "Read-only")
    let codeStrip = MobileCodeStrip("cargo test", systemImage: "terminal", tone: .warning)
    let meter = MobileMeterBar(fraction: 0.62, tone: .accent)
    let deck = MobileDecisionDeck(
      title: "Needs Attention",
      items: [DemoItem(id: "1"), DemoItem(id: "2")],
      currentIndex: .constant(0)
    ) { item in
      Text(item.id)
    }

    XCTAssertNotNil(card)
    XCTAssertNotNil(header)
    XCTAssertNotNil(dot)
    XCTAssertNotNil(badge)
    XCTAssertNotNil(chip)
    XCTAssertNotNil(tabBar)
    XCTAssertNotNil(iconBtn)
    XCTAssertNotNil(banner)
    XCTAssertNotNil(codeStrip)
    XCTAssertNotNil(meter)
    XCTAssertNotNil(deck)
  }
}
