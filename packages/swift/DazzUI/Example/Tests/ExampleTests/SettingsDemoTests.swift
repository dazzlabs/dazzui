import AppKit
import DazzUI
import SwiftUI
import XCTest
@testable import Example

@MainActor
final class SettingsDemoTests: XCTestCase {
  func testSettingsPanes() throws {
    for (pane, theme) in [("翻译", ThemeName.brightLight), ("快捷键", .brightLight),
        ("外观", .brightLight), ("翻译", .studioDark)] {
      let host = NSHostingView(rootView: SettingsDemo(pane: pane)
        .frame(width: 840, height: 600)
        .theme(theme, sizing: .system, scaling: 1).overlayHost())
      let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 840, height: 600),
        styleMask: .borderless, backing: .buffered, defer: false)
      window.isReleasedWhenClosed = false
      defer { window.close() }
      window.contentView = host
      window.orderFront(nil)
      RunLoop.current.run(until: Date().addingTimeInterval(0.12))
      host.layoutSubtreeIfNeeded()
      let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
      host.cacheDisplay(in: host.bounds, to: bitmap)
      let data = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
      let snapshot = XCTAttachment(data: data, uniformTypeIdentifier: "public.png")
      snapshot.name = "\(pane)-\(theme.rawValue)"
      snapshot.lifetime = .keepAlways
      add(snapshot)
    }
  }
}
