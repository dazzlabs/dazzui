import SwiftUI
import XCTest

@testable import DazzUI

final class LayoutAndShellTests: XCTestCase {
  // MARK: - WrappingLayout

  func testWrappingLayoutArrangesRunsAndMeasuresHeight() {
    let sizes = [
      CGSize(width: 60, height: 20),
      CGSize(width: 70, height: 24),
      CGSize(width: 50, height: 18),
      CGSize(width: 80, height: 22),
    ]

    let runs = WrappingLayout.arrange(sizes: sizes, maxWidth: 140, spacing: 8)
    XCTAssertEqual(runs.count, 2)
    XCTAssertEqual(runs[0].items.map(\.index), [0, 1])
    XCTAssertEqual(runs[0].width, 138)
    XCTAssertEqual(runs[0].height, 24)
    XCTAssertEqual(runs[1].items.map(\.index), [2, 3])
    XCTAssertEqual(runs[1].width, 138)
    XCTAssertEqual(runs[1].height, 22)

    let finiteSize = WrappingLayout.measuredSize(runs: runs, proposedWidth: 140, lineSpacing: 6)
    XCTAssertEqual(finiteSize, CGSize(width: 140, height: 52))

    let intrinsicSize = WrappingLayout.measuredSize(runs: runs, proposedWidth: nil, lineSpacing: 6)
    XCTAssertEqual(intrinsicSize, CGSize(width: 138, height: 52))
  }

  func testWrappingLayoutVerticalAlignmentAndUnboundedProposal() {
    XCTAssertEqual(
      WrappingLayout.verticalOffset(itemHeight: 16, runHeight: 28, alignment: .top),
      0
    )
    XCTAssertEqual(
      WrappingLayout.verticalOffset(itemHeight: 16, runHeight: 28, alignment: .center),
      6
    )
    XCTAssertEqual(
      WrappingLayout.verticalOffset(itemHeight: 16, runHeight: 28, alignment: .bottom),
      12
    )
    XCTAssertEqual(WrappingLayout.resolvedMaxWidth(nil), .greatestFiniteMagnitude)
    XCTAssertEqual(WrappingLayout.resolvedMaxWidth(.infinity), .greatestFiniteMagnitude)
    XCTAssertEqual(WrappingLayout.resolvedMaxWidth(240), 240)
    XCTAssertEqual(WrappingLayout.resolvedMaxWidth(-10), 0)
  }

  // MARK: - MaxWidthLayout & FillHeightLayout

  func testMaxWidthLayoutResolvesLimit() {
    XCTAssertEqual(MaxWidthLayout.resolvedLimit(proposedWidth: nil, maxWidth: 360), 360)
    XCTAssertEqual(MaxWidthLayout.resolvedLimit(proposedWidth: 500, maxWidth: 360), 360)
    XCTAssertEqual(MaxWidthLayout.resolvedLimit(proposedWidth: 280, maxWidth: 360), 280)
    XCTAssertEqual(MaxWidthLayout.resolvedLimit(proposedWidth: 0, maxWidth: 360), 360)
    XCTAssertEqual(MaxWidthLayout.resolvedLimit(proposedWidth: .infinity, maxWidth: 360), 360)
  }

  func testFillHeightLayoutExpandsToMinHeightAndRespectsTallerContent() {
    let stretched = FillHeightLayout.resolvedSize(
      proposedWidth: 420,
      natural: CGSize(width: 200, height: 180),
      minHeight: 500
    )
    XCTAssertEqual(stretched, CGSize(width: 420, height: 500))

    let scrolling = FillHeightLayout.resolvedSize(
      proposedWidth: 420,
      natural: CGSize(width: 200, height: 760),
      minHeight: 500
    )
    XCTAssertEqual(scrolling, CGSize(width: 420, height: 760))

    let unboundedWidth = FillHeightLayout.resolvedSize(
      proposedWidth: nil,
      natural: CGSize(width: 260, height: 120),
      minHeight: 300
    )
    XCTAssertEqual(unboundedWidth, CGSize(width: 260, height: 300))
  }

  // MARK: - DialogScrim & Declarative Dialog Host

  func testDialogScrimOpacityRespectsReduceTransparency() {
    XCTAssertEqual(
      DialogScrim<EmptyView>.resolvedOpacity(baseAlpha: 0.25, reduceTransparency: false),
      0.25,
      accuracy: 0.0001
    )
    XCTAssertEqual(
      DialogScrim<EmptyView>.resolvedOpacity(baseAlpha: 0.25, reduceTransparency: true),
      0.68,
      accuracy: 0.0001
    )
    XCTAssertEqual(
      DialogScrim<EmptyView>.resolvedOpacity(baseAlpha: 0.85, reduceTransparency: true),
      0.85,
      accuracy: 0.0001
    )
  }

  func testDialogSheetPreferenceKeepsFirstPresentationAndTracksIdentity() {
    let first = DialogSheetPresentation(
      id: AnyHashable("rename"),
      dismissible: true,
      onDismiss: {},
      content: AnyView(EmptyView())
    )
    let firstUpdated = DialogSheetPresentation(
      id: AnyHashable("rename"),
      dismissible: true,
      onDismiss: {},
      content: AnyView(Text("Updated"))
    )
    let firstLocked = DialogSheetPresentation(
      id: AnyHashable("rename"),
      dismissible: false,
      onDismiss: {},
      content: AnyView(EmptyView())
    )
    let second = DialogSheetPresentation(
      id: AnyHashable("delete"),
      dismissible: true,
      onDismiss: {},
      content: AnyView(EmptyView())
    )

    XCTAssertEqual(first, firstUpdated)
    XCTAssertNotEqual(first, firstLocked)
    XCTAssertNotEqual(first, second)

    var reduced = DialogSheetPreferenceKey.defaultValue
    XCTAssertNil(reduced)
    DialogSheetPreferenceKey.reduce(value: &reduced, nextValue: { first })
    DialogSheetPreferenceKey.reduce(value: &reduced, nextValue: { second })
    XCTAssertEqual(reduced?.id, AnyHashable("rename"))
  }

  // MARK: - ReorderList & ReorderHandle

  private struct DemoRow: Identifiable, Equatable {
    let id: String
  }

  func testReorderListMovesAndClampsIndices() {
    var rows = [DemoRow(id: "a"), DemoRow(id: "b"), DemoRow(id: "c"), DemoRow(id: "d")]

    XCTAssertNil(ReorderList.move(&rows, id: "a", by: -1))
    XCTAssertEqual(rows.map(\.id), ["a", "b", "c", "d"])

    XCTAssertEqual(ReorderList.move(&rows, id: "b", by: 1), 2)
    XCTAssertEqual(rows.map(\.id), ["a", "c", "b", "d"])

    XCTAssertEqual(ReorderList.move(&rows, id: "d", by: -10), 0)
    XCTAssertEqual(rows.map(\.id), ["d", "a", "c", "b"])

    XCTAssertNil(ReorderList.move(&rows, id: "missing", by: 1))
    XCTAssertFalse(ReorderList.move(&rows, from: 2, to: 2))
  }

  func testReorderListDragStepAndResidualOffsets() {
    XCTAssertEqual(ReorderList.dragStepOffset(translation: 0, rowHeight: 36), 0)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: 17, rowHeight: 36), 0)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: 18, rowHeight: 36), 1)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: 53, rowHeight: 36), 1)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: 54, rowHeight: 36), 2)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: -18, rowHeight: 36), -1)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: -60, rowHeight: 36), -2)
    XCTAssertEqual(ReorderList.dragStepOffset(translation: 24, rowHeight: 0), 0)

    XCTAssertEqual(
      ReorderList.residualDragOffset(translation: 42, committedSteps: 1, rowHeight: 36),
      6
    )
    XCTAssertEqual(
      ReorderList.residualDragOffset(translation: -20, committedSteps: -1, rowHeight: 36),
      16
    )
  }

  func testDotsSixVerticalSystemIconResolvesVectorGlyph() {
    let glyph = IconSet.default.glyph(for: .dotsSixVertical)
    if case .vector(let viewBox, let commands) = glyph.storage {
      XCTAssertEqual(viewBox, 256)
      XCTAssertFalse(commands.isEmpty)
    } else {
      XCTFail("Expected built-in vector glyph for SystemIcon.dotsSixVertical")
    }
  }

  // MARK: - Sidebar Unified Header Slot

  func testSidebarHeaderLayoutOnMacOSCollapsedAndExpanded() {
    let collapsedMac = Sidebar<EmptyView, EmptyView>.resolveHeaderLayout(
      hasTrafficLights: true,
      side: .left,
      variant: .sidebar,
      isIconCompact: true,
      reservesTrafficLightClearance: true,
      explicitHeight: 42,
      defaultTitlebarHeight: 38,
      iconRailWidth: 48,
      hairline: 1,
      expandedHorizontalPadding: 16,
      compactTrailingPadding: 8,
      iconContentWidth: 20,
      headerDivider: nil
    )
    XCTAssertEqual(collapsedMac.height, 42)
    XCTAssertTrue(collapsedMac.usesContinuousTrafficLightBand)
    XCTAssertFalse(collapsedMac.showsHeaderContent)
    XCTAssertTrue(collapsedMac.showsBottomDivider)

    let expandedMac = Sidebar<EmptyView, EmptyView>.resolveHeaderLayout(
      hasTrafficLights: true,
      side: .left,
      variant: .sidebar,
      isIconCompact: false,
      reservesTrafficLightClearance: true,
      explicitHeight: nil,
      defaultTitlebarHeight: 38,
      iconRailWidth: 48,
      hairline: 1,
      expandedHorizontalPadding: 16,
      compactTrailingPadding: 8,
      iconContentWidth: 20,
      headerDivider: nil
    )
    XCTAssertEqual(expandedMac.height, 38)
    XCTAssertFalse(expandedMac.usesContinuousTrafficLightBand)
    XCTAssertTrue(expandedMac.showsHeaderContent)
    XCTAssertFalse(expandedMac.showsBottomDivider)
    XCTAssertEqual(expandedMac.leadingPadding, 16)
    XCTAssertEqual(expandedMac.trailingPadding, 16)
  }

  func testSidebarHeaderLayoutAlignsAcrossWindowsAndLinuxStates() {
    let expanded = Sidebar<EmptyView, EmptyView>.resolveHeaderLayout(
      hasTrafficLights: false,
      side: .left,
      variant: .sidebar,
      isIconCompact: false,
      reservesTrafficLightClearance: true,
      explicitHeight: 42,
      defaultTitlebarHeight: 38,
      iconRailWidth: 48,
      hairline: 1,
      expandedHorizontalPadding: 16,
      compactTrailingPadding: 8,
      iconContentWidth: 20,
      headerDivider: nil
    )
    let collapsed = Sidebar<EmptyView, EmptyView>.resolveHeaderLayout(
      hasTrafficLights: false,
      side: .left,
      variant: .sidebar,
      isIconCompact: true,
      reservesTrafficLightClearance: true,
      explicitHeight: 42,
      defaultTitlebarHeight: 38,
      iconRailWidth: 48,
      hairline: 1,
      expandedHorizontalPadding: 16,
      compactTrailingPadding: 8,
      iconContentWidth: 20,
      headerDivider: nil
    )

    XCTAssertFalse(expanded.usesContinuousTrafficLightBand)
    XCTAssertFalse(collapsed.usesContinuousTrafficLightBand)
    XCTAssertTrue(expanded.showsHeaderContent)
    XCTAssertTrue(collapsed.showsHeaderContent)
    XCTAssertTrue(expanded.showsBottomDivider)
    XCTAssertTrue(collapsed.showsBottomDivider)
    // Leading offset stays identical between expanded and collapsed states so a
    // leading brand glyph never jumps horizontally when toggling.
    XCTAssertEqual(expanded.leadingPadding, 13.5)
    XCTAssertEqual(collapsed.leadingPadding, 13.5)
    XCTAssertEqual(expanded.trailingPadding, 8)
    XCTAssertEqual(collapsed.trailingPadding, 13.5)
  }

  // MARK: - Capability-Driven DesktopWindowChrome

  @MainActor
  func testDesktopWindowChromeResolvesStyleByCapability() {
    XCTAssertNil(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "macOS",
        isCloseSupported: true
      )
    )
    XCTAssertEqual(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Windows",
        isCloseSupported: true
      ),
      .windows
    )
    XCTAssertEqual(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Linux",
        isCloseSupported: true,
        detectLinuxStyle: { .gnome }
      ),
      .linux(.gnome)
    )
    XCTAssertEqual(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Linux",
        isCloseSupported: true,
        linuxStyle: .kde,
        detectLinuxStyle: { .gnome }
      ),
      .linux(.kde)
    )
    // Web desktop mode (or other hosts where Window.isCloseSupported() is true)
    // dynamically enables custom caption buttons instead of hard-coding only
    // Windows and Linux.
    XCTAssertEqual(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Web",
        isCloseSupported: true
      ),
      .windows
    )
    XCTAssertEqual(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Web",
        isCloseSupported: true,
        linuxStyle: .gnome
      ),
      .linux(.gnome)
    )
    // Hosts that cannot close windows (such as single-page browser mode or
    // mobile) never enable custom caption buttons.
    XCTAssertNil(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Web",
        isCloseSupported: false
      )
    )
    XCTAssertNil(
      DesktopWindowChrome.resolvedStyle(
        platformDisplayName: "Windows",
        isCloseSupported: false
      )
    )
  }

  @MainActor
  func testDesktopChromeMaximizeBoundsZeroWhenNotMaximizable() {
    let normal = DesktopChromeController.maximizeButtonBounds(
      width: 800, height: 42, fullScreen: false, isMaximizable: true
    )
    XCTAssertEqual(normal.width, Double(WindowChromeMetrics.windowsCaptionButtonWidth))
    XCTAssertEqual(normal.height, 42)

    let nonMaximizable = DesktopChromeController.maximizeButtonBounds(
      width: 800, height: 42, fullScreen: false, isMaximizable: false
    )
    XCTAssertEqual(nonMaximizable.width, 0)
    XCTAssertEqual(nonMaximizable.height, 0)
  }
}
