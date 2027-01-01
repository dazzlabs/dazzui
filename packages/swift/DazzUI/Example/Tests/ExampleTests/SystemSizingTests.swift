import AppKit
import SwiftUI
import XCTest

@testable import DazzUI
@testable import Example

@MainActor
final class SystemSizingTests: XCTestCase {
  private func scaled(_ base: SystemSizingMetrics, by scale: CGFloat) -> SystemSizingMetrics {
    SystemSizingMetrics(bodyFontSize: base.bodyFontSize * scale, controls: base.controls.map {
      .init(fontSize: $0.fontSize * scale, height: $0.height * scale)
    })
  }

  func testRegistryFiresRegisteredListenersUntilRemoved() {
    let ticker = SystemSizingTicker()
    let first = UUID()
    let second = UUID()
    var calls = 0
    ticker.add(first) { XCTFail("Removed listener fired") }
    ticker.add(second) { calls += 1 }
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(ticker.listenerCount, 2)
    XCTAssertTrue(ticker.isRunning)
    ticker.remove(first)
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(ticker.listenerCount, 1)
    XCTAssertTrue(ticker.isRunning)
    ticker.fire()
    XCTAssertEqual(calls, 1)
    ticker.fire()
    XCTAssertEqual(calls, 2)
    ticker.remove(second)
    XCTAssertFalse(ticker.isRunning)
    XCTAssertEqual(ticker.listenerCount, 0)
    ticker.fire()
    XCTAssertEqual(calls, 2)
  }

  func testListenerCanRemoveItselfWhileFiring() {
    let ticker = SystemSizingTicker()
    let selfRemoving = UUID()
    let remaining = UUID()
    var selfRemovingCalls = 0
    var remainingCalls = 0
    ticker.add(selfRemoving) {
      selfRemovingCalls += 1
      ticker.remove(selfRemoving)
    }
    ticker.add(remaining) {
      remainingCalls += 1
    }
    ticker.fire()
    XCTAssertEqual(selfRemovingCalls, 1)
    XCTAssertEqual(remainingCalls, 1)
    XCTAssertEqual(ticker.listenerCount, 1)
    XCTAssertTrue(ticker.isRunning)
    ticker.fire()
    XCTAssertEqual(selfRemovingCalls, 1)
    XCTAssertEqual(remainingCalls, 2)
    ticker.remove(remaining)
    XCTAssertEqual(ticker.listenerCount, 0)
    XCTAssertFalse(ticker.isRunning)
  }

  func testInactiveHostReceivesChangesWithoutPolling() {
    let ticker = SystemSizingTicker()
    var calls = 0
    ticker.add(1, active: false) { calls += 1 }
    XCTAssertFalse(ticker.isRunning)
    ticker.fire(activeOnly: true)
    XCTAssertEqual(calls, 0)
    ticker.fire()
    XCTAssertEqual(calls, 1)
    ticker.remove(1)
    ticker.fire()
    XCTAssertEqual(calls, 1)
  }

  func testReadsNativeFontsAndControlSizes() {
    let metrics = SystemSizingMetrics.read()
    let body = NSFont.preferredFont(forTextStyle: .body, options: [:]).pointSize
    XCTAssertEqual(metrics.bodyFontSize, body)
    let sizes: [(DazzUI.ControlSize, NSControl.ControlSize)] = [
      (.small, .small), (.medium, .regular), (.large, .large),
    ]
    XCTAssertEqual(metrics.controls.count, sizes.count)
    for (size, native) in sizes {
      let control = metrics.control(size)
      XCTAssertEqual(
        control.fontSize, NSFont.systemFontSize(for: native) * body / NSFont.systemFontSize,
        accuracy: 0.001)
      XCTAssertGreaterThan(control.height, control.fontSize)
    }
    XCTAssertEqual(Theme(.cobaltLight).sizing, .design)
    XCTAssertEqual(Theme(.cobaltLight, sizing: .system).vars.bodyMedium.size, body)
  }

  func testAllThemesResolveSystemSizingWithoutChangingPaintOrTimings() {
    let native = SystemSizingMetrics.read()
    for name in ThemeName.allCases {
      let design = name.variables
      for scale in [CGFloat(1), 1.5, 2.25] {
        let metrics = scaled(native, by: scale)
        let vars = Theme(name, sizing: .system, metrics: metrics).vars
        let layoutScale = metrics.bodyFontSize / design.bodyMedium.size
        XCTAssertEqual(vars.bodyMedium.size, metrics.bodyFontSize, accuracy: 0.001)
        XCTAssertEqual(vars.bodyMedium.lineHeight, design.bodyMedium.lineHeight * layoutScale, accuracy: 0.001)
        XCTAssertEqual(vars.spacing4, design.spacing4 * layoutScale, accuracy: 0.001)
        XCTAssertEqual(vars.controlSmallPaddingInline, design.controlSmallPaddingInline * layoutScale, accuracy: 0.001)
        XCTAssertEqual(vars.iconMedium, design.iconMedium * layoutScale, accuracy: 0.001)
        XCTAssertEqual(vars.strokeHairline, design.strokeHairline)
        XCTAssertEqual(vars.radiusMedium, design.radiusMedium)
        XCTAssertEqual(vars.focusWidth, design.focusWidth)
        XCTAssertEqual(vars.motionDuration, design.motionDuration)
        XCTAssertEqual(vars.colorSurface, design.colorSurface)
        XCTAssertEqual(vars.controlColorFilledContent, design.controlColorFilledContent)
        for size in DazzUI.ControlSize.allCases {
          XCTAssertEqual(vars.metrics(size).size, metrics.control(size).height)
          XCTAssertEqual(vars.metrics(size).content.size, metrics.control(size).fontSize, accuracy: 0.001)
          let host = NSHostingView(rootView: DazzUI.Button(size: size, action: {}) { Text("Save 保存") }
            .environment(\.theme, Theme(name, sizing: .system, metrics: metrics)))
          XCTAssertEqual(host.fittingSize.height, metrics.control(size).height, accuracy: 0.001)
        }
      }
    }
  }

  func testUserScalingComposesWithBothSizingModes() {
    let native = scaled(SystemSizingMetrics.read(), by: 1.5)
    for name in ThemeName.allCases {
      for sizing in ThemeSizing.allCases {
        let base = Theme(name, sizing: sizing, metrics: native)
        let original = base.vars
        var theme = base
        for factor in [CGFloat(0.85), 1.10, 1.15, 1] {
          theme = theme.scaled(to: factor)
          let vars = theme.vars
          XCTAssertEqual(theme.scaling, factor)
          XCTAssertEqual(theme == base, factor == 1)
          XCTAssertEqual(vars.bodyMedium.size, original.bodyMedium.size * factor, accuracy: 0.001)
          XCTAssertEqual(vars.headlineLarge.lineHeight, original.headlineLarge.lineHeight * factor, accuracy: 0.001)
          XCTAssertEqual(vars.frameSidebarWidth, original.frameSidebarWidth * factor)
          XCTAssertEqual(vars.dialogWidth, original.dialogWidth * factor)
          XCTAssertEqual(vars.spacing4, original.spacing4 * factor)
          XCTAssertEqual(vars.radiusFull, original.radiusFull)
          XCTAssertEqual(vars.radiusSmall, original.radiusSmall == original.radiusFull
            ? original.radiusFull : original.radiusSmall * factor)
          XCTAssertEqual(vars.colorSurface, original.colorSurface)
          XCTAssertEqual(vars.motionDuration, original.motionDuration)
          XCTAssertEqual(vars.strokeHairline, original.strokeHairline)
          XCTAssertEqual(vars.focusWidth, original.focusWidth)
          XCTAssertEqual(vars.dialogTransitionScale, original.dialogTransitionScale)
          XCTAssertEqual(vars.badgeLineHeight, original.badgeLineHeight)
          for size in DazzUI.ControlSize.allCases {
            let a = original.metrics(size)
            let b = vars.metrics(size)
            XCTAssertEqual(b.size, a.size * factor, accuracy: 0.001)
            XCTAssertEqual(b.content.size, a.content.size * factor, accuracy: 0.001)
            XCTAssertEqual(b.content.lineHeight, a.content.lineHeight * factor, accuracy: 0.001)
            XCTAssertEqual(b.gap, a.gap * factor)
            XCTAssertEqual(b.paddingInline, a.paddingInline * factor)
            XCTAssertEqual(b.iconSize, a.iconSize * factor)
          }
        }
        XCTAssertEqual(theme.vars.storageIdentity, original.storageIdentity)
      }
    }
  }

  func testAbsoluteScalingAndCache() {
    let base = Theme(.cobaltLight)
    let large = Theme(.cobaltLight, scaling: 1.15)
    XCTAssertEqual(large.vars.storageIdentity, base.scaled(to: 1.15).vars.storageIdentity)
    XCTAssertEqual(large.scaled(to: 0.85), Theme(.cobaltLight, scaling: 0.85))
    for invalid in [CGFloat.zero, -1, .infinity, .nan] {
      XCTAssertEqual(large.scaled(to: invalid), base)
    }
    var vars = base.vars
    vars.spacing4 = 40
    let custom = Theme(vars: vars, colorScheme: .light)
    XCTAssertEqual(custom.scaled(to: 0.85).vars.spacing4, 34)
    XCTAssertEqual(custom.scaled(to: 1.15).scaled(to: 1), custom)
  }

  func testRenderedUserScaledControls() {
    for sizing in ThemeSizing.allCases {
      for factor in [CGFloat(0.85), 1, 1.10, 1.15] {
        let base = Theme(.cobaltLight, sizing: sizing).vars
        let button = NSHostingView(rootView: DazzUI.Button(size: .medium, action: {}) { Text("Save") }
          .theme(.cobaltLight, sizing: sizing, scaling: factor))
        // NSHostingView rounds its fitting size up to whole points. The token
        // tests above check the fractional values before AppKit measures them.
        XCTAssertEqual(button.fittingSize.height, ceil(base.controlMediumSize * factor))
        let icon = NSHostingView(rootView: Icon(Image(systemName: "plus"))
          .theme(family: .cobalt, mode: .light, sizing: sizing, scaling: factor))
        XCTAssertEqual(icon.fittingSize.width, ceil(base.iconMedium * factor))
      }
    }
  }

  @MainActor private final class Model: ObservableObject {
    @Published var metrics = SystemSizingMetrics.read()
    @Published var sizing: ThemeSizing = .system
    @Published var scaling: CGFloat = 1
  }

  private struct EditingFixture: View {
    @ObservedObject var model: Model
    @State private var text = "Keep this selection"
    var body: some View {
      DazzUI.TextField(text: $text)
        .modifier(
          SystemThemeModifier(
            name: .cobaltLight, sizing: model.sizing, scaling: model.scaling,
            readMetrics: { model.metrics }
          )
        )
        .frame(width: 320)
    }
  }

  private func descendants(_ view: NSView) -> [NSView] {
    [view] + view.subviews.flatMap { descendants($0) }
  }

  func testLiveSizingPreservesNativeEditorAndSelection() throws {
    let native = SystemSizingMetrics.read()
    let model = Model()
    let host = NSHostingView(rootView: EditingFixture(model: model))
    host.frame = NSRect(x: 0, y: 0, width: 400, height: 160)
    let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
    window.contentView = host
    window.makeKeyAndOrderFront(nil)
    defer { window.orderOut(nil); window.contentView = nil }
    host.layoutSubtreeIfNeeded()
    let field = try XCTUnwrap(descendants(host).compactMap { $0 as? NSTextField }.first)
    window.makeFirstResponder(field)
    let editor = try XCTUnwrap(field.currentEditor())
    editor.selectedRange = NSRange(location: 5, length: 4)
    for scale in [CGFloat(1.5), 2.25, 1] {
      model.metrics = scaled(native, by: scale)
      // Deliver the same refresh as a native typography change, using the injected metrics.
      SystemSizingTicker.shared.fire()
      RunLoop.main.run(until: Date().addingTimeInterval(0.05))
      host.layoutSubtreeIfNeeded()
      let current = try XCTUnwrap(descendants(host).compactMap { $0 as? NSTextField }.first)
      XCTAssertTrue(current === field)
      XCTAssertEqual(current.stringValue, "Keep this selection")
      XCTAssertEqual(editor.selectedRange, NSRange(location: 5, length: 4))
      XCTAssertEqual(current.font?.pointSize ?? 0, native.control(.medium).fontSize * scale, accuracy: 0.001)
    }
    for sizing in [ThemeSizing.system, .design] {
      model.sizing = sizing
      let base = Theme(.cobaltLight, sizing: sizing).vars.controlMediumContent.size
      for factor in [CGFloat(0.85), 1.10, 1.15, 1] {
        model.scaling = factor
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        host.layoutSubtreeIfNeeded()
        XCTAssertTrue(field.currentEditor() === editor)
        XCTAssertEqual(editor.selectedRange, NSRange(location: 5, length: 4))
        XCTAssertEqual(field.font?.pointSize ?? 0, base * factor, accuracy: 0.001)
      }
    }
    XCTAssertEqual(field.stringValue, "Keep this selection")
    XCTAssertEqual(field.font?.pointSize ?? 0, Theme.default.vars.controlMediumContent.size, accuracy: 0.001)
  }

  func testEveryStoryRendersAtLargestTestedSystemSize() throws {
    let metrics = scaled(SystemSizingMetrics.read(), by: 2.25)
    for name in [ThemeName.cobaltLight, .cobaltDark] {
      for story in GalleryStories.all {
        let host = NSHostingView(rootView: story.preview.makeView()
          .environment(\.theme, Theme(name, sizing: .system, metrics: metrics))
          .frame(width: 960, height: 720).overlayHost())
        host.frame = NSRect(x: 0, y: 0, width: 960, height: 720)
        host.layoutSubtreeIfNeeded()
        let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds), story.id)
        host.cacheDisplay(in: host.bounds, to: bitmap)
        XCTAssertGreaterThan(bitmap.pixelsWide, 0, story.id)
      }
    }
  }
}
