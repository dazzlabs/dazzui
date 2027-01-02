import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class MarkdownTests: XCTestCase {
  func testParsesCommonMarkAndGFMConstructs() {
    let source = [
      "# Heading 1",
      "## Heading 2 ###",
      "Setext Sub",
      "---",
      "",
      "Paragraph with **bold *and italic***, ~~strike~~, `` code `tick` ``, and &mdash; &amp; &#x2713;.",
      "",
      "Links: [inline](https://example.com \"Docs\"), [ref][r1], <https://auto.example>, bare https://bare.example/path_(1). and hi@example.com.",
      "",
      "Unsafe [js](javascript:alert(1)) and ![bad](javascript:alert(2)) and ![ok](https://example.com/a.png) and footnote[^n1].",
      "",
      "> [!WARNING]",
      "> Alert line 1<br>Alert line 2",
      "",
      "- [x] Checked",
      "- [ ] Unchecked",
      "  - Nested bullet",
      "",
      "3. Third",
      "4. Fourth",
      "",
      "    indentedCode()",
      "",
      "| Col A | Col B | Col C |",
      "|-|:-:|---:|",
      "| a \\| b | center | 100 |",
      "| row 2 | middle | 200 |",
      "",
      "---",
      "",
      "```swift",
      "let closed = true",
      "```",
      "",
      "[r1]: https://ref.example \"Ref Title\"",
      "[^n1]: Footnote body text.",
    ].joined(separator: "\n")

    let doc = MarkdownParser.parse(source)
    XCTAssertEqual(doc.footnotes.count, 1)
    XCTAssertEqual(doc.footnotes[0].id, "n1")
    XCTAssertEqual(doc.footnotes[0].index, 1)

    // Headings
    XCTAssertEqual(doc.blocks[0], .heading(level: 1, inlines: [.text("Heading 1")]))
    XCTAssertEqual(doc.blocks[1], .heading(level: 2, inlines: [.text("Heading 2")]))
    XCTAssertEqual(doc.blocks[2], .heading(level: 2, inlines: [.text("Setext Sub")]))

    // Paragraph with nested emphasis, strikethrough, code, entities
    if case .paragraph(let inlines) = doc.blocks[3] {
      XCTAssertTrue(inlines.contains(.strong([.text("bold "), .emphasis([.text("and italic")])])))
      XCTAssertTrue(inlines.contains(.strikethrough([.text("strike")])))
      XCTAssertTrue(inlines.contains(.code("code `tick`")))
      XCTAssertTrue(inlines.contains(.text(", and — & ✓.")))
    } else {
      XCTFail("Expected paragraph at index 3, got \(doc.blocks[3])")
    }

    // Links: inline, reference, angle autolink, bare URL, bare email
    if case .paragraph(let inlines) = doc.blocks[4] {
      let urls = inlines.compactMap { inline -> String? in
        if case .link(_, let url, _) = inline { return url }
        return nil
      }
      XCTAssertEqual(
        urls,
        [
          "https://example.com",
          "https://ref.example",
          "https://auto.example",
          "https://bare.example/path_(1)",
          "mailto:hi@example.com",
        ]
      )
    } else {
      XCTFail("Expected links paragraph at index 4")
    }

    // Unsafe schemes stripped, safe image preserved, footnote ref resolved
    if case .paragraph(let inlines) = doc.blocks[5] {
      XCTAssertTrue(inlines.contains(.link(label: [.text("js")], url: nil, title: nil)))
      XCTAssertTrue(inlines.contains(.image(alt: "bad", url: nil, title: nil)))
      XCTAssertTrue(inlines.contains(.image(alt: "ok", url: "https://example.com/a.png", title: nil)))
      XCTAssertTrue(inlines.contains(.footnoteRef(id: "n1", index: 1)))
    } else {
      XCTFail("Expected safety/image paragraph at index 5")
    }

    // Alert blockquote with <br>
    if case .blockQuote(let alert, let inner) = doc.blocks[6] {
      XCTAssertEqual(alert, .warning)
      XCTAssertEqual(
        inner,
        [.paragraph(inlines: [.text("Alert line 1"), .hardBreak, .text("Alert line 2")])]
      )
    } else {
      XCTFail("Expected warning alert at index 6")
    }

    // Table with 1-dash delimiter and escaped pipe
    let tableBlock = doc.blocks.first {
      if case .table = $0 { return true }
      return false
    }
    if case .table(let headers, let alignments, let rows)? = tableBlock {
      XCTAssertEqual(headers.count, 3)
      XCTAssertEqual(alignments, [.leading, .center, .trailing])
      XCTAssertEqual(rows.count, 2)
      XCTAssertEqual(rows[0][0], [.text("a | b")])
      XCTAssertEqual(rows[1][2], [.text("200")])
    } else {
      XCTFail("Expected GFM table block")
    }
  }

  func testStreamingUnclosedCodeFenceAndBreaksMode() {
    let streaming = MarkdownParser.parse("```rust\nfn main() {}")
    XCTAssertEqual(streaming.blocks, [.codeBlock(language: "rust", code: "fn main() {}")])

    let soft = MarkdownParser.parse("Line 1\nLine 2")
    XCTAssertEqual(
      soft.blocks,
      [.paragraph(inlines: [.text("Line 1"), .softBreak, .text("Line 2")])]
    )

    let hard = MarkdownParser.parse("Line 1  \nLine 2\\\nLine 3")
    XCTAssertEqual(
      hard.blocks,
      [
        .paragraph(
          inlines: [.text("Line 1"), .hardBreak, .text("Line 2"), .hardBreak, .text("Line 3")]
        )
      ]
    )
  }

  func testRendersRichMarkdownWithoutCrashing() {
    let view = Markdown(
      "# Title\n\n**Bold** and `code` and [link](https://dazzui.dev)\n\n|A|B|C|D|\n|-|-|-|-|\n|1|2|3|4|\n\n> [!NOTE]\n> Body",
      compact: true,
      breaks: true
    )
    .environment(\.theme, Theme(.cobaltLight))

    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = ProposedViewSize(width: 340, height: nil)
    var measured = CGSize.zero
    renderer.render { size, _ in measured = size }
    XCTAssertGreaterThan(measured.height, 40)
  }

  func testAlertContainerRadiusIsFiniteInLimeLight() {
    let lime = Theme(.limeLight).vars
    XCTAssertEqual(Markdown.containerCornerRadius(for: lime), lime.controlContainerRadius)
    XCTAssertLessThan(Markdown.containerCornerRadius(for: lime), 100)

    let view = Markdown(
      "> [!NOTE]\n> Multi-line note body\n>\n> Preserves container corner radius in Lime Light.",
      compact: true,
      breaks: true
    )
    .environment(\.theme, Theme(.limeLight))

    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = ProposedViewSize(width: 340, height: nil)
    var measured = CGSize.zero
    renderer.render { size, _ in measured = size }
    XCTAssertGreaterThan(measured.height, 40)
  }
}
