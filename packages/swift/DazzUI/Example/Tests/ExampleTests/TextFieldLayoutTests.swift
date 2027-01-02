import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class TextFieldLayoutTests: XCTestCase {
  private func measureEditorHeight(
    text: String,
    autoGrow: Bool = true,
    rows: Int = 3,
    maxRows: Int? = 8,
    lineHeight: CGFloat? = 24,
    borderless: Bool = true,
    showCount: Bool = false
  ) -> (editor: CGFloat, sibling: CGFloat) {
    var editorHeight: CGFloat = 0
    var siblingHeight: CGFloat = 0
    let typeStyle = TypeStyle(
      family: ["-apple-system"],
      size: 14,
      weight: .regular,
      lineHeight: lineHeight ?? 24
    )

    let root = DazzUI.FillHeightLayout(minHeight: 600) {
      VStack(spacing: 0) {
        DazzUI.TextField(
          text: .constant(text),
          placeholder: "Enter text…",
          multiline: true,
          showCount: showCount,
          autoGrow: autoGrow,
          typeStyle: typeStyle,
          rows: rows,
          maxRows: maxRows,
          lineHeight: lineHeight,
          borderless: borderless
        )
        .background(
          GeometryReader { proxy in
            Color.clear.onAppear { editorHeight = proxy.size.height }
          }
        )

        Color.clear
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .background(
            GeometryReader { proxy in
              Color.clear.onAppear { siblingHeight = proxy.size.height }
            }
          )
      }
      .frame(maxWidth: .infinity, alignment: .top)
    }
    .frame(width: 520, height: 600)
    .theme(.cobaltLight)

    let host = NSHostingView(rootView: root)
    host.frame = NSRect(x: 0, y: 0, width: 520, height: 600)
    let window = NSWindow(
      contentRect: host.frame,
      styleMask: .borderless,
      backing: .buffered,
      defer: false
    )
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    withExtendedLifetime(window) {}
    return (editorHeight, siblingHeight)
  }

  func testBorderlessAutoGrowMultilineFieldHugsContentInsideFlexibleVStack() {
    let vars = Theme(.cobaltLight).vars
    let style = TypeStyle(family: ["-apple-system"], size: 14, weight: .regular, lineHeight: 24)
    let metrics = DazzUI.TextField.multilineMetrics(
      rows: 3,
      maxRows: 8,
      line: style,
      borderless: true,
      showCount: false,
      vars: vars
    )
    let maxHeight = metrics.maxHeight ?? 0

    let empty = measureEditorHeight(text: "")
    XCTAssertEqual(empty.editor, metrics.minHeight, accuracy: 1)
    XCTAssertGreaterThan(empty.sibling, 500)

    let singleLine = measureEditorHeight(text: "Hello world")
    XCTAssertEqual(singleLine.editor, metrics.minHeight, accuracy: 1)

    let fiveLines = measureEditorHeight(
      text: (1...5).map { "Line \($0)" }.joined(separator: "\n")
    )
    XCTAssertGreaterThan(fiveLines.editor, metrics.minHeight)
    XCTAssertLessThanOrEqual(fiveLines.editor, maxHeight + 1)

    let twentyLines = measureEditorHeight(
      text: (1...20).map { "Line \($0)" }.joined(separator: "\n")
    )
    XCTAssertGreaterThan(twentyLines.editor, fiveLines.editor)
    XCTAssertLessThanOrEqual(twentyLines.editor, maxHeight + 1)
  }

  func testBorderedBoundedMultilineFieldWithCountDoesNotStretchWhenEmpty() {
    let vars = Theme(.cobaltLight).vars
    let style = TypeStyle(family: ["-apple-system"], size: 14, weight: .regular, lineHeight: 24)
    let metrics = DazzUI.TextField.multilineMetrics(
      rows: 2,
      maxRows: 6,
      line: style,
      borderless: false,
      showCount: true,
      vars: vars
    )

    let empty = measureEditorHeight(
      text: "",
      autoGrow: false,
      rows: 2,
      maxRows: 6,
      lineHeight: 24,
      borderless: false,
      showCount: true
    )
    XCTAssertEqual(empty.editor, metrics.minHeight, accuracy: 1)
    XCTAssertLessThan(empty.editor, (metrics.maxHeight ?? 0) - 20)
  }

  func testUnboundedAutoGrowMultilineFieldGrowsWithContent() {
    let empty = measureEditorHeight(
      text: "",
      autoGrow: true,
      rows: 2,
      maxRows: nil,
      lineHeight: 24,
      borderless: true
    )
    let fifteenLines = measureEditorHeight(
      text: (1...15).map { "Line \($0)" }.joined(separator: "\n"),
      autoGrow: true,
      rows: 2,
      maxRows: nil,
      lineHeight: 24,
      borderless: true
    )
    XCTAssertEqual(empty.editor, 48, accuracy: 1)
    XCTAssertGreaterThan(fifteenLines.editor, 200)
  }
}
