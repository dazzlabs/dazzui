import XCTest
import SwiftUI
import CrossUIBridge
import SwiftCompose
import SwiftArkUI
@testable import DazzUIMobile

private extension NativeNode {
  // Preserve every control, style, child order and modifier. Color roles
  // such as secondary label ink may legitimately change inside a row.
  var withoutColors: NativeNode {
    NativeNode(nodeId: nodeId, kindId: kindId, props: props.map { prop in
      if case .color = prop.value { return NativeProp(propId: prop.propId, value: .color(0)) }
      return prop
    }, modifiers: modifiers.map { modifier in
      NativeModifierOp(modifierId: modifier.modifierId, args: modifier.args.map { value in
        if case .color = value { return .color(0) }
        return value
      })
    }, slots: slots.map {
      NativeSlot(slotId: $0.slotId, children: $0.children.map(\.withoutColors))
    }, children: children.map(\.withoutColors))
  }

  func prop(_ id: UInt16) -> NativeValue? {
    props.first { $0.propId == id }?.value
  }

  func contains(_ text: String) -> Bool {
    props.contains { $0.value == .string(text) }
      || (slots.flatMap(\.children) + children).contains { $0.contains(text) }
  }

  func nodes(_ kind: UInt16) -> [NativeNode] {
    let nested = slots.flatMap(\.children) + children
    return (kindId == kind ? [self] : []) + nested.flatMap { $0.nodes(kind) }
  }

  func send(_ id: UInt16, _ value: NativeValue?, to session: any SessionBinding) throws {
    guard case .handler(let token) = prop(id) else {
      throw BridgeError.invalidWirePayload("Missing handler \(id) on \(kindId)")
    }
    XCTAssertTrue(session.dispatchEvent(NativeHostEvent(sessionEpoch: session.sessionEpoch,
      nodeId: nodeId, propId: id, handlerToken: token, value: value)))
  }
}

final class RendererParityTests: XCTestCase {
  /// Measure the native theme output independently of the palette calculation.
  private func assertLevels(
    _ node: NativeNode, _ roles: [(UInt16, Int)], variant: ThemeVariant
  ) {
    for (role, level) in roles {
      guard case let .color(value) = node.prop(role) else {
        XCTFail("Missing colour role \(role)")
        continue
      }
      let channels = [16, 8, 0].map { Int((value >> $0) & 255) }
      XCTAssertEqual(value >> 24, 255)
      XCTAssertEqual(Double(channels.reduce(0, +)) / 3, Double(level), accuracy: 1)
      if variant == .minimal {
        XCTAssertEqual(channels, [level, level, level])
      }
    }
  }

  func testTintedSurfacesKeepTheFamilyTintAndMinimalUsesNeutralLevels() {
    for dark in [false, true] {
      let material = ThemeFamily.lime.materialColorScheme(isDark: dark, variant: .tinted)
      let ark = ThemeFamily.lime.arkUIColorScheme(isDark: dark, variant: .tinted)
      let tinted = MaterialSurfaces(scheme: material, dark: dark, variant: .tinted)
      let neutral = MaterialSurfaces(scheme: material, dark: dark, variant: .minimal)
      XCTAssertNotEqual(tinted.surface, neutral.surface)
      XCTAssertNotEqual(tinted.highest, neutral.highest)
      let tintedArk = ArkUISurfaces(scheme: ark, dark: dark, variant: .tinted)
      let neutralArk = ArkUISurfaces(scheme: ark, dark: dark, variant: .minimal)
      XCTAssertNotEqual(tintedArk.page, neutralArk.page)
      XCTAssertNotEqual(tintedArk.componentSecondary, neutralArk.componentSecondary)
    }
  }

  func testExplicitCardDoesNotGetAnotherGroupSurface() throws {
    let tree = DazzMobileList {
      DazzMobileSection(header: "Profile") {
        DazzMobileCard {
          DazzMobileButton("Edit") {}
        }
      }
    }
    let compose = ComposeSession { renderDazzMobileToCompose(tree) }
    let material = try XCTUnwrap(compose.render().root)
    XCTAssertEqual(material.nodes(ComposeKindID.card).count, 1)

    let ark = ArkUISession { renderDazzMobileToArkUI(tree) }
    let group = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.listItemGroup).first)
    XCTAssertFalse(group.modifiers.contains { $0.modifierId == ArkUIModifierID.backgroundColor })
    XCTAssertEqual(group.nodes(ArkUIKindID.button).count, 1)
  }

  func testChangingPalettePreservesNativeControlsAndLayout() throws {
    var materialContent: [NativeNode]?
    var harmonyContent: [NativeNode]?
    for family in ThemeFamily.allCases {
      for dark in [false, true] {
        for variant in ThemeVariant.allCases {
          let tree = DazzMobileThemeScope(family: family, dark: dark, variant: variant, iconPack: .phosphor) {
            DazzMobileScreen(title: "Settings") {
              DazzMobileList {
                DazzMobileSection {
                  DazzMobileListItem(title: "Profile", subtitle: "Name", trailingText: "Open")
                }
                DazzMobileButton("Continue") {}
                DazzMobileFlow {
                  DazzMobileChip("Inbox", selected: true) {}
                  DazzMobileChip("Archive", selected: false) {}
                }
                DazzMobileTextEditor("Notes", value: "Hello") { _ in }
              }
            }
          }
          let compose = ComposeSession { renderDazzMobileToCompose(tree) }
          let material = try XCTUnwrap(compose.render().root?.nodes(ComposeKindID.theme).first)
          let materialColors = family.materialColorScheme(isDark: dark, variant: variant)
          XCTAssertEqual(material.prop(ComposePropID.primary), .color(materialColors.primary))
          XCTAssertEqual(material.prop(ComposePropID.onPrimary), .color(materialColors.onPrimary))
          XCTAssertEqual(material.prop(ComposePropID.background), material.prop(ComposePropID.surface))
          assertLevels(material, [
            (ComposePropID.surface, dark ? 19 : 250),
            (ComposePropID.surfaceContainerLowest, dark ? 14 : 255),
            (ComposePropID.surfaceContainerLow, dark ? 27 : 244),
            (ComposePropID.surfaceContainer, dark ? 32 : 238),
            (ComposePropID.surfaceContainerHigh, dark ? 42 : 232),
            (ComposePropID.surfaceContainerHighest, dark ? 53 : 227),
            (ComposePropID.surfaceVariant, dark ? 71 : 226),
            (ComposePropID.outline, dark ? 145 : 119),
            (ComposePropID.outlineVariant, dark ? 71 : 198),
          ], variant: variant)
          let card = try XCTUnwrap(material.nodes(ComposeKindID.card).first)
          XCTAssertEqual(card.prop(ComposePropID.variant), .enumCode(SwiftCompose.CardVariant.outlined.rawValue))
          XCTAssertEqual(card.nodes(ComposeKindID.listItem).count, 1)
          XCTAssertEqual(material.nodes(ComposeKindID.button).count, 1)
          XCTAssertEqual(material.nodes(ComposeKindID.listItem).count, 1)
          XCTAssertEqual(material.nodes(ComposeKindID.flowRow).count, 1)
          XCTAssertEqual(material.nodes(ComposeKindID.textField).count, 1)
          for label in material.nodes(ComposeKindID.text) {
            XCTAssertNil(label.prop(ComposePropID.fontSize))
            XCTAssertNil(label.prop(ComposePropID.fontWeight))
          }
          if let materialContent { XCTAssertEqual(material.children, materialContent) }
          materialContent = material.children

          let ark = ArkUISession { renderDazzMobileToArkUI(tree) }
          let harmony = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.theme).first)
          let arkColors = family.arkUIColorScheme(isDark: dark, variant: variant)
          XCTAssertEqual(harmony.prop(ArkUIPropID.brand), .color(arkColors.brand))
          XCTAssertEqual(harmony.prop(ArkUIPropID.fontOnPrimary), .color(arkColors.fontOnPrimary))
          assertLevels(harmony, [
            (ArkUIPropID.backgroundPrimary, dark ? 15 : 244),
            (ArkUIPropID.backgroundSecondary, dark ? 25 : 235),
            (ArkUIPropID.backgroundTertiary, dark ? 36 : 224),
            (ArkUIPropID.compBackgroundPrimary, dark ? 32 : 255),
            (ArkUIPropID.compBackgroundSecondary, dark ? 22 : 232),
            (ArkUIPropID.compBackgroundTertiary, dark ? 48 : 219),
          ], variant: variant)
          let divider: UInt32 = dark ? 0x38FF_FFFF : 0x2400_0000 | (arkColors.fontPrimary & 0x00FF_FFFF)
          XCTAssertEqual(harmony.prop(ArkUIPropID.compDivider), .color(divider))
          let group = try XCTUnwrap(harmony.nodes(ArkUIKindID.listItemGroup).first)
          let fill = group.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }
          XCTAssertEqual(fill?.args.first, harmony.prop(ArkUIPropID.compBackgroundPrimary))
          XCTAssertEqual(harmony.nodes(ArkUIKindID.button).count, 1)
          // ArkUI wraps the profile, button, flow and editor in separate ListItems.
          XCTAssertEqual(harmony.nodes(ArkUIKindID.listItem).count, 4)
          XCTAssertEqual(harmony.nodes(ArkUIKindID.flex).count, 1)
          XCTAssertEqual(harmony.nodes(ArkUIKindID.textArea).count, 1)
          let controls = harmony.children.map(\.withoutColors)
          if let harmonyContent { XCTAssertEqual(controls, harmonyContent) }
          harmonyContent = controls
        }
      }
    }
  }

  @MainActor
  func testListRestorationAndDatePresentation() throws {
    let list = DazzMobileList(scrollKey: "orders") {
      DazzMobileDatePicker(label: "Ship", isoDate: "2028-02-29", compact: true) { _ in }
      DazzMobileDatePicker(label: "Inline", isoDate: "2028-02-29") { _ in }
    }
    let compose = ComposeSession { renderDazzMobileToCompose(list) }
    let ark = ArkUISession { renderDazzMobileToArkUI(list) }
    let android = try XCTUnwrap(compose.render().root)
    let harmony = try XCTUnwrap(ark.render().root)
    XCTAssertEqual(android.prop(ComposePropID.scrollKey), .string("orders"))
    XCTAssertEqual(harmony.prop(ArkUIPropID.scrollKey), .string("orders"))
    let expected: [NativeValue?] = [.string("Ship: 2028-02-29"), nil]
    XCTAssertEqual(android.nodes(ComposeKindID.datePicker).map { $0.prop(ComposePropID.dialogLabel) }, expected)
    XCTAssertEqual(harmony.nodes(ArkUIKindID.datePicker).map { $0.prop(ArkUIPropID.dialogLabel) }, expected)
  }

  @MainActor
  func testFilteredSelectionAndDisabledDate() async throws {
    var selected: [Int] = []
    var dates: [String] = []
    let select: (Int) -> Void = { selected.append($0) }
    let tree = DazzMobileNode.column(spacing: 8, alignment: .leading, children: [
      .segmented(options: ["One", "Two"], selectedIndex: 9, onSelect: select),
      .select(label: "Empty", options: [], selectedIndex: -1, enabled: true,
              isExpanded: true, onExpandedChange: nil, onSelect: select),
      .datePicker(label: "Date", isoDate: "2028-02-29", enabled: false,
                  onChange: { dates.append($0) }),
    ])
    let image = ImageRenderer(content: renderDazzMobileToSwiftUI(tree).frame(width: 390, height: 500))
    XCTAssertNotNil(image.cgImage)
    let apple = MobilePickerSelection(count: 2, selected: 9, onSelect: select)
    XCTAssertEqual(apple.binding.wrappedValue, 1)
    apple.binding.wrappedValue = 1
    apple.binding.wrappedValue = 0
    XCTAssertEqual(selected, [0])

    let compose = ComposeSession { renderDazzMobileToCompose(tree) }
    let android = try XCTUnwrap(compose.render().root)
    let segments = android.nodes(ComposeKindID.segmentedButton)
    XCTAssertEqual(segments.map { $0.prop(ComposePropID.selected) }, [.bool(false), .bool(true)])
    try XCTUnwrap(segments.last).send(ComposePropID.onClick, nil, to: compose)
    try XCTUnwrap(segments.first).send(ComposePropID.onClick, nil, to: compose)
    XCTAssertEqual(selected, [0, 0])
    let menu = try XCTUnwrap(android.nodes(ComposeKindID.dropdownMenu).first)
    XCTAssertEqual(menu.prop(ComposePropID.expanded), .bool(false))
    XCTAssertEqual(menu.nodes(ComposeKindID.button).first?.prop(ComposePropID.enabled), .bool(false))
    let picker = try XCTUnwrap(android.nodes(ComposeKindID.datePicker).first)
    XCTAssertEqual(picker.prop(ComposePropID.enabled), .bool(false))
    try picker.send(ComposePropID.onDateSelected, .double(0), to: compose)

    let ark = ArkUISession { renderDazzMobileToArkUI(tree) }
    let harmony = try XCTUnwrap(ark.render().root)
    let segment = try XCTUnwrap(harmony.nodes(ArkUIKindID.segmentButton).first)
    XCTAssertEqual(segment.prop(ArkUIPropID.selectedIndex), .int(1))
    for index in [-1, 2, 1, 0] {
      try segment.send(ArkUIPropID.onSelect, .int(index), to: ark)
    }
    XCTAssertEqual(selected, [0, 0, 0])
    XCTAssertEqual(harmony.nodes(ArkUIKindID.select).first?.prop(ArkUIPropID.enabled), .bool(false))
    let date = try XCTUnwrap(harmony.nodes(ArkUIKindID.datePicker).first)
    XCTAssertEqual(date.prop(ArkUIPropID.enabled), .bool(false))
    XCTAssertEqual(date.prop(ArkUIPropID.epochSeconds), picker.prop(ComposePropID.epochSeconds))
    try date.send(ArkUIPropID.onDateSelected, .double(0), to: ark)
    XCTAssertTrue(dates.isEmpty)
  }

  @MainActor
  func testToggleAndEditorCallbacks() async throws {
    var events: [String] = []
    let node = DazzMobileNode.column(spacing: 8, alignment: .leading, children: [
      .toggleSwitch(label: "Sync", isOn: false, enabled: true,
                    onChange: { events.append(String($0)) }),
      .textField(label: "Name", value: "原文", placeholder: "", isSecure: false, errorText: nil,
                 supportingText: nil, enabled: true, submitAction: .done,
                 onChange: { events.append($0) }, onSubmit: { events.append("submit") }),
    ])
    let image = ImageRenderer(content: renderDazzMobileToSwiftUI(node).frame(width: 390, height: 200))
    XCTAssertNotNil(image.cgImage)
    XCTAssertTrue(events.isEmpty)

    let compose = ComposeSession { renderDazzMobileToCompose(node) }
    let android = try XCTUnwrap(compose.render().root)
    let toggle = try XCTUnwrap(android.nodes(ComposeKindID.switch).first)
    XCTAssertEqual(toggle.prop(ComposePropID.checked), .bool(false))
    try toggle.send(ComposePropID.onCheckedChange, .bool(true), to: compose)
    let editor = try XCTUnwrap(android.nodes(ComposeKindID.outlinedTextField).first)
    XCTAssertEqual(editor.prop(ComposePropID.value), .string("原文"))
    try editor.send(ComposePropID.onValueChange, .string("更新"), to: compose)
    try editor.send(ComposePropID.onSubmit, .string("更新"), to: compose)
    XCTAssertEqual(events, ["true", "更新", "submit"])

    events.removeAll()
    let ark = ArkUISession { renderDazzMobileToArkUI(node) }
    let harmony = try XCTUnwrap(ark.render().root)
    let control = try XCTUnwrap(harmony.nodes(ArkUIKindID.toggle).first)
    XCTAssertEqual(control.prop(ArkUIPropID.isOn), .bool(false))
    try control.send(ArkUIPropID.onChange, .bool(true), to: ark)
    let field = try XCTUnwrap(harmony.nodes(ArkUIKindID.textInput).first)
    XCTAssertEqual(field.prop(ArkUIPropID.text), .string("原文"))
    try field.send(ArkUIPropID.onChange, .string("更新"), to: ark)
    try field.send(ArkUIPropID.onSubmit, .string("更新"), to: ark)
    XCTAssertEqual(events, ["true", "更新", "submit"])
  }

  @MainActor
  func testMultilineEditorAndFlow() async throws {
    var events: [String] = []
    let tree = DazzMobileColumn {
      DazzMobileTextEditor("Notes", value: "一\n二", onFocusChange: { events.append(String($0)) }) {
        events.append($0)
      }
      DazzMobileFlow(horizontalSpacing: 7, verticalSpacing: 5) {
        DazzMobileChip("A", selected: false) {}
        DazzMobileChip("B", selected: true) {}
      }
    }
    let image = ImageRenderer(content: renderDazzMobileToSwiftUI(tree).frame(width: 220, height: 300))
    XCTAssertNotNil(image.cgImage)
    XCTAssertTrue(events.isEmpty)

    let compose = ComposeSession { renderDazzMobileToCompose(tree) }
    let android = try XCTUnwrap(compose.render().root)
    let flow = try XCTUnwrap(android.nodes(ComposeKindID.flowRow).first)
    XCTAssertEqual(flow.prop(ComposePropID.horizontalSpacing), .double(7))
    XCTAssertEqual(flow.prop(ComposePropID.verticalSpacing), .double(5))
    XCTAssertEqual(flow.nodes(ComposeKindID.filterChip).count, 2)
    let field = try XCTUnwrap(android.nodes(ComposeKindID.textField).first)
    XCTAssertEqual(field.prop(ComposePropID.value), .string("一\n二"))
    try field.send(ComposePropID.onFocusChange, .bool(true), to: compose)
    try field.send(ComposePropID.onValueChange, .string("一\n二\n三"), to: compose)
    try field.send(ComposePropID.onFocusChange, .bool(false), to: compose)
    XCTAssertEqual(events, ["true", "一\n二\n三", "false"])

    events.removeAll()
    let ark = ArkUISession { renderDazzMobileToArkUI(tree) }
    let harmony = try XCTUnwrap(ark.render().root)
    let flex = try XCTUnwrap(harmony.nodes(ArkUIKindID.flex).first)
    XCTAssertEqual(flex.prop(ArkUIPropID.wrap), .bool(true))
    XCTAssertEqual(flex.prop(ArkUIPropID.mainSpace), .double(7))
    XCTAssertEqual(flex.prop(ArkUIPropID.crossSpace), .double(5))
    XCTAssertEqual(flex.nodes(ArkUIKindID.chip).count, 2)
    let area = try XCTUnwrap(harmony.nodes(ArkUIKindID.textArea).first)
    XCTAssertEqual(area.prop(ArkUIPropID.text), .string("一\n二"))
    try area.send(ArkUIPropID.onFocusChange, .bool(true), to: ark)
    try area.send(ArkUIPropID.onChange, .string("一\n二\n三"), to: ark)
    try area.send(ArkUIPropID.onFocusChange, .bool(false), to: ark)
    XCTAssertEqual(events, ["true", "一\n二\n三", "false"])
  }

  @MainActor
  func testDisabledEditorsIgnoreLateEvents() async throws {
    let tree = DazzMobileNode.column(spacing: 8, alignment: .leading, children: [
      .textField(label: "Title", value: "标题", placeholder: "", isSecure: false,
                 errorText: nil, supportingText: nil, enabled: false, submitAction: .done,
                 onChange: { _ in XCTFail("Disabled edit") }, onSubmit: { XCTFail("Disabled submit") }),
      .textEditor(label: "Notes", value: "", enabled: false, onFocusChange: nil,
                  onChange: { _ in XCTFail("Disabled multiline edit") }),
      .searchField(query: "保留", placeholder: "", enabled: false,
                   onQueryChange: { _ in XCTFail("Disabled search") },
                   onSubmit: { _ in XCTFail("Disabled submit") }),
    ])
    let image = ImageRenderer(content: renderDazzMobileToSwiftUI(tree).frame(width: 390, height: 200))
    XCTAssertNotNil(image.cgImage)

    let compose = ComposeSession { renderDazzMobileToCompose(tree) }
    let android = try XCTUnwrap(compose.render().root)
    let editor = try XCTUnwrap(android.nodes(ComposeKindID.outlinedTextField).first)
    let search = try XCTUnwrap(android.nodes(ComposeKindID.searchBar).first)
    XCTAssertNil(editor.prop(ComposePropID.onSubmit))
    XCTAssertNil(search.prop(ComposePropID.onSearch))
    let notes = try XCTUnwrap(android.nodes(ComposeKindID.textField).first)
    try notes.send(ComposePropID.onValueChange, .string("迟到"), to: compose)
    try editor.send(ComposePropID.onValueChange, .string("迟到"), to: compose)
    try search.send(ComposePropID.onQueryChange, .string(""), to: compose)

    let ark = ArkUISession { renderDazzMobileToArkUI(tree) }
    let harmony = try XCTUnwrap(ark.render().root)
    for kind in [ArkUIKindID.textInput, ArkUIKindID.textArea, ArkUIKindID.search] {
      let field = try XCTUnwrap(harmony.nodes(kind).first)
      XCTAssertNil(field.prop(ArkUIPropID.onSubmit))
      try field.send(ArkUIPropID.onChange, .string(""), to: ark)
    }
  }

  @MainActor
  func testAndroidGalleryEntryAndNavigation() throws {
    try exerciseGallery(makeComposeSession(), row: ComposeKindID.listItem, click: ComposeModifierID.clickable,
      navigation: ComposeKindID.topAppBar, back: ComposePropID.onBack,
      menu: ComposeKindID.actionMenu, select: ComposePropID.onSelect, link: ComposeKindID.webLink)
  }

  func testHarmonyGalleryEntryAndNavigation() throws {
    try exerciseGallery(makeArkUISession(), row: ArkUIKindID.listItem, click: ArkUIModifierID.onClick,
      navigation: ArkUIKindID.navigation, back: ArkUIPropID.onBack,
      menu: ArkUIKindID.actionMenu, select: ArkUIPropID.onSelect, link: ArkUIKindID.webLink)
  }

  private func exerciseGallery(
    _ session: any SessionBinding, row: UInt16, click: UInt16, navigation: UInt16, back: UInt16,
    menu: UInt16, select: UInt16, link: UInt16
  ) throws {
    let host = NativeHeadlessHost(hostSchema: session.schema)
    try session.validateHandshake(hostSchema: session.schema)
    func update() throws -> NativeNode {
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      XCTAssertTrue(host.root == session.currentRoot)
      return try XCTUnwrap(host.root)
    }
    var catalog = try update()
    XCTAssertTrue(catalog.contains("10 Modules"))
    for page in UnifiedCatalogPage.allCases {
      let item = try XCTUnwrap(catalog.nodes(row).first { $0.contains(page.title) }, page.title)
      guard case .handler(let token) = item.modifiers.first(where: { $0.modifierId == click })?.args.first else {
        return XCTFail("No tap handler for \(page.title)")
      }
      XCTAssertTrue(session.dispatchEvent(NativeHostEvent(sessionEpoch: host.sessionEpoch,
        nodeId: item.nodeId, propId: 0, handlerToken: token)))
      var detail = try update()
      XCTAssertTrue(detail.contains("Interactive Inspector ▴"), page.title)
      if page == .actions {
        XCTAssertEqual(detail.nodes(link).count, 2)
        let actions = detail.nodes(menu)
        XCTAssertEqual(actions.count, 2)
        try XCTUnwrap(actions.last).send(select, .int(1), to: session)
        detail = try update()
        XCTAssertTrue(detail.contains("Context: Duplicate"))
      }
      try XCTUnwrap(detail.nodes(navigation).first).send(back, nil, to: session)
      catalog = try update()
      XCTAssertTrue(catalog.contains("10 Modules"))
      XCTAssertFalse(catalog.contains("Context: Duplicate"))
    }
  }

  func testNativeRGBChannelWriteBack() throws {
    var changes: [UInt32] = []
    let node = DazzMobileColorPicker("Sample", color: 0xFF102030) { changes.append($0) }
    let compose = ComposeSession { renderDazzMobileToCompose(node) }
    let android = try XCTUnwrap(compose.render().root?.nodes(ComposeKindID.slider))
    XCTAssertEqual(android.count, 3)
    try XCTUnwrap(android.first).send(ComposePropID.onValueChange, .double(255), to: compose)
    let ark = ArkUISession { renderDazzMobileToArkUI(node) }
    let harmony = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.slider))
    XCTAssertEqual(harmony.count, 3)
    try XCTUnwrap(harmony.last).send(ArkUIPropID.onChange, .double(0), to: ark)
    XCTAssertEqual(changes, [0xFFFF2030, 0xFF102000])
  }

  func testSliderIntervalsAndWriteBack() async throws {
    var values: [Double] = []
    let onChange: (Double) -> Void = { values.append($0) }
    let node = DazzMobileNode.slider(label: "Volume", value: 0, min: 0, max: 100,
      steps: 4, enabled: true, onChange: onChange)
    let scale = MobileSliderScale(value: 0, min: 0, max: 100, steps: 4, enabled: true, onChange: onChange)
    XCTAssertEqual(scale.step, 25)
    scale.change(25)
    let compose = ComposeSession { renderDazzMobileToCompose(node) }
    let android = try XCTUnwrap(compose.render().root?.nodes(ComposeKindID.slider).first)
    XCTAssertEqual(android.prop(ComposePropID.steps), .int(3))
    try android.send(ComposePropID.onValueChange, .double(25.000001), to: compose)
    let ark = ArkUISession { renderDazzMobileToArkUI(node) }
    let harmony = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.slider).first)
    XCTAssertEqual(harmony.prop(ArkUIPropID.step), .double(25))
    try harmony.send(ArkUIPropID.onChange, .double(25), to: ark)
    XCTAssertEqual(values, [25, 25, 25])
  }
}
