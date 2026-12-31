import XCTest
@testable import DazzUIMobile
#if canImport(SwiftUI)
import SwiftUI
#endif

final class UnifiedMobileTests: XCTestCase {
  func testFlowClampsNegativeSpacing() {
    let flow = Flow(horizontalSpacing: -4, verticalSpacing: 6) {
      Text("First")
      Text("Second")
    }
    XCTAssertEqual(flow.horizontalSpacing, 0)
    XCTAssertEqual(flow.verticalSpacing, 6)
  }

  func testColorPickerNormalizesOpaqueSRGBAndHexLabel() {
    XCTAssertEqual(ColorPicker.normalizedOpaque(0x102030), 0xFF102030)
    XCTAssertEqual(ColorPicker.hexLabel(for: 0xFF00AB12), "#00AB12")
    XCTAssertTrue(ColorPicker.isLight(0xFFFFFFFF))
    XCTAssertFalse(ColorPicker.isLight(0xFF102030))
  }

  func testDisabledChoicesAndSliderBounds() {
    let disabled = MobilePickerSelection(count: 2, selected: -1, enabled: false) { _ in XCTFail() }
    XCTAssertEqual(disabled.index, 0)
    disabled.select(1)

    let empty = MobilePickerSelection(count: 0, selected: 0) { _ in XCTFail() }
    XCTAssertNil(empty.index)
    empty.select(0)

    let collapsed = MobileSliderScale(value: 5, min: 10, max: 10, steps: 2, enabled: true) { _ in XCTFail() }
    XCTAssertFalse(collapsed.enabled)
    XCTAssertEqual(collapsed.value, 10)
    collapsed.change(11)

    var values: [Double] = []
    let scale = MobileSliderScale(value: 10, min: 10, max: 20, steps: 2, enabled: true) {
      values.append($0)
    }
    for next in [Double.nan, 0, 14.999, 25] { scale.change(next) }
    XCTAssertEqual(values, [15, 20])
  }

  func testPureSwiftDateCodecRoundTripsLeapYearsAndEpoch() {
    let samples = ["1970-01-01", "2000-02-29", "2024-02-29", "2026-06-15", "2030-12-31"]
    for iso in samples {
      let epoch = DateCodec.epochSeconds(fromISODate: iso)
      let roundTripped = DateCodec.isoDate(fromEpochSeconds: epoch)
      XCTAssertEqual(roundTripped, iso, "Expected exact ISO round-trip for \(iso)")
    }
    XCTAssertEqual(DateCodec.epochSeconds(fromISODate: "1970-01-01"), 0.0, accuracy: 0.001)
  }

  func testVectorIconsResolveDistinctPhosphorAndLucidePaths() {
    for name in IconName.allCases {
      let phosphor = VectorGlyph.resolve(name, pack: .phosphor)
      let lucide = VectorGlyph.resolve(name, pack: .lucide)

      XCTAssertEqual(phosphor.viewBox, 256)
      XCTAssertFalse(phosphor.isStroked)
      XCTAssertFalse(phosphor.svgPath.isEmpty)
      XCTAssertFalse(phosphor.parsePathCommands().isEmpty)

      XCTAssertEqual(lucide.viewBox, 24)
      XCTAssertTrue(lucide.isStroked)
      XCTAssertEqual(lucide.strokeWidth, 2)
      XCTAssertFalse(lucide.svgPath.isEmpty)
      XCTAssertFalse(lucide.parsePathCommands().isEmpty)

      XCTAssertNotEqual(phosphor.svgPath, lucide.svgPath)
    }
  }

  func testFromPathCommandsRoundTrip() {
    let commands: [PathCommand] = [
      .move(4, 4),
      .line(20, 4),
      .curve(20, 12, 12, 20, 4, 20),
      .close,
    ]
    let glyph = VectorGlyph.fromPathCommands(commands, viewBox: 24, isStroked: true, strokeWidth: 2)
    XCTAssertEqual(glyph.parsePathCommands(), commands)
  }

  func testExpandedMobileIconSetBoundsAndGrammar() {
    let expectedNewIcons: [IconName] = [
      .settings, .qrCode, .scan, .copy, .share, .lock, .shield, .shieldCheck,
      .key, .globe, .wifi, .phone, .laptop, .paperclip, .clipboard, .document,
      .photo, .video, .eye, .eyeOff, .people, .plus, .arrowUp, .arrowDown,
      .externalLink, .radio,
      .mic, .speaker, .camera, .edit, .filter, .keyboard, .chat, .book,
      .cloud, .database, .arrowRight, .arrowLeft, .arrowSwap, .stop,
      .starFilled, .lightning, .minus, .moreHorizontal, .clock, .history,
      .download, .play, .pause, .sparkle, .pin, .question, .cpu, .translate,
    ]
    XCTAssertEqual(IconName.allCases.count, 80)
    for name in expectedNewIcons {
      XCTAssertTrue(IconName.allCases.contains(name), "Missing \(name.rawValue)")
    }

    for name in IconName.allCases {
      for pack in IconPack.allCases {
        let glyph = VectorGlyph.resolve(name, pack: pack)
        let tokens = glyph.svgPath.split(separator: " ")
        var idx = 0
        var commandCount = 0
        var minX = Double.infinity
        var minY = Double.infinity
        var maxX = -Double.infinity
        var maxY = -Double.infinity

        func readCoord() -> Double {
          XCTAssertLessThan(idx, tokens.count, "\(name.rawValue) \(pack.rawValue) truncated")
          guard idx < tokens.count, let value = Double(tokens[idx]) else {
            XCTFail("Invalid coordinate in \(name.rawValue) \(pack.rawValue)")
            return 0
          }
          idx += 1
          return value
        }

        while idx < tokens.count {
          let op = tokens[idx]
          idx += 1
          commandCount += 1
          switch op {
          case "M", "L":
            let x = readCoord()
            let y = readCoord()
            minX = min(minX, x); maxX = max(maxX, x)
            minY = min(minY, y); maxY = max(maxY, y)
          case "C":
            for _ in 0..<3 {
              let x = readCoord()
              let y = readCoord()
              minX = min(minX, x); maxX = max(maxX, x)
              minY = min(minY, y); maxY = max(maxY, y)
            }
          case "Z":
            break
          default:
            XCTFail("Unexpected command '\(op)' in \(name.rawValue) \(pack.rawValue)")
          }
        }

        XCTAssertGreaterThan(commandCount, 0, "\(name.rawValue) \(pack.rawValue) empty")
        XCTAssertEqual(commandCount, glyph.parsePathCommands().count)
        let tolerance = pack == .phosphor ? 8.0 : 1.0
        XCTAssertGreaterThanOrEqual(minX, -tolerance, "\(name.rawValue) \(pack.rawValue) minX=\(minX)")
        XCTAssertGreaterThanOrEqual(minY, -tolerance, "\(name.rawValue) \(pack.rawValue) minY=\(minY)")
        XCTAssertLessThanOrEqual(maxX, glyph.viewBox + tolerance, "\(name.rawValue) \(pack.rawValue) maxX=\(maxX)")
        XCTAssertLessThanOrEqual(maxY, glyph.viewBox + tolerance, "\(name.rawValue) \(pack.rawValue) maxY=\(maxY)")
      }
    }
  }

  func testAllThemeFamiliesResolveDistinctSchemesForVariantsAndAppearances() {
    for family in ThemeFamily.allCases {
      for variant in ThemeVariant.allCases {
        let materialLight = family.materialColorScheme(isDark: false, variant: variant)
        let materialDark = family.materialColorScheme(isDark: true, variant: variant)
        XCTAssertNotEqual(
          materialLight.background,
          materialDark.background,
          "Material 3 background should differ light vs dark for \(family.rawValue)"
        )

        let arkUILight = family.arkUIColorScheme(isDark: false, variant: variant)
        let arkUIDark = family.arkUIColorScheme(isDark: true, variant: variant)
        XCTAssertNotEqual(
          arkUILight.backgroundPrimary,
          arkUIDark.backgroundPrimary,
          "ArkUI background should differ light vs dark for \(family.rawValue)"
        )
      }
    }
  }

  func testAvatarInitialsAndMetrics() {
    XCTAssertEqual(Avatar.initials(of: "Alice Chen"), "AC")
    XCTAssertEqual(Avatar.initials(of: "MacBook Pro Studio"), "MS")
    XCTAssertEqual(Avatar.initials(of: "Alice"), "A")
    XCTAssertEqual(Avatar.initials(of: "   "), "")
    XCTAssertEqual(Avatar.initials(of: "李明"), "李")

    XCTAssertEqual(AvatarSize.small.cornerRadius(for: .circle), 16)
    XCTAssertEqual(AvatarSize.small.cornerRadius(for: .rounded), 8)
    XCTAssertEqual(AvatarSize.medium.cornerRadius(for: .circle), 20)
    XCTAssertEqual(AvatarSize.medium.cornerRadius(for: .rounded), 10)
    XCTAssertEqual(AvatarSize.large.cornerRadius(for: .circle), 28)
    XCTAssertEqual(AvatarSize.large.cornerRadius(for: .rounded), 14)

    let badge = AvatarBadge(icon: .check, tone: .success, accessibilityLabel: "Trusted")
    let avatar = Avatar(name: "Alice Chen", size: .large, shape: .rounded, tone: .info, badge: badge)
    XCTAssertEqual(avatar.content, .initials("AC"))
    XCTAssertEqual(avatar.badge?.icon, .check)
    XCTAssertEqual(avatar.badge?.tone, .success)
  }

  func testIconButtonFormattedBadgeCount() {
    XCTAssertNil(IconButton.formattedBadgeCount(nil))
    XCTAssertNil(IconButton.formattedBadgeCount(0))
    XCTAssertNil(IconButton.formattedBadgeCount(-3))
    XCTAssertEqual(IconButton.formattedBadgeCount(1), "1")
    XCTAssertEqual(IconButton.formattedBadgeCount(99), "99")
    XCTAssertEqual(IconButton.formattedBadgeCount(100), "99+")
    XCTAssertEqual(IconButton.formattedBadgeCount(250), "99+")
  }

  #if canImport(SwiftUI)
  @MainActor
  func testAppleExportsUseNativeSwiftUITypes() {
    let _: SwiftUI.State<Bool>.Type = DazzUIMobile.State<Bool>.self
    let _: SwiftUI.ViewBuilder.Type = DazzUIMobile.ViewBuilder.self
    var external = false
    let binding: DazzUIMobile.Binding<Bool> = SwiftUI.Binding(
      get: { external },
      set: { external = $0 }
    )
    binding.wrappedValue = true
    XCTAssertTrue(external)

    let toggle: SwiftUI.Toggle<SwiftUI.Text> = DazzUIMobile.Toggle("Notifications", isOn: binding)
    let button: SwiftUI.Button<SwiftUI.Text> = DazzUIMobile.Button("Save") {}
    let text: SwiftUI.Text = DazzUIMobile.Text("Hello")
    let divider: SwiftUI.Divider = DazzUIMobile.Divider()
    let spacer: SwiftUI.Spacer = DazzUIMobile.Spacer()
    let stepper: SwiftUI.Stepper<SwiftUI.Text> = DazzUIMobile.Stepper(
      "Count",
      value: .constant(2),
      in: 1...5
    )
    let disclosure: SwiftUI.DisclosureGroup<SwiftUI.Text, SwiftUI.Text> = DazzUIMobile.DisclosureGroup(
      "Details",
      isExpanded: .constant(true)
    ) {
      DazzUIMobile.Text("Body")
    }
    XCTAssertNotNil(toggle)
    XCTAssertNotNil(button)
    XCTAssertNotNil(text)
    XCTAssertNotNil(divider)
    XCTAssertNotNil(spacer)
    XCTAssertNotNil(stepper)
    XCTAssertNotNil(disclosure)
  }

  @MainActor
  func testFlowWrapsOnlyWhenNeeded() async throws {
    func height(_ width: CGFloat) throws -> Int {
      let content = MobileFlowLayout(horizontal: 6, vertical: 4) {
        Color.red.frame(width: 40, height: 10)
        Color.blue.frame(width: 40, height: 15)
      }.frame(width: width)
      return try XCTUnwrap(ImageRenderer(content: content).cgImage).height
    }
    XCTAssertEqual(try height(86), 15)
    XCTAssertEqual(try height(85), 29)
  }

  @MainActor
  func testPickerHandlesEmptyOptionsAndSelectionAfterFiltering() {
    var selections: [Int] = []
    let empty = MobilePickerSelection(count: 0, selected: 0) { selections.append($0) }
    XCTAssertNil(empty.binding.wrappedValue)
    empty.binding.wrappedValue = 0

    let picker = MobilePickerSelection(count: 3, selected: 7) { selections.append($0) }
    XCTAssertEqual(picker.binding.wrappedValue, 2)
    picker.binding.wrappedValue = nil
    picker.binding.wrappedValue = -1
    picker.binding.wrappedValue = 3
    picker.binding.wrappedValue = 2
    picker.binding.wrappedValue = 1
    XCTAssertEqual(selections, [1])
  }

  @MainActor
  func testDialogChoiceWinsOverAutomaticBindingResetInEitherOrder() async {
    var events: [String] = []
    for resetFirst in [true, false] {
      let response = MobileDialogResponse()
      let binding = response.binding(isPresented: true) { events.append("dismiss") }
      if resetFirst { binding.wrappedValue = false }
      response.choose { events.append("confirm") }
      binding.wrappedValue = false
      response.choose { events.append("cancel") }
    }
    let dismissed = expectation(description: "passive dismissal")
    let next = MobileDialogResponse().binding(isPresented: true) {
      events.append("dismiss")
      dismissed.fulfill()
    }
    next.wrappedValue = false
    next.wrappedValue = false
    await fulfillment(of: [dismissed], timeout: 3)
    XCTAssertEqual(events, ["confirm", "confirm", "dismiss"])
  }

  @MainActor
  func testComposedControlsRenderWithAndWithoutThemeWrapper() {
    let preview = NavigationPage(
      title: "Preview",
      showBack: true,
      onBack: {},
      largeTitle: false,
      toastMessage: "Release scheduled",
      toastRevision: 1
    ) {
      PullToRefresh(isRefreshing: false, onRefresh: {}) {
        VStack(alignment: .leading, spacing: 10) {
          Text("Unified Mobile").mobileStyle(.title)
          Icon(.calendar, size: 20, tone: .accent)
          Toggle("Notifications", isOn: .constant(true))
          Checkbox("Native", isChecked: .constant(true))
          TextInput(
            "Release",
            text: .constant("v2.6"),
            errorText: "Check version",
            supportingText: "SemVer required",
            submitAction: .send,
            onSubmit: {}
          )
          TextArea("Notes", text: .constant("Line 1\nLine 2"))
          Slider(value: .constant(0.6), in: 0...1)
          ProgressIndicator("Determinate", value: 0.6)
          ProgressIndicator("Indeterminate", value: nil)
          RadioGroup("Cadence", options: ["Immediate", "Daily"], selection: .constant(0))
          Select("Channel", options: ["Prod", "Beta"], selection: .constant(0))
          DatePicker("Ship Date", isoDate: .constant("2026-06-15"))
          SwipeRow(startLabel: "Approve", endLabel: "Archive", onStart: {}, onEnd: {}) {
            ListRow(title: "v2.6.0", subtitle: "Ready", leadingIcon: .checkCircle)
          }
          AdaptiveGrid(minColumnWidth: 160, spacing: 10) {
            Card(variant: .filled) {
              Text("Cell 1").mobileStyle(.headline)
            }
            Card(variant: .outlined) {
              Text("Cell 2").mobileStyle(.headline)
            }
          }
        }
      }
    }

    // Theme is optional: renders cleanly with system defaults.
    let unthemed = ImageRenderer(content: preview.frame(width: 390, height: 844))
    unthemed.scale = 1.0
    unthemed.proposedSize = ProposedViewSize(width: 390, height: 844)
    XCTAssertNotNil(unthemed.cgImage)

    // And renders cleanly when wrapped in `.mobileTheme`.
    let themed = ImageRenderer(
      content: preview
        .mobileTheme(.cobalt, isDark: true, variant: .minimal, iconPack: .lucide)
        .frame(width: 390, height: 844)
    )
    themed.scale = 1.0
    themed.proposedSize = ProposedViewSize(width: 390, height: 844)
    XCTAssertNotNil(themed.cgImage)
  }

  @MainActor
  func testAvatarIconButtonBadgeAndCTAButtonRenderAcrossThemes() {
    let sample = VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 12) {
        Avatar(
          name: "Alice Chen",
          size: .small,
          shape: .circle,
          tone: .accent,
          badge: AvatarBadge(tone: .success, accessibilityLabel: "Online")
        )
        Avatar(
          name: "MacBook Pro",
          icon: .grid,
          size: .medium,
          shape: .rounded,
          tone: .info,
          badge: AvatarBadge(icon: .check, tone: .success, accessibilityLabel: "Trusted")
        )
        Avatar(
          name: "Office Node",
          image: nil,
          fallbackIcon: .warning,
          size: .large,
          shape: .circle,
          tone: .warning,
          badge: AvatarBadge(icon: .danger, tone: .danger, accessibilityLabel: "Alert")
        )
      }
      HStack(spacing: 12) {
        IconButton(.bell, accessibilityLabel: "Notifications", variant: .borderless, tone: .neutral, badgeCount: 3) {}
        IconButton(.sync, accessibilityLabel: "Sync", variant: .tinted, tone: .accent, badgeCount: 120) {}
        IconButton(.check, accessibilityLabel: "Approve", variant: .circular, tone: .success) {}
        IconButton(.close, accessibilityLabel: "Dismiss", variant: .circular, tone: .neutral) {}
          .disabled(true)
      }
      HStack(spacing: 8) {
        Badge("Trusted", tone: .success, icon: .check, variant: .filled)
        Badge("Pending", tone: .warning, icon: .warning, variant: .tinted)
        Badge("Verify", tone: .info, icon: .info, variant: .outlined)
        Badge("Accent", tone: .accent)
      }
      Button("Continue") {}
        .mobileButtonStyle(.filled, fullWidth: true, shape: .capsule)
      Button("Review Details") {}
        .mobileButtonStyle(.tonal, fullWidth: true, shape: .rounded)
      Button("Cancel") {}
        .mobileButtonStyle(.outlined, fullWidth: true, shape: .capsule)
      Button("Delete", role: .destructive) {}
        .mobileButtonStyle(.filled, fullWidth: true, shape: .rounded)
    }

    let unthemed = ImageRenderer(content: sample.frame(width: 390, height: 420))
    unthemed.scale = 1.0
    unthemed.proposedSize = ProposedViewSize(width: 390, height: 420)
    XCTAssertNotNil(unthemed.cgImage)

    for isDark in [false, true] {
      let themed = ImageRenderer(
        content: sample
          .mobileTheme(.cobalt, isDark: isDark, variant: .tinted, iconPack: isDark ? .lucide : .phosphor)
          .frame(width: 390, height: 420)
      )
      themed.scale = 1.0
      themed.proposedSize = ProposedViewSize(width: 390, height: 420)
      XCTAssertNotNil(themed.cgImage)
    }
  }

  func testVectorCommandConversionBridge() {
    let glyph = VectorGlyph.fromVectorCommands(
      [.move(0, 0), .line(10, 10), .close],
      viewBox: 24,
      isStroked: true,
      strokeWidth: 2
    )
    XCTAssertEqual(glyph.svgPath, "M 0.0 0.0 L 10.0 10.0 Z")
    XCTAssertEqual(glyph.parsePathCommands().count, 3)
  }

  @MainActor
  func testIssue85CompositionControlsRenderAcrossThemes() {
    var selectedMode = 0
    let radioItems = [
      RadioOption("Contacts Only", subtitle: "Visible to trusted devices"),
      RadioOption("Everyone Nearby", subtitle: "Temporarily discoverable"),
      RadioOption("Legacy Relay", subtitle: "Unavailable on this network", isDisabled: true),
    ]
    let content = VStack(alignment: .leading, spacing: 12) {
      Card(variant: .tinted, tint: .info) {
        Text("Tinted Info Card").mobileStyle(.headline)
      }
      Card(variant: .tinted, tint: .success, padding: .none, selected: true) {
        Text("Zero Padding Banner")
      }
      Card(variant: .outlined, padding: .none) {
        ListRow(
          title: "Wi-Fi Direct",
          subtitle: "Ready",
          leading: { Badge("P2P", tone: .info) },
          trailing: { ActionMenu("Options", items: ["Reset", "Copy"]) { _ in } }
        )
        ListRow(
          title: "Trusted Only",
          trailingText: "On",
          leading: { Icon(.checkCircle, size: 18, tone: .success) }
        )
        ListRow(
          title: "Protocol",
          leadingIcon: .sliders,
          trailing: { Badge("TLS", tone: .success) }
        )
      }
      RadioGroup("Visibility", items: radioItems, selection: .init(get: { selectedMode }, set: { selectedMode = $0 }))
      HStack(spacing: 16) {
        ProgressIndicator("Sending", value: 0.68, tone: .accent, size: 80, lineWidth: 6)
        ProgressIndicator(value: 0.45, tone: .success, size: 78, lineWidth: 5) {
          Text("45%").mobileStyle(.caption)
        }
        ProgressIndicator("Connecting", value: nil, tone: .info, size: 64, lineWidth: 4)
      }
    }
    .padding(16)

    for isDark in [false, true] {
      let renderer = ImageRenderer(
        content: content
          .mobileTheme(.cobalt, isDark: isDark, variant: .tinted)
          .frame(width: 390, height: 640)
      )
      renderer.scale = 1.0
      renderer.proposedSize = ProposedViewSize(width: 390, height: 640)
      XCTAssertNotNil(renderer.cgImage)
    }
  }

  func testTabBadgeNormalizationAndSheetDetentResolution() {
    XCTAssertEqual(TabBadge.dot.resolved, .dot)
    XCTAssertNil(TabBadge.dot.resolved?.displayText)
    XCTAssertNil(TabBadge.count(0).resolved)
    XCTAssertNil(TabBadge.count(-3).resolved)
    XCTAssertEqual(TabBadge.count(5).resolved?.displayText, "5")
    XCTAssertEqual(TabBadge.count(99).resolved?.displayText, "99")
    XCTAssertEqual(TabBadge.count(120).resolved?.displayText, "99+")
    XCTAssertNil(TabBadge.text("").resolved)
    XCTAssertEqual(TabBadge.text("New").resolved?.displayText, "New")

    XCTAssertEqual(resolveMobileSheetDetents(detent: .medium, detents: nil), [.medium])
    XCTAssertEqual(resolveMobileSheetDetents(detent: .large, detents: []), [.large])
    XCTAssertEqual(
      resolveMobileSheetDetents(detent: .medium, detents: [.large, .medium, .large]),
      [.large, .medium]
    )
    XCTAssertEqual(
      resolveMobileSheetInitialDetent(detent: .medium, detents: [.large, .medium]),
      .medium
    )
    XCTAssertEqual(
      resolveMobileSheetInitialDetent(detent: .medium, detents: [.large]),
      .large
    )
  }

  @MainActor
  func testMultiLevelTabsTrailingToolbarAndEnhancedSheetRender() {
    let settings = TabDestination(
      id: "settings",
      title: "Settings",
      onBack: {},
      trailing: {
        Button("Reset") {}
      }
    ) {
      Text("Settings")
    }
    let interop = TabDestination(id: "interop", title: "Interop", onBack: {}) {
      Text("Protocol")
    }
    let singleTab = Tab(
      id: "single",
      title: "Single",
      icon: .bell,
      destination: settings,
      badge: .dot
    ) {
      Text("Root")
    }
    XCTAssertEqual(singleTab.destinations.map(\.id), ["settings"])
    XCTAssertEqual(singleTab.destination?.id, "settings")
    XCTAssertEqual(singleTab.badge, .dot)

    let receiveTab = Tab(
      id: "receive",
      title: "Receive",
      icon: .list,
      destinations: [settings, interop],
      badge: .count(4),
      trailing: {
        Button("Scan") {}
      }
    ) {
      Text("Receive")
    }
    XCTAssertEqual(receiveTab.destinations.map(\.id), ["settings", "interop"])
    XCTAssertEqual(receiveTab.destination?.id, "interop")
    XCTAssertEqual(receiveTab.badge, .count(4))

    let sheetHost = Text("Host")
      .mobileSheet(
        isPresented: .constant(false),
        title: "Verify Key",
        detents: [.medium, .large],
        isDismissDisabled: true,
        scrollable: false,
        closeAction: SheetAction("Close") {},
        confirmAction: SheetAction("Trust", isEnabled: false) {}
      ) {
        List {
          Section("Peer") {
            ListRow(title: "Studio Mac")
          }
        }
      }

    let trailingPage = NavigationPage(
      title: "Transfers",
      trailing: {
        Button("Refresh") {}
      }
    ) {
      Text("Body")
    }

    let sheetRenderer = ImageRenderer(content: sheetHost.frame(width: 390, height: 844))
    sheetRenderer.scale = 1.0
    sheetRenderer.proposedSize = ProposedViewSize(width: 390, height: 844)
    XCTAssertNotNil(sheetRenderer.cgImage)

    let pageRenderer = ImageRenderer(content: trailingPage.frame(width: 390, height: 844))
    pageRenderer.scale = 1.0
    pageRenderer.proposedSize = ProposedViewSize(width: 390, height: 844)
    XCTAssertNotNil(pageRenderer.cgImage)
  }

  @MainActor
  func testCustomGlyphMobileIconAndExpandedTabImagesRender() throws {
    let filledGlyph = VectorGlyph.fromPathCommands(
      [.move(12, 2), .line(22, 12), .line(12, 22), .line(2, 12), .close],
      viewBox: 24,
      isStroked: false
    )
    let strokedGlyph = VectorGlyph.fromPathCommands(
      [.move(3, 12), .line(9, 18), .line(21, 6)],
      viewBox: 24,
      isStroked: true,
      strokeWidth: 2
    )

    let named = Icon(.settings, size: 22, tone: .accent, description: "Settings")
    XCTAssertEqual(named.name, .settings)
    XCTAssertNil(named.glyph)

    let custom = Icon(glyph: filledGlyph, size: 24, tone: .success, description: "Diamond")
    XCTAssertNil(custom.name)
    XCTAssertEqual(custom.glyph, filledGlyph)

    let undecorated = Icon(glyph: strokedGlyph, size: 24)
    XCTAssertNil(undecorated.name)
    XCTAssertNil(undecorated.description)
    XCTAssertEqual(undecorated.glyph, strokedGlyph)

    let sheet = HStack(spacing: 12) {
      custom
      undecorated
      Icon(.qrCode, size: 20, tone: .neutral)
      Icon(.radio, size: 20, tone: .info)
    }
    let unthemed = ImageRenderer(content: sheet.frame(width: 160, height: 48))
    unthemed.scale = 2
    XCTAssertNotNil(unthemed.cgImage)

    let themed = ImageRenderer(
      content: sheet
        .mobileTheme(.cobalt, isDark: true, variant: .tinted, iconPack: .lucide)
        .frame(width: 160, height: 48)
    )
    themed.scale = 2
    XCTAssertNotNil(themed.cgImage)

    for pack in IconPack.allCases {
      for name in IconName.allCases {
        XCTAssertNotNil(name.tabImage(pack: pack, scale: 2), "\(name.rawValue) \(pack.rawValue)")
        XCTAssertNotNil(name.templateImage(pack: pack, pointSize: 18, scale: 3), "\(name.rawValue) \(pack.rawValue)")
      }
    }
  }

  func testVectorGlyphTemplateImageCachingAndDimensions() throws {
    TemplateImageRasterizer.clearCache()

    let filledGlyph = VectorGlyph.resolve(.starFilled, pack: .phosphor)
    let strokedGlyph = VectorGlyph.resolve(.mic, pack: .lucide)

    let cg1 = try XCTUnwrap(filledGlyph.templateCGImage(pointSize: 22, scale: 2))
    let cg2 = try XCTUnwrap(filledGlyph.templateCGImage(pointSize: 22, scale: 2))
    XCTAssertTrue(cg1 === cg2, "Expected repeated VectorGlyph.templateImage calls to hit cache")
    XCTAssertEqual(cg1.width, 44)
    XCTAssertEqual(cg1.height, 44)

    let cg3 = try XCTUnwrap(strokedGlyph.templateCGImage(pointSize: 18, scale: 3))
    XCTAssertEqual(cg3.width, 54)
    XCTAssertEqual(cg3.height, 54)
    XCTAssertNotNil(filledGlyph.templateImage(pointSize: 22, scale: 2))
    XCTAssertNotNil(strokedGlyph.templateImage(pointSize: 18, scale: 3))

    // tabImage shares the same underlying 24pt cache entry as VectorGlyph.templateImage.
    let tabCG = try XCTUnwrap(VectorGlyph.resolve(.camera, pack: .phosphor).templateCGImage(pointSize: 24, scale: 2))
    let countBeforeTab = TemplateImageRasterizer.cachedCount
    XCTAssertNotNil(IconName.camera.tabImage(pack: .phosphor, scale: 2))
    XCTAssertEqual(TemplateImageRasterizer.cachedCount, countBeforeTab)
    XCTAssertEqual(tabCG.width, 48)

    // Invalid inputs return nil cleanly.
    XCTAssertNil(VectorGlyph(svgPath: "").templateImage(pointSize: 24, scale: 2))
    XCTAssertNil(VectorGlyph(svgPath: "M 0 0 L 10 10", viewBox: 0).templateImage(pointSize: 24, scale: 2))
    XCTAssertNil(filledGlyph.templateImage(pointSize: 0, scale: 2))
    XCTAssertNil(filledGlyph.templateImage(pointSize: -4, scale: 2))
    XCTAssertNil(filledGlyph.templateImage(pointSize: .nan, scale: 2))
    XCTAssertNil(filledGlyph.templateImage(pointSize: 24, scale: .infinity))
  }
  #endif

  func testPickerRejectsDisabledIndicesAndClampsProgressRingSizing() {
    var selected: [Int] = []
    let choice = MobilePickerSelection(
      count: 3,
      selected: 0,
      enabled: true,
      disabledIndices: [2]
    ) { selected.append($0) }
    choice.select(2)
    choice.select(1)
    XCTAssertEqual(selected, [1])

    let implicitCircular = ProgressIndicator("Transfer", value: 0.5, size: 80, lineWidth: 6)
    XCTAssertEqual(implicitCircular.style, .circular)
    XCTAssertTrue(implicitCircular.hasCustomCircularRing)
    XCTAssertEqual(implicitCircular.resolvedDiameter, 80)
    XCTAssertEqual(implicitCircular.resolvedLineWidth, 6)

    let defaultLinear = ProgressIndicator("Linear", value: 0.5)
    XCTAssertEqual(defaultLinear.style, .linear)
    XCTAssertFalse(defaultLinear.hasCustomCircularRing)

    let explicitLinear = ProgressIndicator("Linear", value: 0.5, style: .linear, lineWidth: 6)
    XCTAssertEqual(explicitLinear.style, .linear)
    XCTAssertFalse(explicitLinear.hasCustomCircularRing)

    let zeroClamped = ProgressIndicator("Ring", value: 0.5, style: .circular, size: -10, lineWidth: 0)
    XCTAssertFalse(zeroClamped.hasCustomCircularRing)
    XCTAssertEqual(zeroClamped.resolvedDiameter, 44)
    XCTAssertEqual(zeroClamped.resolvedLineWidth, 4)

    let defaultStroke = ProgressIndicator("Ring", value: 0.5, size: 84)
    XCTAssertEqual(defaultStroke.resolvedLineWidth, 7)
  }

  func testIssue105DetentFractionIconButtonSelectionIconBadgeAndSkeletonNormalization() {
    // SheetDetent.fraction normalization & dedup
    XCTAssertEqual(SheetDetent.fraction(0.01).clampedFraction, 0.1)
    XCTAssertEqual(SheetDetent.fraction(1.5).clampedFraction, 1.0)
    XCTAssertEqual(SheetDetent.fraction(.nan).clampedFraction, 0.5)
    XCTAssertEqual(SheetDetent.fraction(0.65).clampedFraction, 0.65)
    XCTAssertNil(SheetDetent.medium.clampedFraction)
    XCTAssertNil(SheetDetent.large.clampedFraction)
    XCTAssertTrue(SheetDetent.large.isLargeEquivalent)
    XCTAssertTrue(SheetDetent.fraction(0.8).isLargeEquivalent)
    XCTAssertFalse(SheetDetent.fraction(0.5).isLargeEquivalent)
    XCTAssertEqual(
      resolveMobileSheetDetents(detent: .fraction(0.4), detents: [.fraction(0.01), .fraction(0.1), .large]),
      [.fraction(0.1), .large]
    )
    XCTAssertEqual(
      resolveMobileSheetInitialDetent(detent: .fraction(0.05), detents: [.fraction(0.1), .large]),
      .fraction(0.1)
    )
    XCTAssertEqual(SheetDragIndicator.allCases, [.automatic, .visible, .hidden])

    // IconButton VectorGlyph + selection state
    let customGlyph = VectorGlyph.fromPathCommands(
      [.move(4, 4), .line(20, 4), .line(20, 20), .line(4, 20), .close],
      viewBox: 24,
      isStroked: false
    )
    let unselected = IconButton(glyph: customGlyph, accessibilityLabel: "Pin", variant: .borderless, tone: .neutral) {}
    XCTAssertNil(unselected.icon)
    XCTAssertEqual(unselected.glyph, customGlyph)
    XCTAssertEqual(unselected.effectiveTone, .neutral)
    XCTAssertEqual(unselected.effectiveVariant, .borderless)

    let selectedDefault = IconButton(.star, accessibilityLabel: "Favorite", variant: .borderless, tone: .neutral, isSelected: true) {}
    XCTAssertEqual(selectedDefault.effectiveTone, .accent)
    XCTAssertEqual(selectedDefault.effectiveVariant, .tinted)

    let selectedCustomTone = IconButton(
      glyph: customGlyph,
      accessibilityLabel: "Record",
      variant: .circular,
      tone: .neutral,
      isSelected: true,
      activeTone: .danger
    ) {}
    XCTAssertEqual(selectedCustomTone.effectiveTone, .danger)
    XCTAssertEqual(selectedCustomTone.effectiveVariant, .circular)

    // IconBadge metrics & ARGB normalization
    let defaultBadge = IconBadge(.globe, tone: .info)
    XCTAssertEqual(defaultBadge.size, 30)
    XCTAssertEqual(defaultBadge.iconSize, 30 * 0.54, accuracy: 0.001)
    XCTAssertEqual(defaultBadge.cornerRadius, 9, accuracy: 0.001)
    XCTAssertEqual(IconBadge.normalizeARGB(0x2563EB), 0xFF2563EB)
    XCTAssertEqual(IconBadge.normalizeARGB(0x802563EB), 0x802563EB)

    // Skeleton line width clamping & defaults
    let defaultSkeleton = Skeleton()
    XCTAssertEqual(defaultSkeleton.lines, [0.94, 0.78, 0.52])
    XCTAssertEqual(defaultSkeleton.resolvedCornerRadius, 7)

    let clampedSkeleton = Skeleton(lines: [-0.2, 0.5, 2.5, .nan], lineHeight: 12, cornerRadius: 4)
    XCTAssertEqual(clampedSkeleton.lines, [0.05, 0.5, 1.0, 0.75])
    XCTAssertEqual(clampedSkeleton.resolvedCornerRadius, 4)

    let emptySkeleton = Skeleton(lines: [])
    XCTAssertEqual(emptySkeleton.lines, [0.94, 0.78, 0.52])

    let fiveLines = Skeleton(lineCount: 5)
    XCTAssertEqual(fiveLines.lines.count, 5)
  }

  #if canImport(SwiftUI)
  private struct TestSheetItem: Identifiable {
    let id: String
    let title: String
  }

  @MainActor
  func testIssue105SwiftUIControlsModifiersAndPaletteHighlightRender() throws {
    // Palette highlight & highlightRule
    for variant in ThemeVariant.allCases {
      let limeLight = ThemeFamily.lime.palette(for: .light, variant: variant)
      XCTAssertEqual(limeLight.highlight, limeLight.onAccent)
      XCTAssertEqual(limeLight.highlightRule, limeLight.onAccent)

      let cobaltLight = ThemeFamily.cobalt.palette(for: .light, variant: variant)
      XCTAssertEqual(cobaltLight.highlight, cobaltLight.accent)
      XCTAssertEqual(cobaltLight.highlightRule, cobaltLight.accent.opacity(0.44))

      let cobaltDark = ThemeFamily.cobalt.palette(for: .dark, variant: variant)
      XCTAssertEqual(cobaltDark.highlight, cobaltDark.accent)
      XCTAssertEqual(cobaltDark.highlightRule, cobaltDark.accent.opacity(0.54))
    }

    // mobileGroupedList paints palette.grouped in non-iOS (#else) branch
    let groupedCanvas = Color.clear
      .frame(width: 40, height: 40)
      .mobileGroupedList()
      .mobileTheme(.cobalt, isDark: false, variant: .tinted)
    let groupedImage = try XCTUnwrap(ImageRenderer(content: groupedCanvas).cgImage)
    XCTAssertEqual(groupedImage.width, 40)
    XCTAssertEqual(groupedImage.height, 40)
    let dataProvider = try XCTUnwrap(groupedImage.dataProvider)
    let bytes = try XCTUnwrap(dataProvider.data as Data?)
    // Verify opaque alpha channel at center pixel (grouped background actually painted, not clear)
    let centerOffset = ((20 * groupedImage.bytesPerRow) + (20 * 4))
    XCTAssertGreaterThan(bytes[centerOffset + 3], 250)

    let customGlyph = VectorGlyph.fromPathCommands(
      [.move(4, 4), .line(20, 4), .line(20, 20), .line(4, 20), .close],
      viewBox: 24,
      isStroked: false
    )
    var presentedItem: TestSheetItem? = TestSheetItem(id: "s1", title: "Sheet Item")
    let itemBinding = SwiftUI.Binding<TestSheetItem?>(
      get: { presentedItem },
      set: { presentedItem = $0 }
    )
    var toastText: String? = "Copied translation"
    let toastBinding = SwiftUI.Binding<String?>(
      get: { toastText },
      set: { toastText = $0 }
    )

    let screen = VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 10) {
        IconBadge(.globe, tone: .info)
        IconBadge(.mic, tone: .success, variant: .tinted)
        IconBadge(glyph: customGlyph, background: .orange, foreground: .white, accessibilityLabel: "Custom")
        IconBadge(.cloud, backgroundARGB: 0x2563EB, foregroundARGB: 0xFFFFFF)
      }
      HStack(spacing: 10) {
        IconButton(glyph: customGlyph, accessibilityLabel: "Custom", variant: .borderless, isSelected: true) {}
        IconButton(.starFilled, accessibilityLabel: "Favorite", variant: .tinted, isSelected: true, activeTone: .warning) {}
      }
      HStack(spacing: 10) {
        Button("Glass") {}.mobileGlassButtonStyle()
        Button("Prominent") {}.mobileGlassButtonStyle(prominent: true)
        Button("Full Glass") {}.mobileButtonStyle(.glassProminent, fullWidth: true, shape: .rounded)
      }
      Card(variant: .filled) {
        Skeleton(lines: [0.9, 0.7, 0.5])
      }
      .mobileConcentricClip(minimumRadius: 20)
      .mobileScrollEdgeSoft()
    }
    .padding(16)
    .mobileToast(message: "Standalone toast", tone: .success, icon: .checkCircle)
    .mobileToast(message: toastBinding, tone: .info, icon: .info)
    .mobileSheet(
      item: itemBinding,
      title: "Details",
      detent: .fraction(0.65),
      detents: [.fraction(0.45), .fraction(0.65), .large],
      dragIndicator: .visible
    ) { item in
      Text(item.title)
    }

    for isDark in [false, true] {
      let renderer = ImageRenderer(
        content: screen
          .mobileTheme(.lime, isDark: isDark, variant: .tinted)
          .frame(width: 390, height: 520)
      )
      renderer.scale = 1.0
      renderer.proposedSize = ProposedViewSize(width: 390, height: 520)
      XCTAssertNotNil(renderer.cgImage)
    }
  }
  #endif
}
