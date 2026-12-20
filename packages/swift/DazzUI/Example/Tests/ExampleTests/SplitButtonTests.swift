import AppKit
import SwiftUI
import XCTest
@testable import DazzUI

@MainActor
final class SplitButtonTests: XCTestCase {
  func testLoadingKeepsTheOriginalButtonWidth() {
    for theme in [ThemeName.cobaltLight, .graphiteDark] {
      for variant in ControlVariant.allCases {
        func width(_ loading: Bool) -> CGFloat {
          NSHostingView(rootView: DazzUI.Button(
            "Synchronize", variant: variant, loading: loading, action: {}
          ).theme(theme)).fittingSize.width
        }
        XCTAssertEqual(width(false), width(true), "\(theme) \(variant)")
      }
    }
  }

  func testButtonGroupSharesOneEdge() {
    let single = NSHostingView(rootView: DazzUI.Button("Pull") {}.theme(.cobaltLight)).fittingSize
    let group = NSHostingView(rootView: DazzUI.ButtonGroup {
      DazzUI.Button("Pull") {}
      DazzUI.Button("Pull") {}
    }.theme(.cobaltLight)).fittingSize
    XCTAssertEqual(group.width, single.width * 2 - 1, accuracy: 1)
    XCTAssertEqual(group.height, single.height)
  }
}
