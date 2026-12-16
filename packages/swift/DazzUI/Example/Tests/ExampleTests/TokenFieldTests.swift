import XCTest
@testable import DazzUI

final class TokenFieldTests: XCTestCase {
  func testPastePreservesOrderAndIgnoresDuplicatesAndEmptyLabels() {
    XCTAssertEqual(
      TokenField.appending(" Design, A；B;  \r\n A，C\tD ", to: ["Design"], options: [], creatable: true),
      ["Design", "A", "B", "C", "D"])
  }

  func testRestrictedPasteCannotCreateANewLabel() {
    XCTAssertEqual(
      TokenField.appending("Design,Unknown;Support", to: ["Engineering"],
                           options: ["Design", "Support"], creatable: false),
      ["Engineering", "Design", "Support"])
  }
}
