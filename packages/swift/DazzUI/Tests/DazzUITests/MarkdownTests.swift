import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class MarkdownTests: XCTestCase {
  func testContainerCornerRadiusUsesFiniteContainerTokenInLime() {
    let lime = Theme(.limeLight).vars
    XCTAssertEqual(lime.radiusSmall, 9999)
    XCTAssertEqual(lime.radiusMedium, 9999)
    XCTAssertEqual(Markdown.containerCornerRadius(for: lime), lime.controlContainerRadius)
    XCTAssertEqual(Markdown.containerCornerRadius(for: lime), 14)

    let cobalt = Theme(.cobaltLight).vars
    XCTAssertEqual(Markdown.containerCornerRadius(for: cobalt), cobalt.controlContainerRadius)
    XCTAssertEqual(Markdown.containerCornerRadius(for: cobalt), 10)

    let graphite = Theme(.graphiteLight).vars
    XCTAssertEqual(Markdown.containerCornerRadius(for: graphite), graphite.controlContainerRadius)
    XCTAssertEqual(Markdown.containerCornerRadius(for: graphite), 8)

    let nocturne = Theme(.nocturneLight).vars
    XCTAssertEqual(Markdown.containerCornerRadius(for: nocturne), nocturne.controlContainerRadius)
    XCTAssertEqual(Markdown.containerCornerRadius(for: nocturne), 8)
  }

  func testRendersAlertAndImageFallbackInLimeLight() {
    let view = Markdown(
      "> [!NOTE]\n> Local models run on-device.\n>\n> Multi-line callout content.\n\n![Offline preview](javascript:alert(1))",
      compact: true,
      breaks: true
    )
    .environment(\.theme, Theme(.limeLight))

    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = ProposedViewSize(width: 340, height: nil)
    var measured = CGSize.zero
    renderer.render { size, _ in measured = size }
    XCTAssertGreaterThan(measured.height, 40)
  }
}
