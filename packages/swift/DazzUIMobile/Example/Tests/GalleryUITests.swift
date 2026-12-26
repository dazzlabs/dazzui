import XCTest

final class GalleryUITests: XCTestCase {
  func testActionMenuAndContextMenu() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    let menus = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Menus & Links")).firstMatch
    XCTAssertTrue(menus.waitForExistence(timeout: 10))
    menus.tap()
    let choose = app.buttons["Choose action"]
    XCTAssertTrue(choose.waitForExistence(timeout: 5))
    choose.tap()
    let pin = app.buttons["Pin"]
    XCTAssertTrue(pin.waitForExistence(timeout: 5))
    pin.tap()
    XCTAssertTrue(app.staticTexts["Menu: Pin"].firstMatch.waitForExistence(timeout: 5))
    app.buttons["Long press for actions"].press(forDuration: 1)
    let archive = app.buttons["Archive"]
    XCTAssertTrue(archive.waitForExistence(timeout: 5))
    archive.tap()
    XCTAssertTrue(app.staticTexts["Context: Archive"].firstMatch.waitForExistence(timeout: 5))
  }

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
