import AppKit
import class NativeAPI.DisplayManager
import class NativeAPI.FullBleedHostingView
import class NativeAPI.Window
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class DesktopPrimitivesTests: XCTestCase {
  func testFilePickerModesAndExtensionFilters() {
    var picker = FilePicker(extensions: [".PNG", "jpg", "", "..."])
    XCTAssertEqual(picker.mode, .openFile)
    XCTAssertEqual(picker.fileTypes, [".png", ".jpg"])
    let paths = ["/tmp/skip.txt", "/tmp/示例 image.PnG", "/tmp/photo.JPG", "/tmp/photo.jpg.txt"]
    XCTAssertEqual(picker.acceptedPaths(paths), [paths[1]])

    picker.multiple = true
    XCTAssertEqual(picker.mode, .openFiles)
    XCTAssertEqual(picker.acceptedPaths(paths), [paths[1], paths[2]])
    picker.extensions = ["..TXT."]
    XCTAssertEqual(picker.fileTypes, [".txt"])
    XCTAssertEqual(picker.acceptedPaths(paths), [paths[0], paths[3]])
    picker.extensions = []
    XCTAssertEqual(picker.acceptedPaths(paths), paths)
  }

  func testFilePickerHandlesSelectionsWithoutPaths() {
    var picker = FilePicker(extensions: ["png"])
    var reads: [UInt] = []
    func pick() -> [FilePicker.Selection] {
      picker.embeddedFiles(
        count: 3, name: { ["skip.txt", "first.PNG", "second.png"][Int($0)] },
        mimeType: { _ in "image/png" },
        data: { reads.append($0); return $0 == 1 ? "AA==" : "" })
    }
    let first = FilePicker.Selection.file(name: "first.PNG", mimeType: "image/png", dataBase64: "AA==")
    XCTAssertNil(first.path)
    XCTAssertEqual(pick(), [first])
    XCTAssertEqual(reads, [1])
    picker.multiple = true
    XCTAssertEqual(pick(), [first, .file(name: "second.png", mimeType: "image/png", dataBase64: "")])
    XCTAssertEqual(reads, [1, 1, 2])
    picker.directory = true
    XCTAssertTrue(pick().isEmpty)
  }

  func testDateSegmentStartsNewDraftAtCaret() {
    XCTAssertEqual(dateSegmentDraft("312", replacing: "12", digits: 2), "3")
    XCTAssertEqual(dateSegmentDraft("132", replacing: "12", digits: 2), "3")
    XCTAssertEqual(dateSegmentDraft("123", replacing: "12", digits: 2), "3")
    XCTAssertEqual(dateSegmentDraft("092025", replacing: "2025", digits: 4), "09")
    XCTAssertEqual(dateSegmentDraft("0", replacing: "01", digits: 2), "0")
    XCTAssertNil(dateSegmentDraft("x", replacing: "12", digits: 2))
  }

  func testEditorCommandsPassThroughCompositionAndModifiedReturn() {
    XCTAssertEqual(EditorCommand(.recorded(.init(modifiers: [], key: "return")), composing: false), .submit)
    XCTAssertNil(EditorCommand(.recorded(.init(modifiers: [.shift], key: "return")), composing: false))
    XCTAssertNil(EditorCommand(.recorded(.init(modifiers: [.meta], key: "return")), composing: false))
    XCTAssertEqual(EditorCommand(.recorded(.init(modifiers: [.fn], key: "up")), composing: false), .up)
    XCTAssertNil(EditorCommand(.recorded(.init(modifiers: [], key: "return")), composing: true))
    XCTAssertNil(EditorCommand(.recorded(.init(modifiers: [], key: "down")), composing: true))
    XCTAssertNil(EditorCommand(.cancel, composing: true))
    XCTAssertNil(EditorCommand(.clear, composing: true))
  }

  func testNativeShortcutNamesPreserveDazzUIGlyphs() {
    XCTAssertEqual(formatShortcut(.init(key: "t", modifiers: [.alt, .meta])), "⌥⌘T")
    XCTAssertEqual(formatShortcut(.init(key: "left", modifiers: [.ctrl])), "⌃←")
    XCTAssertEqual(formatShortcut(.init(key: "space", modifiers: [.alt])), "⌥ Space")
    XCTAssertEqual(formatShortcut(.init(key: "return", modifiers: [.meta])), "⌘↩")
    XCTAssertEqual(formatShortcut(.init(key: "f12", modifiers: [])), "F12")
    XCTAssertNil(formatShortcut(.init(key: "a", modifiers: [.shift])))
  }

  func testFilePickerSupportsMultipleFoldersForDialogsAndDrops() {
    var picker = FilePicker(directory: true, extensions: ["png"])
    let folders = ["/tmp/first", "/tmp/second"]
    XCTAssertEqual(picker.mode, .selectFolder)
    XCTAssertTrue(picker.fileTypes.isEmpty)
    XCTAssertEqual(picker.acceptedPaths(folders), [folders[0]])

    picker.multiple = true
    XCTAssertEqual(picker.mode, .selectFolders)
    XCTAssertTrue(picker.isSupported)
    XCTAssertTrue(picker.fileTypes.isEmpty)
    XCTAssertEqual(picker.acceptedPaths(folders), folders)
  }

  func testModalFocusRestoresOnceInTheCapturedWindow() throws {
    let host = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 200, height: 80),
      styleMask: .titled, backing: .buffered, defer: false)
    host.isReleasedWhenClosed = false
    defer { host.close() }
    let window = try XCTUnwrap(NativeAPI.Window.createWithNativeWindow(
      Unmanaged.passUnretained(host).toOpaque()))
    let field = NSTextField(frame: NSRect(x: 10, y: 10, width: 160, height: 24))
    host.contentView?.addSubview(field)
    XCTAssertTrue(host.makeFirstResponder(field))
    let editor = try XCTUnwrap(host.firstResponder)
    let restorer = ModalFocusRestorer()
    restorer.captureAndClearFocus(in: window)
    XCTAssertFalse(host.firstResponder === editor)
    restorer.restoreFocus()
    XCTAssertTrue(host.firstResponder === editor)
    window.clearFocus()
    restorer.restoreFocus()
    XCTAssertFalse(host.firstResponder === editor)
  }

  func testWindowDragTargetsPressWindowWhenCursorCrossesIntoAnotherWindow() async throws {
    let screen = try XCTUnwrap(NSScreen.screens.first)
    let x = screen.visibleFrame.midX
    let y = screen.visibleFrame.midY
    func showWindow(at left: CGFloat) -> NSWindow {
      let window = NSWindow(
        contentRect: NSRect(x: left, y: y - 40, width: 120, height: 80),
        styleMask: .borderless, backing: .buffered, defer: false)
      window.contentView = NSHostingView(rootView: WindowDragRegion())
      window.level = .floating
      window.orderFrontRegardless()
      return window
    }
    let left = showWindow(at: x - 120)
    let right = showWindow(at: x)
    defer {
      left.orderOut(nil)
      right.orderOut(nil)
    }

    // Ordering a window is asynchronous. Wait for both test points to be
    // visible to the window server before exercising NativeAPI.
    func owner(at x: CGFloat) -> Int {
      NSWindow.windowNumber(at: NSPoint(x: x, y: y), belowWindowWithWindowNumber: 0)
    }
    for _ in 0..<50 {
      if owner(at: x - 4) == left.windowNumber, owner(at: x + 4) == right.windowNumber { break }
      try await Task.sleep(nanoseconds: 10_000_000)
    }

    let top = screen.frame.maxY - y
    let click = WindowDragRegion.targetWindow(cursor: .init(x: x + 4, y: top))
    XCTAssertEqual(click?.nativeNumber, Int64(right.windowNumber))
    let drag = WindowDragRegion.targetWindow(cursor: .init(x: x + 4, y: top), dx: 8)
    XCTAssertEqual(drag?.nativeNumber, Int64(left.windowNumber))
  }

  func testWindowPointerDragRetargetsAndEndsOnRelease() async throws {
    let first = try XCTUnwrap(NativeAPI.Window.create())
    let second = try XCTUnwrap(NativeAPI.Window.create())
    defer {
      _ = first.close()
      _ = second.close()
    }

    let display = try XCTUnwrap(NativeAPI.DisplayManager.shared.getPrimary())
    let workArea = display.workArea
    second.setBounds(.init(x: workArea.x + 80, y: 0, width: 240, height: 120))
    let start = second.position

    XCTAssertFalse(first.isFollowingPointer)
    XCTAssertTrue(first.followPointer())
    XCTAssertTrue(first.isFollowingPointer)
    XCTAssertFalse(second.isFollowingPointer)

    XCTAssertTrue(second.followPointer())
    XCTAssertFalse(first.isFollowingPointer)
    XCTAssertTrue(second.isFollowingPointer)

    // No button is held. NativeAPI reports release on the next tracking tick.
    for _ in 0..<50 {
      if !second.isFollowingPointer { break }
      try await Task.sleep(nanoseconds: 10_000_000)
    }
    XCTAssertFalse(second.isFollowingPointer)
    XCTAssertEqual(second.position.x, start.x, accuracy: 0.5)
    XCTAssertEqual(second.position.y, max(start.y, workArea.y), accuracy: 0.5)
  }

  func testWindowDragUsesWorkAreaOfDisplayAtTopEdge() {
    let displays = [
      WindowDragDisplay(bounds: .init(x: 0, y: 0, width: 1440, height: 900), workAreaTop: 24),
      WindowDragDisplay(bounds: .init(x: -1200, y: -200, width: 1200, height: 900), workAreaTop: -170),
    ]
    func inset(_ x: Double, _ y: Double) -> Double {
      WindowDragDisplay.topInset(
        for: .init(x: x, y: y, width: 400, height: 300), on: displays)
    }
    XCTAssertEqual(inset(200, 10), 14)
    XCTAssertEqual(inset(200, 30), 0)
    XCTAssertEqual(inset(-800, -190), 20)
    XCTAssertEqual(inset(-200, 10), 14)
    // The top edge is in a gap. Most of the window overlaps the primary display.
    XCTAssertEqual(inset(-50, -50), 74)
    XCTAssertEqual(inset(2000, -50), 0)
  }

  // MARK: - P0: TypeStyle metrics cache

  func testTypeStyleNaturalLineHeightIsCachedByFamilyAndSize() {
    TypeMetricsCache.shared.resetForTesting()

    let body13 = ThemeVariables.cobaltLight.bodyMedium
    let first = body13.naturalLineHeight
    let second = body13.naturalLineHeight
    let spacing = body13.lineSpacing

    XCTAssertGreaterThan(first, 0)
    XCTAssertEqual(first, second)
    XCTAssertEqual(spacing, body13.lineHeight - first)
    XCTAssertEqual(TypeMetricsCache.shared.totalComputations, 1)
    XCTAssertEqual(TypeMetricsCache.shared.cachedEntryCount, 1)

    // A distinct size populates a second cache entry.
    let title17 = ThemeVariables.cobaltLight.titleLarge
    let titleHeight = title17.naturalLineHeight
    XCTAssertGreaterThan(titleHeight, 0)
    XCTAssertEqual(TypeMetricsCache.shared.totalComputations, 2)

    // A monospaced code family populates its own entry cleanly.
    let code11 = ThemeVariables.cobaltLight.codeStyle(size: 11)
    XCTAssertGreaterThan(code11.naturalLineHeight, 0)
    XCTAssertEqual(TypeMetricsCache.shared.totalComputations, 3)

    // Concurrent reads stay thread-safe and hit the cache.
    DispatchQueue.concurrentPerform(iterations: 32) { _ in
      _ = body13.naturalLineHeight
      _ = title17.lineSpacing
      _ = code11.halfLeading
    }
    XCTAssertEqual(TypeMetricsCache.shared.totalComputations, 3)
  }

  // MARK: - P1: AppearanceMode, ThemeFamily & ThemeAppearanceController

  func testAppearanceModeAndThemeFamilyResolution() {
    XCTAssertEqual(AppearanceMode.light.colorScheme, .light)
    XCTAssertEqual(AppearanceMode.dark.colorScheme, .dark)
    XCTAssertNil(AppearanceMode.system.colorScheme)

    XCTAssertEqual(AppearanceMode.system.effectiveColorScheme(system: .dark), .dark)
    XCTAssertEqual(AppearanceMode.system.effectiveColorScheme(system: .light), .light)
    XCTAssertEqual(AppearanceMode.light.effectiveColorScheme(system: .dark), .light)
    XCTAssertEqual(AppearanceMode.dark.effectiveColorScheme(system: .light), .dark)

    for family in ThemeFamily.allCases {
      let light = ThemeName.resolve(family: family, dark: false)
      let dark = ThemeName.resolve(family: family, dark: true)
      XCTAssertFalse(light.isDark, "\(family.rawValue) light must not be dark")
      XCTAssertTrue(dark.isDark, "\(family.rawValue) dark must be dark")
      XCTAssertEqual(light.family, family)
      XCTAssertEqual(dark.family, family)
      XCTAssertEqual(ThemeName.resolve(family: family.rawValue, dark: false), light)
      XCTAssertEqual(ThemeName.resolve(family: family.rawValue, dark: true), dark)
    }

    // Unknown family string falls back to Lime (`:root` default) in the requested light/dark half.
    XCTAssertEqual(ThemeName.resolve(family: "nonexistent", dark: false), .limeLight)
    XCTAssertEqual(ThemeName.resolve(family: "nonexistent", dark: true), .limeDark)
  }

  func testThemeAppearanceControllerAppliesAndReleasesNativeOverride() {
    let original = NSApp.appearance
    defer { NSApp.appearance = original }
    let controller = ThemeAppearanceController()
    let systemScheme = controller.systemColorScheme
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 200, height: 100),
      styleMask: .borderless, backing: .buffered, defer: false)
    window.appearance = NSAppearance(named: .darkAqua)

    controller.apply(.light)
    XCTAssertEqual(ThemeAppearanceController.detectSystemColorScheme(), systemScheme)
    XCTAssertEqual(controller.mode, .light)
    XCTAssertEqual(controller.effectiveColorScheme, .light)
    XCTAssertEqual(NSApp.appearance?.name, .aqua)
    XCTAssertEqual(window.appearance?.name, .darkAqua)

    controller.apply(.dark)
    XCTAssertEqual(ThemeAppearanceController.detectSystemColorScheme(), systemScheme)
    XCTAssertEqual(controller.mode, .dark)
    XCTAssertEqual(controller.effectiveColorScheme, .dark)
    XCTAssertEqual(NSApp.appearance?.name, .darkAqua)

    controller.apply(.system)
    XCTAssertEqual(controller.effectiveColorScheme, systemScheme)
    XCTAssertEqual(controller.mode, .system)
    XCTAssertNil(NSApp.appearance)
    XCTAssertEqual(window.appearance?.name, .darkAqua)
  }

  func testWindowChromeResolvesHostAndReleasesItsOverride() throws {
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 100, height: 40),
      styleMask: .titled, backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    defer { window.close() }
    window.appearance = NSAppearance(named: .aqua)
    let content = Color.clear.frame(width: 100, height: 40)
      .syncNativeWindowChrome()
      .environment(\.theme, Theme(.cobaltDark))
    let host = NSHostingView(rootView: AnyView(content))
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    XCTAssertEqual(window.appearance?.name, .darkAqua)
    host.rootView = AnyView(Color.clear)
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    XCTAssertEqual(window.appearance?.name, .aqua)
  }

  func testAccessibilitySnapshotAndImperativeReadsAgree() {
    let prefs = AccessibilityDisplayPreferences.current
    XCTAssertEqual(prefs.reduceMotion, NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
    XCTAssertEqual(prefs.increaseContrast, NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast)
    XCTAssertEqual(prefs.reduceTransparency, NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency)
    XCTAssertEqual(prefs.reduceMotion, AccessibilityDisplayPreferences.shouldReduceMotionNow)
    XCTAssertEqual(prefs.increaseContrast, AccessibilityDisplayPreferences.shouldIncreaseContrastNow)
    XCTAssertEqual(prefs.reduceTransparency, AccessibilityDisplayPreferences.shouldReduceTransparencyNow)
    XCTAssertEqual(prefs.textScale, AccessibilityDisplayPreferences.currentTextScaleNow)
    XCTAssertTrue((0.9...1.5).contains(prefs.textScale))
  }

  func testScopedWindowChromeOnlyUpdatesTheSuppliedWindow() throws {
    let first = try XCTUnwrap(NativeAPI.Window.create())
    let second = try XCTUnwrap(NativeAPI.Window.create())
    defer {
      _ = first.close()
      _ = second.close()
    }
    let previous = NSApp.appearance
    let originalBrightness = first.brightness
    let original = first.backgroundColor
    let model = Theme(.cobaltDark)
    let content = Color.clear.frame(width: 100, height: 40)
      .syncNativeWindowChrome()
      .environment(\.dazzWindow, second)
      .environment(\.theme, model)
    let host = NSHostingView(rootView: content)
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 100, height: 40),
      styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    let surface = model.vars.colorSurface.srgbComponents
    XCTAssertEqual(Double(second.backgroundColor.r), surface.r * 255, accuracy: 1)
    XCTAssertEqual(Double(second.backgroundColor.g), surface.g * 255, accuracy: 1)
    XCTAssertEqual(Double(second.backgroundColor.b), surface.b * 255, accuracy: 1)
    XCTAssertEqual(first.brightness, originalBrightness)
    XCTAssertEqual(second.brightness, .dark)
    XCTAssertEqual(first.backgroundColor.r, original.r)
    XCTAssertEqual(NSApp.appearance, previous)
  }

  // MARK: - P1: Color math & derived semantic tokens

  func testTokenFieldHandlesMixedSeparatorsAndWhitespace() {
    let tokens = TokenField.appending(
      " apple；\t banana\r\n橘子，apple;\rpear  ", to: ["香蕉"], options: [], creatable: true)
    XCTAssertEqual(tokens, ["香蕉", "apple", "banana", "橘子", "pear"])
  }

  func testFixedColorsKeepNativeChannelsRegardlessOfAppearance() throws {
    for argb: UInt32 in [0x00ABCDEF, 0x014080FE, 0x80A32F70, 0xFFFFFFFE] {
      let color = Color(argb: argb)
      let native = try XCTUnwrap(ColorMathCache.shared.nativeColor(for: color))
      XCTAssertEqual(native.toArgb(), argb)
      XCTAssertEqual(color.srgbBytes(in: .dark).toArgb(), argb)
      XCTAssertEqual(color.srgbBytes(in: .light).toArgb(), argb)
      XCTAssertEqual(color.srgbComponents.b, CGFloat(native.b) / 255, accuracy: 1e-12)
    }
  }

  @available(macOS 14, *)
  func testNativeChromeUsesWindowAppearanceForDynamicColors() throws {
    let light = try XCTUnwrap(NativeAPI.Window.create())
    defer { _ = light.close() }
    let dark = try XCTUnwrap(NativeAPI.Window.create())
    defer { _ = dark.close() }
    XCTAssertTrue(light.setBrightness(.light))
    XCTAssertTrue(dark.setBrightness(.dark))
    for window in [light, dark] {
      ThemeAppearanceController.syncWindowChrome(
        window, surface: .primary, chrome: .primary, content: .secondary)
    }
    XCTAssertLessThan(light.backgroundColor.r, dark.backgroundColor.r)
    XCTAssertEqual(light.backgroundColor.toArgb(), Color.primary.srgbBytes(in: .light).toArgb())
    XCTAssertEqual(dark.backgroundColor.toArgb(), Color.primary.srgbBytes(in: .dark).toArgb())
  }

  func testNativeColorParsingAndByteOrder() throws {
    let color = try XCTUnwrap(parseRGBHex("#012abC80"))
    XCTAssertEqual(color.toArgb(), 0x80012ABC)
    XCTAssertEqual(Color(argb: color.toArgb()).srgbBytes.toArgb(), color.toArgb())
    XCTAssertEqual(parseRGBHex("00000000")?.toArgb(), 0)
    XCTAssertEqual(parseRGBHex("ABCDEF")?.toArgb(), 0xFFABCDEF)
    XCTAssertNil(parseRGBHex("#FFF"))
    XCTAssertNil(parseRGBHex("#ZZ0000"))
    XCTAssertNil(parseRGBHex("#01020304", allowAlpha: false))
    XCTAssertEqual(PickerColor(h: 120, s: 1, v: 1, a: 0.5).hex(alpha: true), "#00FF0080")
  }

  func testColorBlendingAndInterpolation() {
    let white = Color(argb: 0xFFFF_FFFF)
    let black = Color(argb: 0xFF00_0000)

    let halfLerp = black.lerp(to: white, t: 0.5).srgbComponents
    XCTAssertEqual(halfLerp.r, 0.5, accuracy: 0.01)
    XCTAssertEqual(halfLerp.g, 0.5, accuracy: 0.01)
    XCTAssertEqual(halfLerp.b, 0.5, accuracy: 0.01)
    XCTAssertEqual(halfLerp.a, 1.0, accuracy: 0.01)

    let blended = black.blended(over: white, alpha: 0.25).srgbComponents
    XCTAssertEqual(blended.r, 0.75, accuracy: 0.01)
    XCTAssertEqual(blended.g, 0.75, accuracy: 0.01)
    XCTAssertEqual(blended.b, 0.75, accuracy: 0.01)
    XCTAssertEqual(blended.a, 1.0, accuracy: 0.01)

    // Derived semantic colors resolve cleanly across all drawn families.
    for family in ThemeFamily.drawn {
      for dark in [false, true] {
        let vars = family.themeName(dark: dark).variables
        XCTAssertEqual(vars.accentSurface.srgbComponents.a, 1.0, accuracy: 0.01)
        XCTAssertEqual(vars.dangerSurface.srgbComponents.a, 1.0, accuracy: 0.01)
        XCTAssertEqual(vars.warnSurface.srgbComponents.a, 1.0, accuracy: 0.01)
        XCTAssertEqual(vars.successSurface.srgbComponents.a, 1.0, accuracy: 0.01)
        XCTAssertGreaterThan(vars.accentHairline.srgbComponents.a, 0)
        XCTAssertGreaterThan(vars.dangerHairline.srgbComponents.a, 0)
        XCTAssertGreaterThan(vars.warnHairline.srgbComponents.a, 0)
        XCTAssertGreaterThan(vars.selection.srgbComponents.a, 0)
        XCTAssertGreaterThan(vars.selectionUnemphasized.srgbComponents.a, 0)
        XCTAssertFalse(vars.fontCode.isEmpty)
        XCTAssertEqual(vars.codeStyle().family, vars.fontCode)
      }
    }
  }

  // MARK: - P1: Desktop Shell Chrome

  func testFullBleedHostingViewZeroesSafeAreaInsets() {
    let host = FullBleedHostingView(rootView: Text("Hello"))
    XCTAssertEqual(host.safeAreaInsets.top, 0)
    XCTAssertEqual(host.safeAreaInsets.left, 0)
    XCTAssertEqual(host.safeAreaInsets.bottom, 0)
    XCTAssertEqual(host.safeAreaInsets.right, 0)
  }

  func testDesktopChromeLeavesSystemTitlebarAloneOnMac() throws {
    let window = try XCTUnwrap(NativeAPI.Window.create())
    defer { _ = window.close() }
    let style = window.titleBarStyle
    let minimum = window.minimumSize
    DesktopWindowChrome.attach(
      to: window, minimumSize: .init(width: 400, height: 300), titlebarHeight: 38)
    DesktopWindowChrome.updateTitlebarHeight(42)
    XCTAssertEqual(window.titleBarStyle, style)
    XCTAssertEqual(window.minimumSize.width, minimum.width)
    XCTAssertEqual(window.minimumSize.height, minimum.height)
    XCTAssertNil(DesktopWindowChrome.controller)
  }

  func testDesktopChromeReattachesAndUpdatesCaptionStyle() throws {
    let window = try XCTUnwrap(NativeAPI.Window.create())
    let chrome = DesktopChromeController(style: .linux(.gnome))
    defer {
      chrome.detach()
      _ = window.close()
    }
    window.setContentSize(.init(width: 640, height: 480))
    var states: [DesktopChromeController.State] = []
    let stop = chrome.observe { states.append($0) }
    chrome.attach(to: window, minimumSize: .init(width: 350, height: 200), titlebarHeight: 38)
    XCTAssertEqual(window.titleBarStyle, .hidden)
    XCTAssertEqual(window.contentSize.width, 640)
    XCTAssertEqual(window.contentSize.height, 480)
    XCTAssertTrue(window.hasShadow)
    XCTAssertEqual(window.minimumSize.width, 350)
    XCTAssertEqual(states.last?.isFocused, window.isFocused)

    chrome.attach(
      to: window, minimumSize: .init(width: 420, height: 260), titlebarHeight: 42,
      linuxStyle: .omarchy)
    XCTAssertFalse(window.hasShadow)
    XCTAssertEqual(window.minimumSize.width, 420)
    XCTAssertEqual(window.minimumSize.height, 260)
    XCTAssertEqual(states.last?.style, .linux(.omarchy))
    stop()
    chrome.attach(to: window, minimumSize: nil, titlebarHeight: 38)
    XCTAssertTrue(window.hasShadow)
    XCTAssertEqual(chrome.state.style, .linux(.gnome))
    XCTAssertEqual(states.last?.style, .linux(.omarchy))
  }

  func testDesktopChromeIgnoresCloseFromPreviousWindow() async throws {
    let first = try XCTUnwrap(NativeAPI.Window.create())
    let second = try XCTUnwrap(NativeAPI.Window.create())
    let chrome = DesktopChromeController(style: .linux(.gnome))
    defer {
      chrome.detach()
      if first.isVisible { _ = first.close() }
      if second.isVisible { _ = second.close() }
    }
    // NativeAPI reports closed events only for windows that have been shown.
    for window in [first, second] {
      window.setBounds(.init(x: 160, y: 160, width: 240, height: 120))
      window.showInactive()
    }
    chrome.attach(to: first, minimumSize: nil, titlebarHeight: 38)
    chrome.attach(to: second, minimumSize: nil, titlebarHeight: 38, linuxStyle: .kde)
    XCTAssertTrue(first.close())
    for _ in 0..<50 {
      if !first.isVisible { break }
      try await Task.sleep(nanoseconds: 10_000_000)
    }
    XCTAssertFalse(first.isVisible)
    XCTAssertTrue(second.isVisible)
    XCTAssertEqual(chrome.state.style, .linux(.kde))
    chrome.close()
    for _ in 0..<50 {
      if !second.isVisible { break }
      try await Task.sleep(nanoseconds: 10_000_000)
    }
    XCTAssertFalse(second.isVisible)
    XCTAssertEqual(chrome.state.style, .linux(.gnome))
  }

  func testDesktopChromeClearsMaximizeBoundsWhenButtonsAreHidden() {
    let button = Double(WindowChromeMetrics.windowsCaptionButtonWidth)
    let bounds = DesktopChromeController.maximizeButtonBounds
    let normal = bounds(800, 38, false)
    XCTAssertEqual(normal.x, 800 - button * 2)
    XCTAssertEqual(normal.width, button)
    XCTAssertEqual(normal.height, 38)
    XCTAssertEqual(bounds(800, 42, false).height, 42)
    XCTAssertEqual(bounds(800, 38, true).width, 0)
    XCTAssertEqual(bounds(button * 3 - 1, 38, false).width, 0)
    XCTAssertEqual(bounds(800, 0, false).width, 0)
  }

  func testLinuxDesktopStyleDetection() {
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["DAZZUI_LINUX_DESKTOP": " KDE "]),
      .kde
    )
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["OMARCHY_PATH": "/home/user/.local/share/omarchy"]),
      .omarchy
    )
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "KDE"]),
      .kde
    )
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "ubuntu:GNOME"]),
      .ubuntu
    )
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "GNOME"]),
      .gnome
    )
  }

  func testShellChromeViewsLayoutCleanly() {
    let root = VStack(spacing: 0) {
      WindowTitlebar(
        title: "Workspace",
        subtitle: "Draft",
        leadingClearance: WindowChromeMetrics.trafficLightClearance
      ) {
        Spacer(minLength: 0)
        IconButton(label: "Settings", icon: .system("gearshape"), tooltipSide: .bottom) {}
      }
      WindowToolbar(title: "Details") {
        Spacer(minLength: 0)
      } trailing: {
        WindowsCaptionButtons(
          isMaximized: false,
          onMinimize: {},
          onToggleMaximize: {},
          onClose: {}
        )
      }
      HStack(spacing: 12) {
        ForEach(LinuxDesktopStyle.allCases, id: \.self) { style in
          LinuxWindowControlButtons(
            style: style,
            onMinimize: {},
            onToggleMaximize: {},
            onClose: {}
          )
        }
      }
      HStack(spacing: 12) {
        WindowsCaptionCloseButton(isFocused: true, height: 42, action: {})
        WindowsCaptionCloseButton(isFocused: false, height: 42, action: {})
        ForEach(LinuxDesktopStyle.allCases, id: \.self) { style in
          LinuxWindowCloseButton(style: style, isFocused: true, height: 42, action: {})
        }
        PlatformWindowCloseButton(height: 42, action: {})
      }
      Spacer(minLength: 0)
      WindowFooter {
        Text("Ready").typeStyle(ThemeVariables.cobaltLight.captionSmall)
        Spacer(minLength: 0)
        Text("42").numericTypeStyle(ThemeVariables.cobaltLight.labelMedium)
      }
    }
    .theme(family: .cobalt, mode: .light)
    .frame(width: 640, height: 320)

    let host = NSHostingView(rootView: root)
    host.frame = NSRect(x: 0, y: 0, width: 640, height: 320)
    host.layoutSubtreeIfNeeded()
    XCTAssertEqual(host.frame.width, 640)
  }

  // MARK: - P2: Sidebar Icon Collapse

  func testSidebarIconCollapsibleModeKeepsIconRailWidth() throws {
    let width: CGFloat = 300
    let height: CGFloat = 120
    let root = HStack(spacing: 0) {
      Sidebar(
        collapsible: .icon,
        collapsed: true
      ) {
        SidebarHeader { Icon(.panelLeft) }
        SidebarContent {
          SidebarGroup("Main") {
            SidebarMenu {
              SidebarMenuItem {
                SidebarMenuButton(
                  active: true,
                  tooltip: "Home",
                  action: {},
                  icon: { Icon(.system("house")) },
                  label: { Text("Home") }
                )
              }
            }
          }
        }
        SidebarFooter {
          IconButton(label: "Help", icon: .system("questionmark.circle")) {}
        }
      }
      Rectangle()
        .fill(Color.red)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .theme(.cobaltLight)
    .frame(width: width, height: height)

    let host = NSHostingView(rootView: root)
    host.frame = NSRect(x: 0, y: 0, width: width, height: height)
    let window = NSWindow(
      contentRect: host.frame,
      styleMask: .borderless,
      backing: .buffered,
      defer: false
    )
    window.contentView = host
    host.layoutSubtreeIfNeeded()

    let bitmap = try XCTUnwrap(
      NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(width * 2),
        pixelsHigh: Int(height * 2),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .calibratedRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
      )
    )
    bitmap.size = host.bounds.size
    host.cacheDisplay(in: host.bounds, to: bitmap)

    // Inside the 48pt icon rail (x = 12pt -> 24px), background is sidebar surface, not red.
    let railColor = try XCTUnwrap(
      bitmap.colorAt(x: 24, y: bitmap.pixelsHigh / 2)?.usingColorSpace(.deviceRGB)
    )
    XCTAssertFalse(
      railColor.redComponent > 0.9 && railColor.greenComponent < 0.35 && railColor.blueComponent < 0.35,
      "Icon-collapsed sidebar should occupy 48pt rail width"
    )

    // Past 48pt (x = 70pt -> 140px), the red main pane starts.
    let paneColor = try XCTUnwrap(
      bitmap.colorAt(x: 140, y: bitmap.pixelsHigh / 2)?.usingColorSpace(.deviceRGB)
    )
    XCTAssertTrue(
      paneColor.redComponent > 0.9 && paneColor.greenComponent < 0.35 && paneColor.blueComponent < 0.35,
      "Main pane should start immediately after the 48pt icon rail"
    )
  }

  // MARK: - P2: Menu Separator, Submenu Checkmarks & Center Align

  func testMenuSeparatorAndMixedCheckmarksInNativeMenuSession() throws {
    let items: [MenuItem] = [
      MenuItem("English", checked: true),
      MenuItem("Japanese", checked: false),
      .separator(),
      MenuItem(
        "More languages",
        items: [
          MenuItem("French", checked: false),
          .separator(),
          MenuItem("German", checked: false),
        ]
      ),
    ]
    XCTAssertTrue(items[2].isSeparator)
    XCTAssertNotEqual(MenuItem.separator().id, MenuItem.separator().id)

    let session = NativeMenuSession(entries: items.map(NativeMenuEntry.item), theme: .default)
    let menu = try XCTUnwrap(session.menu)
    let nativeItems = menu.allItems
    XCTAssertEqual(nativeItems.count, 4)
    XCTAssertEqual(nativeItems[0].state, .checked)
    XCTAssertEqual(nativeItems[1].state, .unchecked)
    XCTAssertEqual(nativeItems[2].type, .separator)
    XCTAssertEqual(nativeItems[3].type, .submenu)
    XCTAssertEqual(nativeItems[3].submenu?.allItems.count, 3)
    XCTAssertEqual(nativeItems[3].submenu?.allItems[1].type, .separator)
    session.cancel()

    XCTAssertTrue(MenuAlign.allCases.contains(.center))
  }

  // MARK: - P2: Toaster Hover-to-Pause & Leading Options

  func testToasterPauseAndResumeDelaysDismissal() async {
    let toaster = Toaster()
    let id = toaster.add(
      ToastOptions(
        title: "Syncing",
        tint: .info,
        timeout: 0.12,
        icon: .semantic(.sync),
        loading: false
      )
    )
    XCTAssertEqual(toaster.toasts.count, 1)
    XCTAssertEqual(toaster.toasts.first?.options.icon, .semantic(.sync))

    // Pause immediately; toast must stay alive past the original 120ms timeout.
    toaster.pause(id)
    XCTAssertTrue(toaster.isPaused(id))
    try? await Task.sleep(for: .milliseconds(180))
    XCTAssertEqual(toaster.toasts.count, 1, "Paused toast must not auto-dismiss while hovered")

    // Resuming lets it finish and auto-dismiss.
    toaster.resume(id)
    XCTAssertFalse(toaster.isPaused(id))
    // The dismissal task and this test share the main actor. Let the task
    // run even when the window server delays both wakeups.
    let deadline = ContinuousClock.now + .seconds(2)
    while !toaster.toasts.isEmpty && ContinuousClock.now < deadline {
      try? await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertTrue(toaster.toasts.isEmpty, "Resumed toast should auto-dismiss after remaining time")

    // Loading toast defaults to persistent (timeout == 0) until closed manually.
    let loadingId = toaster.add(ToastOptions(title: "Uploading", loading: true))
    XCTAssertEqual(toaster.toasts.first?.options.resolvedTimeout, 0)
    toaster.close(loadingId)
    XCTAssertTrue(toaster.toasts.isEmpty)
  }

  // MARK: - P2: Component Initializer Compilation & Rendering Smoke

  func testNewComponentInitializersRenderCleanly() {
    var text = "Hello"
    let textBinding = Binding(get: { text }, set: { text = $0 })
    var sidebarWidth: CGFloat = 160
    let sidebarBinding = Binding(get: { sidebarWidth }, set: { sidebarWidth = $0 })
    var filterQuery = ""
    let filterBinding = Binding(get: { filterQuery }, set: { filterQuery = $0 })

    let root = SidebarProvider {
      Sidebar(collapsible: .none, resizable: true, width: sidebarBinding) {
        SidebarHeader {
          SidebarInput(text: filterBinding, placeholder: "Filter")
        }
        SidebarContent {
          SidebarGroup {
            SidebarGroupLabel("Section")
            SidebarGroupContent {
              SidebarMenu {
                SidebarMenuItem {
                  SidebarMenuButton(
                    active: true,
                    showActionOnHover: true,
                    action: {},
                    icon: { Icon(.folder) },
                    label: { Text("Projects") },
                    badge: { SidebarMenuBadge("3") },
                    rowAction: {
                      SidebarMenuAction(showOnHover: true) {
                        IconButton(label: "More", icon: .moreHorizontal) {}
                      }
                    }
                  )
                  SidebarMenuSub {
                    SidebarMenuSubItem {
                      SidebarMenuSubButton(active: true, action: {}) { Text("Active") }
                    }
                  }
                }
                SidebarMenuItem {
                  SidebarMenuSkeleton(showIcon: true)
                }
              }
            }
          }
          SidebarSeparator()
        }
        SidebarFooter {
          SidebarTrigger()
        }
      }
      SidebarInset {
        SettingsPage {
        PreferenceBackButton("All Settings") {}
        PreferenceSection(label: "Account", variant: .grouped) {
          PreferenceRow(
            title: "Documentation",
            subtitle: "Opens in browser",
            href: "https://example.com",
            align: .top,
            trailing: {
              PreferenceThemeSwatches(
                options: ThemeFamily.drawn.map { PreferenceThemeOption(family: $0, dark: false) },
                value: .cobalt
              )
            }
          )
          PreferenceDivider()
          PreferenceRow(
            title: "Controls",
            trailing: {
              HStack(spacing: 8) {
                Button("Save", variant: .filled, loading: true) {}
                Button("Add", variant: .recessed, action: {}) { Icon(.system("plus")) }
                Toggle(
                  .system("pin"),
                  label: "Pin",
                  pressed: true,
                  tint: .primary,
                  shape: .circle,
                  tooltip: "Pin window",
                  tooltipSide: .bottom
                ) {}
                Checkbox("Work", checked: true, accentColor: Color(argb: 0xFF3A_7BFD))
              }
            }
          )
        }
        Card(padding: .none, interactive: true) {
          Text("Card Header").typeStyle(ThemeVariables.cobaltLight.labelMedium)
        } content: {
          TextField(
            text: textBinding,
            placeholder: "Search",
            borderless: false,
            onSubmit: {},
            leading: { Icon(.search) },
            trailing: { Badge("⌘K", size: .small) }
          )
          TextField(
            text: textBinding,
            placeholder: "Notes",
            multiline: true,
            borderless: true,
            submitOnReturn: true,
            onSubmit: {}
          )
        }
        EmptyState(
          icon: .semantic(.search),
          title: "No results",
          description: "Try a different query"
        ) {
          Button("Reset") {}
        }
        Dialog(width: 380, height: 220, onDismiss: {}) {
          DialogHeader(
            title: "Device",
            subtitle: "192.168.1.42",
            monoSubtitle: true,
            leading: { Icon(.system("desktopcomputer")) },
            accessory: { IconButton(label: "Close", icon: .close) {} }
          )
          DialogBody {
            Code("dazzui --version")
          }
          DialogFooter {
            Button("Close") {}
          }
        }
      }
      }
      Aside(width: 200) {
        Text("Inspector")
      } content: {
        Text("Details")
      }
    }
    .theme(.cobaltLight)
    .windowDialog(isPresented: .constant(false)) {
      Dialog { DialogBody { Text("Modal") } }
    }
    .frame(width: 1100, height: 700)

    let host = NSHostingView(rootView: root)
    host.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
    host.layoutSubtreeIfNeeded()
    XCTAssertEqual(host.frame.width, 1100)
  }

  private struct StatusMarker: NSViewRepresentable {
    let view: NSView
    func makeNSView(context: Context) -> NSView { view }
    func updateNSView(_ view: NSView, context: Context) {}
  }

  func testStatusBarPlacesSectionsByAlignmentRegardlessOfOrder() {
    let left = NSView(), middle = NSView(), right = NSView()
    let bar = StatusBar {
      StatusBarSection(.trailing) { StatusMarker(view: right).frame(width: 10, height: 10) }
      StatusBarSection(.leading) { StatusMarker(view: left).frame(width: 10, height: 10) }
      StatusBarSection(.center) { StatusMarker(view: middle).frame(width: 10, height: 10) }
    }.theme(.cobaltLight).frame(width: 320)
    let host = NSHostingView(rootView: bar)
    host.frame = NSRect(origin: .zero, size: host.fittingSize)
    host.layoutSubtreeIfNeeded()
    let inset = ThemeVariables.cobaltLight.spacing1
    XCTAssertEqual(left.convert(left.bounds, to: host).minX, inset, accuracy: 1)
    XCTAssertEqual(middle.convert(middle.bounds, to: host).midX, 160, accuracy: 1)
    XCTAssertEqual(right.convert(right.bounds, to: host).maxX, 320 - inset, accuracy: 1)
  }

  func testPreferencesAndGroupHalveSpacingAroundDividers() {
    let vars = ThemeVariables.cobaltLight
    let hairline = vars.strokeHairline

    func measuredHeight<V: View>(_ view: V, width: CGFloat = 480) -> CGFloat {
      let host = NSHostingView(rootView: view.theme(.cobaltLight).frame(width: width))
      host.layoutSubtreeIfNeeded()
      return host.fittingSize.height
    }

    let plainPreferences = measuredHeight(
      Preferences {
        Color.clear.frame(height: 10)
        Color.clear.frame(height: 10)
      }
    )
    let thinRow = measuredHeight(
      Preferences {
        Color.clear.frame(height: 10)
        Color.clear.frame(height: 1)
        Color.clear.frame(height: 10)
      }
    )
    XCTAssertEqual(thinRow, 21 + 2 * vars.preferencesGroupGap, accuracy: 0.5)
    let dividedPreferences = measuredHeight(
      Preferences {
        Color.clear.frame(height: 10)
        PreferenceDivider()
        Color.clear.frame(height: 10)
      }
    )
    let rawDividerPreferences = measuredHeight(
      Preferences {
        Color.clear.frame(height: 10)
        DazzUI.Divider()
        Color.clear.frame(height: 10)
      }
    )
    let forEachPreferences = measuredHeight(
      Preferences {
        ForEach(0..<3, id: \.self) { index in
          if index > 0 {
            PreferenceDivider()
          }
          Color.clear.frame(height: 10)
        }
      }
    )

    XCTAssertEqual(plainPreferences, 20 + vars.preferencesGroupGap, accuracy: 0.5)
    XCTAssertEqual(dividedPreferences, plainPreferences + hairline, accuracy: 0.5)
    XCTAssertEqual(rawDividerPreferences, plainPreferences + hairline, accuracy: 0.5)
    XCTAssertEqual(
      forEachPreferences,
      30 + 2 * vars.preferencesGroupGap + 2 * hairline,
      accuracy: 0.5
    )

    let plainGroup = measuredHeight(
      PreferenceGroup(title: "Group") {
        Color.clear.frame(height: 10)
        Color.clear.frame(height: 10)
      }
    )
    let dividedGroup = measuredHeight(
      PreferenceGroup(title: "Group") {
        Color.clear.frame(height: 10)
        PreferenceDivider()
        Color.clear.frame(height: 10)
      }
    )

    XCTAssertEqual(dividedGroup, plainGroup + hairline, accuracy: 0.5)
  }
}
