import AppKit
import DazzUI
import SwiftUI
import XCTest

@MainActor
final class ScrollAreaTests: XCTestCase {
  func testOverlayFollowsNativeClipWithoutReservingSpace() throws {
    let host = NSHostingView(rootView: ScrollArea(alwaysShow: true) {
      Color.white.frame(height: 400)
    }.frame(width: 200, height: 100).theme(.cobaltLight))
    let rect = NSRect(x: 0, y: 0, width: 200, height: 100)
    let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    host.layoutSubtreeIfNeeded()

    func findScrollView(in view: NSView) -> NSScrollView? {
      if let scroll = view as? NSScrollView { return scroll }
      return view.subviews.compactMap { findScrollView(in: $0) }.first
    }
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
