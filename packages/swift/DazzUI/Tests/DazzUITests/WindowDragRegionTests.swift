import NativeAPI
import XCTest

@testable import DazzUI

final class WindowDragRegionTests: XCTestCase {
  func testDragAnchorReturnsOffsetWithinUnmaximizedBounds() {
    let bounds = NativeAPI.Rectangle(x: 100, y: 80, width: 900, height: 600)
    let anchor = WindowDragRegion.dragAnchor(
      cursor: NativeAPI.Point(x: 350, y: 112),
      bounds: bounds
    )
    XCTAssertEqual(anchor.x, 250, accuracy: 0.001)
    XCTAssertEqual(anchor.y, 32, accuracy: 0.001)
  }

  func testMaximizedDragAnchorScalesHorizontalRatioAndClampsVerticalOffset() {
    let maximized = NativeAPI.Rectangle(x: 0, y: 0, width: 2000, height: 1200)
    let anchor = WindowDragRegion.dragAnchor(
      cursor: NativeAPI.Point(x: 500, y: 40),
      bounds: maximized,
      restoredWidth: 800
    )
    XCTAssertEqual(anchor.x, 200, accuracy: 0.001)
    XCTAssertEqual(anchor.y, 24, accuracy: 0.001)

    let shallow = WindowDragRegion.dragAnchor(
      cursor: NativeAPI.Point(x: 1500, y: 12),
      bounds: maximized,
      restoredWidth: 800
    )
    XCTAssertEqual(shallow.x, 600, accuracy: 0.001)
    XCTAssertEqual(shallow.y, 12, accuracy: 0.001)
  }

  func testMaximizedDragAnchorClampsOutOfBoundsCursorAndDegenerateWidth() {
    let maximized = NativeAPI.Rectangle(x: 100, y: 50, width: 1600, height: 900)
    let leading = WindowDragRegion.dragAnchor(
      cursor: NativeAPI.Point(x: 20, y: 10),
      bounds: maximized,
      restoredWidth: 800
    )
    XCTAssertEqual(leading.x, 0, accuracy: 0.001)
    XCTAssertEqual(leading.y, 0, accuracy: 0.001)

    let trailing = WindowDragRegion.dragAnchor(
      cursor: NativeAPI.Point(x: 2500, y: 200),
      bounds: maximized,
      restoredWidth: 800
    )
    XCTAssertEqual(trailing.x, 800, accuracy: 0.001)
    XCTAssertEqual(trailing.y, 24, accuracy: 0.001)

    let degenerate = WindowDragRegion.dragAnchor(
      cursor: NativeAPI.Point(x: 100.5, y: 60),
      bounds: NativeAPI.Rectangle(x: 100, y: 50, width: 0, height: 900),
      restoredWidth: 800
    )
    XCTAssertEqual(degenerate.x, 400, accuracy: 0.001)
    XCTAssertEqual(degenerate.y, 10, accuracy: 0.001)
  }
}
