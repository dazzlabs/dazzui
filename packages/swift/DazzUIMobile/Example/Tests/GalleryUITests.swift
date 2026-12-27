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

  func testInteractiveBackRestoresCatalog() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Buttons")).firstMatch
    XCTAssertTrue(row.waitForExistence(timeout: 10))
    row.tap()
    XCTAssertTrue(app.buttons["Filled +1"].waitForExistence(timeout: 5))
    let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.006, dy: 0.48))
    let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.48))
    start.press(forDuration: 0.05, thenDragTo: end)
    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 5))
    XCTAssertTrue(row.waitForExistence(timeout: 5))
  }

  func testSelectedChipLabelsAndInspector() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Segmented & Chips")).firstMatch
    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 10))
    if !row.isHittable { app.swipeUp() }
    XCTAssertTrue(row.waitForExistence(timeout: 5))
    row.tap()
    let inspector = app.buttons["Interactive Inspector"]
    XCTAssertTrue(inspector.waitForExistence(timeout: 5), app.debugDescription)
    inspector.tap()
    XCTAssertFalse(app.switches["Disabled"].exists)
    for label in ["Native", "Themed"] {
      let chip = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
      XCTAssertTrue(chip.waitForExistence(timeout: 5), app.debugDescription)
      XCTAssertGreaterThan(chip.frame.width, chip.frame.height)
    }
  }

  func testCatalogSearchAndClear() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 10))
    let field = app.searchFields["Search components"]
    if !field.isHittable { app.swipeDown() }
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    field.tap()
    field.typeText("button")
    let buttons = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Buttons")).firstMatch
    XCTAssertTrue(buttons.waitForExistence(timeout: 5))
    XCTAssertTrue(buttons.isHittable)
    let menus = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Menus & Links")).firstMatch
    XCTAssertFalse(menus.exists)
    field.buttons.firstMatch.tap()
    XCTAssertTrue(menus.waitForExistence(timeout: 5))
  }

  func testQuickNoteValidationRemainsVisibleWhileEditing() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 10))
    let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Text Input")).firstMatch
    for _ in 0..<5 {
      if row.exists && row.isHittable { break }
      app.swipeUp(velocity: .slow)
    }
    row.tap()
    let note = app.textFields.firstMatch
    XCTAssertTrue(note.waitForExistence(timeout: 5))
    note.tap()
    note.typeText("ab")
    let error = app.staticTexts["Note must be at least 4 characters."]
    XCTAssertTrue(error.waitForExistence(timeout: 5))
    XCTAssertLessThanOrEqual(error.frame.maxY, note.frame.minY)
    note.typeText("cd")
    XCTAssertTrue(error.waitForNonExistence(timeout: 5))
  }

  func testThemePreviewWithCatalogDetailOpen() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launch()
    let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Buttons")).firstMatch
    XCTAssertTrue(row.waitForExistence(timeout: 10))
    row.tap()
    XCTAssertTrue(app.buttons["Filled +1"].waitForExistence(timeout: 5))
    app.tabBars.buttons["Themes"].tap()
    XCTAssertTrue(app.navigationBars["Themes"].waitForExistence(timeout: 5))
    app.swipeUp()
    let preview = app.buttons["Preview Theme Sheet"]
    XCTAssertTrue(preview.waitForExistence(timeout: 5))
    preview.tap()
    let done = app.buttons["Done"].firstMatch
    XCTAssertTrue(done.waitForExistence(timeout: 5))
    XCTAssertFalse(app.staticTexts["Unified Native Sheet"].exists)
    done.tap()
    XCTAssertTrue(done.waitForNonExistence(timeout: 5))
    app.tabBars.buttons["Catalog"].tap()
    XCTAssertTrue(app.buttons["Filled +1"].waitForExistence(timeout: 5))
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
    app.navigationBars.buttons.firstMatch.tap()
    XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 5))
  }
}
