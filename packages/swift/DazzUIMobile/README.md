# DazzUI Mobile

Cross-platform native mobile components in Swift backed by the `ds` colour
schemes. Targets iOS 16+ (with macOS 13+ support for package tests and
previews), Android (via `SwiftCompose` -> Jetpack Compose Material 3), and
HarmonyOS (via `SwiftArkUI` -> ArkUI `WithTheme`). The Swift module and
library product are both `DazzUIMobile`; on Apple platforms there are zero
external dependencies and zero UIKit usage.

## Single-import compositional API

Apps import only `DazzUIMobile`:

```swift
import DazzUIMobile

struct ContentView: View {
  @State private var enabled = false

  var body: some View {
    NavigationPage(title: "Welcome") {
      List {
        Section("Preferences") {
          Toggle("Notifications", isOn: $enabled)
          Button("Continue") { }
            .mobileButtonStyle(.filled)
        }
      }
      .mobileGroupedList()
    }
    .mobileTheme(.lime, isDark: false, variant: .tinted)
  }
}
```

`Sources/DazzUIMobile/Exports.swift` re-exports four framework primitives:
`View`, `ViewBuilder`, `State`, and `Binding`. On Apple platforms they alias
system `SwiftUI` directly with zero external dependencies. On Android and
HarmonyOS they alias `SwiftCompose` and `SwiftArkUI` (backed by
`CrossUICore`).

## Package layout

```
Sources/DazzUIMobile/
  Exports.swift           View / ViewBuilder / State / Binding re-exports
  Theme/
    Generated/            ds-generated Colors, Palette, ThemeFamily, NativeColorSchemes
    AppearanceMode.swift  system / light / dark mode
    ColorSwatch.swift     SwiftUI shade ramp storage
    MobileSurfaces.swift  Material 3 and ArkUI surface level projections
    MobileTone.swift      semantic emphasis tones + ThemeFamily.drawn
    PaletteSemantics.swift SwiftUI Palette derived roles and swatch colors
    Theme+SwiftUI.swift   .mobileTheme / .mobileGroupedList / .mobileBackground
    Theme+Compose.swift   Compose Theme scope and lexically scoped render context
    Theme+ArkUI.swift     ArkUI WithTheme scope and lexically scoped render context
  Views/<Type>/           per-component public API + (+SwiftUI/+Compose/+ArkUI) adaptations
```

Where Apple's SwiftUI API matches directly, `DazzUIMobile` aliases the native
type directly (`Toggle`, `Button`, `ButtonRole`, `Text`, `VStack`, `HStack`,
`HorizontalAlignment`, `List`, `Section`, `Slider`, `Stepper`,
`DisclosureGroup`, `ForEach`, `Group`, `Spacer`, `Divider`). Cross-platform
semantic views (`Checkbox`, `RadioGroup`, `SegmentedPicker`, `Select`,
`FilterChip`, `TextInput`, `TextArea`, `SearchField`, `MobileDatePicker`,
`MobileColorPicker`, `ActionMenu`, `InfoPopover`, `WebLink`, `Badge`, `Card`,
`ProgressIndicator`, `ListRow`, `Flow`, `ColumnGrid`, `AdaptiveGrid`,
`PullToRefresh`, `SwipeRow`, `NavigationPage`, `MobileTabs`, `MobileIcon`,
and `.mobileSheet` / `.mobileAlert` / `.mobileActionSheet`) live in their own
`Views/<Type>/` folders with platform adaptations.

Components work with system default styling out of the box — `.mobileTheme` is
optional. Platform-transient interaction state (popover presentation, Android
dropdown open state, Apple text-editor focus, and toast auto-dismissal) is
owned internally by each control rather than by shared app models.

For migrating from the legacy `DazzMobileNode` / `Unified/` API, see
[MIGRATION.md](MIGRATION.md).

## Theming

Cobalt (`.cobalt`), Lime (`.lime`), Frost (`.frost`), Graphite (`.graphite`),
Ember (`.ember`), and Nocturne (`.nocturne`) each have light and dark palettes,
alongside imported Omarchy theme families.

On Apple platforms, `.mobileTheme` applies the selected action colour through
SwiftUI's `.tint` and publishes the palette and variant through
`@Environment(\.mobilePalette)` and `@Environment(\.mobileThemeVariant)`.
Existing overloads (`mobileTheme(_:colorScheme:variant:)` and
`mobileTheme(_:mode:variant:)`) remain supported alongside the cross-platform
`mobileTheme(_:isDark:variant:iconPack:)` modifier.

On iOS, `.mobileGroupedList()` uses inset grouped lists with system row
backgrounds and separators (tinting only the canvas in `.tinted` and keeping
system backgrounds in `.minimal`). `.mobileBackground()` paints a custom
surface and hides the scroll background when explicitly desired.

## Icons

`DazzUIMobile` uses a zero-dependency vector icon system with no SF Symbols or
UIKit dependency:

- **Cross-platform icons**: `MobileIcon(_:size:tone:description:)` renders
  embedded Phosphor (filled 256×256) or Lucide (stroked 24×24) vector paths
  switched via `MobileIconPack` on iOS, Android, and HarmonyOS.
- **SwiftUI chrome icon provider**: `SystemIcon`, `IconGlyph`, `IconSet`,
  `IconProvider`, `Icon`, and `.icons(...)` remain available for Apple hosts
  that override individual chrome glyphs or plug in custom SwiftUI views.

```swift
ContentView()
  .icons([
    .search: .stroke(viewBox: 24, lineWidth: 2, commands: [
      .move(21, 21),
      .line(16.66, 16.66),
    ]),
  ])
```

## Generation and validation

`pnpm tokens` at the repository root regenerates `Sources/DazzUIMobile/Theme/Generated/`.
Never edit generated files directly.

```sh
cd packages/swift/DazzUIMobile
swift test
bash Scripts/test-renderers.sh /path/to/crossswift
xcodebuild -scheme DazzUIMobile -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

`Scripts/test-renderers.sh` compiles the Compose and ArkUI backends in two
separate isolated temporary packages (`DAZZ_PROBE_COMPOSE` and
`DAZZ_PROBE_ARKUI`) against a CrossSwift checkout providing `CrossUICore`,
`CrossUIBridge`, `SwiftCompose`, and `SwiftArkUI` (preventing symbol
collisions between backends and keeping CrossSwift out of `Package.swift`).

React geometry conformance does not apply: native component rendering is
deliberately owned by the OS.

## Example & CrossXcodeBuild

`Example/UnifiedGallery.swift` implements `UnifiedGallery: View` using only
`import DazzUIMobile` (zero `#if` platform conditionals), with `@State` /
`@Binding` across all four tabs (**Catalog**, **Flows**, **Adaptive**, and
**Themes**). `ExampleApp.swift`, `Entry.Android.swift`, and
`Entry.Harmony.swift` mount `UnifiedGallery()` directly into SwiftUI,
`ComposeSession`, and `ArkUISession`.

```sh
open packages/swift/DazzUIMobile/Example/Example.xcodeproj
crossxcodebuild -project Example/Example.xcodeproj -scheme Example -destination generic/platform=Android build
crossxcodebuild -project Example/Example.xcodeproj -scheme Example -destination generic/platform=HarmonyOS build
```

See [Example/README.md](Example/README.md) for simulator, device, and test
commands.
