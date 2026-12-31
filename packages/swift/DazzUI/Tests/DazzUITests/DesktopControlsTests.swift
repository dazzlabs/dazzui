import SwiftUI
import XCTest

@testable import DazzUI

final class DesktopControlsTests: XCTestCase {
  // MARK: - CircularProgress

  func testCircularProgressClampsValues() {
    XCTAssertNil(CircularProgress<EmptyView>.clampedValue(nil))
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(-25), 0)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(0), 0)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(42.5), 42.5)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(100), 100)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(180), 100)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(.nan), 0)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(-.infinity), 0)
    XCTAssertEqual(CircularProgress<EmptyView>.clampedValue(.infinity), 100)
  }

  func testCircularProgressResolvesSafeGeometry() {
    let defaults = CircularProgress<EmptyView>.resolvedMetrics(
      diameter: nil,
      lineWidth: nil,
      defaultDiameter: 36,
      defaultLineWidth: 4
    )
    XCTAssertEqual(defaults.diameter, 36)
    XCTAssertEqual(defaults.lineWidth, 4)

    let custom = CircularProgress<EmptyView>.resolvedMetrics(
      diameter: 84,
      lineWidth: 6,
      defaultDiameter: 36,
      defaultLineWidth: 4
    )
    XCTAssertEqual(custom.diameter, 84)
    XCTAssertEqual(custom.lineWidth, 6)

    let clampedStroke = CircularProgress<EmptyView>.resolvedMetrics(
      diameter: 20,
      lineWidth: 24,
      defaultDiameter: 36,
      defaultLineWidth: 4
    )
    XCTAssertEqual(clampedStroke.diameter, 20)
    XCTAssertEqual(clampedStroke.lineWidth, 10)

    let negative = CircularProgress<EmptyView>.resolvedMetrics(
      diameter: -12,
      lineWidth: -3,
      defaultDiameter: 36,
      defaultLineWidth: 4
    )
    XCTAssertEqual(negative.diameter, 0)
    XCTAssertEqual(negative.lineWidth, 0)

    let nonFinite = CircularProgress<EmptyView>.resolvedMetrics(
      diameter: .nan,
      lineWidth: .infinity,
      defaultDiameter: 40,
      defaultLineWidth: 5
    )
    XCTAssertEqual(nonFinite.diameter, 40)
    XCTAssertEqual(nonFinite.lineWidth, 5)
  }

  func testCircularProgressInitializersCompile() {
    let determinate = CircularProgress(
      value: 64,
      diameter: 80,
      lineWidth: 6,
      tint: .success,
      gradient: true,
      label: "Transfer"
    ) {
      Text("64%")
    }
    XCTAssertEqual(determinate.value, 64)
    XCTAssertEqual(determinate.diameter, 80)
    XCTAssertEqual(determinate.lineWidth, 6)

    let spin = CircularProgress(size: .medium, tint: .primary, indeterminateStyle: .spin)
    XCTAssertNil(spin.value)
    XCTAssertEqual(spin.indeterminateStyle, .spin)

    let pulse = CircularProgress(
      diameter: 56,
      lineWidth: 4,
      tint: .info,
      indeterminateStyle: .pulse
    )
    XCTAssertNil(pulse.value)
    XCTAssertEqual(pulse.indeterminateStyle, .pulse)

    let linear = Progress(value: 50, size: .medium, tint: .primary)
    XCTAssertEqual(linear.value, 50)
  }

  // MARK: - Indicator & IconButton

  func testIndicatorFormatsNumericCounts() {
    XCTAssertNil(Indicator<EmptyView>.badgeText(for: -3))
    XCTAssertNil(Indicator<EmptyView>.badgeText(for: 0))
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 1), "1")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 9), "9")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 99), "99")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 100), "99+")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 420), "99+")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 9, maxCount: 9), "9")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 10, maxCount: 9), "9+")
    XCTAssertEqual(Indicator<EmptyView>.badgeText(for: 2, maxCount: 0), "1+")
  }

  func testIndicatorMapsTabStatusToTint() {
    XCTAssertEqual(Indicator<EmptyView>.tint(for: .neutral), .neutral)
    XCTAssertEqual(Indicator<EmptyView>.tint(for: .primary), .primary)
    XCTAssertEqual(Indicator<EmptyView>.tint(for: .success), .success)
    XCTAssertEqual(Indicator<EmptyView>.tint(for: .warning), .warning)
    XCTAssertEqual(Indicator<EmptyView>.tint(for: .danger), .danger)
  }

  func testIndicatorAndIconButtonNumericBadgeInitializers() {
    _ = Indicator(.success, label: "Online") { Avatar("Mira Chen") }
    _ = Indicator(.danger, label: "4 pending", count: 4) { Avatar("Mira Chen") }
    _ = Indicator(count: 12, tint: .warning) { Text("Inbox") }
    _ = Indicator(count: 0, tint: .danger) { Text("Shelf") }

    let button = IconButton(
      label: "Shelf",
      icon: .folder,
      badgeCount: 120,
      badgeMaxCount: 99,
      badgeTint: .danger
    ) {}
    XCTAssertEqual(button.badgeCount, 120)
    XCTAssertEqual(button.badgeMaxCount, 99)
    XCTAssertEqual(button.badgeTint, .danger)

    let customButton = IconButton(
      label: "Queue",
      size: .small,
      badgeCount: 3,
      action: {},
      content: { Icon(.sync) }
    )
    XCTAssertEqual(customButton.badgeCount, 3)
  }

  // MARK: - FileDropzone

  func testDropFilterClassifiesURLStrings() {
    XCTAssertTrue(DropFilter.isURLString("https://example.com"))
    XCTAssertTrue(DropFilter.isURLString("http://localhost:8080/drop?id=1"))
    XCTAssertTrue(DropFilter.isURLString("  dazzdrop://pair/device  "))
    XCTAssertFalse(DropFilter.isURLString(""))
    XCTAssertFalse(DropFilter.isURLString("   "))
    XCTAssertFalse(DropFilter.isURLString("hello world"))
    XCTAssertFalse(DropFilter.isURLString("https://example.com extra"))
    XCTAssertFalse(DropFilter.isURLString("://missing-scheme"))
    XCTAssertFalse(DropFilter.isURLString("123://bad-scheme"))
    XCTAssertFalse(DropFilter.isURLString("https://"))
    XCTAssertFalse(DropFilter.isURLString("/tmp/archive.zip"))
    XCTAssertFalse(DropFilter.isURLString("note: reminder"))
  }

  func testDropFilterLegacyDefaultAcceptance() {
    XCTAssertEqual(DropFilter.defaultAcceptance(for: FilePicker(directory: false)), .files)
    XCTAssertEqual(DropFilter.defaultAcceptance(for: FilePicker(directory: true)), .folders)
  }

  func testDropFilterHandlesMixedPayloadsAndExtensions() {
    let candidates: [DropCandidate] = [
      .file("/tmp/photo.PNG"),
      .file("/tmp/notes.txt"),
      .folder("/tmp/assets"),
      .url("https://dazzlabs.dev/drop"),
      .text("https://example.com/item"),
      .text("Shared snippet"),
      .text("   \n  "),
    ]

    let allAccepted = DropFilter.acceptedPayloads(
      candidates,
      accept: .all,
      extensions: ["png"],
      multiple: true
    )
    XCTAssertEqual(
      allAccepted,
      [
        .file("/tmp/photo.PNG"),
        .folder("/tmp/assets"),
        .url("https://dazzlabs.dev/drop"),
        .url("https://example.com/item"),
        .text("Shared snippet"),
      ]
    )
    XCTAssertEqual(allAccepted[0].path, "/tmp/photo.PNG")
    XCTAssertEqual(allAccepted[1].path, "/tmp/assets")
    XCTAssertNil(allAccepted[2].path)
    XCTAssertNil(allAccepted[4].path)

    let single = DropFilter.acceptedPayloads(
      candidates,
      accept: .items,
      extensions: [],
      multiple: false
    )
    XCTAssertEqual(single, [.file("/tmp/photo.PNG")])

    let textOnly = DropFilter.acceptedPayloads(
      candidates,
      accept: .text,
      extensions: [],
      multiple: true
    )
    XCTAssertEqual(
      textOnly,
      [
        .text("https://example.com/item"),
        .text("Shared snippet"),
      ]
    )

    let urlsOnly = DropFilter.acceptedPayloads(
      candidates,
      accept: .urls,
      extensions: [],
      multiple: true
    )
    XCTAssertEqual(
      urlsOnly,
      [
        .url("https://dazzlabs.dev/drop"),
        .url("https://example.com/item"),
      ]
    )

    let foldersOnly = DropFilter.acceptedPayloads(
      candidates,
      accept: .folders,
      extensions: ["png"],
      multiple: true
    )
    XCTAssertEqual(foldersOnly, [.folder("/tmp/assets")])
  }

  func testDropFilterPromptDescriptions() {
    XCTAssertEqual(DropFilter.promptDescription(accept: .files), "files")
    XCTAssertEqual(DropFilter.promptDescription(accept: .folders), "folders")
    XCTAssertEqual(DropFilter.promptDescription(accept: .items), "files or folders")
    XCTAssertEqual(
      DropFilter.promptDescription(accept: .all),
      "files, folders, links, or text"
    )
  }

  func testFileDropzoneInitializersCompile() {
    _ = FileDropzone(picker: FilePicker(multiple: true)) { (_: [String]) in }
    _ = FileDropzone(files: "Drop files", picker: FilePicker(multiple: true)) {
      (_: [FilePicker.Selection]) in
    }
    _ = FileDropzone(
      "Drop anything",
      detail: "Files, folders, links, or text",
      icon: .semantic(.file),
      targetedIcon: .semantic(.check),
      picker: FilePicker(multiple: true),
      accept: .all
    ) { (_: [DropPayload]) in }
    _ = FileDropzone(accept: .items, onDrop: { _ in }) { isTargeted in
      Text(isTargeted ? "Release to drop" : "Drag here")
    }
  }

  // MARK: - EditableText

  func testEditableTextInitializersAndEditIconGlyph() {
    let basic = EditableText(value: .constant("Coastline"))
    XCTAssertFalse(basic.doubleClick)
    XCTAssertTrue(basic.commitOnBlur)
    XCTAssertTrue(basic.enabled)
    XCTAssertFalse(basic.showEditIcon)

    let withIcon = EditableText(
      value: .constant("Coastline"),
      doubleClick: true,
      commitOnBlur: false,
      enabled: false,
      showEditIcon: true
    )
    XCTAssertTrue(withIcon.doubleClick)
    XCTAssertFalse(withIcon.commitOnBlur)
    XCTAssertFalse(withIcon.enabled)
    XCTAssertTrue(withIcon.showEditIcon)

    guard case .vector(let viewBox, let commands) = IconSet.default.glyph(for: .edit).storage else {
      XCTFail("Expected Phosphor vector glyph for SystemIcon.edit")
      return
    }
    XCTAssertEqual(viewBox, 256)
    XCTAssertFalse(commands.isEmpty)
  }
}
