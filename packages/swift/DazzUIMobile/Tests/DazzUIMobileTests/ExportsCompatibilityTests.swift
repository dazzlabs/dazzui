#if canImport(SwiftUI)
import DazzUIMobile
import SwiftUI
import XCTest

private struct DualImportBindingProbe: View {
  @State private var internalFlag = false
  @Binding var isEnabled: Bool

  @ViewBuilder
  var body: some View {
    VStack {
      Toggle("Enabled", isOn: $isEnabled)
      Button("Toggle Internal") {
        internalFlag.toggle()
      }
      .mobileButtonStyle(DazzUIMobile.ButtonStyle.filled)
      Text(internalFlag ? "On" : "Off")
      Icon(.search, size: 16, tone: Tone.accent)
      Badge("New", tone: .info)
      Banner("Notice", tone: .warning)
      Callout("Heads up", tone: .neutral)
      EmptyState(title: "Empty", description: "No items")
      Toast("Saved", tone: .success)
      Avatar(name: "Ada Lovelace")
      IconButton(.bell, accessibilityLabel: "Alerts") {}
      QRCode("https://dazzlabs.dev")
    }
  }
}

private struct DualImportCollidingProbe: View {
  @State private var selectedTab = 0
  @State private var pickedColor: UInt32 = 0xFF336699
  @State private var nativeColor = SwiftUI.Color.blue
  @State private var pickedISODate = "2026-06-15"
  @State private var nativeDate = Date(timeIntervalSince1970: 0)

  var body: some View {
    Tabs(selection: $selectedTab) {
      DazzUIMobile.Tab(id: "home", title: "Home", icon: .grid) {
        VStack {
          DazzUIMobile.ColorPicker("Accent", selection: $pickedColor)
          SwiftUI.ColorPicker("Native", selection: $nativeColor)
          DazzUIMobile.DatePicker("ISO", isoDate: $pickedISODate, compact: true)
          SwiftUI.DatePicker("Native", selection: $nativeDate, displayedComponents: .date)
        }
      }
    }
  }
}

private struct DualImportButtonStyle: SwiftUI.ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
  }
}

private struct DualImportHostProbe: View {
  @State private var isEnabled: Bool

  init(isEnabled: Bool) {
    _isEnabled = State(initialValue: isEnabled)
  }

  var body: some View {
    DualImportBindingProbe(isEnabled: $isEnabled)
      .buttonStyle(DualImportButtonStyle())
  }
}

final class ExportsCompatibilityTests: XCTestCase {
  @MainActor
  func testDualImportResolvesBarePropertyWrappersAndQualifiedSymbols() {
    var value = false
    let binding = Binding(get: { value }, set: { value = $0 })
    let probe = DualImportBindingProbe(isEnabled: binding)
    let colliding = DualImportCollidingProbe()
    let qualifiedBinding: DazzUIMobile.Binding<Bool> = binding
    let _: SwiftUI.State<Bool>.Type = DazzUIMobile.State<Bool>.self
    let _: SwiftUI.ViewBuilder.Type = DazzUIMobile.ViewBuilder.self
    let _: (any SwiftUI.View).Type = (any DazzUIMobile.View).self
    let _: DazzUIMobile.ButtonStyle = .filled
    let _: any SwiftUI.ButtonStyle.Type = DualImportButtonStyle.self
    let _: DazzUIMobile.ColorPicker.Type = DazzUIMobile.ColorPicker.self
    let _: SwiftUI.ColorPicker<SwiftUI.Text>.Type = SwiftUI.ColorPicker<SwiftUI.Text>.self
    let _: DazzUIMobile.DatePicker.Type = DazzUIMobile.DatePicker.self
    let _: SwiftUI.DatePicker<SwiftUI.Text>.Type = SwiftUI.DatePicker<SwiftUI.Text>.self
    let _: DazzUIMobile.Tab.Type = DazzUIMobile.Tab.self

    qualifiedBinding.wrappedValue = true
    XCTAssertTrue(value)
    XCTAssertNotNil(colliding)
    XCTAssertNotNil(ImageRenderer(content: probe).cgImage)
    XCTAssertNotNil(ImageRenderer(content: DualImportHostProbe(isEnabled: value)).cgImage)
  }
}
#endif
