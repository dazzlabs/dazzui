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
  // Preserve every control, style, child order and modifier. Color roles
  // such as secondary label ink may legitimately change inside a row.
  var withoutColors: NativeNode {
    NativeNode(
      nodeId: nodeId,
      kindId: kindId,
      props: props.map { prop in
        if case .color = prop.value { return NativeProp(propId: prop.propId, value: .color(0)) }
        return prop
      },
      modifiers: modifiers.map { modifier in
        NativeModifierOp(
          modifierId: modifier.modifierId,
          args: modifier.args.map { value in
            if case .color = value { return .color(0) }
            return value
          }
        )
      },
      slots: slots.map {
        NativeSlot(slotId: $0.slotId, children: $0.children.map(\.withoutColors))
      },
      children: children.map(\.withoutColors)
    )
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

  func sendModifier(_ modifierId: UInt16, to session: any SessionBinding) throws {
    guard case .handler(let token) = modifiers.first(where: { $0.modifierId == modifierId })?.args.first else {
      throw BridgeError.invalidWirePayload("Missing modifier handler \(modifierId) on \(kindId)")
    }
    XCTAssertTrue(
      session.dispatchEvent(
        NativeHostEvent(
          sessionEpoch: session.sessionEpoch,
          nodeId: nodeId,
          propId: 0,
          handlerToken: token
        )
      )
    )
  }
}

private struct ToggleProbeRoot: DazzUIMobile.View {
  @DazzUIMobile.State private var enabled = false

  var body: some DazzUIMobile.View {
    DazzUIMobile.Toggle("Notifications", isOn: $enabled)
  }
}

private let testFilledCustomGlyph = VectorGlyph.fromPathCommands(
  [.move(12, 2), .line(22, 12), .line(12, 22), .line(2, 12), .close],
  viewBox: 24,
  isStroked: false
)

private let testStrokedCustomGlyph = VectorGlyph.fromPathCommands(
  [.move(3, 12), .line(9, 18), .line(21, 6)],
  viewBox: 24,
  isStroked: true,
  strokeWidth: 2
)

private struct IconParityProbeRoot: DazzUIMobile.View {
  let pack: IconPack

  var body: some DazzUIMobile.View {
    VStack {
      ForEach(Array(IconName.allCases.enumerated()), id: \.offset) { _, name in
        Icon(name, size: 20, tone: .neutral, description: name.rawValue)
      }
      Icon(glyph: testFilledCustomGlyph, size: 28, tone: .accent, description: "CustomFilled")
      Icon(glyph: testStrokedCustomGlyph, size: 24, tone: nil, description: "CustomStroked")
    }
    .mobileTheme(.cobalt, isDark: false, variant: .tinted, iconPack: pack)
  }
}

final class RendererParityTests: XCTestCase {
  func testNativePaletteHierarchy() {
    // Compare perceived lightness. Adding RGB channels reverses the order
    // of yellow-green and grey surfaces with similar lightness.
    func luminance(_ color: UInt32) -> Double {
      func linear(_ shift: Int) -> Double {
        let v = Double((color >> shift) & 255) / 255
        return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
      }
      return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
    }
    for dark in [false, true] {
      for variant in ThemeVariant.allCases {
        for family in ThemeFamily.allCases {
          let m = MaterialPalette.resolve(family, dark: dark, variant: variant).surfaces
          let h = family.arkUIColorScheme(isDark: dark, variant: variant)
          let levels = [
            m.surfaceContainerLowest, m.surface, m.surfaceContainerLow,
            m.surfaceContainer, m.surfaceContainerHigh, m.surfaceContainerHighest,
          ].map(luminance)
          XCTAssertGreaterThan(luminance(m.row(dark: dark)), luminance(m.page(dark: dark)))
          for (a, b) in zip(levels, levels.dropFirst()) {
            XCTAssertTrue(dark ? a < b : a > b, family.rawValue)
          }
          XCTAssertNotEqual(m.secondaryContainer, m.surfaceContainer)
          XCTAssertGreaterThan(h.compDivider >> 24, 0, family.rawValue)
          if variant == .minimal {
            for value in [m.surface, m.secondaryContainer, m.surfaceContainerHighest] {
              XCTAssertEqual(value & 0x00FF_FFFF, (value & 0xFF) * 0x010101)
            }
          }
        }
      }
    }
  }

  func testDrawnFamiliesKeepDistinctTints() {
    for dark in [false, true] {
      for variant in ThemeVariant.allCases {
        let palettes = ThemeFamily.drawn.map { MaterialPalette.resolve($0, dark: dark, variant: variant) }
        let schemes = ThemeFamily.drawn.map { $0.arkUIColorScheme(isDark: dark, variant: variant) }
        // Desktop themes can share a white page. The page, card and border
        // together describe the family, without inventing a different canvas.
        let surfaces = schemes.map { [$0.backgroundPrimary, $0.compBackgroundTertiary, $0.compDivider] }
        let expected = variant == .tinted ? ThemeFamily.drawn.count : 1
        XCTAssertEqual(Set(palettes.map { $0.accent.primary }).count, ThemeFamily.drawn.count)
        // SPRITZ may quantize two similar hues to the same individual neutral role.
        XCTAssertEqual(Set(palettes.map(\.surfaces)).count, expected)
        XCTAssertEqual(Set(surfaces).count, expected)
      }
    }
  }

  #if DAZZ_PROBE_COMPOSE
  func testDisabledDestructiveButtonUsesMaterialDisabledInk() throws {
    for disabled in [false, true] {
      let session = ComposeSession {
        DazzUIMobile.Button("Reset", role: .destructive) {}
          .mobileButtonStyle(.outlined)
          .disabled(disabled)
      }
      defer { session.close() }
      let root = try XCTUnwrap(session.render().root)
      let label = try XCTUnwrap(root.nodes(ComposeKindID.text).first)
      XCTAssertEqual(label.prop(ComposePropID.color) == nil, disabled)
    }
  }

  func testStandaloneToggleStateWriteBackAndSessionIsolation() throws {
    let first = ComposeSession { ToggleProbeRoot() }
    let second = ComposeSession { ToggleProbeRoot() }

    func check(_ session: ComposeSession, expected: Bool) throws {
      _ = session.render()
      let row = try XCTUnwrap(session.currentRoot)
      XCTAssertEqual(row.children.count, 2)
      XCTAssertEqual(row.children[0].prop(ComposePropID.text), .string("Notifications"))
      let sw = row.children[1]
      XCTAssertEqual(sw.kindId, ComposeKindID.switch)
      XCTAssertEqual(sw.prop(ComposePropID.checked), .bool(expected))
    }

    try check(first, expected: false)
    try check(second, expected: false)
    try XCTUnwrap(first.currentRoot?.children[1]).send(ComposePropID.onCheckedChange, .bool(true), to: first)
    try check(first, expected: true)
    try check(first, expected: true)
    try check(second, expected: false)
    try XCTUnwrap(first.currentRoot?.children[1]).send(ComposePropID.onCheckedChange, .bool(false), to: first)
    try check(first, expected: false)
    try XCTUnwrap(first.currentRoot?.children[0]).sendModifier(ComposeModifierID.clickable, to: first)
    try check(first, expected: true)
    try check(second, expected: false)

    let disabled = ComposeSession { ToggleProbeRoot().disabled(true) }
    let row = try XCTUnwrap(disabled.render().root)
    XCTAssertFalse(row.children[0].modifiers.contains { $0.modifierId == ComposeModifierID.clickable })
    XCTAssertEqual(row.children[1].prop(ComposePropID.enabled), .bool(false))
    disabled.close()
    first.close()
    second.close()
  }

  func testExplicitCardDoesNotGetAnotherGroupSurface() throws {
    let compose = ComposeSession {
      DazzUIMobile.List {
        DazzUIMobile.Section("Profile") {
          DazzUIMobile.Card {
            DazzUIMobile.Button("Edit") {}
          }
        }
      }
    }
    let material = try XCTUnwrap(compose.render().root)
    XCTAssertEqual(material.nodes(ComposeKindID.card).count, 1)
  }

  func testThemeGridHasNoExtraSurfaceAndShowsOriginalSeed() throws {
    let compose = ComposeSession {
      DazzUIMobile.List {
        DazzUIMobile.Section("Themes") {
          DazzUIMobile.ColumnGrid(columns: 2, spacing: 10) {
            DazzUIMobile.Card(accent: .family(.lime)) {
              DazzUIMobile.Text("Lime")
            }
          }
        }
      }.mobileTheme(.cobalt, isDark: false)
    }
    let root = try XCTUnwrap(compose.render().root)
    let columns = root.nodes(ComposeKindID.column)
    XCTAssertFalse(columns.flatMap(\.modifiers).contains { $0.modifierId == ComposeModifierID.background })
    let dots = root.nodes(ComposeKindID.spacer).flatMap(\.modifiers)
      .filter { $0.modifierId == ComposeModifierID.background }
    XCTAssertEqual(dots.count, 3)
    XCTAssertEqual(dots.first?.args.first, .color(MaterialPalette.limeLight.seed))
  }

  func testComposeSettingsTypographyUsesMaterialRoles() throws {
    let session = ComposeSession {
      DazzUIMobile.List {
        DazzUIMobile.Section("Network", footer: "Footer") {
          DazzUIMobile.ListRow(title: "Internet", subtitle: "Wi-Fi", trailingText: "On")
        }
      }
      .mobileTheme()
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let labels = root.nodes(ComposeKindID.text)
    let roles: [String: SwiftCompose.TypographyRole] = [
      "Network": .titleSmall, "Internet": .titleMedium, "Wi-Fi": .bodyMedium,
      "On": .labelMedium, "Footer": .bodySmall,
    ]
    for (label, role) in roles {
      let text = try XCTUnwrap(labels.first { $0.contains(label) }, label)
      XCTAssertEqual(text.prop(ComposePropID.typography), .enumCode(role.rawValue), label)
      XCTAssertNil(text.prop(ComposePropID.fontSize))
      XCTAssertNil(text.prop(ComposePropID.fontWeight))
    }
  }

  func testChangingPalettePreservesNativeControlsAndLayout() throws {
    var materialContent: [NativeNode]?
    for family in ThemeFamily.allCases {
      for dark in [false, true] {
        for variant in ThemeVariant.allCases {
          let compose = ComposeSession {
            DazzUIMobile.NavigationPage(title: "Settings") {
              DazzUIMobile.List {
                DazzUIMobile.Section {
                  DazzUIMobile.ListRow(title: "Profile", subtitle: "Name", trailingText: "Open")
                }
                DazzUIMobile.Button("Continue") {}
                DazzUIMobile.Flow {
                  DazzUIMobile.FilterChip("Inbox", isSelected: true) {}
                  DazzUIMobile.FilterChip("Archive", isSelected: false) {}
                }
                DazzUIMobile.TextArea("Notes", text: .constant("Hello"))
              }
            }
            .mobileTheme(family, isDark: dark, variant: variant, iconPack: .phosphor)
          }
          let material = try XCTUnwrap(compose.render().root?.nodes(ComposeKindID.theme).first)
          let palette = MaterialPalette.resolve(family, dark: dark, variant: variant)
          let colors = palette.surfaces
          let accent = palette.accent
          XCTAssertEqual(material.prop(ComposePropID.useSystemTypography), .bool(true))
          XCTAssertEqual(material.prop(ComposePropID.primary), .color(accent.primary))
          XCTAssertEqual(material.prop(ComposePropID.onPrimary), .color(accent.onPrimary))
          XCTAssertEqual(material.prop(ComposePropID.primaryContainer), .color(accent.primaryContainer))
          XCTAssertEqual(material.prop(ComposePropID.secondaryContainer), .color(colors.secondaryContainer))
          XCTAssertEqual(material.prop(ComposePropID.onSecondaryContainer), .color(colors.onSecondaryContainer))
          XCTAssertEqual(material.prop(ComposePropID.background), .color(colors.page(dark: dark)))
          XCTAssertEqual(material.prop(ComposePropID.surface), .color(colors.row(dark: dark)))
          XCTAssertEqual(material.prop(ComposePropID.surfaceContainer), .color(colors.surfaceContainer))
          XCTAssertEqual(material.prop(ComposePropID.surfaceContainerHighest), .color(colors.surfaceContainerHighest))
          XCTAssertTrue(material.nodes(ComposeKindID.card).isEmpty)
          XCTAssertEqual(material.prop(ComposePropID.tertiary), .color(accent.tertiary))
          XCTAssertEqual(material.prop(ComposePropID.error), .color(accent.error))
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
        }
      }
    }
  }

  func testListRestorationAndDatePresentation() throws {
    let compose = ComposeSession {
      DazzUIMobile.List(scrollKey: "orders") {
        DazzUIMobile.DatePicker("Ship", isoDate: .constant("2028-02-29"), compact: true)
        DazzUIMobile.DatePicker("Inline", isoDate: .constant("2028-02-29"))
      }
    }
    let android = try XCTUnwrap(compose.render().root)
    XCTAssertEqual(android.prop(ComposePropID.scrollKey), .string("orders"))
    let expected: [NativeValue?] = [.string("Ship: 2028-02-29"), nil]
    XCTAssertEqual(android.nodes(ComposeKindID.datePicker).map { $0.prop(ComposePropID.dialogLabel) }, expected)
  }

  func testFilteredSelectionAndDisabledDate() throws {
    var selected: [Int] = []
    var dates: [String] = []
    let selectBinding = DazzUIMobile.Binding<Int>(get: { 9 }, set: { selected.append($0) })
    let emptyBinding = DazzUIMobile.Binding<Int>(get: { -1 }, set: { selected.append($0) })
    let dateBinding = DazzUIMobile.Binding<String>(get: { "2028-02-29" }, set: { dates.append($0) })

    let compose = ComposeSession {
      DazzUIMobile.VStack(alignment: .leading, spacing: 8) {
        DazzUIMobile.SegmentedPicker(options: ["One", "Two"], selection: selectBinding)
        DazzUIMobile.Select("Empty", options: [], selection: emptyBinding)
        DazzUIMobile.DatePicker("Date", isoDate: dateBinding).disabled(true)
      }
    }
    let android = try XCTUnwrap(compose.render().root)
    let segments = android.nodes(ComposeKindID.segmentedButton)
    XCTAssertEqual(segments.map { $0.prop(ComposePropID.selected) }, [.bool(false), .bool(true)])
    try XCTUnwrap(segments.last).send(ComposePropID.onClick, nil, to: compose)
    try XCTUnwrap(segments.first).send(ComposePropID.onClick, nil, to: compose)
    XCTAssertEqual(selected, [0])

    let menu = try XCTUnwrap(android.nodes(ComposeKindID.dropdownMenu).first)
    XCTAssertEqual(menu.prop(ComposePropID.expanded), .bool(false))
    XCTAssertEqual(menu.nodes(ComposeKindID.button).first?.prop(ComposePropID.enabled), .bool(false))

    let picker = try XCTUnwrap(android.nodes(ComposeKindID.datePicker).first)
    XCTAssertEqual(picker.prop(ComposePropID.enabled), .bool(false))
    try picker.send(ComposePropID.onDateSelected, .double(0), to: compose)
    XCTAssertTrue(dates.isEmpty)
  }

  func testToggleAndEditorCallbacks() throws {
    var events: [String] = []
    let toggleBinding = DazzUIMobile.Binding<Bool>(get: { false }, set: { events.append(String($0)) })
    let textBinding = DazzUIMobile.Binding<String>(get: { "原文" }, set: { events.append($0) })

    let compose = ComposeSession {
      DazzUIMobile.VStack(alignment: .leading, spacing: 8) {
        DazzUIMobile.Toggle("Sync", isOn: toggleBinding)
        DazzUIMobile.TextInput("Name", text: textBinding, submitAction: .done) { events.append("submit") }
      }
    }
    let android = try XCTUnwrap(compose.render().root)
    let toggle = try XCTUnwrap(android.nodes(ComposeKindID.switch).first)
    XCTAssertEqual(toggle.prop(ComposePropID.checked), .bool(false))
    try toggle.send(ComposePropID.onCheckedChange, .bool(true), to: compose)

    let editor = try XCTUnwrap(android.nodes(ComposeKindID.outlinedTextField).first)
    XCTAssertEqual(editor.prop(ComposePropID.value), .string("原文"))
    try editor.send(ComposePropID.onValueChange, .string("更新"), to: compose)
    try editor.send(ComposePropID.onSubmit, .string("更新"), to: compose)
    XCTAssertEqual(events, ["true", "更新", "submit"])
  }

  func testMultilineEditorAndFlow() throws {
    var events: [String] = []
    let textBinding = DazzUIMobile.Binding<String>(get: { "一\n二" }, set: { events.append($0) })

    let compose = ComposeSession {
      DazzUIMobile.VStack {
        DazzUIMobile.TextArea("Notes", text: textBinding) { events.append(String($0)) }
        DazzUIMobile.Flow(horizontalSpacing: 7, verticalSpacing: 5) {
          DazzUIMobile.FilterChip("A", isSelected: false) {}
          DazzUIMobile.FilterChip("B", isSelected: true) {}
        }
      }
    }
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
  }

  func testDisabledEditorsIgnoreLateEvents() throws {
    let compose = ComposeSession {
      DazzUIMobile.VStack(alignment: .leading, spacing: 8) {
        DazzUIMobile.TextInput(
          "Title",
          text: DazzUIMobile.Binding(get: { "标题" }, set: { _ in XCTFail("Disabled edit") }),
          submitAction: .done,
          onSubmit: { XCTFail("Disabled submit") }
        )
        DazzUIMobile.TextArea(
          "Notes",
          text: DazzUIMobile.Binding(get: { "" }, set: { _ in XCTFail("Disabled multiline edit") })
        )
        DazzUIMobile.SearchField(
          text: DazzUIMobile.Binding(get: { "保留" }, set: { _ in XCTFail("Disabled search") }),
          placeholder: "",
          onSubmit: { _ in XCTFail("Disabled submit") }
        )
      }
      .disabled(true)
    }
    let android = try XCTUnwrap(compose.render().root)
    let editor = try XCTUnwrap(android.nodes(ComposeKindID.outlinedTextField).first)
    let search = try XCTUnwrap(android.nodes(ComposeKindID.searchBar).first)
    XCTAssertNil(editor.prop(ComposePropID.onSubmit))
    XCTAssertNil(search.prop(ComposePropID.onSearch))
    let notes = try XCTUnwrap(android.nodes(ComposeKindID.textField).first)
    try notes.send(ComposePropID.onValueChange, .string("迟到"), to: compose)
    try editor.send(ComposePropID.onValueChange, .string("迟到"), to: compose)
    try search.send(ComposePropID.onQueryChange, .string(""), to: compose)
  }

  func testNativeRGBChannelWriteBack() throws {
    var changes: [UInt32] = []
    let colorBinding = DazzUIMobile.Binding<UInt32>(get: { 0xFF102030 }, set: { changes.append($0) })
    let compose = ComposeSession {
      DazzUIMobile.ColorPicker("Sample", selection: colorBinding)
    }
    let sliders = try XCTUnwrap(compose.render().root?.nodes(ComposeKindID.slider))
    XCTAssertEqual(sliders.count, 3)
    try XCTUnwrap(sliders.first).send(ComposePropID.onValueChange, .double(255), to: compose)
    XCTAssertEqual(changes, [0xFFFF2030])
  }

  func testSliderIntervalsAndWriteBack() throws {
    var values: [Double] = []
    let valueBinding = DazzUIMobile.Binding<Double>(get: { 0 }, set: { values.append($0) })
    let compose = ComposeSession {
      DazzUIMobile.Slider(value: valueBinding, in: 0...100, step: 25)
    }
    let android = try XCTUnwrap(compose.render().root?.nodes(ComposeKindID.slider).first)
    XCTAssertEqual(android.prop(ComposePropID.steps), .int(3))
    try android.send(ComposePropID.onValueChange, .double(25.000001), to: compose)
    XCTAssertEqual(values, [25])
  }

  func testAndroidNavigationBarUsesItsOwnSurface() throws {
    for family in ThemeFamily.drawn {
      for dark in [false, true] {
        for variant in ThemeVariant.allCases {
          let session = ComposeSession {
            DazzUIMobile.Tabs(selection: .constant(0)) {
              DazzUIMobile.Tab(id: "catalog", title: "Catalog", icon: .grid) {
                DazzUIMobile.Text("Catalog")
              }
            }.mobileTheme(family, isDark: dark, variant: variant)
          }
          defer { session.close() }
          let root = try XCTUnwrap(session.render().root)
          let theme = try XCTUnwrap(root.nodes(ComposeKindID.theme).first)
          let bar = try XCTUnwrap(root.nodes(ComposeKindID.navigationBar).first)
          let color = try XCTUnwrap(bar.prop(ComposePropID.containerColor))
          let expected = dark ? ComposePropID.surfaceContainer : ComposePropID.surfaceContainerHigh
          XCTAssertEqual(color, theme.prop(expected))
          XCTAssertNotEqual(color, theme.prop(ComposePropID.background))
          XCTAssertNotEqual(color, theme.prop(ComposePropID.secondaryContainer))
        }
      }
    }
  }

  func testAndroidSystemColorsFollowTheHostAndRespectManualChoice() throws {
    func snapshot(dark: Bool, base: UInt32) -> ComposeSystemTheme {
      func roles(_ start: UInt32) -> String {
        ComposeSystemTheme.Role.allCases.enumerated().map { index, role in
          role.rawValue + "=" + String(start + UInt32(index), radix: 16)
        }.joined(separator: ",")
      }
      return ComposeSystemTheme(isDark: dark, light: roles(base), dark: roles(base + 0x100))
    }

    let session = makeComposeSession()
    defer { session.close() }
    func theme() throws -> NativeNode {
      _ = try XCTUnwrap(session.renderIfNeeded())
      return try XCTUnwrap(session.currentRoot?.nodes(ComposeKindID.theme).first)
    }
    let first = snapshot(dark: false, base: 0xFF00_1000)
    session.updateSystemTheme(first)
    let light = try theme()
    XCTAssertTrue(light.contains("System · Light"))
    XCTAssertEqual(light.prop(ComposePropID.primary), .color(try XCTUnwrap(first.light)[.primary]))
    XCTAssertEqual(light.prop(ComposePropID.background), .color(try XCTUnwrap(first.light)[.surfaceContainer]))
    let second = snapshot(dark: true, base: 0xFF00_2000)
    session.updateSystemTheme(second)
    let dark = try theme()
    let colors = try XCTUnwrap(second.dark)
    XCTAssertTrue(dark.contains("System · Dark"))
    XCTAssertEqual(dark.prop(ComposePropID.primary), .color(colors[.primary]))
    XCTAssertEqual(dark.prop(ComposePropID.background), .color(colors[.surface]))
    XCTAssertEqual(dark.prop(ComposePropID.surface), .color(colors[.surfaceContainerHigh]))
    let bar = try XCTUnwrap(dark.nodes(ComposeKindID.navigationBar).first)
    XCTAssertEqual(bar.prop(ComposePropID.containerColor), .color(colors[.surfaceContainer]))

    ComposeSystemTheme.$current.withValue(second) {
      var state = UnifiedGalleryState()
      state.setFamily(.lime)
      XCTAssertFalse(state.useSystemColors)
      XCTAssertTrue(state.isDark)
      state.setAppearance(.light)
      state.setSystemColors(true)
      XCTAssertFalse(state.isDark)
      XCTAssertTrue(state.useSystemColors)
    }
  }

  func testSystemColorsKeepMinimalSurfacesAndFallBackWithoutDynamicRoles() throws {
    let session = ComposeSession {
      DazzUIMobile.Text("Preview").mobileTheme(.ember, isDark: true, variant: .minimal, useSystemColors: true)
    }
    defer { session.close() }
    session.updateSystemTheme(ComposeSystemTheme(isDark: false, light: "", dark: ""))
    let fallback = try XCTUnwrap(session.render().root)
    XCTAssertEqual(fallback.prop(ComposePropID.primary), .color(MaterialPalette.emberDark.accent.primary))
    let light = ComposeSystemTheme.Role.allCases.map { $0.rawValue + "=ff112233" }.joined(separator: ",")
    let dark = ComposeSystemTheme.Role.allCases.map { $0.rawValue + "=ff8899aa" }.joined(separator: ",")
    session.updateSystemTheme(ComposeSystemTheme(isDark: false, light: light, dark: dark))
    _ = try XCTUnwrap(session.renderIfNeeded())
    let minimal = try XCTUnwrap(session.currentRoot)
    XCTAssertEqual(minimal.prop(ComposePropID.primary), .color(0xFF88_99AA))
    XCTAssertEqual(minimal.prop(ComposePropID.background), .color(MaterialPalette.neutralDark.surface))
  }

  func testAndroidGalleryOmitsVariantControlsWithoutHidingFamilies() throws {
    let session = makeComposeSession()
    defer { session.close() }
    let catalog = try XCTUnwrap(session.render().root)
    XCTAssertTrue(catalog.contains("Lime · Light"))
    let tabs = catalog.nodes(ComposeKindID.navigationBarItem)
    let themes = try XCTUnwrap(tabs.first { $0.contains("Themes") })
    try themes.send(ComposePropID.onClick, nil, to: session)
    _ = session.render()
    let picker = try XCTUnwrap(session.currentRoot)
    XCTAssertTrue(picker.contains("Color Schemes"))
    for family in ThemeFamily.drawn {
      XCTAssertTrue(picker.contains(family.displayName))
    }
    for label in ["Variant", "Tinted", "Minimal", "Use system colors"] {
      XCTAssertFalse(picker.contains(label))
    }
  }

  func testQRCodeUsesHighContrastVectorAndThemedBorder() throws {
    let payload = "https://dazzdrop.local/pair?token=demo-123&name=Pixel"
    for dark in [false, true] {
      let qr = DazzUIMobile.QRCode(payload, size: 196, errorCorrection: .quartile, quietZone: 4)
      let glyph = try XCTUnwrap(qr.vectorGlyph)
      let session = ComposeSession {
        DazzUIMobile.QRCode(payload, size: 196, errorCorrection: .quartile, quietZone: 4)
          .mobileTheme(.cobalt, isDark: dark)
      }
      defer { session.close() }
      let root = try XCTUnwrap(session.render().root)
      let box = try XCTUnwrap(root.nodes(ComposeKindID.box).first)
      let bg = box.modifiers.first { $0.modifierId == ComposeModifierID.background }
      let border = box.modifiers.first { $0.modifierId == ComposeModifierID.border }
      XCTAssertEqual(bg?.args, [.color(0xFFFF_FFFF)])
      XCTAssertEqual(border?.args.first, .double(1))
      let expectedBorder = MaterialPalette.resolve(.cobalt, dark: dark, variant: .tinted).surfaces.outlineVariant
      XCTAssertEqual(border?.args.dropFirst().first, .color(expectedBorder))
      let vector = try XCTUnwrap(box.nodes(ComposeKindID.vectorIcon).first)
      XCTAssertEqual(vector.prop(ComposePropID.size), .double(196))
      XCTAssertEqual(vector.prop(ComposePropID.contentDescription), .string(payload))
      guard case .vector(let wire)? = vector.prop(ComposePropID.vectorPayload) else {
        return XCTFail("Expected vector payload")
      }
      XCTAssertEqual(wire.viewBoxWidth, glyph.viewBox)
      XCTAssertEqual(wire.viewBoxHeight, glyph.viewBox)
      XCTAssertEqual(wire.layers.first?.svgPath, glyph.svgPath)
      XCTAssertEqual(wire.layers.first?.fillColor, 0xFF00_0000)
      XCTAssertEqual(wire.layers.first?.fillCurrentContent, false)
    }

    let empty = ComposeSession { DazzUIMobile.QRCode("", size: 120) }
    defer { empty.close() }
    let emptyRoot = try XCTUnwrap(empty.render().root)
    XCTAssertTrue(emptyRoot.nodes(ComposeKindID.vectorIcon).isEmpty)
    let emptyBox = try XCTUnwrap(emptyRoot.nodes(ComposeKindID.box).first)
    let emptyBg = emptyBox.modifiers.first { $0.modifierId == ComposeModifierID.background }
    XCTAssertNotEqual(emptyBg?.args, [.color(0xFFFF_FFFF)])
  }

  func testAndroidGalleryEntryNavigationAndControls() throws {
    try exerciseGallery(
      makeComposeSession(),
      row: ComposeKindID.listItem,
      click: ComposeModifierID.clickable,
      navigation: ComposeKindID.topAppBar,
      back: ComposePropID.onBack,
      menu: ComposeKindID.actionMenu,
      select: ComposePropID.onSelect,
      button: ComposeKindID.button,
      disclosure: ComposeKindID.row,
      tabItem: ComposeKindID.navigationBarItem,
      tabClick: ComposePropID.onClick
    )
  }

  func testAvatarInitialsIconAndBadgeOverlay() throws {
    let session = ComposeSession {
      DazzUIMobile.VStack {
        DazzUIMobile.Avatar(
          name: "Alice Chen",
          size: .large,
          shape: .circle,
          tone: .accent,
          badge: AvatarBadge(icon: .check, tone: .success, accessibilityLabel: "Trusted")
        )
        DazzUIMobile.Avatar(
          name: "Office Node",
          icon: .grid,
          size: .small,
          shape: .rounded,
          tone: .warning,
          badge: AvatarBadge(tone: .danger)
        )
      }.mobileTheme(.cobalt, isDark: false)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.contains("AC"))
    let icons = root.nodes(ComposeKindID.vectorIcon)
    XCTAssertEqual(icons.count, 2)
    XCTAssertEqual(icons.first?.prop(ComposePropID.contentDescription), .string("Trusted"))
    XCTAssertEqual(icons.last?.prop(ComposePropID.contentDescription), .string("Office Node"))
    let bordered = root.nodes(ComposeKindID.box).filter { box in
      box.modifiers.contains { $0.modifierId == ComposeModifierID.border }
    }
    XCTAssertEqual(bordered.count, 2)
    let clips = root.nodes(ComposeKindID.box).compactMap { box -> Double? in
      guard let op = box.modifiers.first(where: { $0.modifierId == ComposeModifierID.clipRounded }),
            case .double(let radius) = op.args.first else { return nil }
      return radius
    }
    XCTAssertTrue(clips.contains(28))
    XCTAssertTrue(clips.contains(8))
  }

  func testIconButtonVariantsAndUnreadBadge() throws {
    var taps = 0
    let session = ComposeSession {
      DazzUIMobile.HStack {
        DazzUIMobile.IconButton(.bell, accessibilityLabel: "Alerts", variant: .borderless, tone: .neutral, badgeCount: 120) {
          taps += 1
        }
        DazzUIMobile.IconButton(.sync, accessibilityLabel: "Sync", variant: .tinted, tone: .info, badgeCount: 0) {}
        DazzUIMobile.IconButton(.check, accessibilityLabel: "Approve", variant: .circular, tone: .success) {}
        DazzUIMobile.IconButton(.close, accessibilityLabel: "Close", variant: .circular, tone: .neutral) {}
          .disabled(true)
      }.mobileTheme(.lime, isDark: false)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let buttons = root.nodes(ComposeKindID.iconButton)
    XCTAssertEqual(buttons.count, 4)
    XCTAssertEqual(buttons[0].prop(ComposePropID.variant), .enumCode(SwiftCompose.IconButtonVariant.standard.rawValue))
    XCTAssertEqual(buttons[1].prop(ComposePropID.variant), .enumCode(SwiftCompose.IconButtonVariant.tonal.rawValue))
    XCTAssertEqual(buttons[2].prop(ComposePropID.variant), .enumCode(SwiftCompose.IconButtonVariant.filled.rawValue))
    XCTAssertEqual(buttons[3].prop(ComposePropID.variant), .enumCode(SwiftCompose.IconButtonVariant.outlined.rawValue))
    XCTAssertEqual(buttons[3].prop(ComposePropID.enabled), .bool(false))
    let badges = root.nodes(ComposeKindID.badge)
    XCTAssertEqual(badges.count, 1)
    XCTAssertEqual(badges.first?.prop(ComposePropID.text), .string("99+"))
    try buttons[0].send(ComposePropID.onClick, nil, to: session)
    XCTAssertEqual(taps, 1)
  }

  func testBadgeVariantsAndLeadingIcon() throws {
    let session = ComposeSession {
      DazzUIMobile.HStack {
        DazzUIMobile.Badge("Tinted", tone: .accent, variant: .tinted)
        DazzUIMobile.Badge("Filled", tone: .success, variant: .filled)
        DazzUIMobile.Badge("Outlined", tone: .warning, variant: .outlined)
        DazzUIMobile.Badge("Trusted", tone: .success, icon: .check, variant: .tinted)
      }.mobileTheme(.cobalt, isDark: false)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let nativeBadges = root.nodes(ComposeKindID.badge)
    XCTAssertEqual(nativeBadges.count, 2)
    XCTAssertEqual(nativeBadges[0].prop(ComposePropID.text), .string("Tinted"))
    XCTAssertEqual(nativeBadges[1].prop(ComposePropID.text), .string("Filled"))
    XCTAssertNotEqual(
      nativeBadges[0].prop(ComposePropID.containerColor),
      nativeBadges[1].prop(ComposePropID.containerColor)
    )
    let outlined = root.nodes(ComposeKindID.row).last { $0.contains("Outlined") }
    XCTAssertNotNil(outlined?.modifiers.first { $0.modifierId == ComposeModifierID.border })
    XCTAssertFalse(outlined?.modifiers.contains { $0.modifierId == ComposeModifierID.background } ?? true)
    let withIcon = try XCTUnwrap(root.nodes(ComposeKindID.row).last { $0.contains("Trusted") })
    XCTAssertEqual(withIcon.nodes(ComposeKindID.vectorIcon).count, 1)
  }

  func testButtonFullWidthAndShapeOptions() throws {
    let session = ComposeSession {
      DazzUIMobile.VStack {
        DazzUIMobile.Button("Capsule CTA") {}
          .mobileButtonStyle(.filled, fullWidth: true, shape: .capsule)
        DazzUIMobile.Button("Rounded") {}
          .mobileButtonStyle(.tonal, fullWidth: false, shape: .rounded)
      }
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let buttons = root.nodes(ComposeKindID.button)
    XCTAssertEqual(buttons.count, 2)
    XCTAssertTrue(buttons[0].modifiers.contains { $0.modifierId == ComposeModifierID.fillMaxWidth })
    XCTAssertEqual(
      buttons[0].modifiers.first { $0.modifierId == ComposeModifierID.clipRounded }?.args.first,
      .double(999)
    )
    XCTAssertFalse(buttons[1].modifiers.contains { $0.modifierId == ComposeModifierID.fillMaxWidth })
    XCTAssertEqual(
      buttons[1].modifiers.first { $0.modifierId == ComposeModifierID.clipRounded }?.args.first,
      .double(12)
    )
  }

  func testCardTintedVariantAndZeroPadding() throws {
    let session = ComposeSession {
      DazzUIMobile.VStack {
        DazzUIMobile.Card(variant: .tinted, tint: .warning) {
          DazzUIMobile.Text("Warning")
        }
        DazzUIMobile.Card(variant: .tinted, tint: .success, padding: .none, selected: true) {
          DazzUIMobile.Text("Banner")
        }
      }.mobileTheme(.cobalt, isDark: false, variant: .tinted)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let cards = root.nodes(ComposeKindID.card)
    XCTAssertEqual(cards.count, 2)
    let context = ComposeRenderContext(family: .cobalt, isDark: false, variant: .tinted)

    XCTAssertEqual(cards[0].prop(ComposePropID.variant), .enumCode(SwiftCompose.CardVariant.outlined.rawValue))
    let firstColumn = try XCTUnwrap(cards[0].children.first)
    let warnColors = context.tintedCardColors(for: .warning)
    XCTAssertEqual(
      firstColumn.modifiers.first { $0.modifierId == ComposeModifierID.background }?.args,
      [.color(warnColors.surface)]
    )
    XCTAssertEqual(
      firstColumn.modifiers.first { $0.modifierId == ComposeModifierID.border }?.args,
      [.double(1), .color(warnColors.hairline), .double(12)]
    )
    XCTAssertTrue(firstColumn.modifiers.contains { $0.modifierId == ComposeModifierID.paddingAll })

    let secondColumn = try XCTUnwrap(cards[1].children.first)
    let successColors = context.tintedCardColors(for: .success)
    XCTAssertEqual(
      secondColumn.modifiers.first { $0.modifierId == ComposeModifierID.border }?.args,
      [.double(2), .color(successColors.ink), .double(12)]
    )
    XCTAssertFalse(secondColumn.modifiers.contains { $0.modifierId == ComposeModifierID.paddingAll })
  }

  func testListRowCustomLeadingAndTrailingSlots() throws {
    let session = ComposeSession {
      DazzUIMobile.VStack {
        DazzUIMobile.ListRow(
          title: "Interop",
          subtitle: "TLS 1.3",
          leading: { DazzUIMobile.Badge("P2P", tone: .info) },
          trailing: { DazzUIMobile.ActionMenu("More", items: ["Reset"]) { _ in } }
        )
        DazzUIMobile.ListRow(
          title: "Trusted",
          trailingText: "On",
          leading: { DazzUIMobile.Badge("OK", tone: .success) }
        )
      }
    }
    defer { session.close() }
    let items = try XCTUnwrap(session.render().root).nodes(ComposeKindID.listItem)
    XCTAssertEqual(items.count, 2)
    let firstLeading = items[0].slots.first { $0.slotId == ComposeSlotID.leadingContent }
    let firstTrailing = items[0].slots.first { $0.slotId == ComposeSlotID.trailingContent }
    XCTAssertEqual(firstLeading?.children.first?.kindId, ComposeKindID.badge)
    XCTAssertEqual(firstTrailing?.children.first?.kindId, ComposeKindID.actionMenu)
    let secondLeading = items[1].slots.first { $0.slotId == ComposeSlotID.leadingContent }
    let secondTrailing = items[1].slots.first { $0.slotId == ComposeSlotID.trailingContent }
    XCTAssertEqual(secondLeading?.children.first?.kindId, ComposeKindID.badge)
    XCTAssertTrue(secondTrailing?.children.first?.contains("On") == true)
  }

  func testRadioGroupSubtitlesAndPerOptionDisabled() throws {
    var selected = 0
    let session = ComposeSession {
      DazzUIMobile.RadioGroup(
        "Visibility",
        items: [
          RadioOption("Contacts", subtitle: "Trusted peers"),
          RadioOption("Everyone", subtitle: "Nearby devices"),
          RadioOption("Legacy", subtitle: "Unavailable", isDisabled: true),
        ],
        selection: Binding(get: { selected }, set: { selected = $0 })
      )
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.contains("Trusted peers"))
    XCTAssertTrue(root.contains("Unavailable"))
    let radios = root.nodes(ComposeKindID.radioButton)
    XCTAssertEqual(radios.count, 3)
    XCTAssertEqual(radios[0].prop(ComposePropID.enabled), .bool(true))
    XCTAssertEqual(radios[2].prop(ComposePropID.enabled), .bool(false))
    let rows = root.nodes(ComposeKindID.row)
    XCTAssertFalse(rows[2].modifiers.contains { $0.modifierId == ComposeModifierID.clickable })
    try radios[2].send(ComposePropID.onClick, nil, to: session)
    XCTAssertEqual(selected, 0)
    try radios[1].send(ComposePropID.onClick, nil, to: session)
    XCTAssertEqual(selected, 1)
  }

  func testProgressIndicatorCustomCircularSizingAndCenter() throws {
    let session = ComposeSession {
      DazzUIMobile.VStack {
        DazzUIMobile.ProgressIndicator("Transfer", value: 0.65, tone: .accent, size: 80, lineWidth: 6)
        DazzUIMobile.ProgressIndicator(value: 0.4, tone: .success, size: 78, lineWidth: 5) {
          DazzUIMobile.Text("Avatar")
        }
        DazzUIMobile.ProgressIndicator("Connecting", value: nil, tone: .info, size: 64, lineWidth: 4)
        DazzUIMobile.ProgressIndicator("Default", value: 0.3, style: .circular)
      }
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let rings = root.nodes(ComposeKindID.circularProgressIndicator)
    XCTAssertEqual(rings.count, 4)
    XCTAssertEqual(rings[0].prop(ComposePropID.strokeWidth), .double(6))
    XCTAssertEqual(rings[0].modifiers.first { $0.modifierId == ComposeModifierID.width }?.args, [.double(80)])
    XCTAssertEqual(rings[0].modifiers.first { $0.modifierId == ComposeModifierID.height }?.args, [.double(80)])
    XCTAssertNotNil(rings[0].prop(ComposePropID.trackColor))
    XCTAssertEqual(rings[2].prop(ComposePropID.strokeWidth), .double(4))
    XCTAssertNil(rings[2].prop(ComposePropID.progress))
    XCTAssertNil(rings[3].prop(ComposePropID.strokeWidth))
    let box = try XCTUnwrap(root.nodes(ComposeKindID.box).first { $0.contains("Avatar") })
    XCTAssertEqual(box.prop(ComposePropID.contentAlignment), .enumCode(SwiftCompose.BoxAlignment.center.rawValue))
    XCTAssertEqual(box.modifiers.first { $0.modifierId == ComposeModifierID.width }?.args, [.double(78)])
  }

  func testComposeMultiLevelTabsBadgesAndToolbarActions() throws {
    var events: [String] = []
    struct StackedTabsProbe: DazzUIMobile.View {
      let record: (String) -> Void
      @DazzUIMobile.State private var path = ["settings", "interop"]

      var body: some DazzUIMobile.View {
        let destinations: [TabDestination] = path.enumerated().map { idx, step in
          if step == "settings" {
            return TabDestination(
              id: "settings",
              title: "Settings",
              onBack: {
                record("back:settings")
                path.removeLast()
              },
              trailing: {
                DazzUIMobile.Button("Reset") { record("action:reset") }
              }
            ) {
              DazzUIMobile.Text("Settings Root")
            }
          }
          return TabDestination(
            id: "interop-\(idx)",
            title: "Interop Protocol",
            onBack: {
              record("back:interop")
              path.removeLast()
            }
          ) {
            DazzUIMobile.Text("Interop Body")
          }
        }
        return DazzUIMobile.Tabs(selection: .constant(0)) {
          DazzUIMobile.Tab(
            id: "receive",
            title: "Receive",
            icon: .list,
            destinations: destinations,
            badge: .count(120),
            trailing: {
              DazzUIMobile.Button("Scan") { record("action:scan") }
            }
          ) {
            DazzUIMobile.Text("Receive Root")
          }
          DazzUIMobile.Tab(
            id: "activity",
            title: "Activity",
            icon: .bell,
            badge: .dot
          ) {
            DazzUIMobile.Text("Activity")
          }
          DazzUIMobile.Tab(
            id: "empty",
            title: "Empty",
            icon: .tag,
            badge: .count(0)
          ) {
            DazzUIMobile.Text("Empty")
          }
        }
      }
    }
    let session = ComposeSession {
      StackedTabsProbe { events.append($0) }
    }
    defer { session.close() }

    let host = NativeHeadlessHost(hostSchema: session.schema)
    func update() throws -> NativeNode {
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      XCTAssertEqual(host.root, session.currentRoot)
      return try XCTUnwrap(host.root)
    }

    let level2 = try update()
    let badges = level2.nodes(ComposeKindID.badge)
    XCTAssertEqual(badges.count, 2)
    XCTAssertEqual(badges[0].prop(ComposePropID.text), .string("99+"))
    XCTAssertNil(badges[1].prop(ComposePropID.text))

    let bar2 = try XCTUnwrap(level2.nodes(ComposeKindID.topAppBar).first)
    XCTAssertTrue(bar2.contains("Interop Protocol"))
    XCTAssertEqual(bar2.prop(ComposePropID.showBack), .bool(true))
    XCTAssertFalse(bar2.slots.contains { $0.slotId == ComposeSlotID.actions })

    try bar2.send(ComposePropID.onBack, nil, to: session)
    let level1 = try update()
    let bar1 = try XCTUnwrap(level1.nodes(ComposeKindID.topAppBar).first)
    XCTAssertTrue(bar1.contains("Settings"))
    XCTAssertEqual(bar1.prop(ComposePropID.showBack), .bool(true))
    let resetAction = try XCTUnwrap(bar1.slots.first { $0.slotId == ComposeSlotID.actions }?.children.first)
    try resetAction.send(ComposePropID.onClick, nil, to: session)

    try bar1.send(ComposePropID.onBack, nil, to: session)
    let root = try update()
    let bar0 = try XCTUnwrap(root.nodes(ComposeKindID.topAppBar).first)
    XCTAssertTrue(bar0.contains("Receive"))
    XCTAssertEqual(bar0.prop(ComposePropID.showBack), .bool(false))
    let scanAction = try XCTUnwrap(bar0.slots.first { $0.slotId == ComposeSlotID.actions }?.children.first)
    try scanAction.send(ComposePropID.onClick, nil, to: session)

    XCTAssertEqual(events, ["back:interop", "action:reset", "back:settings", "action:scan"])
  }

  func testComposeNavigationPageTrailingAndEnhancedSheet() throws {
    var events: [String] = []
    let pageSession = ComposeSession {
      DazzUIMobile.NavigationPage(
        title: "Inbox",
        trailing: {
          DazzUIMobile.Button("Refresh") { events.append("refresh") }
        }
      ) {
        DazzUIMobile.Text("Body")
      }
    }
    defer { pageSession.close() }
    let pageRoot = try XCTUnwrap(pageSession.render().root)
    let bar = try XCTUnwrap(pageRoot.nodes(ComposeKindID.topAppBar).first)
    let action = try XCTUnwrap(bar.slots.first { $0.slotId == ComposeSlotID.actions }?.children.first)
    try action.send(ComposePropID.onClick, nil, to: pageSession)
    XCTAssertEqual(events, ["refresh"])

    let sheetSession = ComposeSession {
      DazzUIMobile.Text("Host")
        .mobileSheet(
          isPresented: .constant(true),
          title: "Verify Key",
          detents: [.medium, .large],
          isDismissDisabled: true,
          scrollable: false,
          closeAction: SheetAction("Close") { events.append("close") },
          confirmAction: SheetAction("Trust", isEnabled: false) { events.append("trust") },
          onDismiss: { events.append("dismiss") }
        ) {
          DazzUIMobile.List {
            DazzUIMobile.ListRow(title: "Peer Fingerprint")
          }
        }
    }
    defer { sheetSession.close() }
    let sheetRoot = try XCTUnwrap(sheetSession.render().root)
    let sheet = try XCTUnwrap(sheetRoot.nodes(ComposeKindID.modalBottomSheet).first)
    XCTAssertFalse(sheet.children.contains { $0.kindId == ComposeKindID.column })
    XCTAssertTrue(sheet.children.contains { $0.kindId == ComposeKindID.lazyColumn })
    try sheet.send(ComposePropID.onDismiss, nil, to: sheetSession)
    let buttons = sheet.nodes(ComposeKindID.button)
    XCTAssertEqual(buttons.count, 2)
    XCTAssertEqual(buttons[0].prop(ComposePropID.enabled), .bool(true))
    XCTAssertEqual(buttons[1].prop(ComposePropID.enabled), .bool(false))
    try buttons[1].send(ComposePropID.onClick, nil, to: sheetSession)
    try buttons[0].send(ComposePropID.onClick, nil, to: sheetSession)
    XCTAssertEqual(events, ["refresh", "close"])
  }

  func testComposeMultiLevelDestinationToastOverrideAndInheritance() throws {
    struct StackedToastProbe: DazzUIMobile.View {
      @DazzUIMobile.State private var depth = 2

      var body: some DazzUIMobile.View {
        var destinations: [TabDestination] = []
        if depth >= 1 {
          destinations.append(
            TabDestination(
              id: "override",
              title: "Override",
              toastMessage: "OK",
              toastRevision: 2,
              onBack: { depth = 0 }
            ) {
              DazzUIMobile.Text("Level 1")
            }
          )
        }
        if depth >= 2 {
          destinations.append(
            TabDestination(
              id: "inherit",
              title: "Inherit",
              onBack: { depth = 1 }
            ) {
              DazzUIMobile.Text("Level 2")
            }
          )
        }
        return DazzUIMobile.Tabs(selection: .constant(0)) {
          DazzUIMobile.Tab(
            id: "tab",
            title: "Tab",
            icon: .list,
            toastMessage: "Error",
            toastRevision: 1,
            toastTone: .danger,
            toastIcon: .danger,
            destinations: destinations
          ) {
            DazzUIMobile.Text("Root")
          }
        }
      }
    }
    let session = ComposeSession { StackedToastProbe() }
    defer { session.close() }

    let host = NativeHeadlessHost(hostSchema: session.schema)
    func update() throws -> NativeNode {
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      return try XCTUnwrap(host.root)
    }

    let level2 = try update()
    let scaffold2 = try XCTUnwrap(level2.nodes(ComposeKindID.scaffold).first)
    XCTAssertNil(scaffold2.prop(ComposePropID.snackbarMessage))
    XCTAssertTrue(scaffold2.contains("Error"))
    XCTAssertFalse(scaffold2.contains("OK"))

    let bar2 = try XCTUnwrap(level2.nodes(ComposeKindID.topAppBar).first)
    try bar2.send(ComposePropID.onBack, nil, to: session)
    let level1 = try update()
    let scaffold1 = try XCTUnwrap(level1.nodes(ComposeKindID.scaffold).first)
    XCTAssertEqual(scaffold1.prop(ComposePropID.snackbarMessage), .string("OK"))
    XCTAssertFalse(scaffold1.contains("Error"))

    let bar1 = try XCTUnwrap(level1.nodes(ComposeKindID.topAppBar).first)
    try bar1.send(ComposePropID.onBack, nil, to: session)
    let root = try update()
    let scaffold0 = try XCTUnwrap(root.nodes(ComposeKindID.scaffold).first)
    XCTAssertNil(scaffold0.prop(ComposePropID.snackbarMessage))
    XCTAssertTrue(scaffold0.contains("Error"))
  }
  #endif

  #if DAZZ_PROBE_ARKUI
  func testOutlinedDestructiveButtonUsesAlertForTextAndBorder() throws {
    let session = ArkUISession {
      DazzUIMobile.Button("Reset", role: .destructive) {}
        .mobileButtonStyle(.outlined)
    }
    defer { session.close() }
    let button = try XCTUnwrap(session.render().root)
    XCTAssertEqual(button.kindId, ArkUIKindID.button)
    let border = try XCTUnwrap(button.modifiers.first { $0.modifierId == ArkUIModifierID.border })
    let ink = try XCTUnwrap(button.prop(ArkUIPropID.fontColor))
    XCTAssertEqual(ink, border.args.last)
    XCTAssertFalse(button.modifiers.contains { $0.modifierId == ArkUIModifierID.backgroundColor })
  }

  func testStandaloneToggleStateWriteBackAndSessionIsolation() throws {
    let first = ArkUISession { ToggleProbeRoot() }
    let second = ArkUISession { ToggleProbeRoot() }

    func check(_ session: ArkUISession, expected: Bool) throws {
      _ = session.render()
      let row = try XCTUnwrap(session.currentRoot)
      XCTAssertEqual(row.children.count, 2)
      XCTAssertEqual(row.children[0].prop(ArkUIPropID.content), .string("Notifications"))
      let toggle = row.children[1]
      XCTAssertEqual(toggle.kindId, ArkUIKindID.toggle)
      XCTAssertEqual(toggle.prop(ArkUIPropID.isOn), .bool(expected))
    }

    try check(first, expected: false)
    try check(second, expected: false)
    try XCTUnwrap(first.currentRoot?.children[1]).send(ArkUIPropID.onChange, .bool(true), to: first)
    try check(first, expected: true)
    try check(first, expected: true)
    try check(second, expected: false)
    try XCTUnwrap(first.currentRoot?.children[1]).send(ArkUIPropID.onChange, .bool(false), to: first)
    try check(first, expected: false)
    try XCTUnwrap(first.currentRoot?.children[0]).sendModifier(ArkUIModifierID.onClick, to: first)
    try check(first, expected: true)
    try check(second, expected: false)

    let disabled = ArkUISession { ToggleProbeRoot().disabled(true) }
    let row = try XCTUnwrap(disabled.render().root)
    XCTAssertFalse(row.children[0].modifiers.contains { $0.modifierId == ArkUIModifierID.onClick })
    XCTAssertEqual(row.children[1].prop(ArkUIPropID.enabled), .bool(false))
    disabled.close()
    first.close()
    second.close()
  }

  func testGroupedCardFillsAndGroupDividers() throws {
    for dark in [false, true] {
      for variant in ThemeVariant.allCases {
        for family in ThemeFamily.drawn {
          let ark = ArkUISession {
            DazzUIMobile.List {
              DazzUIMobile.Section {
                DazzUIMobile.ListRow(title: "First")
                DazzUIMobile.ListRow(title: "Last")
              }
              DazzUIMobile.Card(variant: .filled) { DazzUIMobile.Text("Filled") }
              DazzUIMobile.Card(variant: .elevated) { DazzUIMobile.Text("Raised") }
              DazzUIMobile.Card(variant: .outlined) { DazzUIMobile.Text("Outlined") }
              DazzUIMobile.Card(variant: .filled, selected: true) { DazzUIMobile.Text("Selected") }
            }.mobileTheme(family, isDark: dark, variant: variant)
          }
          let root = try XCTUnwrap(ark.render().root)
          let scheme = family.arkUIColorScheme(isDark: dark, variant: variant)
          let group = try XCTUnwrap(root.nodes(ArkUIKindID.listItemGroup).first)
          XCTAssertEqual(group.children.map(\.kindId), [
            ArkUIKindID.listItem, ArkUIKindID.divider, ArkUIKindID.listItem,
          ])
          let divider = try XCTUnwrap(group.nodes(ArkUIKindID.divider).first)
          XCTAssertEqual(divider.prop(ArkUIPropID.color), .color(scheme.compDivider))
          let cards = root.nodes(ArkUIKindID.card)
          let expected: [(UInt32, Double, UInt32)] = [
            (scheme.compBackgroundTertiary, 1, scheme.compDivider),
            (scheme.backgroundFourth, 1, scheme.compDivider),
            (0, 1, scheme.compDivider),
            (scheme.compBackgroundTertiary, 2, scheme.brand),
          ]
          XCTAssertEqual(cards.count, expected.count)
          for (card, (fill, width, stroke)) in zip(cards, expected) {
            let surface = card.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }
            let border = card.modifiers.first { $0.modifierId == ArkUIModifierID.border }
            XCTAssertEqual(surface?.args, [.color(fill)])
            XCTAssertEqual(border?.args, [.double(width), .color(stroke)])
          }
        }
      }
    }
  }

  func testExplicitCardDoesNotGetAnotherGroupSurface() throws {
    let ark = ArkUISession {
      DazzUIMobile.List {
        DazzUIMobile.Section("Profile") {
          DazzUIMobile.Card {
            DazzUIMobile.Button("Edit") {}
          }
        }
      }
    }
    let group = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.listItemGroup).first)
    XCTAssertFalse(group.modifiers.contains { $0.modifierId == ArkUIModifierID.backgroundColor })
    XCTAssertEqual(group.nodes(ArkUIKindID.button).count, 1)
  }

  func testThemeGridDoesNotGetAnotherGroupSurface() throws {
    let ark = ArkUISession {
      DazzUIMobile.List {
        DazzUIMobile.Section("Themes") {
          DazzUIMobile.ColumnGrid(columns: 2, spacing: 10) {
            DazzUIMobile.Card(accent: .family(.lime)) {
              DazzUIMobile.Text("Lime")
            }
          }
        }
      }.mobileTheme(.cobalt, isDark: false)
    }
    let group = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.listItemGroup).first)
    XCTAssertEqual(group.nodes(ArkUIKindID.card).count, 1)
    XCTAssertFalse(group.modifiers.contains { $0.modifierId == ArkUIModifierID.backgroundColor })
  }

  func testChangingPalettePreservesNativeControlsAndLayout() throws {
    var harmonyContent: [NativeNode]?
    for family in ThemeFamily.allCases {
      for dark in [false, true] {
        for variant in ThemeVariant.allCases {
          let ark = ArkUISession {
            DazzUIMobile.NavigationPage(title: "Settings") {
              DazzUIMobile.List {
                DazzUIMobile.Section {
                  DazzUIMobile.ListRow(title: "Profile", subtitle: "Name", trailingText: "Open")
                }
                DazzUIMobile.Button("Continue") {}
                DazzUIMobile.Flow {
                  DazzUIMobile.FilterChip("Inbox", isSelected: true) {}
                  DazzUIMobile.FilterChip("Archive", isSelected: false) {}
                }
                DazzUIMobile.TextArea("Notes", text: .constant("Hello"))
              }
            }
            .mobileTheme(family, isDark: dark, variant: variant, iconPack: .phosphor)
          }
          let harmony = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.theme).first)
          let arkColors = family.arkUIColorScheme(isDark: dark, variant: variant)
          let page = arkColors.backgroundPrimary
          let card = arkColors.compBackgroundTertiary
          XCTAssertEqual(harmony.prop(ArkUIPropID.brand), .color(arkColors.brand))
          XCTAssertEqual(harmony.prop(ArkUIPropID.fontOnPrimary), .color(arkColors.fontOnPrimary))
          XCTAssertEqual(harmony.prop(ArkUIPropID.fontEmphasize), .color(arkColors.fontEmphasize))
          XCTAssertEqual(harmony.prop(ArkUIPropID.iconEmphasize), .color(arkColors.iconEmphasize))
          XCTAssertEqual(harmony.prop(ArkUIPropID.backgroundPrimary), .color(page))
          XCTAssertEqual(harmony.prop(ArkUIPropID.backgroundSecondary), .color(arkColors.backgroundSecondary))
          XCTAssertEqual(harmony.prop(ArkUIPropID.backgroundTertiary), .color(arkColors.compBackgroundSecondary))
          XCTAssertEqual(harmony.prop(ArkUIPropID.compBackgroundPrimary), .color(card))
          XCTAssertEqual(harmony.prop(ArkUIPropID.compBackgroundSecondary), .color(arkColors.compBackgroundSecondary))
          XCTAssertEqual(harmony.prop(ArkUIPropID.compBackgroundTertiary), .color(arkColors.compBackgroundGray))
          XCTAssertEqual(harmony.prop(ArkUIPropID.compDivider), .color(arkColors.compDivider))
          let group = try XCTUnwrap(harmony.nodes(ArkUIKindID.listItemGroup).first)
          let fill = group.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }
          XCTAssertEqual(fill?.args.first, harmony.prop(ArkUIPropID.compBackgroundPrimary))
          let border = group.modifiers.first { $0.modifierId == ArkUIModifierID.border }
          XCTAssertEqual(border?.args, [.double(1), .color(arkColors.compDivider)])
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

  func testListRestorationAndDatePresentation() throws {
    let ark = ArkUISession {
      DazzUIMobile.List(scrollKey: "orders") {
        DazzUIMobile.DatePicker("Ship", isoDate: .constant("2028-02-29"), compact: true)
        DazzUIMobile.DatePicker("Inline", isoDate: .constant("2028-02-29"))
      }
    }
    let harmony = try XCTUnwrap(ark.render().root)
    XCTAssertEqual(harmony.prop(ArkUIPropID.scrollKey), .string("orders"))
    let expected: [NativeValue?] = [.string("Ship: 2028-02-29"), nil]
    XCTAssertEqual(harmony.nodes(ArkUIKindID.datePicker).map { $0.prop(ArkUIPropID.dialogLabel) }, expected)
  }

  func testFilteredSelectionAndDisabledDate() throws {
    var selected: [Int] = []
    var dates: [String] = []
    let selectBinding = DazzUIMobile.Binding<Int>(get: { 9 }, set: { selected.append($0) })
    let emptyBinding = DazzUIMobile.Binding<Int>(get: { -1 }, set: { selected.append($0) })
    let dateBinding = DazzUIMobile.Binding<String>(get: { "2028-02-29" }, set: { dates.append($0) })

    let ark = ArkUISession {
      DazzUIMobile.VStack(alignment: .leading, spacing: 8) {
        DazzUIMobile.SegmentedPicker(options: ["One", "Two"], selection: selectBinding)
        DazzUIMobile.Select("Empty", options: [], selection: emptyBinding)
        DazzUIMobile.DatePicker("Date", isoDate: dateBinding).disabled(true)
      }
    }
    let harmony = try XCTUnwrap(ark.render().root)
    let segment = try XCTUnwrap(harmony.nodes(ArkUIKindID.segmentButton).first)
    XCTAssertEqual(segment.prop(ArkUIPropID.selectedIndex), .int(1))
    for index in [-1, 2, 1, 0] {
      try segment.send(ArkUIPropID.onSelect, .int(index), to: ark)
    }
    XCTAssertEqual(selected, [0])
    XCTAssertEqual(harmony.nodes(ArkUIKindID.select).first?.prop(ArkUIPropID.enabled), .bool(false))
    let date = try XCTUnwrap(harmony.nodes(ArkUIKindID.datePicker).first)
    XCTAssertEqual(date.prop(ArkUIPropID.enabled), .bool(false))
    XCTAssertEqual(date.prop(ArkUIPropID.epochSeconds), .double(DateCodec.epochSeconds(fromISODate: "2028-02-29")))
    try date.send(ArkUIPropID.onDateSelected, .double(0), to: ark)
    XCTAssertTrue(dates.isEmpty)
  }

  func testToggleAndEditorCallbacks() throws {
    var events: [String] = []
    let toggleBinding = DazzUIMobile.Binding<Bool>(get: { false }, set: { events.append(String($0)) })
    let textBinding = DazzUIMobile.Binding<String>(get: { "原文" }, set: { events.append($0) })

    let ark = ArkUISession {
      DazzUIMobile.VStack(alignment: .leading, spacing: 8) {
        DazzUIMobile.Toggle("Sync", isOn: toggleBinding)
        DazzUIMobile.TextInput("Name", text: textBinding, submitAction: .done) { events.append("submit") }
      }
    }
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

  func testMultilineEditorAndFlow() throws {
    var events: [String] = []
    let textBinding = DazzUIMobile.Binding<String>(get: { "一\n二" }, set: { events.append($0) })

    let ark = ArkUISession {
      DazzUIMobile.VStack {
        DazzUIMobile.TextArea("Notes", text: textBinding) { events.append(String($0)) }
        DazzUIMobile.Flow(horizontalSpacing: 7, verticalSpacing: 5) {
          DazzUIMobile.FilterChip("A", isSelected: false) {}
          DazzUIMobile.FilterChip("B", isSelected: true) {}
        }
      }
    }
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

  func testDisabledEditorsIgnoreLateEvents() throws {
    let ark = ArkUISession {
      DazzUIMobile.VStack(alignment: .leading, spacing: 8) {
        DazzUIMobile.TextInput(
          "Title",
          text: DazzUIMobile.Binding(get: { "标题" }, set: { _ in XCTFail("Disabled edit") }),
          submitAction: .done,
          onSubmit: { XCTFail("Disabled submit") }
        )
        DazzUIMobile.TextArea(
          "Notes",
          text: DazzUIMobile.Binding(get: { "" }, set: { _ in XCTFail("Disabled multiline edit") })
        )
        DazzUIMobile.SearchField(
          text: DazzUIMobile.Binding(get: { "保留" }, set: { _ in XCTFail("Disabled search") }),
          placeholder: "",
          onSubmit: { _ in XCTFail("Disabled submit") }
        )
      }
      .disabled(true)
    }
    let harmony = try XCTUnwrap(ark.render().root)
    for kind in [ArkUIKindID.textInput, ArkUIKindID.textArea, ArkUIKindID.search] {
      let field = try XCTUnwrap(harmony.nodes(kind).first)
      XCTAssertNil(field.prop(ArkUIPropID.onSubmit))
      try field.send(ArkUIPropID.onChange, .string(""), to: ark)
    }
  }

  func testNativeRGBChannelWriteBack() throws {
    var changes: [UInt32] = []
    let colorBinding = DazzUIMobile.Binding<UInt32>(get: { 0xFF102030 }, set: { changes.append($0) })
    let ark = ArkUISession {
      DazzUIMobile.ColorPicker("Sample", selection: colorBinding)
    }
    let sliders = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.slider))
    XCTAssertEqual(sliders.count, 3)
    try XCTUnwrap(sliders.last).send(ArkUIPropID.onChange, .double(0), to: ark)
    XCTAssertEqual(changes, [0xFF102000])
  }

  func testSliderIntervalsAndWriteBack() throws {
    var values: [Double] = []
    let valueBinding = DazzUIMobile.Binding<Double>(get: { 0 }, set: { values.append($0) })
    let ark = ArkUISession {
      DazzUIMobile.Slider(value: valueBinding, in: 0...100, step: 25)
    }
    let harmony = try XCTUnwrap(ark.render().root?.nodes(ArkUIKindID.slider).first)
    XCTAssertEqual(harmony.prop(ArkUIPropID.step), .double(25))
    try harmony.send(ArkUIPropID.onChange, .double(25), to: ark)
    XCTAssertEqual(values, [25])
  }

  func testTabBackgroundFollowsSelection() throws {
    let session = makeArkUISession()
    func highlightedTabs(_ root: NativeNode) -> [Int] {
      root.nodes(ArkUIKindID.tabContent).enumerated().compactMap { index, tab in
        let icon = tab.slots.first { $0.slotId == ArkUISlotID.tabIcon }?.children.first
        let background = icon?.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }
        guard case let .color(color) = background?.args.first, color >> 24 != 0 else { return nil }
        return index
      }
    }

    let initial = try XCTUnwrap(session.render().root)
    XCTAssertEqual(highlightedTabs(initial), [0])
    let tabs = try XCTUnwrap(initial.nodes(ArkUIKindID.tabs).first)
    try tabs.send(ArkUIPropID.onChange, .int(3), to: session)
    _ = session.render()
    XCTAssertEqual(highlightedTabs(try XCTUnwrap(session.currentRoot)), [3])
  }

  func testQRCodeUsesHighContrastVectorAndThemedBorder() throws {
    let payload = "https://dazzdrop.local/pair?token=demo-123&name=Harmony"
    for dark in [false, true] {
      let qr = DazzUIMobile.QRCode(payload, size: 196, errorCorrection: .quartile, quietZone: 4)
      let glyph = try XCTUnwrap(qr.vectorGlyph)
      let session = ArkUISession {
        DazzUIMobile.QRCode(payload, size: 196, errorCorrection: .quartile, quietZone: 4)
          .mobileTheme(.cobalt, isDark: dark)
      }
      defer { session.close() }
      let root = try XCTUnwrap(session.render().root)
      let stack = try XCTUnwrap(root.nodes(ArkUIKindID.stack).first)
      let bg = stack.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }
      let border = stack.modifiers.first { $0.modifierId == ArkUIModifierID.border }
      XCTAssertEqual(bg?.args, [.color(0xFFFF_FFFF)])
      let expectedBorder = ThemeFamily.cobalt.arkUIColorScheme(isDark: dark, variant: .tinted).compDivider
      XCTAssertEqual(border?.args, [.double(1), .color(expectedBorder)])
      let vector = try XCTUnwrap(stack.nodes(ArkUIKindID.vectorIcon).first)
      XCTAssertEqual(vector.prop(ArkUIPropID.size), .double(196))
      XCTAssertEqual(vector.prop(ArkUIPropID.contentDescription), .string(payload))
      guard case .vector(let wire)? = vector.prop(ArkUIPropID.vectorPayload) else {
        return XCTFail("Expected vector payload")
      }
      XCTAssertEqual(wire.viewBoxWidth, glyph.viewBox)
      XCTAssertEqual(wire.viewBoxHeight, glyph.viewBox)
      XCTAssertEqual(wire.layers.first?.svgPath, glyph.svgPath)
      XCTAssertEqual(wire.layers.first?.fillColor, 0xFF00_0000)
      XCTAssertEqual(wire.layers.first?.fillCurrentContent, false)
    }

    let empty = ArkUISession { DazzUIMobile.QRCode("", size: 120) }
    defer { empty.close() }
    let emptyRoot = try XCTUnwrap(empty.render().root)
    XCTAssertTrue(emptyRoot.nodes(ArkUIKindID.vectorIcon).isEmpty)
    let emptyStack = try XCTUnwrap(emptyRoot.nodes(ArkUIKindID.stack).first)
    let emptyBg = emptyStack.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }
    let fallbackColor = ThemeFamily.cobalt.arkUIColorScheme(isDark: false, variant: .tinted).compBackgroundSecondary
    XCTAssertEqual(emptyBg?.args, [.color(fallbackColor)])
    XCTAssertNotEqual(emptyBg?.args, [.color(0xFFFF_FFFF)])
  }

  func testHarmonyGalleryStartsWithCobalt() throws {
    let session = makeArkUISession()
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let theme = try XCTUnwrap(root.nodes(ArkUIKindID.theme).first)
    let cobalt = ThemeFamily.cobalt.arkUIColorScheme(isDark: false)
    XCTAssertEqual(theme.prop(ArkUIPropID.brand), .color(cobalt.brand))
    XCTAssertEqual(theme.prop(ArkUIPropID.backgroundPrimary), .color(cobalt.backgroundPrimary))
    XCTAssertTrue(root.contains("Cobalt · Light · Tinted"))
  }

  func testHarmonyGalleryEntryNavigationAndControls() throws {
    try exerciseGallery(
      makeArkUISession(),
      row: ArkUIKindID.listItem,
      click: ArkUIModifierID.onClick,
      navigation: ArkUIKindID.navigation,
      back: ArkUIPropID.onBack,
      menu: ArkUIKindID.actionMenu,
      select: ArkUIPropID.onSelect,
      button: ArkUIKindID.button,
      disclosure: ArkUIKindID.row,
      tabItem: ArkUIKindID.tabs,
      tabClick: ArkUIPropID.onChange
    )
  }

  func testAvatarInitialsIconAndBadgeOverlay() throws {
    let session = ArkUISession {
      DazzUIMobile.VStack {
        DazzUIMobile.Avatar(
          name: "Alice Chen",
          size: .large,
          shape: .circle,
          tone: .accent,
          badge: AvatarBadge(icon: .check, tone: .success, accessibilityLabel: "Trusted")
        )
        DazzUIMobile.Avatar(
          name: "Office Node",
          icon: .grid,
          size: .small,
          shape: .rounded,
          tone: .warning,
          badge: AvatarBadge(tone: .danger)
        )
      }.mobileTheme(.cobalt, isDark: false)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.contains("AC"))
    let icons = root.nodes(ArkUIKindID.vectorIcon)
    XCTAssertEqual(icons.count, 2)
    XCTAssertEqual(icons.first?.prop(ArkUIPropID.contentDescription), .string("Trusted"))
    XCTAssertEqual(icons.last?.prop(ArkUIPropID.contentDescription), .string("Office Node"))
    let bordered = root.nodes(ArkUIKindID.stack).filter { stack in
      stack.modifiers.contains { $0.modifierId == ArkUIModifierID.border }
    }
    XCTAssertEqual(bordered.count, 2)
    let radii = root.nodes(ArkUIKindID.stack).compactMap { stack -> Double? in
      guard let op = stack.modifiers.first(where: { $0.modifierId == ArkUIModifierID.borderRadius }),
            case .double(let radius) = op.args.first else { return nil }
      return radius
    }
    XCTAssertTrue(radii.contains(28))
    XCTAssertTrue(radii.contains(8))
  }

  func testIconButtonVariantsAndUnreadBadge() throws {
    var taps = 0
    let session = ArkUISession {
      DazzUIMobile.HStack {
        DazzUIMobile.IconButton(.bell, accessibilityLabel: "Alerts", variant: .borderless, tone: .neutral, badgeCount: 120) {
          taps += 1
        }
        DazzUIMobile.IconButton(.sync, accessibilityLabel: "Sync", variant: .tinted, tone: .info, badgeCount: 0) {}
        DazzUIMobile.IconButton(.check, accessibilityLabel: "Approve", variant: .circular, tone: .success) {}
        DazzUIMobile.IconButton(.close, accessibilityLabel: "Close", variant: .circular, tone: .neutral) {}
          .disabled(true)
      }.mobileTheme(.lime, isDark: false)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let buttons = root.nodes(ArkUIKindID.iconButton)
    XCTAssertEqual(buttons.count, 4)
    XCTAssertEqual(buttons[0].prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.textual.rawValue))
    XCTAssertEqual(buttons[1].prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.normal.rawValue))
    XCTAssertEqual(buttons[2].prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.emphasized.rawValue))
    XCTAssertEqual(buttons[3].prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.normal.rawValue))
    XCTAssertEqual(buttons[3].prop(ArkUIPropID.enabled), .bool(false))
    XCTAssertTrue(buttons[3].modifiers.contains { $0.modifierId == ArkUIModifierID.opacity })
    let badges = root.nodes(ArkUIKindID.badge)
    XCTAssertEqual(badges.count, 1)
    XCTAssertEqual(badges.first?.prop(ArkUIPropID.count), .int(120))
    XCTAssertEqual(badges.first?.prop(ArkUIPropID.maxCount), .int(99))
    XCTAssertEqual(badges.first?.prop(ArkUIPropID.position), .enumCode(SwiftArkUI.BadgePosition.rightTop.rawValue))
    try buttons[0].send(ArkUIPropID.onClick, nil, to: session)
    XCTAssertEqual(taps, 1)
  }

  func testBadgeVariantsAndLeadingIcon() throws {
    let scheme = ThemeFamily.cobalt.arkUIColorScheme(isDark: false)
    let session = ArkUISession {
      DazzUIMobile.HStack {
        DazzUIMobile.Badge("Tinted", tone: .accent, variant: .tinted)
        DazzUIMobile.Badge("Filled", tone: .accent, variant: .filled)
        DazzUIMobile.Badge("Outlined", tone: .warning, variant: .outlined)
        DazzUIMobile.Badge("Trusted", tone: .success, icon: .check, variant: .tinted)
      }.mobileTheme(.cobalt, isDark: false)
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let tinted = try XCTUnwrap(root.nodes(ArkUIKindID.text).first { $0.contains("Tinted") })
    let filled = try XCTUnwrap(root.nodes(ArkUIKindID.text).first { $0.contains("Filled") })
    let outlined = try XCTUnwrap(root.nodes(ArkUIKindID.text).first { $0.contains("Outlined") })
    XCTAssertEqual(
      tinted.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }?.args.first,
      .color(scheme.compEmphasizeSecondary)
    )
    XCTAssertEqual(tinted.prop(ArkUIPropID.fontColor), .color(scheme.fontEmphasize))
    XCTAssertEqual(
      filled.modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }?.args.first,
      .color(scheme.brand)
    )
    XCTAssertEqual(filled.prop(ArkUIPropID.fontColor), .color(scheme.fontOnPrimary))
    XCTAssertNotNil(outlined.modifiers.first { $0.modifierId == ArkUIModifierID.border })
    XCTAssertFalse(outlined.modifiers.contains { $0.modifierId == ArkUIModifierID.backgroundColor })
    let withIcon = try XCTUnwrap(root.nodes(ArkUIKindID.row).last { $0.contains("Trusted") })
    XCTAssertEqual(withIcon.nodes(ArkUIKindID.vectorIcon).count, 1)
  }

  func testButtonFullWidthAndShapeOptions() throws {
    let session = ArkUISession {
      DazzUIMobile.VStack {
        DazzUIMobile.Button("Capsule CTA") {}
          .mobileButtonStyle(.filled, fullWidth: true, shape: .capsule)
        DazzUIMobile.Button("Rounded") {}
          .mobileButtonStyle(.tonal, fullWidth: false, shape: .rounded)
      }
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let buttons = root.nodes(ArkUIKindID.button)
    XCTAssertEqual(buttons.count, 2)
    XCTAssertEqual(buttons[0].prop(ArkUIPropID.type), .enumCode(SwiftArkUI.ButtonType.capsule.rawValue))
    XCTAssertEqual(
      buttons[0].modifiers.first { $0.modifierId == ArkUIModifierID.widthPercent }?.args.first,
      .double(100)
    )
    XCTAssertEqual(buttons[1].prop(ArkUIPropID.type), .enumCode(SwiftArkUI.ButtonType.normal.rawValue))
    XCTAssertFalse(buttons[1].modifiers.contains { $0.modifierId == ArkUIModifierID.widthPercent })
    XCTAssertEqual(
      buttons[1].modifiers.first { $0.modifierId == ArkUIModifierID.borderRadius }?.args.first,
      .double(12)
    )
  }

  func testCardTintedVariantAndZeroPadding() throws {
    let session = ArkUISession {
      DazzUIMobile.VStack {
        DazzUIMobile.Card(variant: .tinted, tint: .warning) {
          DazzUIMobile.Text("Warning")
        }
        DazzUIMobile.Card(variant: .tinted, tint: .success, padding: .none, selected: true) {
          DazzUIMobile.Text("Banner")
        }
      }.mobileTheme(.cobalt, isDark: false, variant: .tinted)
    }
    defer { session.close() }
    let cards = try XCTUnwrap(session.render().root).nodes(ArkUIKindID.card)
    XCTAssertEqual(cards.count, 2)
    let context = ArkUIRenderContext(family: .cobalt, isDark: false, variant: .tinted)

    let warnColors = context.tintedCardColors(for: .warning)
    XCTAssertEqual(cards[0].prop(ArkUIPropID.variant), .enumCode(SwiftArkUI.CardVariant.outlined.rawValue))
    XCTAssertEqual(cards[0].modifiers.first { $0.modifierId == ArkUIModifierID.backgroundColor }?.args, [.color(warnColors.surface)])
    XCTAssertEqual(cards[0].modifiers.first { $0.modifierId == ArkUIModifierID.border }?.args, [.double(1), .color(warnColors.hairline)])
    XCTAssertTrue(cards[0].modifiers.contains { $0.modifierId == ArkUIModifierID.paddingAll })

    let successColors = context.tintedCardColors(for: .success)
    XCTAssertEqual(cards[1].modifiers.first { $0.modifierId == ArkUIModifierID.border }?.args, [.double(2), .color(successColors.ink)])
    XCTAssertFalse(cards[1].modifiers.contains { $0.modifierId == ArkUIModifierID.paddingAll })
  }

  func testListRowCustomLeadingAndTrailingSlots() throws {
    let session = ArkUISession {
      DazzUIMobile.VStack {
        DazzUIMobile.ListRow(
          title: "Interop",
          subtitle: "TLS 1.3",
          leading: { DazzUIMobile.Badge("P2P", tone: .info) },
          trailing: { DazzUIMobile.ActionMenu("More", items: ["Reset"]) { _ in } }
        )
        DazzUIMobile.ListRow(
          title: "Trusted",
          trailingText: "On",
          leading: { DazzUIMobile.Badge("OK", tone: .success) }
        )
      }
    }
    defer { session.close() }
    let items = try XCTUnwrap(session.render().root).nodes(ArkUIKindID.listItem)
    XCTAssertEqual(items.count, 2)
    let firstLeading = items[0].slots.first { $0.slotId == ArkUISlotID.leading }
    let firstTrailing = items[0].slots.first { $0.slotId == ArkUISlotID.trailing }
    XCTAssertTrue(firstLeading?.children.first?.contains("P2P") == true)
    XCTAssertEqual(firstTrailing?.children.first?.kindId, ArkUIKindID.actionMenu)
    let secondLeading = items[1].slots.first { $0.slotId == ArkUISlotID.leading }
    let secondTrailing = items[1].slots.first { $0.slotId == ArkUISlotID.trailing }
    XCTAssertTrue(secondLeading?.children.first?.contains("OK") == true)
    XCTAssertTrue(secondTrailing?.children.first?.contains("On") == true)
  }

  func testRadioGroupSubtitlesAndPerOptionDisabled() throws {
    var selected = 0
    let session = ArkUISession {
      DazzUIMobile.RadioGroup(
        "Visibility",
        items: [
          RadioOption("Contacts", subtitle: "Trusted peers"),
          RadioOption("Everyone", subtitle: "Nearby devices"),
          RadioOption("Legacy", subtitle: "Unavailable", isDisabled: true),
        ],
        selection: Binding(get: { selected }, set: { selected = $0 })
      )
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.contains("Trusted peers"))
    XCTAssertTrue(root.contains("Unavailable"))
    let radios = root.nodes(ArkUIKindID.radio)
    XCTAssertEqual(radios.count, 3)
    XCTAssertEqual(radios[0].prop(ArkUIPropID.enabled), .bool(true))
    XCTAssertEqual(radios[2].prop(ArkUIPropID.enabled), .bool(false))
    try radios[2].send(ArkUIPropID.onChange, .bool(true), to: session)
    XCTAssertEqual(selected, 0)
    try radios[1].send(ArkUIPropID.onChange, .bool(true), to: session)
    XCTAssertEqual(selected, 1)
  }

  func testProgressIndicatorCustomCircularSizingAndCenter() throws {
    let session = ArkUISession {
      DazzUIMobile.VStack {
        DazzUIMobile.ProgressIndicator("Transfer", value: 0.65, tone: .accent, size: 80, lineWidth: 6)
        DazzUIMobile.ProgressIndicator(value: 0.4, tone: .success, size: 78, lineWidth: 5) {
          DazzUIMobile.Text("Avatar")
        }
        DazzUIMobile.ProgressIndicator("Connecting", value: nil, tone: .info, size: 64, lineWidth: 4)
        DazzUIMobile.ProgressIndicator("Default", value: 0.3, style: .circular)
      }
    }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    let progressNodes = root.nodes(ArkUIKindID.progress)
    XCTAssertEqual(progressNodes.count, 3)
    XCTAssertEqual(progressNodes[0].modifiers.first { $0.modifierId == ArkUIModifierID.width }?.args, [.double(80)])
    XCTAssertEqual(progressNodes[0].modifiers.first { $0.modifierId == ArkUIModifierID.height }?.args, [.double(80)])
    XCTAssertNil(progressNodes[2].modifiers.first { $0.modifierId == ArkUIModifierID.width })
    XCTAssertEqual(progressNodes[2].modifiers.first { $0.modifierId == ArkUIModifierID.height }?.args, [.double(36)])
    let loading = try XCTUnwrap(root.nodes(ArkUIKindID.loadingProgress).first)
    XCTAssertEqual(loading.modifiers.first { $0.modifierId == ArkUIModifierID.width }?.args, [.double(64)])
    XCTAssertEqual(loading.modifiers.first { $0.modifierId == ArkUIModifierID.height }?.args, [.double(64)])
    let stack = try XCTUnwrap(root.nodes(ArkUIKindID.stack).first { $0.contains("Avatar") })
    XCTAssertEqual(stack.prop(ArkUIPropID.alignContent), .enumCode(SwiftArkUI.Alignment.center.rawValue))
    XCTAssertEqual(stack.modifiers.first { $0.modifierId == ArkUIModifierID.width }?.args, [.double(78)])
  }

  func testHarmonyMultiLevelTabsBadgesAndToolbarActions() throws {
    var events: [String] = []
    struct StackedTabsProbe: DazzUIMobile.View {
      let record: (String) -> Void
      @DazzUIMobile.State private var path = ["settings", "interop"]

      var body: some DazzUIMobile.View {
        let destinations: [TabDestination] = path.enumerated().map { idx, step in
          if step == "settings" {
            return TabDestination(
              id: "settings",
              title: "Settings",
              onBack: {
                record("back:settings")
                path.removeLast()
              },
              trailing: {
                DazzUIMobile.Button("Reset") { record("action:reset") }
              }
            ) {
              DazzUIMobile.Text("Settings Root")
            }
          }
          return TabDestination(
            id: "interop-\(idx)",
            title: "Interop Protocol",
            onBack: {
              record("back:interop")
              path.removeLast()
            }
          ) {
            DazzUIMobile.Text("Interop Body")
          }
        }
        return DazzUIMobile.Tabs(selection: .constant(0)) {
          DazzUIMobile.Tab(
            id: "receive",
            title: "Receive",
            icon: .list,
            destinations: destinations,
            badge: .count(120),
            trailing: {
              DazzUIMobile.Button("Scan") { record("action:scan") }
            }
          ) {
            DazzUIMobile.Text("Receive Root")
          }
          DazzUIMobile.Tab(
            id: "activity",
            title: "Activity",
            icon: .bell,
            badge: .dot
          ) {
            DazzUIMobile.Text("Activity")
          }
          DazzUIMobile.Tab(
            id: "empty",
            title: "Empty",
            icon: .tag,
            badge: .count(0)
          ) {
            DazzUIMobile.Text("Empty")
          }
        }
      }
    }
    let session = ArkUISession {
      StackedTabsProbe { events.append($0) }
    }
    defer { session.close() }

    let host = NativeHeadlessHost(hostSchema: session.schema)
    func update() throws -> NativeNode {
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      XCTAssertEqual(host.root, session.currentRoot)
      return try XCTUnwrap(host.root)
    }

    let level2 = try update()
    let badges = level2.nodes(ArkUIKindID.badge)
    XCTAssertEqual(badges.count, 2)
    XCTAssertEqual(badges[0].prop(ArkUIPropID.count), .int(120))
    XCTAssertEqual(badges[0].prop(ArkUIPropID.maxCount), .int(99))
    XCTAssertEqual(badges[1].prop(ArkUIPropID.value), .string(""))

    let nav2 = try XCTUnwrap(level2.nodes(ArkUIKindID.navigation).first)
    XCTAssertEqual(nav2.prop(ArkUIPropID.title), .string("Interop Protocol"))
    XCTAssertEqual(nav2.prop(ArkUIPropID.showBack), .bool(true))
    XCTAssertFalse(nav2.slots.contains { $0.slotId == ArkUISlotID.menus })

    try nav2.send(ArkUIPropID.onBack, nil, to: session)
    let level1 = try update()
    let nav1 = try XCTUnwrap(level1.nodes(ArkUIKindID.navigation).first)
    XCTAssertEqual(nav1.prop(ArkUIPropID.title), .string("Settings"))
    XCTAssertEqual(nav1.prop(ArkUIPropID.showBack), .bool(true))
    let resetAction = try XCTUnwrap(nav1.slots.first { $0.slotId == ArkUISlotID.menus }?.children.first)
    try resetAction.send(ArkUIPropID.onClick, nil, to: session)

    try nav1.send(ArkUIPropID.onBack, nil, to: session)
    let root = try update()
    let nav0 = try XCTUnwrap(root.nodes(ArkUIKindID.navigation).first)
    XCTAssertEqual(nav0.prop(ArkUIPropID.title), .string("Receive"))
    XCTAssertEqual(nav0.prop(ArkUIPropID.showBack), .bool(false))
    let scanAction = try XCTUnwrap(nav0.slots.first { $0.slotId == ArkUISlotID.menus }?.children.first)
    try scanAction.send(ArkUIPropID.onClick, nil, to: session)

    XCTAssertEqual(events, ["back:interop", "action:reset", "back:settings", "action:scan"])
  }

  func testHarmonyNavigationPageTrailingAndEnhancedSheet() throws {
    var events: [String] = []
    let pageSession = ArkUISession {
      DazzUIMobile.NavigationPage(
        title: "Inbox",
        trailing: {
          DazzUIMobile.Button("Refresh") { events.append("refresh") }
        }
      ) {
        DazzUIMobile.Text("Body")
      }
    }
    defer { pageSession.close() }
    let pageRoot = try XCTUnwrap(pageSession.render().root)
    let nav = try XCTUnwrap(pageRoot.nodes(ArkUIKindID.navigation).first)
    let action = try XCTUnwrap(nav.slots.first { $0.slotId == ArkUISlotID.menus }?.children.first)
    try action.send(ArkUIPropID.onClick, nil, to: pageSession)
    XCTAssertEqual(events, ["refresh"])

    let sheetSession = ArkUISession {
      DazzUIMobile.Text("Host")
        .mobileSheet(
          isPresented: .constant(true),
          title: "Verify Key",
          detent: .large,
          detents: [.medium, .large],
          isDismissDisabled: true,
          scrollable: false,
          closeAction: SheetAction("Close") { events.append("close") },
          confirmAction: SheetAction("Trust", isEnabled: false) { events.append("trust") },
          onDismiss: { events.append("dismiss") }
        ) {
          DazzUIMobile.List {
            DazzUIMobile.ListRow(title: "Peer Fingerprint")
          }
        }
    }
    defer { sheetSession.close() }
    let sheetRoot = try XCTUnwrap(sheetSession.render().root)
    let sheet = try XCTUnwrap(sheetRoot.nodes(ArkUIKindID.sheet).first)
    XCTAssertEqual(sheet.prop(ArkUIPropID.detent), .enumCode(SheetDetent.large.rawValue))
    let slotChildren = try XCTUnwrap(sheet.slots.first { $0.slotId == ArkUISlotID.sheetContent }?.children)
    XCTAssertFalse(slotChildren.contains { $0.kindId == ArkUIKindID.column })
    XCTAssertTrue(slotChildren.contains { $0.kindId == ArkUIKindID.list })
    try sheet.send(ArkUIPropID.onDismiss, nil, to: sheetSession)
    let buttons = sheet.nodes(ArkUIKindID.button)
    XCTAssertEqual(buttons.count, 2)
    XCTAssertEqual(buttons[0].prop(ArkUIPropID.enabled), .bool(true))
    XCTAssertEqual(buttons[1].prop(ArkUIPropID.enabled), .bool(false))
    try buttons[1].send(ArkUIPropID.onClick, nil, to: sheetSession)
    try buttons[0].send(ArkUIPropID.onClick, nil, to: sheetSession)
    XCTAssertEqual(events, ["refresh", "close"])
  }

  func testHarmonyMultiLevelDestinationToastOverrideAndInheritance() throws {
    struct StackedToastProbe: DazzUIMobile.View {
      @DazzUIMobile.State private var depth = 2

      var body: some DazzUIMobile.View {
        var destinations: [TabDestination] = []
        if depth >= 1 {
          destinations.append(
            TabDestination(
              id: "override",
              title: "Override",
              toastMessage: "OK",
              toastRevision: 2,
              onBack: { depth = 0 }
            ) {
              DazzUIMobile.Text("Level 1")
            }
          )
        }
        if depth >= 2 {
          destinations.append(
            TabDestination(
              id: "inherit",
              title: "Inherit",
              onBack: { depth = 1 }
            ) {
              DazzUIMobile.Text("Level 2")
            }
          )
        }
        return DazzUIMobile.Tabs(selection: .constant(0)) {
          DazzUIMobile.Tab(
            id: "tab",
            title: "Tab",
            icon: .list,
            toastMessage: "Error",
            toastRevision: 1,
            toastTone: .danger,
            toastIcon: .danger,
            destinations: destinations
          ) {
            DazzUIMobile.Text("Root")
          }
        }
      }
    }
    let session = ArkUISession { StackedToastProbe() }
    defer { session.close() }

    let host = NativeHeadlessHost(hostSchema: session.schema)
    func update() throws -> NativeNode {
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      return try XCTUnwrap(host.root)
    }

    let level2 = try update()
    let nav2 = try XCTUnwrap(level2.nodes(ArkUIKindID.navigation).first)
    XCTAssertNil(nav2.prop(ArkUIPropID.toastMessage))
    XCTAssertTrue(nav2.contains("Error"))
    XCTAssertFalse(nav2.contains("OK"))

    try nav2.send(ArkUIPropID.onBack, nil, to: session)
    let level1 = try update()
    let nav1 = try XCTUnwrap(level1.nodes(ArkUIKindID.navigation).first)
    XCTAssertEqual(nav1.prop(ArkUIPropID.toastMessage), .string("OK"))
    XCTAssertFalse(nav1.contains("Error"))

    try nav1.send(ArkUIPropID.onBack, nil, to: session)
    let root = try update()
    let nav0 = try XCTUnwrap(root.nodes(ArkUIKindID.navigation).first)
    XCTAssertNil(nav0.prop(ArkUIPropID.toastMessage))
    XCTAssertTrue(nav0.contains("Error"))
  }
  #endif

  func testCatalogSearchPrioritizesResultsAndRestoresSummary() throws {
    #if DAZZ_PROBE_COMPOSE
    let session = makeComposeSession()
    let kind = ComposeKindID.searchBar
    let change = ComposePropID.onQueryChange
    #else
    let session = makeArkUISession()
    let kind = ArkUIKindID.search
    let change = ArkUIPropID.onChange
    #endif
    let host = NativeHeadlessHost(hostSchema: session.schema)
    func update() throws -> NativeNode {
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      XCTAssertEqual(host.root, session.currentRoot)
      return try XCTUnwrap(host.root)
    }

    var root = try update()
    let searchID = try XCTUnwrap(root.nodes(kind).first).nodeId
    for query in ["  BUTTON  ", "zznomatch", " ", ""] {
      let search = try XCTUnwrap(root.nodes(kind).first)
      try search.send(change, .string(query), to: session)
      root = try update()
      XCTAssertEqual(root.nodes(kind).first?.nodeId, searchID)
      let unfiltered = query == " " || query.isEmpty
      XCTAssertEqual(root.contains("10 Modules"), unfiltered)
      XCTAssertEqual(root.contains("Menus & Links"), unfiltered)
      XCTAssertEqual(root.contains("Buttons"), query != "zznomatch")
      XCTAssertEqual(root.contains("No matching components"), query == "zznomatch")
    }
  }

  private func exerciseGallery(
    _ session: any SessionBinding,
    row: UInt16,
    click: UInt16,
    navigation: UInt16,
    back: UInt16,
    menu: UInt16,
    select: UInt16,
    button: UInt16,
    disclosure: UInt16,
    tabItem: UInt16,
    tabClick: UInt16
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
      try item.sendModifier(click, to: session)
      var detail = try update()
      XCTAssertTrue(detail.contains("Interactive Inspector"), page.title)

      if page == .actions {
        for label in ["Open DazzUI", "Share DazzUI"] {
          XCTAssertEqual(detail.nodes(button).filter { $0.contains(label) }.count, 1, label)
        }
        let actions = detail.nodes(menu)
        XCTAssertEqual(actions.count, 2)
        try XCTUnwrap(actions.last).send(select, .int(1), to: session)
        detail = try update()
        XCTAssertTrue(detail.contains("Context: Duplicate"))

        func toggleInspector() throws {
          let header = try XCTUnwrap(detail.nodes(disclosure).first {
            $0.contains("Interactive Inspector") && $0.modifiers.contains { $0.modifierId == click }
          })
          try header.sendModifier(click, to: session)
          detail = try update()
        }
        try toggleInspector()
        XCTAssertTrue(detail.contains("Interactive Inspector"))
        XCTAssertFalse(detail.contains("Disabled"))
        try toggleInspector()
        XCTAssertTrue(detail.contains("Disabled"))
      }

      try XCTUnwrap(detail.nodes(navigation).first).send(back, nil, to: session)
      catalog = try update()
      XCTAssertTrue(catalog.contains("10 Modules"))
      XCTAssertFalse(catalog.contains("Context: Duplicate"))
    }

    // Switch to Flows tab and verify compact ship date & release form render.
    #if DAZZ_PROBE_COMPOSE
    let navItems = catalog.nodes(tabItem)
    XCTAssertEqual(navItems.count, 4)
    try navItems[1].send(tabClick, nil, to: session)
    #else
    let tabsNode = try XCTUnwrap(catalog.nodes(tabItem).first)
    try tabsNode.send(tabClick, .int(1), to: session)
    #endif
    let flows = try update()
    XCTAssertTrue(flows.contains("Ship Date: 2026-06-20"))
    XCTAssertTrue(flows.contains("Schedule Release"))
  }

  func testCustomGlyphAndExpandedIconsRenderAcrossBackends() throws {
    #if DAZZ_PROBE_COMPOSE
    let vectorKind = ComposeKindID.vectorIcon
    let payloadProp = ComposePropID.vectorPayload
    let sizeProp = ComposePropID.size
    let descriptionProp = ComposePropID.contentDescription
    let expectedAccent = ComposeRenderContext(family: .cobalt, isDark: false, variant: .tinted).toneColor(.accent)
    #else
    let vectorKind = ArkUIKindID.vectorIcon
    let payloadProp = ArkUIPropID.vectorPayload
    let sizeProp = ArkUIPropID.size
    let descriptionProp = ArkUIPropID.contentDescription
    let expectedAccent = ArkUIRenderContext(family: .cobalt, isDark: false, variant: .tinted).toneColor(.accent)
    #endif

    for pack in IconPack.allCases {
      #if DAZZ_PROBE_COMPOSE
      let session = ComposeSession { IconParityProbeRoot(pack: pack) }
      #else
      let session = ArkUISession { IconParityProbeRoot(pack: pack) }
      #endif
      let host = NativeHeadlessHost(hostSchema: session.schema)
      try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
      let root = try XCTUnwrap(host.root)
      let nodes = root.nodes(vectorKind)
      XCTAssertEqual(nodes.count, IconName.allCases.count + 2, pack.rawValue)

      for (index, name) in IconName.allCases.enumerated() {
        let expected = VectorGlyph.resolve(name, pack: pack)
        let node = nodes[index]
        XCTAssertEqual(node.prop(descriptionProp), .string(name.rawValue))
        guard case .vector(let payload)? = node.prop(payloadProp) else {
          return XCTFail("Missing vector payload for \(name.rawValue)")
        }
        XCTAssertEqual(payload.viewBoxWidth, expected.viewBox)
        XCTAssertEqual(payload.layers.first?.svgPath, expected.svgPath)
        if expected.isStroked {
          XCTAssertNil(payload.layers.first?.fillColor)
          XCTAssertFalse(payload.layers.first?.fillCurrentContent ?? true)
          XCTAssertNotNil(payload.layers.first?.strokeColor)
        } else {
          XCTAssertNotNil(payload.layers.first?.fillColor)
          XCTAssertNil(payload.layers.first?.strokeColor)
        }
      }

      let filledNode = nodes[IconName.allCases.count]
      XCTAssertEqual(filledNode.prop(sizeProp), .double(28))
      XCTAssertEqual(filledNode.prop(descriptionProp), .string("CustomFilled"))
      guard case .vector(let filledPayload)? = filledNode.prop(payloadProp),
            let filledLayer = filledPayload.layers.first else {
        return XCTFail("Missing filled custom glyph payload")
      }
      XCTAssertEqual(filledPayload.viewBoxWidth, 24)
      XCTAssertEqual(filledLayer.svgPath, testFilledCustomGlyph.svgPath)
      XCTAssertEqual(filledLayer.fillColor, expectedAccent)
      XCTAssertFalse(filledLayer.fillCurrentContent)
      XCTAssertNil(filledLayer.strokeColor)

      let strokedNode = nodes[IconName.allCases.count + 1]
      XCTAssertEqual(strokedNode.prop(sizeProp), .double(24))
      XCTAssertEqual(strokedNode.prop(descriptionProp), .string("CustomStroked"))
      guard case .vector(let strokedPayload)? = strokedNode.prop(payloadProp),
            let strokedLayer = strokedPayload.layers.first else {
        return XCTFail("Missing stroked custom glyph payload")
      }
      XCTAssertEqual(strokedPayload.viewBoxWidth, 24)
      XCTAssertEqual(strokedLayer.svgPath, testStrokedCustomGlyph.svgPath)
      XCTAssertNil(strokedLayer.fillColor)
      XCTAssertFalse(strokedLayer.fillCurrentContent)
      XCTAssertNil(strokedLayer.strokeColor)
      XCTAssertTrue(strokedLayer.strokeCurrentContent)
      XCTAssertEqual(strokedLayer.strokeWidth, 2)
    }
  }

  func testTemplateImageCachingAndNativeVectorAdaptation() throws {
    let requiredNewIcons: [IconName] = [
      .mic, .speaker, .camera, .edit, .filter, .keyboard, .chat, .book,
      .cloud, .database, .arrowRight, .arrowLeft, .arrowSwap, .stop,
      .starFilled, .lightning, .minus, .moreHorizontal, .clock, .history,
      .download, .play, .pause, .sparkle, .pin, .question, .cpu, .translate,
    ]
    XCTAssertEqual(IconName.allCases.count, 80)
    for name in requiredNewIcons {
      XCTAssertTrue(IconName.allCases.contains(name), "Missing \(name.rawValue)")
    }

    #if DAZZ_PROBE_COMPOSE
    ComposeTemplateIconCache.clear()
    let vectorKind = ComposeKindID.vectorIcon
    let payloadProp = ComposePropID.vectorPayload
    let sizeProp = ComposePropID.size
    #else
    ArkUITemplateIconCache.clear()
    let vectorKind = ArkUIKindID.vectorIcon
    let payloadProp = ArkUIPropID.vectorPayload
    let sizeProp = ArkUIPropID.size
    #endif

    let filledTemplate = try XCTUnwrap(testFilledCustomGlyph.templateImage(pointSize: 22, scale: 2))
    let strokedTemplate = try XCTUnwrap(testStrokedCustomGlyph.templateImage(pointSize: 18, scale: 3))
    let micTab = try XCTUnwrap(IconName.mic.tabImage(pack: .phosphor, scale: 2))
    let lightningTemplate = try XCTUnwrap(IconName.lightning.templateImage(pack: .lucide, pointSize: 20, scale: 2))

    #if DAZZ_PROBE_COMPOSE
    let countAfterFirstPass = ComposeTemplateIconCache.cachedCount
    XCTAssertEqual(countAfterFirstPass, 4)
    _ = testFilledCustomGlyph.templateImage(pointSize: 22, scale: 3)
    XCTAssertEqual(ComposeTemplateIconCache.cachedCount, countAfterFirstPass)
    let session = ComposeSession {
      SwiftCompose.Column {
        filledTemplate
        strokedTemplate
        micTab
        lightningTemplate
      }
    }
    #else
    let countAfterFirstPass = ArkUITemplateIconCache.cachedCount
    XCTAssertEqual(countAfterFirstPass, 4)
    _ = testFilledCustomGlyph.templateImage(pointSize: 22, scale: 3)
    XCTAssertEqual(ArkUITemplateIconCache.cachedCount, countAfterFirstPass)
    let session = ArkUISession {
      SwiftArkUI.Column {
        filledTemplate
        strokedTemplate
        micTab
        lightningTemplate
      }
    }
    #endif
    defer { session.close() }

    let host = NativeHeadlessHost(hostSchema: session.schema)
    try host.applyBatchJSON(session.encodeBatchJSON(session.render()))
    let nodes = try XCTUnwrap(host.root).nodes(vectorKind)
    XCTAssertEqual(nodes.count, 4)

    XCTAssertEqual(nodes[0].prop(sizeProp), .double(22))
    guard case .vector(let filledPayload)? = nodes[0].prop(payloadProp),
          let filledLayer = filledPayload.layers.first else {
      return XCTFail("Missing filled template payload")
    }
    XCTAssertEqual(filledLayer.svgPath, testFilledCustomGlyph.svgPath)
    XCTAssertNil(filledLayer.fillColor)
    XCTAssertTrue(filledLayer.fillCurrentContent)
    XCTAssertNil(filledLayer.strokeColor)
    XCTAssertFalse(filledLayer.strokeCurrentContent)

    XCTAssertEqual(nodes[1].prop(sizeProp), .double(18))
    guard case .vector(let strokedPayload)? = nodes[1].prop(payloadProp),
          let strokedLayer = strokedPayload.layers.first else {
      return XCTFail("Missing stroked template payload")
    }
    XCTAssertEqual(strokedLayer.svgPath, testStrokedCustomGlyph.svgPath)
    XCTAssertNil(strokedLayer.fillColor)
    XCTAssertFalse(strokedLayer.fillCurrentContent)
    XCTAssertNil(strokedLayer.strokeColor)
    XCTAssertTrue(strokedLayer.strokeCurrentContent)

    XCTAssertEqual(nodes[2].prop(sizeProp), .double(24))
    XCTAssertEqual(nodes[3].prop(sizeProp), .double(20))

    // Invalid inputs return nil cleanly.
    XCTAssertNil(VectorGlyph(svgPath: "").templateImage(pointSize: 24, scale: 2))
    XCTAssertNil(VectorGlyph(svgPath: "M 0 0 L 10 10", viewBox: 0).templateImage(pointSize: 24, scale: 2))
    XCTAssertNil(testFilledCustomGlyph.templateImage(pointSize: 0, scale: 2))
    XCTAssertNil(testFilledCustomGlyph.templateImage(pointSize: -2, scale: 2))
    XCTAssertNil(testFilledCustomGlyph.templateImage(pointSize: .nan, scale: 2))
    XCTAssertNil(testFilledCustomGlyph.templateImage(pointSize: 20, scale: .infinity))
  }

  private struct ParitySheetItem: Identifiable {
    let id: String
    let label: String
  }

  func testIssue105SheetItemIconBadgeIconButtonSelectionGlassToastAndSkeleton() throws {
    var activeItem: ParitySheetItem? = ParitySheetItem(id: "detail", label: "Item Sheet Body")
    var dismissed = 0
    let itemBinding = DazzUIMobile.Binding<ParitySheetItem?>(
      get: { activeItem },
      set: { activeItem = $0 }
    )
    var boundToast: String? = "Bound toast"
    let toastBinding = DazzUIMobile.Binding<String?>(
      get: { boundToast },
      set: { boundToast = $0 }
    )

    let rootView = DazzUIMobile.VStack(spacing: 12) {
      DazzUIMobile.HStack(spacing: 8) {
        DazzUIMobile.IconBadge(.globe, tone: .info, accessibilityLabel: "Globe")
        DazzUIMobile.IconBadge(
          glyph: testFilledCustomGlyph,
          variant: .tinted,
          size: 32,
          backgroundARGB: 0x2563EB,
          foregroundARGB: 0xFFFFFF,
          accessibilityLabel: "CustomBadge"
        )
      }
      DazzUIMobile.HStack(spacing: 8) {
        DazzUIMobile.IconButton(
          glyph: testStrokedCustomGlyph,
          accessibilityLabel: "SelectedGlyph",
          variant: .borderless,
          tone: .neutral,
          isSelected: true
        ) {}
        DazzUIMobile.IconButton(
          .mic,
          accessibilityLabel: "ActiveMic",
          variant: .circular,
          tone: .neutral,
          isSelected: true,
          activeTone: .danger
        ) {}
      }
      DazzUIMobile.HStack(spacing: 8) {
        DazzUIMobile.Button("Glass") {}.mobileButtonStyle(.glass)
        DazzUIMobile.Button("Prominent") {}.mobileButtonStyle(.glassProminent)
      }
      DazzUIMobile.Skeleton(lines: [0.9, 0.7, 0.5], lineHeight: 12)
    }
    .mobileToast(message: "Saved", tone: .success, icon: .checkCircle)
    .mobileToast(message: toastBinding, tone: .info, icon: .info)
    .mobileSheet(
      item: itemBinding,
      title: "Inspector",
      detent: .fraction(0.85),
      detents: [.fraction(0.5), .fraction(0.85)],
      dragIndicator: .visible,
      onDismiss: { dismissed += 1 }
    ) { item in
      DazzUIMobile.Text(item.label)
    }
    .mobileTheme(.cobalt, isDark: false, variant: .tinted)

    #if DAZZ_PROBE_COMPOSE
    let session = ComposeSession { rootView }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.contains("Item Sheet Body"))
    XCTAssertTrue(root.contains("Saved"))
    XCTAssertTrue(root.contains("Bound toast"))

    let sheet = try XCTUnwrap(root.nodes(ComposeKindID.modalBottomSheet).first)
    XCTAssertEqual(sheet.prop(ComposePropID.isPresented), .bool(true))
    try sheet.send(ComposePropID.onDismiss, nil, to: session)
    XCTAssertNil(activeItem)
    XCTAssertEqual(dismissed, 1)

    let iconButtons = root.nodes(ComposeKindID.iconButton)
    XCTAssertGreaterThanOrEqual(iconButtons.count, 2)
    // Borderless selected button elevates to .tonal; circular selected danger uses .filled
    XCTAssertEqual(iconButtons[0].prop(ComposePropID.variant), .enumCode(SwiftCompose.IconButtonVariant.tonal.rawValue))
    XCTAssertEqual(iconButtons[1].prop(ComposePropID.variant), .enumCode(SwiftCompose.IconButtonVariant.filled.rawValue))

    let buttons = root.nodes(ComposeKindID.button)
    let glassBtn = try XCTUnwrap(buttons.first { $0.contains("Glass") })
    let prominentBtn = try XCTUnwrap(buttons.first { $0.contains("Prominent") })
    XCTAssertEqual(glassBtn.prop(ComposePropID.variant), .enumCode(SwiftCompose.ButtonVariant.tonal.rawValue))
    XCTAssertEqual(prominentBtn.prop(ComposePropID.variant), .enumCode(SwiftCompose.ButtonVariant.filled.rawValue))

    let customBadgeBox = root.nodes(ComposeKindID.box).first { box in
      box.modifiers.contains { $0.modifierId == ComposeModifierID.background && $0.args == [.color(0xFF2563EB)] }
    }
    XCTAssertNotNil(customBadgeBox)

    let skeletonSpacers = root.nodes(ComposeKindID.spacer).filter { spacer in
      spacer.modifiers.contains { $0.modifierId == ComposeModifierID.height && $0.args == [.double(12)] }
    }
    XCTAssertEqual(skeletonSpacers.count, 3)

    // Empty / nil toast renders cleanly without extra Toast text.
    let emptyToastSession = ComposeSession {
      DazzUIMobile.Text("OnlyBase").mobileToast(message: nil, tone: .success, icon: .check)
    }
    defer { emptyToastSession.close() }
    let emptyRoot = try XCTUnwrap(emptyToastSession.render().root)
    XCTAssertTrue(emptyRoot.contains("OnlyBase"))
    XCTAssertTrue(emptyRoot.nodes(ComposeKindID.vectorIcon).isEmpty)
    #else
    let session = ArkUISession { rootView }
    defer { session.close() }
    let root = try XCTUnwrap(session.render().root)
    XCTAssertTrue(root.contains("Item Sheet Body"))
    XCTAssertTrue(root.contains("Saved"))
    XCTAssertTrue(root.contains("Bound toast"))

    let sheet = try XCTUnwrap(root.nodes(ArkUIKindID.sheet).first)
    XCTAssertEqual(sheet.prop(ArkUIPropID.isPresented), .bool(true))
    XCTAssertEqual(sheet.prop(ArkUIPropID.detent), .enumCode(SwiftArkUI.SheetDetent.large.rawValue))
    try sheet.send(ArkUIPropID.onDismiss, nil, to: session)
    XCTAssertNil(activeItem)
    XCTAssertEqual(dismissed, 1)

    let iconButtons = root.nodes(ArkUIKindID.iconButton)
    XCTAssertGreaterThanOrEqual(iconButtons.count, 2)
    XCTAssertEqual(iconButtons[0].prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.normal.rawValue))
    XCTAssertEqual(iconButtons[1].prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.emphasized.rawValue))

    let buttons = root.nodes(ArkUIKindID.button)
    let glassBtn = try XCTUnwrap(buttons.first { $0.contains("Glass") })
    let prominentBtn = try XCTUnwrap(buttons.first { $0.contains("Prominent") })
    XCTAssertEqual(glassBtn.prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.normal.rawValue))
    XCTAssertEqual(prominentBtn.prop(ArkUIPropID.buttonStyle), .enumCode(SwiftArkUI.ButtonStyle.emphasized.rawValue))

    let customBadgeStack = root.nodes(ArkUIKindID.stack).first { stack in
      stack.modifiers.contains { $0.modifierId == ArkUIModifierID.backgroundColor && $0.args == [.color(0xFF2563EB)] }
    }
    XCTAssertNotNil(customBadgeStack)

    let skeletonBars = root.nodes(ArkUIKindID.row).filter { row in
      row.modifiers.contains { $0.modifierId == ArkUIModifierID.height && $0.args == [.double(12)] }
    }
    XCTAssertEqual(skeletonBars.count, 3)

    let emptyToastSession = ArkUISession {
      DazzUIMobile.Text("OnlyBase").mobileToast(message: "", tone: .success, icon: .check)
    }
    defer { emptyToastSession.close() }
    let emptyRoot = try XCTUnwrap(emptyToastSession.render().root)
    XCTAssertTrue(emptyRoot.contains("OnlyBase"))
    XCTAssertTrue(emptyRoot.nodes(ArkUIKindID.vectorIcon).isEmpty)
    #endif
  }
}
