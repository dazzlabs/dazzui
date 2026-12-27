#if canImport(SwiftUI)
import DazzUIMobile
import XCTest

private struct SingleImportProbe: View {
  @State private var selection = 0
  @State private var color: UInt32 = 0xFF336699
  @State private var isoDate = "2026-06-15"
  @State private var text = ""
  @State private var isSheetPresented = false

  var body: some View {
    let style: ButtonStyle = .filled
    let shape: ButtonShape = .capsule
    let tone: Tone = .accent
    let detent: SheetDetent = .medium
    let progressStyle: ProgressStyle = .circular
    let textStyle: TextStyle = .headline
    let submitAction: SubmitAction = .done
    let iconPack: IconPack = .phosphor
    let iconName: IconName = .search
    let path: [PathCommand] = [.move(0, 0), .line(10, 10)]
    let glyph = VectorGlyph.fromPathCommands(path, viewBox: 24)
    let badge: TabBadge = .count(3)
    let action = FeedbackAction("Retry") {}
    let sheetAction = SheetAction("Close") {}
    let _ = DateCodec.isoDate(fromEpochSeconds: 0)
    let _ = SystemTheme.isDark
    let _: MaterialColorScheme = ThemeFamily.lime.materialColorScheme(isDark: false)
    let _: ArkUIColorScheme = ThemeFamily.lime.arkUIColorScheme(isDark: false)
    let _ = (detent, progressStyle, iconPack, iconName)

    return Tabs(selection: $selection) {
      Tab(
        id: "main",
        title: "Main",
        icon: .grid,
        destination: TabDestination(id: "detail", title: "Detail", onBack: {}) {
          Text("Detail")
        },
        badge: badge
      ) {
        VStack {
          Text("Hello").mobileStyle(textStyle).mobileTone(tone)
          Button("Go") {}.mobileButtonStyle(style, shape: shape)
          ColorPicker("Color", selection: $color)
          DatePicker("Date", isoDate: $isoDate, compact: true)
          TextInput("Name", text: $text, submitAction: submitAction)
          Icon(iconName, size: 18, tone: tone)
          Icon(glyph: glyph, size: 18, tone: tone)
          Callout("Notice", tone: tone, action: action)
        }
        .mobileSheet(isPresented: $isSheetPresented, closeAction: sheetAction) {
          Text("Sheet")
        }
      }
    }
  }
}

final class SingleImportCompatibilityTests: XCTestCase {
  @MainActor
  func testSingleImportResolvesUnprefixedTypesBare() {
    let view = SingleImportProbe()
    let renderable = VStack {
      Text("Hello").mobileStyle(TextStyle.headline).mobileTone(Tone.accent)
      Button("Go") {}.mobileButtonStyle(ButtonStyle.filled, shape: ButtonShape.capsule)
      Icon(.search, size: 18, tone: .accent)
      Callout("Notice", tone: .info, action: FeedbackAction("Retry") {})
    }
    XCTAssertNotNil(view)
    XCTAssertNotNil(ImageRenderer(content: renderable.frame(width: 390, height: 220)).cgImage)
  }
}
#endif
