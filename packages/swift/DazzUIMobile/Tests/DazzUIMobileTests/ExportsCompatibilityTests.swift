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
      Text(internalFlag ? "On" : "Off")
    }
  }
}

private struct DualImportHostProbe: View {
  @State private var isEnabled: Bool

  init(isEnabled: Bool) {
    _isEnabled = State(initialValue: isEnabled)
  }

  var body: some View {
    DualImportBindingProbe(isEnabled: $isEnabled)
  }
}

final class ExportsCompatibilityTests: XCTestCase {
  @MainActor
  func testDualImportResolvesBarePropertyWrappersAndQualifiedSymbols() {
    var value = false
    let binding = Binding(get: { value }, set: { value = $0 })
    let probe = DualImportBindingProbe(isEnabled: binding)
    let qualifiedBinding: DazzUIMobile.Binding<Bool> = binding
    let _: SwiftUI.State<Bool>.Type = DazzUIMobile.State<Bool>.self
    let _: SwiftUI.ViewBuilder.Type = DazzUIMobile.ViewBuilder.self
    let _: (any SwiftUI.View).Type = (any DazzUIMobile.View).self

    qualifiedBinding.wrappedValue = true
    XCTAssertTrue(value)
    XCTAssertNotNil(ImageRenderer(content: probe).cgImage)
    XCTAssertNotNil(ImageRenderer(content: DualImportHostProbe(isEnabled: value)).cgImage)
  }
}
#endif
