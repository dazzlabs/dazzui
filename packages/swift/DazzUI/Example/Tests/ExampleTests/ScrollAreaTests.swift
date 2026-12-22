import AppKit
@testable import DazzUI
import SwiftUI
import XCTest

@MainActor
final class ScrollAreaTests: XCTestCase {
  func testScrollAnchorsPreserveTheOtherAxisAndClamp() {
    let position = ScrollAreaPosition(
      frame: CGRect(x: -60, y: -75, width: 500, height: 400),
      viewport: CGSize(width: 200, height: 100))
    XCTAssertEqual(position.anchor(.horizontal, to: 600), UnitPoint(x: 1, y: 0.25))
    XCTAssertEqual(position.anchor(.vertical, to: -20), UnitPoint(x: 0.2, y: 0))
    XCTAssertEqual(position.anchor(.vertical, to: 150), UnitPoint(x: 0.2, y: 0.5))
    let fit = ScrollAreaPosition(frame: .zero, viewport: CGSize(width: 200, height: 100))
    XCTAssertEqual(fit.anchor(.vertical, to: 10), .topLeading)
  }

  func testScrollReaderReachesAnIntermediateOffset() throws {
    var move: ((CGFloat) -> Void)?
    let host = NSHostingView(rootView: ScrollViewReader { reader in
      ScrollView(.vertical, showsIndicators: false) {
        Color.white.frame(height: 400).id("document")
      }
      .onAppear {
        move = { offset in
          let position = ScrollAreaPosition(
            frame: CGRect(x: 0, y: 0, width: 200, height: 400),
            viewport: CGSize(width: 200, height: 100))
          reader.scrollTo("document", anchor: position.anchor(.vertical, to: offset))
        }
      }
    }.frame(width: 200, height: 100))
    let rect = NSRect(x: 0, y: 0, width: 200, height: 100)
    let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    let seek = try XCTUnwrap(move)
    let scroll = try XCTUnwrap(findScrollView(in: host))
    for offset: CGFloat in [150, 300, 0] {
      seek(offset)
      RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
      XCTAssertEqual(scroll.contentView.bounds.minY, offset, accuracy: 1)
    }
    withExtendedLifetime(window) {}
  }

  private func findScrollView(in view: NSView) -> NSScrollView? {
    if let scroll = view as? NSScrollView { return scroll }
    return view.subviews.compactMap { findScrollView(in: $0) }.first
  }

  func testOverlayFollowsNativeClipWithoutReservingSpace() throws {
    let host = NSHostingView(rootView: ScrollArea(alwaysShow: true) {
      Color.white.frame(height: 400)
    }.frame(width: 200, height: 100).theme(.cobaltLight))
    let rect = NSRect(x: 0, y: 0, width: 200, height: 100)
    let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    host.layoutSubtreeIfNeeded()

    let scroll = try XCTUnwrap(findScrollView(in: host))
    XCTAssertEqual(scroll.contentSize.width, 200)

    func thumbCenter() throws -> CGFloat {
      RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
      host.layoutSubtreeIfNeeded()
      let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: rect))
      host.cacheDisplay(in: rect, to: bitmap)
      let x = Int(CGFloat(bitmap.pixelsWide) * 195 / 200)
      let rows = (0..<bitmap.pixelsHigh).filter { y in
        guard let pixel = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { return false }
        return pixel.redComponent < 0.9
      }
      return CGFloat(try XCTUnwrap(rows.first) + XCTUnwrap(rows.last)) / (2 * CGFloat(bitmap.pixelsHigh))
    }

    let start = try thumbCenter()
    scroll.contentView.scroll(to: NSPoint(x: 0, y: 300))
    XCTAssertGreaterThan(abs(try thumbCenter() - start), 0.5)
    withExtendedLifetime(window) {}
  }
}
