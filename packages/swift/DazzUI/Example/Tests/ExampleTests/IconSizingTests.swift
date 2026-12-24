import AppKit
import SwiftUI
import XCTest

@testable import DazzUI
@testable import Example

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

  func testDefaultSystemIconsProvideNonEmptyPhosphorGeometry() {
    for icon in SystemIcon.allCases {
      let glyph = IconSet.default.glyph(for: icon)
      guard case .vector(let viewBox, let commands) = glyph.storage else {
        XCTFail("Expected Phosphor vector glyph for \(icon.rawValue)")
        continue
      }
      XCTAssertEqual(viewBox, 256, icon.rawValue)
      XCTAssertFalse(commands.isEmpty, icon.rawValue)
    }
  }

  func testIconSetMergingAndPartialOverrides() {
    let base = IconSet([
      .search: .system("magnifyingglass"),
      .close: .system("xmark"),
    ])
    let nested = base.merging(IconSet([
      .close: .system("xmark.circle"),
    ]))

    XCTAssertEqual(nested.glyph(for: .search), .system("magnifyingglass"))
    XCTAssertEqual(nested.glyph(for: .close), .system("xmark.circle"))
    XCTAssertEqual(nested.glyph(for: .check), IconSet.default.glyph(for: .check))
  }

  @MainActor func testSystemIconAndExamplePacksRenderAtExpectedSize() {
    for pack in IconPack.allCases {
      for icon in SystemIcon.allCases {
        let host = NSHostingView(
          rootView: Icon(icon, size: 16)
            .exampleIconPack(pack)
            .theme(.cobaltLight)
        )
        XCTAssertEqual(host.fittingSize, NSSize(width: 16, height: 16), "\(pack.rawValue).\(icon.rawValue)")
      }
    }

    for storyIcon in ExampleIcon.allCases {
      for pack in IconPack.allCases {
        let host = NSHostingView(
          rootView: Icon(storyIcon.glyph, size: 18)
            .exampleIconPack(pack)
            .theme(.cobaltLight)
        )
        XCTAssertEqual(host.fittingSize, NSSize(width: 18, height: 18), "\(pack.rawValue).\(storyIcon.rawValue)")
      }
    }
  }
}
