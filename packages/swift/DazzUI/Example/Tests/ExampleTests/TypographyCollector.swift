import AppKit
import DazzUI
import SwiftUI
import XCTest

/// The two columns differ only in family. The image is the actual component.
/// Core Text reports matching font runs independently of SwiftUI's drawing.
@MainActor
final class TypographyCollector: XCTestCase {
  private struct Suite: Decodable {
    struct Row: Decodable, Identifiable {
      let id: String
      let text: String
      let top: CGFloat
      let width: CGFloat
      let limit: Int?
      let tabular: Bool?
    }
    let height: CGFloat
    let rows: [Row]
  }

  private func families(_ text: String, _ font: NSFont) -> [String] {
    let attributed = NSAttributedString(string: text, attributes: [.font: font])
    let line = CTLineCreateWithAttributedString(attributed)
    return (CTLineGetGlyphRuns(line) as! [CTRun]).map { run in
      let attrs = CTRunGetAttributes(run) as NSDictionary
      let resolved = attrs[kCTFontAttributeName] as! CTFont
      return CTFontCopyPostScriptName(resolved) as String
    }
  }

  func testCapture() throws {
    guard let output = ProcessInfo.processInfo.environment["DAZZUI_TYPOGRAPHY"] else {
      throw XCTSkip("Run pnpm typography:test")
    }
    let dir = URL(fileURLWithPath: output)
    let suite = try JSONDecoder().decode(
      Suite.self, from: Data(contentsOf: dir.appendingPathComponent("suite.json")))
    for mode in [ThemeSizing.design, .system] {
      let base = Theme(.cobaltLight, sizing: mode)
      let face = base.vars.bodyMedium
      var vars = base.vars
      vars.bodyMedium = TypeStyle(
        family: ["Arial"], size: face.size, weight: face.weight, lineHeight: face.lineHeight)
      let control = Theme(vars: vars, colorScheme: .light)
      let themes = [base, control]
      let sheet = ZStack(alignment: .topLeading) {
        Color.white
        ForEach(0..<2, id: \.self) { index in
          ForEach(suite.rows) { row in
            Typography.Text(row.text, lineClamp: row.limit, tabularNums: row.tabular ?? false)
              .environment(\.theme, themes[index])
              .frame(width: row.width, alignment: .leading)
              .fixedSize(horizontal: false, vertical: true)
              .offset(x: 8 + CGFloat(index) * 288, y: row.top)
          }
        }
      }.frame(width: 576, height: suite.height)
      let renderer = ImageRenderer(content: sheet)
      renderer.scale = 2
      let image = try XCTUnwrap(renderer.cgImage)
      let bitmap = NSBitmapImageRep(cgImage: image)
      let name = mode == .design ? "swiftui" : "swiftui-system"
      let png = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
      try png.write(to: dir.appendingPathComponent(name + ".png"))
      var data: [String: Any] = ["size": face.size, "lineHeight": face.lineHeight]
      let fonts = [
        NSFont.systemFont(ofSize: face.size), try XCTUnwrap(NSFont(name: "Arial", size: face.size)),
      ]
      for index in themes.indices {
        for row in suite.rows {
          let label = Typography.Text(
            row.text, lineClamp: row.limit, tabularNums: row.tabular ?? false
          )
          .environment(\.theme, themes[index])
          let probe = ImageRenderer(content: label)
          probe.proposedSize = ProposedViewSize(width: row.width, height: nil)
          probe.scale = 2
          var size = CGSize.zero
          probe.render { measured, _ in size = measured }
          XCTAssertGreaterThan(size.width, 0)
          if row.id == "file" { XCTAssertEqual(size.height, face.lineHeight, accuracy: 1) }
          data["\(index)-\(row.id)"] = [
            "width": size.width, "height": size.height,
            "coreText": families(row.text, fonts[index]),
          ]
        }
      }
      try JSONSerialization.data(withJSONObject: data).write(
        to: dir.appendingPathComponent(name + ".json"))
    }
  }
}
