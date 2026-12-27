import Foundation
import XCTest
import CrossUIBridge
@testable import DazzUIMobile
#if DAZZ_PROBE_COMPOSE
import SwiftCompose
#elseif DAZZ_PROBE_ARKUI
import SwiftArkUI
#endif

private extension NativeNode {
  func feedbackProp(_ id: UInt16) -> NativeValue? {
    props.first { $0.propId == id }?.value
  }

  func feedbackNodes(_ kind: UInt16) -> [NativeNode] {
    let nested = slots.flatMap(\.children) + children
    return (kindId == kind ? [self] : []) + nested.flatMap { $0.feedbackNodes(kind) }
  }

  func feedbackContains(_ text: String) -> Bool {
    props.contains { $0.value == .string(text) }
      || (slots.flatMap(\.children) + children).contains { $0.feedbackContains(text) }
  }

  func feedbackSend(_ id: UInt16, _ value: NativeValue? = nil, to session: any SessionBinding) throws {
    guard case .handler(let token) = feedbackProp(id) else {
      throw BridgeError.invalidWirePayload("Missing handler \(id) on \(kindId)")
    }
    XCTAssertTrue(
      session.dispatchEvent(
        NativeHostEvent(
          sessionEpoch: session.sessionEpoch,
          nodeId: nodeId,
          propId: id,
          handlerToken: token,
          value: value
        )
      )
    )
  }

  func modifierArg(_ modifierId: UInt16, index: Int = 0) -> NativeValue? {
    guard let args = modifiers.first(where: { $0.modifierId == modifierId })?.args,
          args.indices.contains(index) else { return nil }
    return args[index]
  }
}

final class FeedbackParityTests: XCTestCase {
  #if DAZZ_PROBE_COMPOSE
  func testEmptyStateIconCustomViewActionsAndDisabledState() throws {
    var events: [String] = []
    let session = ComposeSession {
      DazzUIMobile.EmptyState(
        title: "No nearby devices",
        description: "Open the app on another device.",
        icon: .sync,
        primaryAction: .init("Refresh") { events.append("primary") },
        secondaryAction: .init("Delete", role: .destructive) { events.append("secondary") }
      )
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.feedbackContains("No nearby devices"))
    XCTAssertTrue(root.feedbackContains("Open the app on another device."))
    XCTAssertEqual(root.feedbackNodes(ComposeKindID.vectorIcon).count, 1)
    let buttons = root.feedbackNodes(ComposeKindID.button)
    XCTAssertEqual(buttons.count, 2)
    try buttons[0].feedbackSend(ComposePropID.onClick, to: session)
    try buttons[1].feedbackSend(ComposePropID.onClick, to: session)
    XCTAssertEqual(events, ["secondary", "primary"])

    let custom = ComposeSession {
      DazzUIMobile.EmptyState(
        title: "Paused",
        primaryAction: .init("Resume") { events.append("resume") }
      ) {
        DazzUIMobile.Badge("Paused", tone: .warning)
      }
      .disabled(true)
    }
    defer { custom.close() }
    let customRoot = try XCTUnwrap(custom.render().root)
    XCTAssertEqual(customRoot.feedbackNodes(ComposeKindID.badge).count, 1)
    XCTAssertEqual(customRoot.feedbackNodes(ComposeKindID.button).first?.feedbackProp(ComposePropID.enabled), .bool(false))
  }

  func testCalloutAndBannerUseToneRolesAcrossAppearances() throws {
    for isDark in [false, true] {
      let context = ComposeRenderContext(family: .cobalt, isDark: isDark, variant: .tinted)
      for tone in MobileTone.allCases {
        var events: [String] = []
        let session = ComposeSession {
          DazzUIMobile.VStack {
            DazzUIMobile.Callout(
              "Callout body",
              title: "Callout title",
              tone: tone,
              icon: .info,
              action: .init("Open") { events.append("callout-action") },
              dismissLabel: "Close callout",
              onDismiss: { events.append("callout-dismiss") }
            )
            DazzUIMobile.Banner(
              "Banner body",
              title: "Banner title",
              tone: tone,
              icon: .warning,
              action: .init("Fix") { events.append("banner-action") },
              dismissLabel: "Close banner",
              onDismiss: { events.append("banner-dismiss") }
            )
          }
          .mobileTheme(.cobalt, isDark: isDark, variant: .tinted)
        }
        defer { session.close() }
        let root = try XCTUnwrap(session.render().root)
        let calloutBox = try XCTUnwrap(root.feedbackNodes(ComposeKindID.box).first)
        XCTAssertEqual(calloutBox.modifierArg(ComposeModifierID.background), .color(context.surface(for: tone)))
        XCTAssertEqual(calloutBox.modifierArg(ComposeModifierID.border, index: 1), .color(context.hairline(for: tone)))
        XCTAssertEqual(calloutBox.modifierArg(ComposeModifierID.clipRounded), .double(12))

        let bannerCol = try XCTUnwrap(root.feedbackNodes(ComposeKindID.column).first {
          $0.feedbackContains("Banner body") && $0.modifierArg(ComposeModifierID.background) != nil
        })
        XCTAssertEqual(bannerCol.modifierArg(ComposeModifierID.background), .color(context.surface(for: tone)))
        let divider = try XCTUnwrap(bannerCol.feedbackNodes(ComposeKindID.horizontalDivider).first)
        XCTAssertEqual(divider.feedbackProp(ComposePropID.color), .color(context.hairline(for: tone)))

        let titleText = try XCTUnwrap(calloutBox.feedbackNodes(ComposeKindID.text).first {
          $0.feedbackProp(ComposePropID.text) == .string("Callout title")
        })
        let expectedTitleColor = tone == .neutral ? context.surfaces.onSurface : context.ink(for: tone)
        XCTAssertEqual(titleText.feedbackProp(ComposePropID.color), .color(expectedTitleColor))

        for button in root.feedbackNodes(ComposeKindID.button) {
          try button.feedbackSend(ComposePropID.onClick, to: session)
        }
        for iconButton in root.feedbackNodes(ComposeKindID.iconButton) {
          try iconButton.feedbackSend(ComposePropID.onClick, to: session)
        }
        XCTAssertEqual(events, ["callout-action", "banner-action", "callout-dismiss", "banner-dismiss"])
      }
    }
  }

  func testToastAndNavigationRoutingPreserveBackwardCompatibility() throws {
    var events: [String] = []
    let standalone = ComposeSession {
      DazzUIMobile.Toast(
        "Synced",
        tone: .success,
        icon: .checkCircle,
        action: .init("Undo") { events.append("undo") },
        dismissLabel: "Dismiss",
        onDismiss: { events.append("dismiss") }
      )
      .mobileTheme(.lime, isDark: false)
    }
    defer { standalone.close() }
    let toastNode = try XCTUnwrap(standalone.render().root?.feedbackNodes(ComposeKindID.row).first)
    let context = ComposeRenderContext(family: .lime, isDark: false)
    XCTAssertEqual(
      toastNode.modifierArg(ComposeModifierID.background),
      .color(feedbackComposite(context.surface(for: .success), over: context.surfaces.surfaceContainerHighest))
    )
    XCTAssertEqual(toastNode.modifierArg(ComposeModifierID.border, index: 1), .color(context.hairline(for: .success)))
    XCTAssertEqual(toastNode.feedbackNodes(ComposeKindID.vectorIcon).count, 2)
    try XCTUnwrap(toastNode.feedbackNodes(ComposeKindID.button).first).feedbackSend(ComposePropID.onClick, to: standalone)
    try XCTUnwrap(toastNode.feedbackNodes(ComposeKindID.iconButton).first).feedbackSend(ComposePropID.onClick, to: standalone)
    XCTAssertEqual(events, ["undo", "dismiss"])

    // Neutral toast without icon still routes directly to native Scaffold snackbar.
    let plainPage = ComposeSession {
      DazzUIMobile.NavigationPage(title: "Home", toastMessage: "Plain", toastRevision: 2) {
        DazzUIMobile.Text("Body")
      }
    }
    defer { plainPage.close() }
    let plainScaffold = try XCTUnwrap(plainPage.render().root?.feedbackNodes(ComposeKindID.scaffold).first)
    XCTAssertEqual(plainScaffold.feedbackProp(ComposePropID.snackbarMessage), .string("Plain"))
    XCTAssertEqual(plainScaffold.feedbackNodes(ComposeKindID.vectorIcon).count, 0)

    // Toned toast routes to overlay Toast primitive and suppresses duplicate native snackbar.
    let errorPage = ComposeSession {
      DazzUIMobile.NavigationPage(
        title: "Home",
        toastMessage: "Failed",
        toastRevision: 3,
        toastTone: .danger,
        toastIcon: .danger
      ) {
        DazzUIMobile.Text("Body")
      }
    }
    defer { errorPage.close() }
    let errorScaffold = try XCTUnwrap(errorPage.render().root?.feedbackNodes(ComposeKindID.scaffold).first)
    XCTAssertNil(errorScaffold.feedbackProp(ComposePropID.snackbarMessage))
    XCTAssertTrue(errorScaffold.feedbackContains("Failed"))
    XCTAssertEqual(errorScaffold.feedbackNodes(ComposeKindID.vectorIcon).count, 1)

    // Destination with no toast inherits parent tab tone/icon; destination with its own neutral toast resets them.
    let inherited = ComposeSession {
      DazzUIMobile.MobileTabs(selection: .constant(0)) {
        DazzUIMobile.MobileTab(
          id: "tab",
          title: "Tab",
          icon: .list,
          toastMessage: "Error",
          toastRevision: 5,
          toastTone: .danger,
          toastIcon: .danger,
          destination: DazzUIMobile.MobileTabDestination(id: "d1", title: "Detail", onBack: {}) {
            DazzUIMobile.Text("Detail")
          }
        ) {
          DazzUIMobile.Text("Root")
        }
      }
    }
    defer { inherited.close() }
    let inheritedScaffold = try XCTUnwrap(inherited.render().root?.feedbackNodes(ComposeKindID.scaffold).first)
    XCTAssertNil(inheritedScaffold.feedbackProp(ComposePropID.snackbarMessage))
    XCTAssertTrue(inheritedScaffold.feedbackContains("Error"))

    let overridden = ComposeSession {
      DazzUIMobile.MobileTabs(selection: .constant(0)) {
        DazzUIMobile.MobileTab(
          id: "tab",
          title: "Tab",
          icon: .list,
          toastMessage: "Error",
          toastRevision: 5,
          toastTone: .danger,
          toastIcon: .danger,
          destination: DazzUIMobile.MobileTabDestination(
            id: "d2",
            title: "Detail",
            toastMessage: "OK",
            toastRevision: 6,
            onBack: {}
          ) {
            DazzUIMobile.Text("Detail")
          }
        ) {
          DazzUIMobile.Text("Root")
        }
      }
    }
    defer { overridden.close() }
    let overriddenScaffold = try XCTUnwrap(overridden.render().root?.feedbackNodes(ComposeKindID.scaffold).first)
    XCTAssertEqual(overriddenScaffold.feedbackProp(ComposePropID.snackbarMessage), .string("OK"))
    XCTAssertFalse(overriddenScaffold.feedbackContains("Error"))
  }
  #endif

  #if DAZZ_PROBE_ARKUI
  func testEmptyStateIconCustomViewActionsAndDisabledState() throws {
    var events: [String] = []
    let session = ArkUISession {
      DazzUIMobile.EmptyState(
        title: "No nearby devices",
        description: "Open the app on another device.",
        icon: .sync,
        primaryAction: .init("Refresh") { events.append("primary") },
        secondaryAction: .init("Delete", role: .destructive) { events.append("secondary") }
      )
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.feedbackContains("No nearby devices"))
    XCTAssertTrue(root.feedbackContains("Open the app on another device."))
    XCTAssertEqual(root.feedbackNodes(ArkUIKindID.vectorIcon).count, 1)
    let buttons = root.feedbackNodes(ArkUIKindID.button)
    XCTAssertEqual(buttons.count, 2)
    try buttons[0].feedbackSend(ArkUIPropID.onClick, to: session)
    try buttons[1].feedbackSend(ArkUIPropID.onClick, to: session)
    XCTAssertEqual(events, ["secondary", "primary"])

    let custom = ArkUISession {
      DazzUIMobile.EmptyState(
        title: "Paused",
        primaryAction: .init("Resume") { events.append("resume") }
      ) {
        DazzUIMobile.Badge("Paused", tone: .warning)
      }
      .disabled(true)
    }
    defer { custom.close() }
    let customRoot = try XCTUnwrap(custom.render().root)
    XCTAssertTrue(customRoot.feedbackContains("Paused"))
    XCTAssertEqual(customRoot.feedbackNodes(ArkUIKindID.button).first?.feedbackProp(ArkUIPropID.enabled), .bool(false))
  }

  func testCalloutAndBannerUseToneRolesAcrossAppearances() throws {
    for isDark in [false, true] {
      let context = ArkUIRenderContext(family: .cobalt, isDark: isDark, variant: .tinted)
      for tone in MobileTone.allCases {
        var events: [String] = []
        let session = ArkUISession {
          DazzUIMobile.VStack {
            DazzUIMobile.Callout(
              "Callout body",
              title: "Callout title",
              tone: tone,
              icon: .info,
              action: .init("Open") { events.append("callout-action") },
              dismissLabel: "Close callout",
              onDismiss: { events.append("callout-dismiss") }
            )
            DazzUIMobile.Banner(
              "Banner body",
              title: "Banner title",
              tone: tone,
              icon: .warning,
              action: .init("Fix") { events.append("banner-action") },
              dismissLabel: "Close banner",
              onDismiss: { events.append("banner-dismiss") }
            )
          }
          .mobileTheme(.cobalt, isDark: isDark, variant: .tinted)
        }
        defer { session.close() }
        let root = try XCTUnwrap(session.render().root)
        let calloutRow = try XCTUnwrap(root.feedbackNodes(ArkUIKindID.row).first {
          $0.modifierArg(ArkUIModifierID.borderRadius) == .double(12)
        })
        XCTAssertEqual(calloutRow.modifierArg(ArkUIModifierID.backgroundColor), .color(context.surface(for: tone)))
        XCTAssertEqual(calloutRow.modifierArg(ArkUIModifierID.border, index: 1), .color(context.hairline(for: tone)))

        let bannerCol = try XCTUnwrap(root.feedbackNodes(ArkUIKindID.column).first {
          $0.feedbackContains("Banner body") && $0.modifierArg(ArkUIModifierID.backgroundColor) != nil
        })
        XCTAssertEqual(bannerCol.modifierArg(ArkUIModifierID.backgroundColor), .color(context.surface(for: tone)))
        let divider = try XCTUnwrap(bannerCol.feedbackNodes(ArkUIKindID.divider).first)
        XCTAssertEqual(divider.feedbackProp(ArkUIPropID.color), .color(context.hairline(for: tone)))

        let titleText = try XCTUnwrap(calloutRow.feedbackNodes(ArkUIKindID.text).first {
          $0.feedbackProp(ArkUIPropID.content) == .string("Callout title")
        })
        let expectedTitleColor = tone == .neutral ? context.scheme.fontPrimary : context.ink(for: tone)
        XCTAssertEqual(titleText.feedbackProp(ArkUIPropID.fontColor), .color(expectedTitleColor))

        for button in root.feedbackNodes(ArkUIKindID.button) {
          try button.feedbackSend(ArkUIPropID.onClick, to: session)
        }
        for iconButton in root.feedbackNodes(ArkUIKindID.iconButton) {
          try iconButton.feedbackSend(ArkUIPropID.onClick, to: session)
        }
        XCTAssertEqual(events, ["callout-action", "banner-action", "callout-dismiss", "banner-dismiss"])
      }
    }
  }

  func testToastAndNavigationRoutingPreserveBackwardCompatibility() throws {
    var events: [String] = []
    let standalone = ArkUISession {
      DazzUIMobile.Toast(
        "Synced",
        tone: .accent,
        icon: .checkCircle,
        action: .init("Undo") { events.append("undo") },
        dismissLabel: "Dismiss",
        onDismiss: { events.append("dismiss") }
      )
      .mobileTheme(.lime, isDark: false)
    }
    defer { standalone.close() }
    let toastNode = try XCTUnwrap(standalone.render().root?.feedbackNodes(ArkUIKindID.row).first)
    let context = ArkUIRenderContext(family: .lime, isDark: false)
    let expectedFill = feedbackComposite(context.surface(for: .accent), over: context.scheme.backgroundPrimary)
    XCTAssertEqual(toastNode.modifierArg(ArkUIModifierID.backgroundColor), .color(expectedFill))
    XCTAssertEqual(expectedFill >> 24, 0xFF)
    XCTAssertEqual(toastNode.modifierArg(ArkUIModifierID.border, index: 1), .color(context.hairline(for: .accent)))
    XCTAssertEqual(toastNode.feedbackNodes(ArkUIKindID.vectorIcon).count, 2)
    try XCTUnwrap(toastNode.feedbackNodes(ArkUIKindID.button).first).feedbackSend(ArkUIPropID.onClick, to: standalone)
    try XCTUnwrap(toastNode.feedbackNodes(ArkUIKindID.iconButton).first).feedbackSend(ArkUIPropID.onClick, to: standalone)
    XCTAssertEqual(events, ["undo", "dismiss"])

    // Neutral toast without icon still routes directly to native Navigation toast.
    let plainPage = ArkUISession {
      DazzUIMobile.NavigationPage(title: "Home", toastMessage: "Plain", toastRevision: 2) {
        DazzUIMobile.Text("Body")
      }
    }
    defer { plainPage.close() }
    let plainNav = try XCTUnwrap(plainPage.render().root?.feedbackNodes(ArkUIKindID.navigation).first)
    XCTAssertEqual(plainNav.feedbackProp(ArkUIPropID.toastMessage), .string("Plain"))
    XCTAssertEqual(plainNav.feedbackNodes(ArkUIKindID.vectorIcon).count, 0)

    // Toned toast routes to overlay Toast primitive and suppresses duplicate native toast.
    let errorPage = ArkUISession {
      DazzUIMobile.NavigationPage(
        title: "Home",
        toastMessage: "Failed",
        toastRevision: 3,
        toastTone: .danger,
        toastIcon: .danger
      ) {
        DazzUIMobile.Text("Body")
      }
    }
    defer { errorPage.close() }
    let errorNav = try XCTUnwrap(errorPage.render().root?.feedbackNodes(ArkUIKindID.navigation).first)
    XCTAssertNil(errorNav.feedbackProp(ArkUIPropID.toastMessage))
    XCTAssertTrue(errorNav.feedbackContains("Failed"))
    XCTAssertEqual(errorNav.feedbackNodes(ArkUIKindID.vectorIcon).count, 1)

    // Destination with no toast inherits parent tab tone/icon; destination with its own neutral toast resets them.
    let inherited = ArkUISession {
      DazzUIMobile.MobileTabs(selection: .constant(0)) {
        DazzUIMobile.MobileTab(
          id: "tab",
          title: "Tab",
          icon: .list,
          toastMessage: "Error",
          toastRevision: 5,
          toastTone: .danger,
          toastIcon: .danger,
          destination: DazzUIMobile.MobileTabDestination(id: "d1", title: "Detail", onBack: {}) {
            DazzUIMobile.Text("Detail")
          }
        ) {
          DazzUIMobile.Text("Root")
        }
      }
    }
    defer { inherited.close() }
    let inheritedNav = try XCTUnwrap(inherited.render().root?.feedbackNodes(ArkUIKindID.navigation).first)
    XCTAssertNil(inheritedNav.feedbackProp(ArkUIPropID.toastMessage))
    XCTAssertTrue(inheritedNav.feedbackContains("Error"))

    let overridden = ArkUISession {
      DazzUIMobile.MobileTabs(selection: .constant(0)) {
        DazzUIMobile.MobileTab(
          id: "tab",
          title: "Tab",
          icon: .list,
          toastMessage: "Error",
          toastRevision: 5,
          toastTone: .danger,
          toastIcon: .danger,
          destination: DazzUIMobile.MobileTabDestination(
            id: "d2",
            title: "Detail",
            toastMessage: "OK",
            toastRevision: 6,
            onBack: {}
          ) {
            DazzUIMobile.Text("Detail")
          }
        ) {
          DazzUIMobile.Text("Root")
        }
      }
    }
    defer { overridden.close() }
    let overriddenNav = try XCTUnwrap(overridden.render().root?.feedbackNodes(ArkUIKindID.navigation).first)
    XCTAssertEqual(overriddenNav.feedbackProp(ArkUIPropID.toastMessage), .string("OK"))
    XCTAssertFalse(overriddenNav.feedbackContains("Error"))
  }
  #endif
}
