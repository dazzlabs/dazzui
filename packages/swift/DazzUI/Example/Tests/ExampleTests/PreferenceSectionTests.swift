import AppKit
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class PreferenceSectionTests: XCTestCase {
  func testGroupedSeparatorsAndCustomContent() throws {
    let vars = ThemeName.nocturneLight.variables
    let scale: CGFloat = 2
    func render<Content: View>(
      @ViewBuilder _ content: @escaping () -> Content
    ) throws -> NSBitmapImageRep {
      let renderer = ImageRenderer(content: PreferenceSection(variant: .grouped, content: content)
        .frame(width: 460).background(Color.white).theme(.nocturneLight))
      renderer.scale = scale
      return NSBitmapImageRep(cgImage: try XCTUnwrap(renderer.cgImage))
    }

    let rows = try render {
      PreferenceRow(title: "Mode")
      PreferenceRow(title: "Size")
    }
    let divided = try render {
      PreferenceRow(title: "Mode")
      PreferenceDivider()
      PreferenceRow(title: "Size")
    }
    let mixed = try render {
      PreferenceRow(title: "Mode")
      HStack {
        Text("Preview")
        Spacer()
        Text("Nocturne")
      }.padding(.vertical, 12)
    }
    let custom = try render {
      Text("Preview").frame(maxWidth: .infinity, alignment: .leading).padding(12)
    }

    let dynamic = try render {
      ForEach(["Mode", "Size", "Preview"], id: \.self) { title in
        if title == "Preview" { PreferenceDivider(tone: .muted) }
        PreferenceRow(title: title)
      }
    }

    // The middle column is free of text in all samples.
    let x = rows.pixelsWide / 2
    let edge = Int(vars.preferencesGroupedEdgeWidth * scale)
    let inset = edge + Int(vars.preferencesGroupedInset * scale)
    let thickness = Int(vars.strokeHairline * scale)
    let start = (rows.pixelsHigh - thickness) / 2
    let surface = try XCTUnwrap(rows.colorAt(x: x, y: edge + 1))
    let rule = try XCTUnwrap(rows.colorAt(x: x, y: start))
    XCTAssertNotEqual(surface, rule)
    XCTAssertEqual(divided.pixelsHigh, rows.pixelsHigh)
    let line = start..<(start + thickness)
    for (name, image) in [("rows", rows), ("divided", divided), ("mixed", mixed)] {
      let interior = edge..<(image.pixelsHigh - edge)
      let mismatch = interior.first { y in
        image.colorAt(x: x, y: y) != (line.contains(y) ? rule : surface)
      }
      XCTAssertNil(mismatch, name)
      for y in line {
        XCTAssertEqual(image.colorAt(x: inset - 1, y: y), surface, name)
        XCTAssertEqual(image.colorAt(x: inset, y: y), rule, name)
        XCTAssertEqual(image.colorAt(x: image.pixelsWide - inset - 1, y: y), rule, name)
        XCTAssertEqual(image.colorAt(x: image.pixelsWide - inset, y: y), surface, name)
      }
    }
    let interior = edge..<(custom.pixelsHigh - edge)
    XCTAssertNil(interior.first { custom.colorAt(x: x, y: $0) != surface })

    let stride = start - edge + thickness
    XCTAssertEqual(dynamic.pixelsHigh, rows.pixelsHigh + stride)
    XCTAssertEqual(dynamic.colorAt(x: x, y: start), rule)
    let muted = try XCTUnwrap(dynamic.colorAt(x: x, y: start + stride))
    XCTAssertNotEqual(muted, surface)
    XCTAssertNotEqual(muted, rule)
  }

  func testTopIconCentersOnFirstTitleLine() throws {
    for name in [ThemeName.brightLight, .emberDark, .windows11Light] {
      let vars = name.variables
      let host = NSHostingView(rootView: PreferenceSection {
        PreferenceRow(title: "Test passed", subtitle: "First line\nSecond line",
          align: .top, icon: { Color(.sRGB, red: 1, green: 0, blue: 0).frame(width: 12, height: 12) })
      }.frame(width: 320).theme(name))
      let window = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
        styleMask: .borderless, backing: .buffered, defer: false)
      window.isReleasedWhenClosed = false
      defer { window.close() }
      window.contentView = host
      window.orderFront(nil)
      RunLoop.current.run(until: Date().addingTimeInterval(0.05))
      host.layoutSubtreeIfNeeded()
      let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
      host.cacheDisplay(in: host.bounds, to: bitmap)
      let scale = CGFloat(bitmap.pixelsHigh) / host.bounds.height
      let x = Int((vars.preferencesGroupedInset + vars.preferencesGroupedEdgeWidth + 6) * scale)
      let pixels = (0..<bitmap.pixelsHigh).filter { y in
        guard let c = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { return false }
        return c.redComponent > 0.75 && c.greenComponent < 0.4 && c.blueComponent < 0.4
      }
      let center = CGFloat(try XCTUnwrap(pixels.first, name.rawValue) + XCTUnwrap(pixels.last) + 1) / (2 * scale)
      let expected = vars.preferencesGroupedEdgeWidth + vars.preferencesGroupedPadding
        + vars.bodyMedium.lineHeight / 2
      XCTAssertEqual(center, expected, accuracy: 1, name.rawValue)
    }
  }

  func testDefaultFramingAndExplicitVariants() {
    for name in ThemeName.allCases {
      let vars = name.variables
      func height(_ variant: PreferenceSectionVariant) -> CGFloat {
        NSHostingView(rootView: PreferenceSection(variant: variant) {
          PreferenceRow(title: "Language")
          PreferenceRow(title: "Updates")
        }.frame(width: 320).theme(name)).fittingSize.height
      }

      let plain = 2 * vars.preferencesRowMinHeight + vars.preferencesRowGap
      XCTAssertEqual(height(.plain), plain, accuracy: 0.5, name.rawValue)
      let row = max(vars.preferencesGroupedMinHeight,
        vars.bodyMedium.lineHeight + 2 * vars.preferencesGroupedPadding)
      let edge = vars.preferencesGroupedEdgeWidth
      let groupedHeight = 2 * (row + edge) + vars.strokeHairline
      XCTAssertEqual(height(.grouped), ceil(groupedHeight), accuracy: 0.5, name.rawValue)
      let expected = name.family == .windows11 ? 2 * (row + 2 * edge) + vars.spacing1 : groupedHeight
      XCTAssertEqual(height(.automatic), ceil(expected), accuracy: 0.5, name.rawValue)
    }
  }
}
