import XCTest

final class GalleryUITests: XCTestCase {
  func testActionMenuAndContextMenu() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    let menus = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Menus & Links")).firstMatch
    XCTAssertTrue(menus.waitForExistence(timeout: 10))
    menus.tap()
    // Tap the label itself when SwiftUI exposes a separate row and label.
    // System menus can expose their actions as menu items or buttons.
    func trigger(_ label: String) -> XCUIElement {
      let button = app.buttons[label]
      XCTAssertTrue(button.waitForExistence(timeout: 10))
      let text = button.staticTexts[label].firstMatch
      return text.exists ? text : button
    }
    func select(_ title: String, expecting result: String) {
      let item = app.descendants(matching: .any).matching(
        NSPredicate(format: "label == %@", title)
      ).firstMatch
      XCTAssertTrue(item.waitForExistence(timeout: 10), app.debugDescription)
      item.tap()
      XCTAssertTrue(app.staticTexts[result].firstMatch.waitForExistence(timeout: 10), app.debugDescription)
    }

    trigger("Choose action").tap()
    select("Pin", expecting: "Menu: Pin")
    trigger("Long press for actions").press(forDuration: 1)
    select("Archive", expecting: "Context: Archive")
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
