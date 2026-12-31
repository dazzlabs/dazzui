import NativeAPI
import SwiftUI
import XCTest

@testable import DazzUI

final class NativeMenuPositionTests: XCTestCase {
  @MainActor
  func testMenuUsesOwningWindowAndClientCoordinates() async throws {
    let window = try XCTUnwrap(NativeAPI.Window.create())
    defer { window.dispose() }
    window.setPosition(NativeAPI.Point(x: 180, y: 140))
    let controller = NativeMenuController()
    controller.frame = CGRect(x: 80, y: 40, width: 100, height: 24)

    let trigger = controller.menuPosition(
      in: window, side: .bottom, align: .center, gap: 4, point: nil)
    let strategy = try XCTUnwrap(trigger.strategy)
    XCTAssertEqual(strategy.type, .relative)
    XCTAssertEqual(strategy.relativeWindow?.id, window.id)
    XCTAssertEqual(strategy.relativeOffset.x, 130)
    XCTAssertEqual(strategy.relativeOffset.y, 64)
    XCTAssertEqual(trigger.placement, .bottom)

    let context = controller.menuPosition(
      in: window, side: .bottom, align: .center, gap: 4, point: CGPoint(x: 12, y: 7))
    let pointer = try XCTUnwrap(context.strategy)
    XCTAssertEqual(pointer.relativeWindow?.id, window.id)
    XCTAssertEqual(pointer.relativeOffset.x, 92)
    XCTAssertEqual(pointer.relativeOffset.y, 47)
    XCTAssertEqual(context.placement, .bottomStart)
  }
}
