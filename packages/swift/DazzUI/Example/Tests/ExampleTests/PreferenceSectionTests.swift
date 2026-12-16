import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class PreferenceSectionTests: XCTestCase {
  func testTopIconCentersOnFirstTitleLine() throws {
    for name in [ThemeName.brightLight, .emberDark, .windows11Light] {
      let vars = name.variables
      let host = NSHostingView(rootView: PreferenceSection {
        PreferenceRow(title: "Test passed", subtitle: "First line\nSecond line",
          align: .top, icon: { Color(.sRGB, red: 1, green: 0, blue: 0).frame(width: 12, height: 12) })
      }.frame(width: 320).theme(name))
      let window = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
        styleMask: .borderless, backing: .buffered, defer: false)
      window.isReleasedWhenClosed = false
      defer { window.close() }
      window.contentView = host
      window.orderFront(nil)
      RunLoop.current.run(until: Date().addingTimeInterval(0.05))
      host.layoutSubtreeIfNeeded()
      let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
      host.cacheDisplay(in: host.bounds, to: bitmap)
      let scale = CGFloat(bitmap.pixelsHigh) / host.bounds.height
      let x = Int((vars.preferencesGroupedInset + vars.preferencesGroupedEdgeWidth + 6) * scale)
      let pixels = (0..<bitmap.pixelsHigh).filter { y in
        guard let c = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { return false }
        return c.redComponent > 0.75 && c.greenComponent < 0.4 && c.blueComponent < 0.4
      }
      let center = CGFloat(try XCTUnwrap(pixels.first, name.rawValue) + XCTUnwrap(pixels.last) + 1) / (2 * scale)
      let expected = vars.preferencesGroupedEdgeWidth + vars.preferencesGroupedPadding
        + vars.bodyMedium.lineHeight / 2
      XCTAssertEqual(center, expected, accuracy: 1, name.rawValue)
    }
  }

  func testDefaultFramingAndExplicitVariants() {
    for name in ThemeName.allCases {
      let vars = name.variables
      func height(_ variant: PreferenceSectionVariant) -> CGFloat {
        NSHostingView(rootView: PreferenceSection(variant: variant) {
          PreferenceRow(title: "Language")
          PreferenceRow(title: "Updates")
        }.frame(width: 320).theme(name)).fittingSize.height
      }

      let plain = 2 * vars.preferencesRowMinHeight + vars.preferencesRowGap
      XCTAssertEqual(height(.plain), plain, accuracy: 0.5, name.rawValue)
      let row = max(vars.preferencesGroupedMinHeight,
        vars.bodyMedium.lineHeight + 2 * vars.preferencesGroupedPadding)
      let edge = vars.preferencesGroupedEdgeWidth
      let groupedHeight = 2 * (row + edge) + vars.strokeHairline
      XCTAssertEqual(height(.grouped), ceil(groupedHeight), accuracy: 0.5, name.rawValue)
      let expected = name.family == .windows11 ? 2 * (row + 2 * edge) + vars.spacing1 : groupedHeight
      XCTAssertEqual(height(.automatic), ceil(expected), accuracy: 0.5, name.rawValue)
    }
  }
}
