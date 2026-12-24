import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

final class IconSizingTests: XCTestCase {
  func testThemeScaleAndControlProfiles() {
    for name in ThemeName.allCases {
      let vars = name.variables
      XCTAssertEqual(vars.iconSmall, 12, name.rawValue)
      XCTAssertEqual(vars.iconMedium, 16, name.rawValue)
      XCTAssertEqual(vars.iconLarge, 20, name.rawValue)
      XCTAssertEqual(vars.metrics(.small).iconSize, vars.iconMedium)
      XCTAssertEqual(vars.metrics(.medium).iconSize, vars.iconMedium)
      XCTAssertEqual(vars.metrics(.large).iconSize, vars.iconMedium)
    }
  }

  @MainActor func testRenderedIconSizeAndOverrides() {
    for name in [ThemeName.cobaltLight, .omarchyNordLight, .omarchyNordDark, .frostDark] {
      let vars = name.variables
      let normal = NSHostingView(rootView: Icon(Image(systemName: "plus")).theme(name))
      XCTAssertEqual(normal.fittingSize, NSSize(width: vars.iconMedium, height: vars.iconMedium))
      let slot = NSHostingView(
        rootView: Icon(Image(systemName: "plus"))
          .environment(\.dazzIconSize, vars.iconSmall).theme(name))
      XCTAssertEqual(slot.fittingSize, NSSize(width: vars.iconSmall, height: vars.iconSmall))
      let explicit = NSHostingView(
        rootView: Icon(Image(systemName: "plus"), size: 10)
          .environment(\.dazzIconSize, vars.iconLarge).theme(name))
      XCTAssertEqual(explicit.fittingSize, NSSize(width: 10, height: 10))
    }
  }
}
