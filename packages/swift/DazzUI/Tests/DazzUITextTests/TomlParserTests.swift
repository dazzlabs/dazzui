import XCTest

@testable import DazzUIText

final class TomlParserTests: XCTestCase {
  func testSectionsCommentsAndQuotes() {
    let source = """
      # a theme
      background = "#1a1b26"
      [colors]
      foreground = 'c0caf5'
      accent = "#7aa2f7" # trailing comment
      """

    let table = TomlTable(source)
    XCTAssertEqual(table["background"], "#1a1b26")
    XCTAssertEqual(table["colors.foreground"], "c0caf5")
    XCTAssertEqual(table["colors.accent"], "#7aa2f7")
    XCTAssertNil(table["missing"])
  }

  func testTypedReaders() {
    let table = TomlTable(
      values: [
        "count": "1_000",
        "mask": "0x1F",
        "ratio": "1.5",
        "enabled": "true",
        "disabled": "false",
        "word": "yes",
      ])

    XCTAssertEqual(table.int("count"), 1_000)
    XCTAssertEqual(table.int("mask"), 31)
    XCTAssertEqual(table.double("ratio"), 1.5)
    XCTAssertEqual(table.bool("enabled"), true)
    XCTAssertEqual(table.bool("disabled"), false)
    XCTAssertNil(table.bool("word"), "only TOML's own booleans read as Bool")
    XCTAssertNil(table.int("word"))
    XCTAssertNil(table.string("missing"))
  }
}
