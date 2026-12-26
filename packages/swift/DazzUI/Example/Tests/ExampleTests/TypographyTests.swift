import SwiftUI
import XCTest

@testable import DazzUI
@testable import DazzUIExtras

@MainActor
final class TypographyTests: XCTestCase {
  private func measure(
    _ view: some View, width: CGFloat? = nil, theme: Theme = Theme(.cobaltLight)
  ) -> CGSize {
    let renderer = ImageRenderer(content: view.environment(\.theme, theme))
    renderer.proposedSize = ProposedViewSize(width: width, height: nil)
    renderer.scale = 2
    var result = CGSize.zero
    renderer.render { size, _ in result = size }
    return result
  }

  func testLineBoxesRespectLineCountAndTruncation() {
    let text = "文件\nAgypqj\n同步"
    for theme in [
      Theme(.cobaltLight), Theme(.cobaltDark, sizing: .system).scaled(to: 1.25),
      Theme(.cobaltLight, scaling: 2),
    ] {
      let v = theme.vars
      func height(_ view: some View) -> CGFloat {
        measure(view, width: 320, theme: theme).height
      }
      XCTAssertEqual(height(Typography.Text(text)), 3 * v.bodyMedium.lineHeight, accuracy: 1)
      XCTAssertEqual(
        height(Typography.Text(text, lineClamp: 2)), 2 * v.bodyMedium.lineHeight, accuracy: 1)
      XCTAssertEqual(
        height(Typography.Text(text, truncate: true)), v.bodyMedium.lineHeight, accuracy: 1)
      XCTAssertEqual(
        height(Typography.Heading(text, size: .small, lineClamp: 2)),
        2 * v.headlineSmall.lineHeight, accuracy: 1)
      XCTAssertEqual(
        height(Typography.Heading(text, lineClamp: 2)), 2 * v.headlineMedium.lineHeight, accuracy: 1
      )
    }
  }

  func testReadingMeasureAndLeadingFollowFontScale() {
    let line = String(repeating: "水", count: 40)
    for theme in [
      Theme(.cobaltLight), Theme(.cobaltDark, scaling: 1.25), Theme(.cobaltLight, scaling: 2),
    ] {
      let v = theme.vars
      let leading = v.bodyLarge.size * 1.6
      func height(_ text: String, width: CGFloat = 1440) -> CGFloat {
        measure(Markdown(text, reading: .chinese), width: width, theme: theme).height
      }
      XCTAssertEqual(
        PlatformTypography.readingWidth(v, ideographic: true),
        measure(Text(verbatim: line).font(v.bodyLarge.font)).width, accuracy: 1)
      XCTAssertEqual(height(line), leading, accuracy: 1)
      XCTAssertEqual(height(line + "水"), 2 * leading, accuracy: 1)
      XCTAssertGreaterThan(height(line, width: 320), leading)
      let zeros = Text(verbatim: String(repeating: "0", count: 65)).font(v.bodyLarge.font)
      XCTAssertEqual(
        PlatformTypography.readingWidth(v, ideographic: false), measure(zeros).width, accuracy: 1)
      let latin = String(repeating: "0", count: 70)
      XCTAssertEqual(
        measure(Markdown(latin, reading: .latin), width: 1440, theme: theme).height,
        2 * leading, accuracy: 1)
    }
  }

  func testChineseReadingKeepsNativeMixedScriptBreaks() {
    let v = Theme(.cobaltLight).vars
    let face = v.bodyLarge
    for source in ["已导出3个PNG文件", "已导出 3 个 PNG 文件", "文件，PNG。", "文件😄PNG", "README.md"] {
      let native = Text(verbatim: source).font(face.font)
      let width = measure(native).width
      let markdown = Markdown(source, reading: .chinese)
      XCTAssertEqual(measure(markdown, width: width).height, 24, accuracy: 0.5, source)
      XCTAssertGreaterThan(measure(markdown, width: width - 3).height, 24, source)
    }
  }

  func testCompactMarkdownAndWideBlocksKeepOriginalMetrics() {
    let v = Theme(.cobaltLight).vars
    let body = String(repeating: "文", count: 50)
    XCTAssertEqual(
      measure(Markdown(body), width: 760).height,
      measure(Text(body).font(v.bodyMedium.font)).height)
    for source in ["```\n" + body + "\n```", "|文件|\n|" + body + "|"] {
      let normal = measure(Markdown(source), width: 760)
      XCTAssertGreaterThan(normal.height, 0)
      XCTAssertEqual(measure(Markdown(source, reading: .chinese), width: 760), normal)
    }
  }

  func testTabularClockKeepsItsAdvanceInBothSizingModes() {
    for mode in [ThemeSizing.design, .system] {
      for scale in [1.0, 1.25, 2.0] {
        let theme = Theme(.cobaltLight, sizing: mode).scaled(to: scale)
        let widths = ["11:11", "00:00", "12:48"].map {
          measure(Typography.Text($0, tabularNums: true), theme: theme).width
        }
        XCTAssertGreaterThan(widths[0], 0)
        XCTAssertEqual(widths[0], widths[1], accuracy: 0.5)
        XCTAssertEqual(widths[0], widths[2], accuracy: 0.5)
      }
    }
  }

  func testArialTabularDigitsKeepPairAdvances() {
    for mode in [ThemeSizing.design, .system] {
      for scale in [1.0, 1.25, 2.0] {
        var vars = Theme(.cobaltLight, sizing: mode).scaled(to: scale).vars
        func arial(_ face: TypeStyle) -> TypeStyle {
          TypeStyle(family: ["Arial"], size: face.size, weight: face.weight, lineHeight: face.lineHeight)
        }
        vars.bodyMedium = arial(vars.bodyMedium)
        vars.headlineMedium = arial(vars.headlineMedium)
        let theme = Theme(vars: vars, colorScheme: .light)
        for (first, second) in [
          ("11:11", "00:00"), ("01:11", "12:48"), ("1111", "8888"),
          ("约 1,111.11 元", "约 2,400.00 元"),
        ] {
          XCTAssertEqual(
            measure(Typography.Text(first, tabularNums: true), theme: theme).width,
            measure(Typography.Text(second, tabularNums: true), theme: theme).width,
            accuracy: 0.5, first)
          XCTAssertEqual(
            measure(Typography.Heading(first, tabularNums: true), theme: theme).width,
            measure(Typography.Heading(second, tabularNums: true), theme: theme).width,
            accuracy: 0.5, first)
        }
      }
    }
  }

  func testHeadingBalancesWithoutAddingLines() {
    let face = Theme(.cobaltLight).vars.titleLarge
    let heading = Text("Keep project notes available on every device").font(face.font).proseLineBox(
      face)
    let width = measure(heading).width * 0.85
    let original = measure(heading, width: width)
    let balanced = measure(BalancedHeading { heading }, width: width)
    XCTAssertGreaterThan(original.height, face.lineHeight)
    XCTAssertEqual(balanced.height, original.height)
    XCTAssertLessThan(balanced.width, original.width)
  }
}
