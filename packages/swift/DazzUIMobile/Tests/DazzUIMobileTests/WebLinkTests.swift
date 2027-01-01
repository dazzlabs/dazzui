import XCTest
@testable import DazzUIMobile

final class WebLinkTests: XCTestCase {
  func testOnlyHTTPSLinksWithHostsCanBeOpenedOrShared() {
    for share in [false, true] {
      let address = "https://example.org/page?q=a%20b#section"
      XCTAssertEqual(WebLink("Example", url: address, share: share).destination, address)
      for invalid in ["", "/relative", "https:///path", "http://example.org", "file:///etc", "javascript:alert(1)"] {
        let link = WebLink("Example", url: invalid, share: share)
        XCTAssertNil(link.destination)
        XCTAssertFalse(link.isAvailable)
      }
    }
  }
}
