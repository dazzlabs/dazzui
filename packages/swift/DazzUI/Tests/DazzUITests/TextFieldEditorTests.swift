import NativeAPI
import SwiftUI
import XCTest

@testable import DazzUI

final class TextFieldEditorTests: XCTestCase {
  // MARK: - EditorCommand IME & Shortcut Mapping

  func testEditorCommandSuppressesAllCommandsDuringIMEComposition() {
    let actions: [RecordedShortcutAction] = [
      .cancel,
      .clear,
      .recorded(KeyboardAccelerator(modifiers: [], key: "return")),
      .recorded(KeyboardAccelerator(modifiers: .meta, key: "return")),
      .recorded(KeyboardAccelerator(modifiers: .ctrl, key: "return")),
      .recorded(KeyboardAccelerator(modifiers: [], key: "tab")),
      .recorded(KeyboardAccelerator(modifiers: .shift, key: "tab")),
      .recorded(KeyboardAccelerator(modifiers: .alt, key: "tab")),
      .recorded(KeyboardAccelerator(modifiers: .meta, key: "v")),
      .recorded(KeyboardAccelerator(modifiers: .ctrl, key: "v")),
      .other(keyCode: 0, keyDown: true, modifiers: .shift, characters: "\u{19}"),
      .other(keyCode: 0, keyDown: true, modifiers: .ctrl, characters: "\u{16}"),
    ]
    for action in actions {
      XCTAssertNil(EditorCommand(action, composing: true))
    }
  }

  func testEditorCommandMapsReturnAndMetaReturnVariants() {
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: [], key: "return")), composing: false),
      .submit
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: [], key: "enter")), composing: false),
      .submit
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "return")), composing: false),
      .metaSubmit
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .ctrl, key: "return")), composing: false),
      .metaSubmit
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .ctrl, key: "enter")), composing: false),
      .metaSubmit
    )
    // Shift+Return must pass through to insert a newline.
    XCTAssertNil(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .shift, key: "return")), composing: false)
    )
    XCTAssertNil(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .alt, key: "return")), composing: false)
    )
    XCTAssertEqual(EditorCommand(.cancel, composing: false), .cancel)
  }

  func testEditorCommandMapsTabNavigationAndInsertTab() {
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: [], key: "tab")), composing: false),
      .tab
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .shift, key: "tab")), composing: false),
      .backtab
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .shift, key: "backtab")), composing: false),
      .backtab
    )
    XCTAssertEqual(
      EditorCommand(.other(keyCode: 48, keyDown: true, modifiers: .shift, characters: "\u{19}"), composing: false),
      .backtab
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .alt, key: "tab")), composing: false),
      .insertTab
    )
    XCTAssertNil(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "tab")), composing: false)
    )
  }

  func testEditorCommandMapsPasteShortcuts() {
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .meta, key: "v")), composing: false),
      .paste
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: .ctrl, key: "v")), composing: false),
      .paste
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: [.meta, .shift], key: "v")), composing: false),
      .paste
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: [.ctrl, .shift], key: "v")), composing: false),
      .paste
    )
    XCTAssertEqual(
      EditorCommand(.recorded(KeyboardAccelerator(modifiers: [.meta, .alt, .shift], key: "v")), composing: false),
      .paste
    )
    XCTAssertEqual(
      EditorCommand(.other(keyCode: 9, keyDown: true, modifiers: .ctrl, characters: "\u{16}"), composing: false),
      .paste
    )
    // Key-up events must not trigger commands.
    XCTAssertNil(
      EditorCommand(.other(keyCode: 9, keyDown: false, modifiers: .ctrl, characters: "\u{16}"), composing: false)
    )
  }

  // MARK: - Placeholder IME Visibility

  func testShowsPlaceholderHidesDuringIMEComposition() {
    XCTAssertTrue(DazzUI.TextField.showsPlaceholder(text: "", placeholder: "Type…", isComposing: false))
    XCTAssertFalse(DazzUI.TextField.showsPlaceholder(text: "", placeholder: "Type…", isComposing: true))
    XCTAssertFalse(DazzUI.TextField.showsPlaceholder(text: "Hello", placeholder: "Type…", isComposing: false))
    XCTAssertFalse(DazzUI.TextField.showsPlaceholder(text: "", placeholder: "", isComposing: false))
  }

  // MARK: - Line Height & Max Rows Geometry

  func testResolvedLineHeightPriorityAndFallbacks() {
    let customStyle = TypeStyle(family: ["-apple-system"], size: 16, weight: .regular, lineHeight: 28)
    let zeroLineStyle = TypeStyle(family: ["-apple-system"], size: 16, weight: .regular, lineHeight: 0)

    XCTAssertEqual(
      DazzUI.TextField.resolvedLineHeight(explicit: 30, typeStyle: customStyle, fallbackSize: 14),
      30
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedLineHeight(explicit: nil, typeStyle: customStyle, fallbackSize: 14),
      28
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedLineHeight(explicit: nil, typeStyle: zeroLineStyle, fallbackSize: 16),
      16 * 1.6,
      accuracy: 0.001
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedLineHeight(explicit: -4, typeStyle: nil, fallbackSize: 15),
      15 * 1.6,
      accuracy: 0.001
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedLineHeight(explicit: .nan, typeStyle: nil, fallbackSize: 15),
      15 * 1.6,
      accuracy: 0.001
    )
  }

  func testMultilineMetricsClampsMaxRowsAndComputesHalfLeading() {
    let vars = ThemeVariables.cobaltLight
    let style = TypeStyle(family: ["-apple-system"], size: 15, weight: .regular, lineHeight: 28)

    let bounded = DazzUI.TextField.multilineMetrics(
      rows: 2,
      maxRows: 5,
      line: style,
      borderless: true,
      showCount: false,
      vars: vars
    )
    XCTAssertEqual(bounded.minRows, 2)
    XCTAssertEqual(bounded.maxRows, 5)
    XCTAssertEqual(bounded.lineHeight, 28)
    XCTAssertEqual(bounded.halfLeading, bounded.lineSpacing / 2, accuracy: 0.001)
    XCTAssertEqual(bounded.minHeight, 56, accuracy: 0.001)
    XCTAssertEqual(bounded.maxHeight ?? 0, 140, accuracy: 0.001)

    // maxRows smaller than rows clamps up to rows.
    let clamped = DazzUI.TextField.multilineMetrics(
      rows: 4,
      maxRows: 2,
      line: style,
      borderless: true,
      showCount: false,
      vars: vars
    )
    XCTAssertEqual(clamped.minRows, 4)
    XCTAssertEqual(clamped.maxRows, 4)
    XCTAssertEqual(clamped.minHeight, clamped.maxHeight ?? 0, accuracy: 0.001)

    // Bordered field respects spacing20 floor and includes vertical chrome.
    let bordered = DazzUI.TextField.multilineMetrics(
      rows: 2,
      maxRows: 6,
      line: style,
      borderless: false,
      showCount: true,
      vars: vars
    )
    let countReserve = vars.captionSmall.lineHeight + vars.spacing1
    let chrome = vars.spacing25 * 2 + vars.strokeHairline * 2
    XCTAssertEqual(bordered.maxHeight ?? 0, 6 * 28 + chrome + countReserve, accuracy: 0.001)
    XCTAssertGreaterThanOrEqual(bordered.minHeight, vars.spacing20)

    // Unbounded when maxRows is nil.
    let unbounded = DazzUI.TextField.multilineMetrics(
      rows: 2,
      maxRows: nil,
      line: style,
      borderless: false,
      showCount: false,
      vars: vars
    )
    XCTAssertNil(unbounded.maxRows)
    XCTAssertNil(unbounded.maxHeight)
  }

  func testSingleLineHeightResolution() {
    let style = TypeStyle(family: ["-apple-system"], size: 16, weight: .regular, lineHeight: 26)
    XCTAssertEqual(
      DazzUI.TextField.resolvedSingleLineHeight(
        explicit: nil, typeStyle: nil, borderless: false, controlHeight: 32
      ),
      32
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedSingleLineHeight(
        explicit: 40, typeStyle: nil, borderless: false, controlHeight: 32
      ),
      40
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedSingleLineHeight(
        explicit: 20, typeStyle: nil, borderless: false, controlHeight: 32
      ),
      32
    )
    XCTAssertNil(
      DazzUI.TextField.resolvedSingleLineHeight(
        explicit: nil, typeStyle: nil, borderless: true, controlHeight: 32
      )
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedSingleLineHeight(
        explicit: nil, typeStyle: style, borderless: true, controlHeight: 32
      ),
      26
    )
    XCTAssertEqual(
      DazzUI.TextField.resolvedSingleLineHeight(
        explicit: 30, typeStyle: style, borderless: true, controlHeight: 32
      ),
      30
    )
  }

  // MARK: - Command Dispatch Behavior

  func testTextFieldDispatchesSubmitEscapeTabAndPasteHooks() {
    var value = "hello"
    var submitCount = 0
    var escapeCount = 0
    var tabDirections: [Bool] = []
    var pasteIntercepted = false
    var shouldConsumePaste = true

    let binding = Binding(get: { value }, set: { value = $0 })
    var field = DazzUI.TextField(
      text: binding,
      multiline: true,
      autoGrow: true,
      rows: 2,
      maxRows: 6,
      lineHeight: 26,
      submitOnReturn: false,
      submitOnMetaReturn: true,
      tabEscapesFocus: true,
      focusToken: 1,
      onSubmit: { submitCount += 1 },
      onEscape: { escapeCount += 1 },
      onTabEscape: { backward in
        tabDirections.append(backward)
        return true
      },
      onPaste: { _ in
        pasteIntercepted = true
        return shouldConsumePaste
      }
    )

    XCTAssertEqual(field.maxRows, 6)
    XCTAssertEqual(field.maxLines, 6)
    field.maxLines = 8
    XCTAssertEqual(field.maxRows, 8)

    // Plain Return does not submit when submitOnReturn is false.
    XCTAssertFalse(field.handleEditorCommand(.submit))
    XCTAssertEqual(submitCount, 0)

    // Cmd/Ctrl+Return submits when submitOnMetaReturn is true.
    XCTAssertTrue(field.handleEditorCommand(.metaSubmit))
    XCTAssertEqual(submitCount, 1)

    // Escape invokes onEscape.
    XCTAssertTrue(field.handleEditorCommand(.cancel))
    XCTAssertEqual(escapeCount, 1)

    // Tab and Shift+Tab invoke onTabEscape with backward flag.
    XCTAssertTrue(field.handleEditorCommand(.tab))
    XCTAssertTrue(field.handleEditorCommand(.backtab))
    XCTAssertEqual(tabDirections, [false, true])

    // Option/Alt+Tab always passes through to insert a literal tab.
    XCTAssertFalse(field.handleEditorCommand(.insertTab))
    XCTAssertEqual(tabDirections, [false, true])

    // Paste invokes onPaste and honors its Bool return value.
    XCTAssertTrue(field.handleEditorCommand(.paste))
    XCTAssertTrue(pasteIntercepted)
    shouldConsumePaste = false
    XCTAssertFalse(field.handleEditorCommand(.paste))

    // When tabEscapesFocus is false, plain Tab inserts a literal tab character.
    field.tabEscapesFocus = false
    XCTAssertTrue(field.handleEditorCommand(.tab))
    XCTAssertEqual(value, "hello\t")
  }
}
