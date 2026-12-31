import NativeAPI
import SwiftUI
import XCTest

@testable import DazzUI

final class ToastHostTests: XCTestCase {
  // MARK: - Multiline Toast & Options

  func testToastMaxWidthResolution() {
    XCTAssertEqual(
      Toast<EmptyView, Text, EmptyView>.resolvedMaxWidth(nil, defaultMaxWidth: 420),
      420
    )
    XCTAssertEqual(
      Toast<EmptyView, Text, EmptyView>.resolvedMaxWidth(320, defaultMaxWidth: 420),
      320
    )
    XCTAssertEqual(
      Toast<EmptyView, Text, EmptyView>.resolvedMaxWidth(0, defaultMaxWidth: 420),
      420
    )
    XCTAssertEqual(
      Toast<EmptyView, Text, EmptyView>.resolvedMaxWidth(-50, defaultMaxWidth: 420),
      420
    )
    XCTAssertEqual(
      Toast<EmptyView, Text, EmptyView>.resolvedMaxWidth(.nan, defaultMaxWidth: 420),
      420
    )
  }

  func testMultilineToastInitializersAndOptionsDefaults() {
    let defaultToast = Toast("Saved")
    XCTAssertFalse(defaultToast.multiline)
    XCTAssertNil(defaultToast.maxWidth)

    let wrappedToast = Toast(
      "Permission is required to capture screen audio on this desktop session.",
      tint: .warning,
      multiline: true,
      maxWidth: 360,
      onDismiss: {}
    )
    XCTAssertTrue(wrappedToast.multiline)
    XCTAssertEqual(wrappedToast.maxWidth, 360)
    XCTAssertEqual(wrappedToast.tint, .warning)

    let defaultOptions = ToastOptions(title: "Copied")
    XCTAssertFalse(defaultOptions.multiline)
    XCTAssertNil(defaultOptions.maxWidth)

    let wrappedOptions = ToastOptions(
      title: "Unable to connect to the configured endpoint.",
      tint: .danger,
      multiline: true,
      maxWidth: 380
    )
    XCTAssertTrue(wrappedOptions.multiline)
    XCTAssertEqual(wrappedOptions.maxWidth, 380)
  }

  // MARK: - WindowToastHost Placement & Width Math

  func testOverlayFrameCentersHorizontallyAndRespectsEdgeAndShadowInsets() {
    let parent = NativeAPI.Rectangle(x: 100, y: 200, width: 800, height: 600)
    let contentSize = CGSize(width: 396, height: 136)

    let bottomFrame = WindowToastHost.overlayFrame(
      parentBounds: parent,
      contentSize: contentSize,
      placement: .bottom,
      edgeInset: 16,
      shadowInset: 48
    )
    XCTAssertEqual(bottomFrame.x, 302)
    XCTAssertEqual(bottomFrame.y, 696)
    XCTAssertEqual(bottomFrame.width, 396)
    XCTAssertEqual(bottomFrame.height, 136)

    let topFrame = WindowToastHost.overlayFrame(
      parentBounds: parent,
      contentSize: contentSize,
      placement: .top,
      edgeInset: 16,
      shadowInset: 48
    )
    XCTAssertEqual(topFrame.x, 302)
    XCTAssertEqual(topFrame.y, 168)
    XCTAssertEqual(topFrame.width, 396)
    XCTAssertEqual(topFrame.height, 136)
  }

  func testAvailableToastWidthClampsToParentWindow() {
    XCTAssertEqual(
      WindowToastHost.availableToastWidth(parentWidth: 900, edgeInset: 16, defaultMaxWidth: 440),
      440
    )
    XCTAssertEqual(
      WindowToastHost.availableToastWidth(parentWidth: 360, edgeInset: 16, defaultMaxWidth: 440),
      328
    )
    XCTAssertEqual(
      WindowToastHost.availableToastWidth(parentWidth: 180, edgeInset: 16, defaultMaxWidth: 440),
      200
    )
    XCTAssertEqual(
      WindowToastHost.availableToastWidth(parentWidth: 0, edgeInset: 16, defaultMaxWidth: 440),
      440
    )
  }

  // MARK: - Escape Dismissal, Multiline Policy & Accessibility Priority

  @MainActor
  func testEscapeDismissTargetPicksNewestDismissableToast() {
    let toaster = Toaster()
    XCTAssertNil(WindowToastHost.escapeDismissTarget(in: toaster.toasts))

    let first = toaster.add(ToastOptions(title: "First", dismissable: true, timeout: 0))
    let nonDismissable = toaster.add(ToastOptions(title: "Working", dismissable: false, timeout: 0))
    XCTAssertEqual(WindowToastHost.escapeDismissTarget(in: toaster.toasts)?.id, first)

    let newest = toaster.add(ToastOptions(title: "Error", tint: .danger, dismissable: true, timeout: 0))
    XCTAssertEqual(WindowToastHost.escapeDismissTarget(in: toaster.toasts)?.id, newest)

    toaster.close(newest)
    XCTAssertEqual(WindowToastHost.escapeDismissTarget(in: toaster.toasts)?.id, first)

    toaster.close(first)
    XCTAssertNil(WindowToastHost.escapeDismissTarget(in: toaster.toasts))
    XCTAssertEqual(toaster.toasts.map(\.id), [nonDismissable])
    toaster.close(nil)
  }

  func testResolvesMultilineByExplicitFlagOrTone() {
    let defaultTones: Set<Tint> = [.warning, .danger]
    XCTAssertFalse(
      WindowToastHost.resolvesMultiline(
        for: ToastOptions(title: "Saved", tint: .success),
        multilineTones: defaultTones
      )
    )
    XCTAssertTrue(
      WindowToastHost.resolvesMultiline(
        for: ToastOptions(title: "Saved", tint: .success, multiline: true),
        multilineTones: defaultTones
      )
    )
    XCTAssertTrue(
      WindowToastHost.resolvesMultiline(
        for: ToastOptions(title: "Warning", tint: .warning),
        multilineTones: defaultTones
      )
    )
    XCTAssertTrue(
      WindowToastHost.resolvesMultiline(
        for: ToastOptions(title: "Failed", tint: .danger),
        multilineTones: defaultTones
      )
    )
  }

  func testAnnouncementPriorityMapsWarningAndDangerToHigh() {
    XCTAssertEqual(WindowToastHost.announcementPriority(for: .danger), .high)
    XCTAssertEqual(WindowToastHost.announcementPriority(for: .warning), .high)
    XCTAssertEqual(WindowToastHost.announcementPriority(for: .neutral), .polite)
    XCTAssertEqual(WindowToastHost.announcementPriority(for: .primary), .polite)
    XCTAssertEqual(WindowToastHost.announcementPriority(for: .info), .polite)
    XCTAssertEqual(WindowToastHost.announcementPriority(for: .success), .polite)
  }
}
