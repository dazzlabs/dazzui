import DazzUIDock
import Foundation
import XCTest

final class DockLayoutTests: XCTestCase {
  func testRoundtripByteArrayAndData() throws {
    let root: DockNode = .split(
      .horizontal,
      40,
      .tabs(["index", "readme"], active: "index"),
      .tabs(["app"], active: "app")
    )
    let original = DockLayout(root: root, bottomOpen: true, bottomPercent: 35)
    let panels: Set<String> = ["index", "app", "readme"]

    let bytes = try original.encode()
    let restoredFromBytes = try DockLayout.restore(bytes, panels: panels)
    XCTAssertEqual(restoredFromBytes, original)

    let data = Data(bytes)
    let restoredFromData = try DockLayout.restore(data, panels: panels)
    XCTAssertEqual(restoredFromData, original)
  }

  func testRestoreWireFormat() throws {
    let json = """
      {
        "version": 1,
        "root": {
          "axis": "vertical",
          "percent": 50,
          "first": { "tabs": ["index", "readme"], "active": "readme" },
          "second": { "tabs": ["app"], "active": "app" }
        },
        "bottomOpen": false,
        "bottomPercent": 30
      }
      """
    let restored = try DockLayout.restore(Array(json.utf8), panels: ["index", "app", "readme"])
    XCTAssertEqual(restored.version, 1)
    XCTAssertEqual(restored.bottomOpen, false)
    XCTAssertEqual(restored.bottomPercent, 30)
    XCTAssertEqual(
      restored.root,
      .split(
        .vertical,
        50,
        .tabs(["index", "readme"], active: "readme"),
        .tabs(["app"], active: "app")
      )
    )
  }

  func testRestoreRejectsInvalidInputs() {
    let panels: Set<String> = ["index", "app"]

    // Both tabs and axis in the same node.
    let ambiguousNode = """
      {
        "version": 1,
        "root": {
          "tabs": ["index", "app"],
          "active": "index",
          "axis": "horizontal",
          "percent": 50,
          "first": { "tabs": ["index"], "active": "index" },
          "second": { "tabs": ["app"], "active": "app" }
        },
        "bottomOpen": false,
        "bottomPercent": 30
      }
      """
    XCTAssertThrowsError(try DockLayout.restore(Array(ambiguousNode.utf8), panels: panels)) {
      error in
      XCTAssertEqual(error as? DockLayoutError, .invalidLayout)
    }

    // Unsupported version.
    let badVersion = """
      {
        "version": 2,
        "root": { "tabs": ["index", "app"], "active": "index" },
        "bottomOpen": false,
        "bottomPercent": 30
      }
      """
    XCTAssertThrowsError(try DockLayout.restore(Array(badVersion.utf8), panels: panels)) { error in
      XCTAssertEqual(error as? DockLayoutError, .invalidLayout)
    }

    // Out-of-range bottomPercent.
    let badBottomPercent = """
      {
        "version": 1,
        "root": { "tabs": ["index", "app"], "active": "index" },
        "bottomOpen": true,
        "bottomPercent": 90
      }
      """
    XCTAssertThrowsError(try DockLayout.restore(Array(badBottomPercent.utf8), panels: panels)) {
      error in
      XCTAssertEqual(error as? DockLayoutError, .invalidLayout)
    }

    // Active tab not present in tabs.
    let badActive = """
      {
        "version": 1,
        "root": { "tabs": ["index", "app"], "active": "missing" },
        "bottomOpen": false,
        "bottomPercent": 30
      }
      """
    XCTAssertThrowsError(try DockLayout.restore(Array(badActive.utf8), panels: panels)) { error in
      XCTAssertEqual(error as? DockLayoutError, .invalidLayout)
    }

    // Mismatched panels set (duplicate or missing panel).
    let duplicatePanel = """
      {
        "version": 1,
        "root": { "tabs": ["index", "index"], "active": "index" },
        "bottomOpen": false,
        "bottomPercent": 30
      }
      """
    XCTAssertThrowsError(try DockLayout.restore(Array(duplicatePanel.utf8), panels: panels)) {
      error in
      XCTAssertEqual(error as? DockLayoutError, .invalidLayout)
    }

    // Malformed JSON.
    XCTAssertThrowsError(try DockLayout.restore(Array("{not json".utf8), panels: panels))
  }
}
