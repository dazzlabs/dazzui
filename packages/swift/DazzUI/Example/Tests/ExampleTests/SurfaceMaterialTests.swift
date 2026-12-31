import AppKit
import SwiftUI
import XCTest

@testable import DazzUI
@testable import Example

@MainActor
final class SurfaceMaterialTests: XCTestCase {
  private var windows: [NSWindow] = []

  override func tearDown() {
    for window in windows {
      window.orderOut(nil)
      window.contentView = nil
    }
    windows = []
    super.tearDown()
  }

  private func host<V: View>(_ content: V, size: CGSize = CGSize(width: 640, height: 420))
    -> NSHostingView<V>
  {
    let host = NSHostingView(rootView: content)
    let window = NSWindow(
      contentRect: NSRect(x: 160, y: 160, width: size.width, height: size.height),
      styleMask: [.titled, .closable],
      backing: .buffered,
      defer: false
    )
    window.isReleasedWhenClosed = false
    window.contentView = host
    windows.append(window)
    window.makeKeyAndOrderFront(nil)
    host.layoutSubtreeIfNeeded()
    pump()
    return host
  }

  private func pump() {
    RunLoop.main.run(until: Date().addingTimeInterval(0.08))
  }

  private func settle(_ condition: () -> Bool) {
    let deadline = Date().addingTimeInterval(2)
    while !condition() && Date() < deadline { pump() }
  }

  private struct Probe: View {
    @Environment(\.surfaceMaterial) private var material
    let read: (SurfaceMaterial) -> Void

    var body: some View {
      ProbeReader(material: material, read: read)
        .frame(width: 10, height: 10)
    }
  }

  private struct ProbeReader: NSViewRepresentable {
    let material: SurfaceMaterial
    let read: (SurfaceMaterial) -> Void

    func makeNSView(context: Context) -> NSView { NSView() }
    func updateNSView(_ view: NSView, context: Context) { read(material) }
  }

  @MainActor
  final class Model: ObservableObject {
    @Published var material: SurfaceMaterial = .glass
    @Published var presented = true
  }

  private struct DialogFixture: View {
    @ObservedObject var model: Model
    let read: (SurfaceMaterial) -> Void

    var body: some View {
      Color.clear
        .dialog(isPresented: $model.presented) {
          Dialog {
            Probe(read: read)
          }
        }
        .surfaceMaterial(model.material)
        .theme(.cobaltLight)
        .overlayHost()
    }
  }

  private struct FloatingFixture: View {
    @ObservedObject var model: Model
    let read: (SurfaceMaterial) -> Void

    var body: some View {
      Text("Anchor")
        .floatingPanel(isPresented: $model.presented, gap: 4, modal: false) {
          PopoverPanel {
            Probe(read: read)
          }
        }
        .surfaceMaterial(model.material)
        .theme(.cobaltLight)
    }
  }

  private struct ToastFixture: View {
    @ObservedObject var model: Model
    let toaster: Toaster
    let read: (SurfaceMaterial) -> Void

    var body: some View {
      Color.clear
        .overlay {
          ToasterViewport()
            .environment(\.toaster, toaster)
        }
        .surfaceMaterial(model.material)
        .theme(.cobaltDark)
        .overlayHost()
        .onAppear {
          toaster.add(
            ToastOptions(
              title: "Saved",
              leading: AnyView(Probe(read: read))
            )
          )
        }
    }
  }

  func testDefaultAndNestedScope() {
    XCTAssertEqual(EnvironmentValues().surfaceMaterial, .standard)
    var outer: SurfaceMaterial?
    var inner: SurfaceMaterial?
    _ = host(
      VStack {
        Probe { outer = $0 }
        Probe { inner = $0 }.surfaceMaterial(.standard)
      }
      .surfaceMaterial(.glass)
    )
    XCTAssertEqual(outer, .glass)
    XCTAssertEqual(inner, .standard)
  }

  func testGlassSupportMatchesRuntimeAvailability() {
    if #available(macOS 26.0, *) {
      XCTAssertTrue(SurfaceMaterial.isGlassSupported)
      XCTAssertTrue(SurfaceMaterial.glass.usesGlassEffects)
    } else {
      XCTAssertFalse(SurfaceMaterial.isGlassSupported)
      XCTAssertFalse(SurfaceMaterial.glass.usesGlassEffects)
    }
    XCTAssertFalse(SurfaceMaterial.standard.usesGlassEffects)
  }

  func testReduceTransparencyDisablesGlassEffect() {
    var environment = EnvironmentValues()
    environment.surfaceMaterial = .glass
    environment.accessibilityDisplayPreferences = AccessibilityDisplayPreferences(
      reduceTransparency: true
    )
    XCTAssertFalse(environment.isGlassActive)
  }

  func testButtonGlassReplacesTheOpaqueFaceAndRespectsOverrides() throws {
    guard #available(macOS 26.0, *) else { throw XCTSkip("Requires Liquid Glass") }
    try XCTSkipIf(NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency)

    var solid = Set<String>()
    func face(_ id: String, _ variant: ControlVariant, hovered: Bool = false) -> some View {
      ButtonSurface(
        variant: variant, surface: .blue, radius: 8, state: PressableState(hovered: hovered)
      ) {
        Probe { _ in solid.insert(id) }
      }
      .frame(width: 80, height: 28)
    }
    _ = host(
      VStack {
        ForEach(ControlVariant.allCases, id: \.self) { variant in
          face(variant.rawValue, variant)
        }
        face("hovered", .plain, hovered: true)
        face("standard", .filled).surfaceMaterial(.standard)
        face("joined", .normal).environment(\.buttonGroupAxis, .horizontal)
        face("reduced", .tinted)
          .environment(
            \.accessibilityDisplayPreferences,
            AccessibilityDisplayPreferences(reduceTransparency: true)
          )
      }
      .surfaceMaterial(.glass)
    )
    XCTAssertEqual(solid, ["plain", "standard", "joined", "reduced"])
  }

  func testButtonMaterialPreservesDimensions() {
    for variant in ControlVariant.allCases {
      func size(_ material: SurfaceMaterial) -> CGSize {
        NSHostingView(rootView: HStack {
          DazzUI.Button("Save", variant: variant, action: {})
          DazzUI.Button("Save", variant: variant, loading: true, action: {})
          IconButton(label: "Back", icon: ExampleIcon.arrowLeft.glyph, variant: variant, action: {})
        }
        .surfaceMaterial(material)
        .theme(.cobaltLight)).fittingSize
      }
      XCTAssertEqual(size(.glass), size(.standard), variant.rawValue)
    }
  }

  func testGlassFieldsRespectDisabledAndGroupedScopes() {
    var environment = EnvironmentValues()
    XCTAssertFalse(environment.allowsFieldGlass)
    environment.surfaceMaterial = .glass
    XCTAssertEqual(environment.allowsFieldGlass, environment.isGlassActive)
    environment.inInputGroup = true
    XCTAssertFalse(environment.allowsFieldGlass)
    environment.inInputGroup = false
    environment.isEnabled = false
    XCTAssertFalse(environment.allowsFieldGlass)
  }

  func testControlGlassPreservesLayoutAcrossThemes() {
    func check<V: View>(_ control: V, theme: ThemeName, line: UInt = #line) {
      func size(_ material: SurfaceMaterial) -> CGSize {
        NSHostingView(rootView: control.surfaceMaterial(material).theme(theme)).fittingSize
      }
      let standard = size(.standard)
      XCTAssertGreaterThan(standard.width, 0, line: line)
      XCTAssertGreaterThan(standard.height, 0, line: line)
      XCTAssertEqual(size(.glass), standard, theme.rawValue, line: line)
    }

    for theme in [ThemeName.graphiteLight, .frostDark, .cobaltLight, .limeDark] {
      for size in CheckboxSize.allCases {
        check(Checkbox("Off", checked: false, size: size), theme: theme)
        check(Checkbox("On", checked: true, size: size, accentColor: .orange), theme: theme)
        check(Checkbox("Mixed", checked: false, indeterminate: true, size: size), theme: theme)
      }
      for size in RadioSize.allCases {
        check(Radio("Team", checked: true, size: size, action: {}), theme: theme)
        check(Radio("Free", checked: false, size: size, action: {}), theme: theme)
      }
      let date = Binding.constant(Date(timeIntervalSinceReferenceDate: 800_000_000))
      check(DazzUI.DatePicker(value: date), theme: theme)
      check(TimePicker(value: date), theme: theme)
      check(TimePicker(value: date, seconds: true, hour12: true, choices: [480, 720]), theme: theme)
      for keys in ["", "⌘K"] {
        check(ShortcutRecorder(value: keys, onValueChange: { _ in }), theme: theme)
      }
      check(EditableText(value: .constant("Project")).frame(width: 220), theme: theme)
      check(EditableText(value: .constant("Project"), showEditIcon: true).frame(width: 220), theme: theme)
      for size in TextFieldSize.allCases {
        check(OtpField(value: .constant("123"), length: 6, groupAfter: 3, size: size), theme: theme)
        check(OtpField(value: .constant("1234"), length: 4, mask: true, size: size), theme: theme)
        check(TokenField(value: .constant(["Design", "Review", "Release"]), size: size)
          .frame(width: 160), theme: theme)
        for visible in [false, true] {
          check(PasswordField(text: .constant("Example"), size: size, visible: .constant(visible))
            .frame(width: 220), theme: theme)
        }
        let options = [
          SelectOption(value: 0, label: "Free"), SelectOption(value: 1, label: "Business"),
        ]
        check(InputGroup {
          DazzUI.Select(options: options, selection: .constant(0), size: size, width: .value)
          DazzUI.TextField(text: .constant("Design"), size: size)
          DazzUI.Button(size: size.controlSize, action: {}) { Text("Save") }
        }.frame(width: 300), theme: theme)
        check(DazzUI.Select(options: options, selection: .constant(0), size: size,
                            width: .longestOption), theme: theme)
        check(Combobox(options: [ComboboxOption(0, label: "Japan")],
                       value: .constant(0), query: .constant("Japan"), size: size)
          .frame(width: 220), theme: theme)
        check(DazzUI.TextField(text: .constant("Design"), size: size, clearable: true)
          .frame(width: 220), theme: theme)
        check(DateRangePicker(value: .constant(nil), size: size), theme: theme)
        for query in ["", "Design"] {
          check(SearchField(value: query, onValueChange: { _ in }, size: size)
            .frame(width: 220), theme: theme)
        }
        check(NumberField(value: .constant(80), unit: "%", scrubbable: true, size: size)
          .frame(width: 150), theme: theme)
        check(NumberField(value: .constant(nil), size: size, state: .error)
          .frame(width: 150), theme: theme)
      }
      for size in SwitchSize.allCases {
        check(Switch(checked: true, size: size), theme: theme)
        check(Switch(checked: false, size: size), theme: theme)
      }
      for size in SliderSize.allCases {
        check(DazzUI.Slider(values: .constant([20, 80]), size: size).frame(width: 220), theme: theme)
        check(DazzUI.Slider(value: .constant(45), size: size, vertical: true)
          .frame(height: 150), theme: theme)
      }
      for style in [SegmentedActiveStyle.raised, .filled] {
        check(SegmentedControl(
          items: [SegmentedItem(value: 0, label: "List"), SegmentedItem(value: 1, label: "Timeline")],
          value: 1, activeStyle: style
        ), theme: theme)
      }
      check(DazzUI.Toggle("Wrap lines", pressed: true, tint: .primary), theme: theme)
      check(DazzUI.Toggle("Wrap lines", pressed: false), theme: theme)
      check(PillTabs(
        items: [PillTabItem(value: 0, label: "All", count: 24), PillTabItem(value: 1, label: "Unread")],
        value: 0
      ), theme: theme)
      let items = [ToggleItem(value: "a", label: "List"), ToggleItem(value: "b", label: "Board")]
      check(ToggleGroup(items: items, value: ["a", "b"]), theme: theme)
      check(ToggleGroup(items: items, value: [], multiple: false), theme: theme)
      for variant in ControlVariant.allCases {
        check(SplitButton(items: [MenuItem("Later")], variant: variant, action: {}) {
          Text("Send")
        }, theme: theme)
      }
      for variant in TagVariant.allCases {
        check(Tag("Design", variant: variant, selected: true, onRemove: {}), theme: theme)
        check(Tag("Design", variant: variant, onRemove: {}), theme: theme)
      }
    }
  }

  func testGlassPressLiftsWithoutChangingLayout() throws {
    guard #available(macOS 26.0, *) else { throw XCTSkip("Requires Liquid Glass") }
    try XCTSkipIf(NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency)
    try XCTSkipIf(NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)

    func width(
      _ material: SurfaceMaterial, pressed: Bool, disabled: Bool = false, reduced: Bool = false
    ) throws -> CGFloat {
      var measured: CGFloat?
      let view = host(
        Color.blue.frame(width: 100, height: 30)
          .background(GeometryReader { proxy in
            let width = proxy.frame(in: .global).width
            Probe { _ in measured = width }
          })
          .glassPress(pressed)
          .environment(\.accessibilityDisplayPreferences,
                       AccessibilityDisplayPreferences(reduceMotion: reduced))
          .disabled(disabled)
          .surfaceMaterial(material)
          .frame(width: 160, height: 60),
        size: CGSize(width: 160, height: 60)
      )
      XCTAssertEqual(view.fittingSize.width, 160)
      return try XCTUnwrap(measured)
    }

    let rest = try width(.glass, pressed: false)
    XCTAssertGreaterThan(try width(.glass, pressed: true), rest)
    XCTAssertEqual(try width(.standard, pressed: true), rest)
    XCTAssertEqual(try width(.glass, pressed: true, disabled: true), rest)
    XCTAssertEqual(try width(.glass, pressed: true, reduced: true), rest)
  }

  func testButtonGlassKeepsTheGallerySidebarSolid() throws {
    guard #available(macOS 26.0, *) else { throw XCTSkip("Requires Liquid Glass") }
    try XCTSkipIf(NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency)

    // Sample the leading column away from its buttons. The window background
    // and sidebar must stay unchanged when button glass is enabled.
    func edge(_ material: SurfaceMaterial, reduced: Bool = false) throws -> NSColor {
      let size = CGSize(width: 1200, height: 720)
      let root = AppView(
        page: "button", theme: ThemeChoice(family: "cobalt"), surfaceMaterial: material
      )
      .environment(\.accessibilityDisplayPreferences,
                   AccessibilityDisplayPreferences(reduceTransparency: reduced))
      .frame(width: size.width, height: size.height)
      let view = host(root, size: size)
      let bitmap = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
      view.cacheDisplay(in: view.bounds, to: bitmap)
      return try XCTUnwrap(bitmap.colorAt(x: 4, y: 20)?.usingColorSpace(.sRGB))
    }

    let standard = try edge(.standard)
    let glass = try edge(.glass)
    let reduced = try edge(.glass, reduced: true)
    for color in [glass, reduced] {
      XCTAssertEqual(standard.redComponent, color.redComponent, accuracy: 0.01)
      XCTAssertEqual(standard.greenComponent, color.greenComponent, accuracy: 0.01)
      XCTAssertEqual(standard.blueComponent, color.blueComponent, accuracy: 0.01)
      XCTAssertEqual(color.alphaComponent, 1, accuracy: 0.01)
    }
  }

  func testPropagatesAcrossDialogOverlayAndUpdatesLive() {
    let model = Model()
    var observed: SurfaceMaterial?
    _ = host(DialogFixture(model: model) { observed = $0 })
    settle { observed == .glass }
    XCTAssertEqual(observed, .glass)

    model.material = .standard
    settle { observed == .standard }
    XCTAssertEqual(observed, .standard)
  }

  func testPropagatesAcrossFloatingPanelAndUpdatesLive() {
    let model = Model()
    var observed: SurfaceMaterial?
    _ = host(FloatingFixture(model: model) { observed = $0 })
    settle { observed == .glass }
    XCTAssertEqual(observed, .glass)

    model.material = .standard
    settle { observed == .standard }
    XCTAssertEqual(observed, .standard)
  }

  func testPropagatesAcrossToasterViewportAndUpdatesLive() {
    let model = Model()
    let toaster = Toaster()
    var observed: SurfaceMaterial?
    _ = host(ToastFixture(model: model, toaster: toaster) { observed = $0 })
    settle { observed == .glass }
    XCTAssertEqual(observed, .glass)

    model.material = .standard
    settle { observed == .standard }
    XCTAssertEqual(observed, .standard)
  }

  func testButtonsInStandardPanelsAcrossThemes() {
    let themes: [ThemeName] = [.graphiteLight, .graphiteDark, .nocturneDark, .limeLight, .emberDark]
    for themeName in themes {
      for material in SurfaceMaterial.allCases {
        var findState = FindReplaceState(query: "glass", expanded: true)
        var notifications = [
          NotificationItem(id: "1", title: "Build complete", timestamp: "now", severity: "info")
        ]
        var activity = "files"
        var segmented = "one"

        let view = VStack(spacing: 0) {
          WindowTitlebar(title: "Workspace", subtitle: "macOS 26") {
            DazzUI.Toolbar {
              ToolbarGroup {
                IconButton(label: "Back", icon: ExampleIcon.arrowLeft.glyph) {}
                IconButton(label: "Forward", icon: ExampleIcon.arrowRight.glyph) {}
              }
            }
          }
          SidebarProvider {
            ActivityBar(
              selection: Binding(get: { activity }, set: { activity = $0 }),
              items: [ActivityBarItem("files", label: "Files", icon: .semantic(.folder))]
            )
            Sidebar(variant: .floating) {
              SidebarHeader { Text("Nav") }
              SidebarContent {
                NavItem(active: true, action: {}) { Text("Overview") }
              }
            }
            SidebarInset {
              ScrollArea(.vertical, fadeEdges: true) {
                VStack(alignment: .leading, spacing: 12) {
                  SegmentedControl(
                    items: [
                      SegmentedItem(value: "one", label: "One"),
                      SegmentedItem(value: "two", label: "Two"),
                    ],
                    value: segmented,
                    onValueChange: { segmented = $0 }
                  )
                  PopoverPanel { Text("Popover body") }
                  MenuSheet { Text("Menu row") }
                  Dialog(tone: .danger) {
                    DialogHeader("Confirm")
                    DialogBody { Text("Proceed?") }
                  }
                  Drawer(side: .trailing, title: "Details", scrolls: true) {
                    Text("Drawer body")
                  }
                  .frame(height: 160)
                  FindReplaceBar(
                    state: Binding(get: { findState }, set: { findState = $0 }),
                    current: 1,
                    total: 3,
                    action: { _ in }
                  )
                  NotificationPanel(
                    items: Binding(get: { notifications }, set: { notifications = $0 })
                  )
                  ToastViewport {
                    Toast("Saved", tint: .success)
                  }
                  .frame(height: 60)
                }
                .padding(12)
              }
              .frame(height: 260)
            }
            Aside(width: 180) {
              Text("Aside")
            }
          }
          WindowFooter {
            Text("Ready")
          }
        }
        .surfaceMaterial(material)
        .theme(themeName)
        .overlayHost()

        let hosting = host(view, size: CGSize(width: 900, height: 600))
        XCTAssertGreaterThan(hosting.frame.width, 0, "\(themeName) \(material)")
        XCTAssertGreaterThan(hosting.frame.height, 0, "\(themeName) \(material)")
      }
    }
  }

  func testSurfaceMaterialAvailability() {
    XCTAssertEqual(SurfaceMaterial.allCases, [.standard, .glass])
    XCTAssertEqual(
      SurfaceMaterial.availableCases,
      SurfaceMaterial.isGlassSupported ? [.standard, .glass] : [.standard]
    )
    XCTAssertEqual(SurfaceMaterial.standard.effective, .standard)
    XCTAssertEqual(
      SurfaceMaterial.glass.effective,
      SurfaceMaterial.isGlassSupported ? .glass : .standard
    )
  }
}
