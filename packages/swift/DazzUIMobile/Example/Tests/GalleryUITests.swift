import XCTest

final class GalleryUITests: XCTestCase {
  func testLaunchesSharedCatalog() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()

    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 10))
    for title in ["Catalog", "Flows", "Adaptive", "Themes"] {
      XCTAssertTrue(app.tabBars.buttons[title].exists, title)
    }
    XCTAssertTrue(app.tabBars.buttons["Catalog"].isSelected)

    let buttons = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Buttons")).firstMatch
    XCTAssertTrue(buttons.waitForExistence(timeout: 5))
    buttons.tap()
    XCTAssertTrue(app.buttons["Filled +1"].waitForExistence(timeout: 5))
    app.navigationBars.buttons["Back"].tap()
    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 5))
  }
}
