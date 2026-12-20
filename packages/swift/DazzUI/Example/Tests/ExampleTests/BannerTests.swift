import AppKit
import SwiftUI
import XCTest
@testable import DazzUI

@MainActor
final class BannerTests: XCTestCase {
  func testDarkBannerResolvesTextInsideItsTheme() throws {
    let surface = Theme(.cobaltDark).vars.colorSurface
    let host = NSHostingView(rootView: Banner("Sync failed", tint: .danger)
      .frame(width: 240).background(surface).theme(.cobaltDark))
    host.frame.size = host.fittingSize
    let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
    host.cacheDisplay(in: host.bounds, to: bitmap)
    // A dark red from the fallback light appearance has almost no green.
    // The dark theme's lighter ink should be visible above the tinted wash.
    var count = 0
    for y in (bitmap.pixelsHigh / 4)..<(bitmap.pixelsHigh * 3 / 4) {
      for x in 0..<(bitmap.pixelsWide / 2) {
        let pixel = try XCTUnwrap(bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB))
        if pixel.redComponent > 0.8 && pixel.greenComponent > 0.4 { count += 1 }
      }
    }
    XCTAssertGreaterThan(count, 10)
    withExtendedLifetime(window) {}
  }
}
