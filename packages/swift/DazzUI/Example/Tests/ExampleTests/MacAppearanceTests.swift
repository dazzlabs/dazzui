import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class MacAppearanceTests: XCTestCase {
  private let families: [ThemeName] = [.macos15Light, .macos15Dark, .macos27Light, .macos27Dark]

  func testMacAppearanceDoesNotDependOnSystemSizingOrAppearance() {
    for name in ThemeName.allCases {
      let theme = Theme(name)
      XCTAssertEqual(theme.usesMacControls, families.contains(name), name.rawValue)
      XCTAssertEqual(
        theme.menuRadius, families.contains(name) ? theme.vars.framePopoverRadius : theme.vars.radiusLarge)
    }
    XCTAssertFalse(Theme(.brightLight, sizing: .system).usesMacControls)
    XCTAssertTrue(Theme(.macos27Light, sizing: .system).usesMacControls)
  }

  func testSwitchShapeFollowsFamily() {
    for name in families + [.brightLight] {
      let host = NSHostingView(rootView: DazzUI.Switch(checked: true).theme(name))
      let wide = name.family == .macos27
      XCTAssertEqual(host.fittingSize.width, wide ? 36 : 32)
      XCTAssertEqual(host.fittingSize.height, wide ? 16 : 18)
    }
  }

  func testMenuSheetReservesItsBorderAndKeepsRowsAtOneEmPlusPadding() {
    for name in families {
      let vars = name.variables
      let host = NSHostingView(rootView: MenuSheet {
        MenuRows(items: [
          MenuItem(label: "Rename", icon: AnyView(Image(systemName: "pencil"))),
          MenuItem(label: "Duplicate", shortcut: AnyView(KeyCap("⌘D"))),
          MenuItem(label: "Delete", disabled: true),
        ], tint: .neutral) {}
      }.theme(name))
      let row = vars.bodyMedium.size + 2 * vars.spacing15
      let inset = vars.spacing1 + vars.strokeHairline
      XCTAssertEqual(host.fittingSize.height, ceil(3 * row + 2 * inset))
    }
  }

  func testMacFieldFocusDoesNotReplaceErrorOrDisabledColors() {
    let theme = Theme(.macos27Dark)
    let vars = theme.vars
    func style(invalid: Bool = false, enabled: Bool = true, inline: Bool = false) -> FieldStyle {
      FieldStyle(vars: vars, tint: .danger, invalid: invalid, enabled: enabled, focused: true,
        mac: true, inline: inline)
    }
    XCTAssertEqual(style().glow, vars.focusRing)
    XCTAssertEqual(style(inline: true).surface, .clear)
    XCTAssertEqual(style(invalid: true, inline: true).surface, vars.ramp(.danger)[50])
    XCTAssertFalse(style(enabled: false, inline: true).glowing)
    XCTAssertNotEqual(style(enabled: false, inline: true).surface, .clear)
  }
}
