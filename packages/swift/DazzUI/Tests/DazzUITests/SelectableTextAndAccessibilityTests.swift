import NativeAPI
import SwiftUI
import XCTest

@testable import DazzUI

final class SelectableTextAndAccessibilityTests: XCTestCase {
  // MARK: - SelectableText

  func testSelectableTextLineHeightResolutionPriorityAndClamping() {
    let style = TypeStyle.system(size: 14, weight: .regular, lineHeight: 20)
    let noLineHeight = TypeStyle.system(size: 14, weight: .regular, lineHeight: 0)

    // Explicit lineHeight wins over multiple and typeStyle.lineHeight.
    XCTAssertEqual(
      SelectableText.resolvedLineHeight(explicit: 28, multiple: 1.5, typeStyle: style),
      28
    )

    // lineHeightMultiple wins over typeStyle.lineHeight when explicit is nil or invalid.
    XCTAssertEqual(
      SelectableText.resolvedLineHeight(explicit: nil, multiple: 1.5, typeStyle: style),
      21
    )
    XCTAssertEqual(
      SelectableText.resolvedLineHeight(explicit: -4, multiple: 1.75, typeStyle: style),
      24.5
    )
    XCTAssertEqual(
      SelectableText.resolvedLineHeight(explicit: .nan, multiple: 1.5, typeStyle: style),
      21
    )

    // Falls back to typeStyle.lineHeight, then 1.5x font size.
    XCTAssertEqual(
      SelectableText.resolvedLineHeight(explicit: nil, multiple: nil, typeStyle: style),
      20
    )
    XCTAssertEqual(
      SelectableText.resolvedLineHeight(explicit: nil, multiple: 0, typeStyle: noLineHeight),
      21
    )
  }

  func testSelectableTextLineMetricsComputesHalfLeading() {
    let style = TypeStyle.system(size: 14, weight: .regular, lineHeight: 20)
    let metrics = SelectableText.resolvedLineMetrics(
      explicit: 30,
      multiple: nil,
      typeStyle: style
    )
    XCTAssertEqual(metrics.lineHeight, 30)
    XCTAssertEqual(metrics.lineSpacing, max(0, 30 - style.naturalLineHeight), accuracy: 0.001)
    XCTAssertEqual(metrics.halfLeading, metrics.lineSpacing / 2, accuracy: 0.001)

    // Tight line height never produces negative spacing or half-leading.
    let tight = SelectableText.resolvedLineMetrics(
      explicit: 4,
      multiple: nil,
      typeStyle: style
    )
    XCTAssertEqual(tight.lineSpacing, 0)
    XCTAssertEqual(tight.halfLeading, 0)
  }

  func testSelectableTextSelectAllTriggerDeduplicatesAndIgnoresEmptyText() {
    var lastApplied = 0

    XCTAssertFalse(
      SelectableText.handleSelectAllTrigger(
        currentTrigger: 0,
        lastAppliedTrigger: &lastApplied,
        text: "Hello"
      )
    )
    XCTAssertTrue(
      SelectableText.handleSelectAllTrigger(
        currentTrigger: 1,
        lastAppliedTrigger: &lastApplied,
        text: "Hello"
      )
    )
    XCTAssertEqual(lastApplied, 1)

    // Re-evaluating with the same trigger does not re-trigger.
    XCTAssertFalse(
      SelectableText.handleSelectAllTrigger(
        currentTrigger: 1,
        lastAppliedTrigger: &lastApplied,
        text: "Hello"
      )
    )

    // Empty text advances the token without activating selection.
    XCTAssertFalse(
      SelectableText.handleSelectAllTrigger(
        currentTrigger: 2,
        lastAppliedTrigger: &lastApplied,
        text: ""
      )
    )
    XCTAssertEqual(lastApplied, 2)
  }

  func testSelectableTextEditorCommandsSelectAllCopyAndCancel() {
    var selectedCallbacks: [String] = []
    let view = SelectableText("Sample paragraph", onSelectAll: { selectedCallbacks.append($0) })

    var isAllSelected = false
    var copied: [String] = []

    // Copy passes through when not programmatically all-selected so partial
    // drag selection uses native copy.
    XCTAssertFalse(
      view.handleEditorCommand(.copy, isAllSelected: &isAllSelected) { copied.append($0) }
    )
    XCTAssertTrue(copied.isEmpty)

    // Select All activates highlight and callback.
    XCTAssertTrue(
      view.handleEditorCommand(.selectAll, isAllSelected: &isAllSelected) { copied.append($0) }
    )
    XCTAssertTrue(isAllSelected)
    XCTAssertEqual(selectedCallbacks, ["Sample paragraph"])

    // Copy while all-selected copies the full text and consumes the command.
    XCTAssertTrue(
      view.handleEditorCommand(.copy, isAllSelected: &isAllSelected) { copied.append($0) }
    )
    XCTAssertEqual(copied, ["Sample paragraph"])

    // Escape clears the programmatic selection.
    XCTAssertTrue(
      view.handleEditorCommand(.cancel, isAllSelected: &isAllSelected) { copied.append($0) }
    )
    XCTAssertFalse(isAllSelected)
    XCTAssertFalse(
      view.handleEditorCommand(.cancel, isAllSelected: &isAllSelected) { copied.append($0) }
    )

    // Empty SelectableText never selects all.
    let emptyView = SelectableText("")
    XCTAssertFalse(
      emptyView.handleEditorCommand(.selectAll, isAllSelected: &isAllSelected) { copied.append($0) }
    )
    XCTAssertFalse(isAllSelected)
  }

  func testEditorCommandMapsCopyAndSelectAllShortcuts() {
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "a")), composing: false),
      .selectAll
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .ctrl, key: "a")), composing: false),
      .selectAll
    )
    XCTAssertEqual(
      EditorCommand(.other(keyCode: 0, keyDown: true, modifiers: .ctrl, characters: "\u{01}"), composing: false),
      .selectAll
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "c")), composing: false),
      .copy
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .ctrl, key: "c")), composing: false),
      .copy
    )
    XCTAssertEqual(
      EditorCommand(.other(keyCode: 8, keyDown: true, modifiers: .ctrl, characters: "\u{03}"), composing: false),
      .copy
    )
    // Suppressed during IME composition.
    XCTAssertNil(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "a")), composing: true)
    )
    XCTAssertNil(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "c")), composing: true)
    )
  }

  // MARK: - Accessibility Helpers, Switch & High-Contrast Focus Ring

  @MainActor
  func testWithAccessibleAnimationExecutesBodyAndRethrows() {
    let reducedResult = withAccessibleAnimation(.easeOut(duration: 0.2), reduceMotion: true) {
      "reduced"
    }
    XCTAssertEqual(reducedResult, "reduced")

    let animatedResult = withAccessibleAnimation(.easeOut(duration: 0.2), reduceMotion: false) {
      42
    }
    XCTAssertEqual(animatedResult, 42)

    struct SampleError: Error {}
    XCTAssertThrowsError(
      try withAccessibleAnimation(.default, reduceMotion: true) {
        throw SampleError()
      }
    )
  }

  func testBackdropOpacityRespectsReduceTransparency() {
    let normal = AccessibilityDisplayPreferences(reduceTransparency: false)
    let reduced = AccessibilityDisplayPreferences(reduceTransparency: true)

    XCTAssertEqual(normal.backdropOpacity(0.28), 0.28, accuracy: 0.0001)
    XCTAssertEqual(reduced.backdropOpacity(0.28), 0.68, accuracy: 0.0001)
    XCTAssertEqual(reduced.backdropOpacity(0.85), 0.85, accuracy: 0.0001)
    XCTAssertEqual(reduced.backdropOpacity(0.2, reducedOpacity: 0.8), 0.8, accuracy: 0.0001)
    XCTAssertEqual(
      AccessibilityDisplayPreferences.resolvedBackdropOpacity(
        baseOpacity: .nan,
        reduceTransparency: false
      ),
      0.25,
      accuracy: 0.0001
    )
  }

  func testFocusRingWidthIncreasesInHighContrastMode() {
    let normal = AccessibilityDisplayPreferences(increaseContrast: false)
    let highContrast = AccessibilityDisplayPreferences(increaseContrast: true)

    XCTAssertEqual(normal.focusRingWidth(2), 2)
    XCTAssertEqual(normal.focusRingWidth(3), 3)
    XCTAssertEqual(highContrast.focusRingWidth(1.5), 3)
    XCTAssertEqual(highContrast.focusRingWidth(2), 3)
    XCTAssertEqual(highContrast.focusRingWidth(3), 4)
    XCTAssertEqual(highContrast.focusRingWidth(0), 0)
    XCTAssertEqual(highContrast.focusRingWidth(-2), 0)
    XCTAssertEqual(highContrast.focusRingWidth(.nan), 0)
  }

  func testSwitchBuiltInAccessibilityDefaultsAndCustomValues() {
    let defaultSwitch = Switch(checked: true)
    XCTAssertNil(defaultSwitch.accessibilityLabel)
    XCTAssertEqual(defaultSwitch.accessibilityOnValue, "On")
    XCTAssertEqual(defaultSwitch.accessibilityOffValue, "Off")
    XCTAssertEqual(
      Switch.resolvedAccessibilityValue(
        checked: true,
        onValue: defaultSwitch.accessibilityOnValue,
        offValue: defaultSwitch.accessibilityOffValue
      ),
      "On"
    )
    XCTAssertEqual(
      Switch.resolvedAccessibilityValue(
        checked: false,
        onValue: defaultSwitch.accessibilityOnValue,
        offValue: defaultSwitch.accessibilityOffValue
      ),
      "Off"
    )

    let localized = Switch(
      checked: false,
      accessibilityLabel: "Auto translate",
      accessibilityOnValue: "Enabled",
      accessibilityOffValue: "Disabled"
    )
    XCTAssertEqual(localized.accessibilityLabel, "Auto translate")
    XCTAssertEqual(
      Switch.resolvedAccessibilityValue(
        checked: localized.checked,
        onValue: localized.accessibilityOnValue,
        offValue: localized.accessibilityOffValue
      ),
      "Disabled"
    )
  }

  func testAccessibilityModifiersComposeCleanly() {
    let view = Text("Content")
      .accessibleMotion(.easeOut(duration: 0.15), value: true)
      .accessibleModalBackdrop(isPresented: true)
      .accessibleBackdropFill(.black, opacity: 0.25)
      .accessibleSelected(true)
      .accessibleProgress(label: "Sync", value: "50%")
      .focusRing(visible: true, color: .blue, cornerRadius: 6, width: 2)
    XCTAssertNotNil(view)

    let decorative = Text("•").accessibleDecorative()
    XCTAssertNotNil(decorative)
  }

  // MARK: - Public Color.srgbComponents(in:)

  func testPublicColorSRGBComponentsForCachedARGBAndResolvedSwiftUIColors() {
    let cached = Color(argb: 0x80336699)
    let cachedComponents = cached.srgbComponents(in: .light)
    XCTAssertEqual(cachedComponents.r, 0x33 / 255.0, accuracy: 0.002)
    XCTAssertEqual(cachedComponents.g, 0x66 / 255.0, accuracy: 0.002)
    XCTAssertEqual(cachedComponents.b, 0x99 / 255.0, accuracy: 0.002)
    XCTAssertEqual(cachedComponents.a, 0x80 / 255.0, accuracy: 0.002)

    // Property and default-argument method agree.
    let prop = cached.srgbComponents
    let defaulted = cached.srgbComponents()
    XCTAssertEqual(prop.r, cachedComponents.r, accuracy: 0.0001)
    XCTAssertEqual(defaulted.g, cachedComponents.g, accuracy: 0.0001)
    XCTAssertEqual(defaulted.b, cachedComponents.b, accuracy: 0.0001)
    XCTAssertEqual(defaulted.a, cachedComponents.a, accuracy: 0.0001)

    // Uncached SwiftUI sRGB color resolves consistently across schemes.
    let custom = Color(.sRGB, red: 0.2, green: 0.5, blue: 0.8, opacity: 0.6)
    let light = custom.srgbComponents(in: .light)
    let dark = custom.srgbComponents(in: .dark)
    XCTAssertEqual(light.r, 0.2, accuracy: 0.01)
    XCTAssertEqual(light.g, 0.5, accuracy: 0.01)
    XCTAssertEqual(light.b, 0.8, accuracy: 0.01)
    XCTAssertEqual(light.a, 0.6, accuracy: 0.01)
    XCTAssertEqual(dark.r, light.r, accuracy: 0.01)
    XCTAssertEqual(dark.g, light.g, accuracy: 0.01)
    XCTAssertEqual(dark.b, light.b, accuracy: 0.01)

    // Theme token colors produce valid normalized components matching srgbBytes.
    let surface = ThemeVariables.cobaltLight.colorSurface
    let surfaceComponents = surface.srgbComponents(in: .light)
    let surfaceBytes = surface.srgbBytes(in: .light)
    XCTAssertEqual(surfaceComponents.r, CGFloat(surfaceBytes.r) / 255.0, accuracy: 0.005)
    XCTAssertEqual(surfaceComponents.g, CGFloat(surfaceBytes.g) / 255.0, accuracy: 0.005)
    XCTAssertEqual(surfaceComponents.b, CGFloat(surfaceBytes.b) / 255.0, accuracy: 0.005)
    XCTAssertEqual(surfaceComponents.a, CGFloat(surfaceBytes.a) / 255.0, accuracy: 0.005)
  }

  // MARK: - KeyCap Cross-Platform Formatting

  func testKeyCapPlatformResolutionFromDeviceInfoStrings() {
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "macOS"), .macOS)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "Darwin"), .macOS)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "Mac OS X"), .macOS)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "Windows"), .windows)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "Windows 11"), .windows)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "Linux"), .linux)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: "Ubuntu"), .linux)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: nil), .linux)
    XCTAssertEqual(KeyCapPlatform.resolve(osName: ""), .linux)

    #if os(macOS)
      XCTAssertEqual(KeyCapPlatform.current, .macOS)
      XCTAssertTrue(KeyCapPlatform.current.usesAppleSymbols)
    #elseif os(Windows)
      XCTAssertEqual(KeyCapPlatform.current, .windows)
      XCTAssertFalse(KeyCapPlatform.current.usesAppleSymbols)
    #else
      XCTAssertEqual(KeyCapPlatform.current, .linux)
      XCTAssertFalse(KeyCapPlatform.current.usesAppleSymbols)
    #endif
  }

  func testKeyCapModifierSymbolsPerPlatform() {
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.primary, platform: .macOS), "⌘")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.option, platform: .macOS), "⌥")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.control, platform: .macOS), "⌃")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.shift, platform: .macOS), "⇧")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.command, platform: .macOS), "⌘")

    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.primary, platform: .windows), "Ctrl")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.option, platform: .windows), "Alt")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.control, platform: .windows), "Ctrl")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.shift, platform: .windows), "Shift")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.command, platform: .windows), "Win")

    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.primary, platform: .linux), "Ctrl")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.option, platform: .linux), "Alt")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.control, platform: .linux), "Ctrl")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.shift, platform: .linux), "Shift")
    XCTAssertEqual(KeyCapFormatter.modifierSymbol(.command, platform: .linux), "Super")
  }

  func testKeyCapFormatterFormatsCanonicalAndGlyphShortcutsAcrossPlatforms() {
    // Primary + letter
    XCTAssertEqual(KeyCapFormatter.format("CmdOrCtrl+C", platform: .macOS), "⌘C")
    XCTAssertEqual(KeyCapFormatter.format("CmdOrCtrl+C", platform: .windows), "Ctrl+C")
    XCTAssertEqual(KeyCapFormatter.format("CmdOrCtrl+C", platform: .linux), "Ctrl+C")

    // Multi-modifier chord with canonical ordering (⌃⌥⇧⌘ on macOS HIG) & Apple glyph input
    XCTAssertEqual(KeyCapFormatter.format("⌘⇧E", platform: .macOS), "⇧⌘E")
    XCTAssertEqual(KeyCapFormatter.format("⌘⇧E", platform: .windows), "Ctrl+Shift+E")
    XCTAssertEqual(KeyCapFormatter.format("⌘⇧E", platform: .linux), "Ctrl+Shift+E")

    // Option/Alt + Enter (including thin-space macOS glyphs)
    XCTAssertEqual(KeyCapFormatter.format("Option+Enter", platform: .macOS), "⌥↩")
    XCTAssertEqual(KeyCapFormatter.format("Option+Enter", platform: .windows), "Alt+Enter")
    XCTAssertEqual(KeyCapFormatter.format("⌘\u{2009}⏎", platform: .macOS), "⌘↩")
    XCTAssertEqual(KeyCapFormatter.format("⌘\u{2009}⏎", platform: .linux), "Ctrl+Enter")

    // Word key spacing on macOS vs + separator on Windows/Linux
    XCTAssertEqual(KeyCapFormatter.format("Option+Space", platform: .macOS), "⌥ Space")
    XCTAssertEqual(KeyCapFormatter.format("Option+Space", platform: .windows), "Alt+Space")
    XCTAssertEqual(KeyCapFormatter.format("Ctrl+Alt+Delete", platform: .macOS), "⌃⌥⌦")
    XCTAssertEqual(KeyCapFormatter.format("Ctrl+Alt+Delete", platform: .windows), "Ctrl+Alt+Del")

    // Explicit OS Super/Win key
    XCTAssertEqual(KeyCapFormatter.format("Super+L", platform: .macOS), "⌘L")
    XCTAssertEqual(KeyCapFormatter.format("Super+L", platform: .windows), "Win+L")
    XCTAssertEqual(KeyCapFormatter.format("Super+L", platform: .linux), "Super+L")

    // Literal "+" key and deduplication
    XCTAssertEqual(KeyCapFormatter.format("CmdOrCtrl++", platform: .macOS), "⌘+")
    XCTAssertEqual(KeyCapFormatter.format("CmdOrCtrl++", platform: .windows), "Ctrl++")
    XCTAssertEqual(
      KeyCapFormatter.format(modifiers: [.primary, .control], key: "k", platform: .windows),
      "Ctrl+K"
    )
    XCTAssertEqual(
      KeyCapFormatter.format(modifiers: [.primary, .command], key: "k", platform: .macOS),
      "⌘K"
    )

    // Empty input
    XCTAssertEqual(KeyCapFormatter.format("   ", platform: .macOS), "")
  }

  func testKeyCapFormatterTokensShortcutEventAndViewInitializers() {
    XCTAssertEqual(
      KeyCapFormatter.tokens("CommandOrControl+Option+Shift+K", platform: .macOS),
      ["⌥", "⇧", "⌘", "K"]
    )
    XCTAssertEqual(
      KeyCapFormatter.tokens("CommandOrControl+Option+Shift+K", platform: .linux),
      ["Ctrl", "Alt", "Shift", "K"]
    )

    let event = ShortcutEvent(code: "KeyK", key: "k", altKey: true, metaKey: true)
    XCTAssertEqual(KeyCapFormatter.format(event, platform: .macOS), "⌥⌘K")
    XCTAssertEqual(KeyCapFormatter.format(event, platform: .windows), "Ctrl+Alt+K")

    let capFromShortcut = KeyCap(shortcut: "CmdOrCtrl+K", platform: .windows, variant: .key)
    let capFromModifiers = KeyCap(
      modifiers: [.primary, .shift],
      key: "Enter",
      platform: .macOS,
      variant: .strong
    )
    XCTAssertNotNil(capFromShortcut)
    XCTAssertNotNil(capFromModifiers)
  }
}
