import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class ControlSurfaceTests: XCTestCase {
  private struct Probe: View {
    @Environment(\.surfaceMaterial) private var material
    @Environment(\.onControlGlass) private var onGlass
    @Environment(\.isGlassActive) private var glass
    let read: (SurfaceMaterial, Bool, Bool) -> Void

    var body: some View {
      Color.clear.frame(width: 40, height: 20).onAppear { read(material, onGlass, glass) }
    }
  }

  private func waitForProbes(_ ready: () -> Bool) {
    let deadline = Date().addingTimeInterval(2)
    while !ready() && Date() < deadline {
      RunLoop.main.run(until: Date().addingTimeInterval(0.01))
    }
    XCTAssertTrue(ready(), "The hosted probes did not appear")
  }

  func testOneSurfaceDoesNotChangeSiblingMaterialOrLayout() {
    var inner: SurfaceMaterial?
    var sibling: SurfaceMaterial?
    var feedback: Bool?
    var active: Bool?
    var reduced: Bool?
    let view = HStack(spacing: 0) {
      Probe { material, onGlass, drawsGlass in
        inner = material
        feedback = onGlass
        XCTAssertFalse(drawsGlass)
      }.controlSurface(cornerRadius: 9999, standardBackground: .white)
      Probe { material, onGlass, drawsGlass in
        sibling = material
        active = drawsGlass
        XCTAssertFalse(onGlass)
      }
      Probe { _, onGlass, _ in reduced = onGlass }
        .controlSurface(cornerRadius: 12, standardBackground: .white)
        .environment(
          \.accessibilityDisplayPreferences,
          AccessibilityDisplayPreferences(reduceTransparency: true))
    }.surfaceMaterial(.glass)
    let host = NSHostingView(rootView: view)
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 120, height: 20),
      styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    window.orderFront(nil)
    defer { window.orderOut(nil) }
    host.layoutSubtreeIfNeeded()
    waitForProbes { active != nil && feedback != nil && reduced != nil }
    XCTAssertNotNil(active)
    XCTAssertEqual(feedback, active)
    XCTAssertEqual(reduced, false)
    XCTAssertEqual(inner, .standard)
    XCTAssertEqual(sibling, .glass)
    XCTAssertEqual(host.fittingSize, CGSize(width: 120, height: 20))
  }

  func testToastKeepsSizeAndSharesItsGlassWithActions() {
    var feedback: Bool?
    var active: Bool?
    func fixture(_ material: SurfaceMaterial) -> some View {
      Toast(
        tint: .success, onDismiss: {},
        leading: { Probe { _, _, glass in active = glass } },
        message: { Text("Saved") },
        trailing: {
          Probe { material, onGlass, glass in
            feedback = onGlass
            XCTAssertEqual(material, .standard)
            XCTAssertFalse(glass)
          }
        }
      ).surfaceMaterial(material).id(material.rawValue)
    }
    let host = NSHostingView(rootView: fixture(.standard))
    let window = NSWindow(
      contentRect: NSRect(origin: .zero, size: host.fittingSize),
      styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    window.orderFront(nil)
    defer { window.orderOut(nil) }
    waitForProbes { active != nil && feedback != nil }
    // Measure both in the same window so pixel rounding uses the same scale.
    let standard = host.fittingSize
    XCTAssertEqual(feedback, false)
    active = nil
    feedback = nil
    host.rootView = fixture(.glass)
    waitForProbes { active != nil && feedback != nil }
    XCTAssertNotNil(active)
    XCTAssertEqual(feedback, active)
    XCTAssertEqual(host.fittingSize, standard)
  }
}
