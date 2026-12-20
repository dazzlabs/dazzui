import XCTest
import SwiftUI
import DazzMobileUI
@testable import DazzMobilePlayground

final class RenderTests: XCTestCase {
  @MainActor
  func testSharedCatalogAndNativeRendering() async throws {
    continueAfterFailure = false
    let windowScene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "scenes", withExtension: "json"))
    let scenes = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
    XCTAssertEqual(Set(mobileStories.map(\.id)), Set(scenes.keys))
    XCTAssertEqual(mobileStories.count, Set(mobileStories.map(\.id)).count)
    // Reuse the window and hosting graph across the catalog. A fresh identity
    // still gives each story its own state, without keeping thousands of
    // windows alive until the main run loop gets another turn.
    let window = UIWindow(windowScene: windowScene)
    window.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
    let host = UIHostingController(rootView: AnyView(EmptyView()))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
      window.isHidden = true
      window.rootViewController = nil
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let renderer = UIGraphicsImageRenderer(size: window.bounds.size, format: format)
    for family in ThemeFamily.allCases {
      for scheme in [ColorScheme.light, .dark] {
        for (index, story) in mobileStories.enumerated() {
          autoreleasepool {
            let id = "\(story.id) \(family) \(scheme)"
            host.rootView = AnyView(story.build().mobileTheme(family, colorScheme: scheme).id(id))
            host.view.frame = window.bounds
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
            let image = renderer.image { _ in
              XCTAssertTrue(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true), id)
            }
            XCTAssertNotNil(image.cgImage, id)
          }
          // Let UIKit finish pending removals and release the old view trees.
          if index.isMultiple(of: 16) { try await Task.sleep(for: .milliseconds(1)) }
        }
        print("Rendered \(mobileStories.count) stories in \(family) \(scheme)")
      }
    }
  }
}
