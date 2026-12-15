import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class PreferenceSectionTests: XCTestCase {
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
      let cardRow = max(vars.spacing11,
        vars.labelQuiet.lineHeight + 2 * (vars.preferencesRowPadding + vars.spacing2))
      XCTAssertEqual(height(.card), ceil(2 * cardRow + 3 * vars.strokeHairline),
        accuracy: 0.5, name.rawValue)
      let row = max(vars.preferencesGroupedMinHeight,
        vars.bodyMedium.lineHeight + 2 * vars.preferencesGroupedPadding)
      let edge = vars.preferencesGroupedEdgeWidth
      let joined = 2 * (row + edge) + vars.strokeHairline
      XCTAssertEqual(height(.grouped), ceil(joined), accuracy: 0.5, name.rawValue)
      let expected = name.family == .windows11 ? 2 * (row + 2 * edge) + vars.spacing1 : joined
      XCTAssertEqual(height(.automatic), ceil(expected), accuracy: 0.5, name.rawValue)
    }
  }
}
