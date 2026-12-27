import XCTest
@testable import DazzUIMobile
#if canImport(SwiftUI)
import SwiftUI
#endif

final class FeedbackTests: XCTestCase {
  func testFeedbackDefaultsAndActionProperties() {
    var tapped = false
    let action = MobileFeedbackAction("Retry", role: .destructive) { tapped = true }
    XCTAssertEqual(action.title, "Retry")
    XCTAssertEqual(action.role, .destructive)
    action.action()
    XCTAssertTrue(tapped)

    let callout = Callout("Notice")
    XCTAssertEqual(callout.tone, .neutral)
    XCTAssertNil(callout.title)
    XCTAssertNil(callout.icon)
    XCTAssertEqual(callout.dismissLabel, "Dismiss")

    let banner = Banner("Alert", tone: .warning, icon: .warning)
    XCTAssertEqual(banner.tone, .warning)
    XCTAssertEqual(banner.icon, .warning)

    let toast = Toast("Saved", tone: .success, icon: .checkCircle)
    XCTAssertEqual(toast.tone, .success)
    XCTAssertEqual(toast.icon, .checkCircle)
  }

  #if canImport(SwiftUI)
  @MainActor
  private func render(_ view: some SwiftUI.View, size: CGSize = CGSize(width: 390, height: 844)) -> CGImage? {
    let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
    renderer.scale = 1.0
    renderer.proposedSize = ProposedViewSize(size)
    return renderer.cgImage
  }

  @MainActor
  func testEmptyStateRendersIconCustomViewAndActions() {
    let iconState = EmptyState(
      title: "No nearby devices",
      description: "Open the app on another device on the same Wi-Fi.",
      icon: .sync,
      primaryAction: .init("Refresh") {},
      secondaryAction: .init("Help") {}
    )
    XCTAssertNotNil(render(iconState))
    XCTAssertNotNil(render(iconState.mobileTheme(.cobalt, isDark: true, variant: .tinted, iconPack: .lucide)))

    let customState = EmptyState(
      title: "Receiving paused",
      description: "Turn receiving back on to accept files.",
      primaryAction: .init("Resume") {}
    ) {
      Badge("Paused", tone: .warning)
    }
    XCTAssertNotNil(render(customState))
    XCTAssertNotNil(render(customState.mobileTheme(.lime, isDark: false, variant: .minimal)))

    let minimalState = EmptyState(title: "Empty history")
    XCTAssertNotNil(render(minimalState))
  }

  @MainActor
  func testBannerAndCalloutRenderAllTonesInLightAndDark() {
    for isDark in [false, true] {
      for tone in MobileTone.allCases {
        let content = VStack(spacing: 12) {
          Banner(
            "Status notice for \(tone.rawValue).",
            title: tone.rawValue.capitalized,
            tone: tone,
            icon: .info,
            action: .init("Action") {},
            onDismiss: {}
          )
          Callout(
            "Inset callout for \(tone.rawValue).",
            title: tone.rawValue.capitalized,
            tone: tone,
            icon: .warning,
            action: .init("Inspect") {},
            onDismiss: {}
          )
        }
        .mobileTheme(.lime, isDark: isDark, variant: .tinted)
        XCTAssertNotNil(render(content, size: CGSize(width: 390, height: 320)), "\(tone.rawValue) dark=\(isDark)")
      }
    }
  }

  @MainActor
  func testToastAndNavigationContainersRenderTonesAndIcons() {
    for tone in MobileTone.allCases {
      let toast = Toast(
        "Message for \(tone.rawValue)",
        tone: tone,
        icon: .checkCircle,
        action: .init("Undo") {},
        onDismiss: {}
      )
      XCTAssertNotNil(render(toast.mobileTheme(.frost, isDark: false), size: CGSize(width: 390, height: 100)))
      XCTAssertNotNil(render(toast.mobileTheme(.frost, isDark: true), size: CGSize(width: 390, height: 100)))
    }

    let page = NavigationPage(
      title: "Transfers",
      showBack: true,
      onBack: {},
      largeTitle: false,
      toastMessage: "Transfer failed",
      toastRevision: 2,
      toastTone: .danger,
      toastIcon: .danger
    ) {
      EmptyState(title: "No transfers", icon: .folder)
    }
    XCTAssertNotNil(render(page.mobileTheme(.ember, isDark: false)))

    let detail = MobileTabDestination(
      id: "detail",
      title: "Detail",
      toastMessage: "Plain update",
      toastRevision: 4,
      onBack: {}
    ) {
      Callout("Detail notice", tone: .info, icon: .info)
    }
    XCTAssertEqual(detail.toastTone, .neutral)
    XCTAssertNil(detail.toastIcon)

    let tab = MobileTab(
      id: "inbox",
      title: "Inbox",
      icon: .list,
      toastMessage: "Synced",
      toastRevision: 3,
      toastTone: .success,
      toastIcon: .checkCircle,
      destination: detail
    ) {
      Banner("Tab banner", tone: .accent, icon: .bell)
    }
    XCTAssertEqual(tab.toastTone, .success)
    XCTAssertEqual(tab.toastIcon, .checkCircle)

    let chrome = MobilePageChrome(
      title: "Inbox",
      showBack: true,
      nativeBack: false,
      onBack: {},
      largeTitle: false,
      toastMessage: tab.toastMessage,
      toastRevision: tab.toastRevision,
      toastTone: tab.toastTone,
      toastIcon: tab.toastIcon
    ) {
      Banner("Tab banner", tone: .accent, icon: .bell)
    }
    XCTAssertNotNil(render(chrome.mobileTheme(.nocturne, isDark: true)))
  }

  @MainActor
  func testPaletteSurfaceHairlineAndInkDistinctPerTone() {
    for family in ThemeFamily.drawn {
      for scheme in [ColorScheme.light, .dark] {
        let palette = family.palette(for: scheme)
        let surfaces = MobileTone.allCases.map { palette.surface(for: $0) }
        let hairlines = MobileTone.allCases.map { palette.hairline(for: $0) }
        let inks = MobileTone.allCases.map { palette.ink(for: $0) }
        XCTAssertEqual(surfaces.count, 6)
        XCTAssertEqual(hairlines.count, 6)
        XCTAssertEqual(inks.count, 6)
        XCTAssertNotEqual(palette.surface(for: .success), palette.surface(for: .danger))
        XCTAssertNotEqual(palette.ink(for: .info), palette.ink(for: .warning))
      }
    }
  }
  #endif
}
