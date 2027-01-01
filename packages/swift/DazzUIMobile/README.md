# DazzUI Mobile

Cross-platform native mobile components in Swift backed by the `ds` colour
schemes. Targets iOS 16+ (with macOS 13+ support for package tests and
previews), Android (via `SwiftCompose` -> Jetpack Compose Material 3), and
HarmonyOS (via `SwiftArkUI` -> ArkUI `WithTheme`). The Swift module and
library product are both `DazzUIMobile`; the components use NativeAPI for platform services and have no direct UIKit dependency.

The Swift package resolves NativeAPI from
`../../../../../libnativeapi/nativeapi/bindings/swift` relative to this directory.
Set `NATIVEAPI_SWIFT_PATH` to the absolute path to the Swift binding for a
different checkout. Initialize NativeAPI’s `core` submodule before building.
`WebLink` uses the same HTTPS validation, URL opener and share service on
all three backends. Unavailable actions render as text.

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
    .mobileTheme(isDark: false, variant: .tinted)
  }
}
```

`Sources/DazzUIMobile/Exports.swift` re-exports four framework primitives:
`View`, `ViewBuilder`, `State`, and `Binding`. On Apple platforms they alias
system `SwiftUI` directly. On Android and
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
    MaterialPalette.swift Android colour roles and family selection
    MaterialPaletteData.swift  Generated Android Material palettes
    MobileSurfaces.swift  ArkUI surfaces, shared accents and status colours
    Tone.swift            semantic emphasis tones + ThemeFamily.drawn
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
`FilterChip`, `TextInput`, `TextArea`, `SearchField`, `SearchableList`, `DatePicker`,
`ColorPicker`, `ActionMenu`, `InfoPopover`, `WebLink`, `Badge`, `Card`,
`ProgressIndicator`, `ListRow`, `Flow`, `ColumnGrid`, `AdaptiveGrid`,
`PullToRefresh`, `SwipeRow`, `NavigationPage`, `Tabs`, `Icon`,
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
alongside imported Omarchy theme families. On iOS and HarmonyOS,
`mobileTheme` and the gallery default to Cobalt. Tinted uses each family's
canvas, ink and borders. Minimal switches those roles to neutral colours.
Both variants keep the family action colours. Lime pairs ink with yellow-green text in light
mode and reverses the pair in dark mode.

### Android system colours

The Android Gallery starts with the system appearance and, on Android 12
or newer, the system's light and dark Material palettes. Choose a family
in **Themes** to stop following system colours. Turn **Use system colors**
back on to resume. The **System**, **Light** and **Dark** appearance choices
are independent of the colour source. Older devices use Lime and still
follow night mode. The Android Gallery omits the variant picker and uses
the full palette. The library still supports both Tinted and Minimal.
The iOS and HarmonyOS galleries keep the variant picker.

For your own Compose view, request the host palette in the view body:

```swift
content.mobileTheme(
  .lime, isDark: SystemTheme.isDark ?? false, useSystemColors: true
)
```

The family is the fallback when dynamic colours are unavailable. Omitting
`useSystemColors` keeps the selected family. Use the matching CrossXcodeBuild
revision when building the Android host so it can deliver system colours.

### Manual families

The six Android presets use Material Color Utilities `SchemeNeutral`
(Android SPRITZ, 2025 phone spec, standard contrast). Each family uses
its light primary from ds, except Lime which uses its yellow-green dark
primary. For the surface role, the generator looks up the scheme's tone
in its neutral palette. At tone 99 this lets Material interpolate yellow
hues between tones 98 and 100, keeping light Lime cards close to white.
Similar hues may share a neutral surface. The dots on each card display
the seed, primary and primary container. The library's Minimal variant
keeps the accent with achromatic secondary and surface roles. Imported
families retain their ds actions on neutral surfaces.

After changing the ds colours, refresh the Android tables from this package
with Node 22.15+ or 24+. The colour utility is only needed for generation.

```sh
tools=$(mktemp -d)
npm install --prefix "$tools" --ignore-scripts @material/material-color-utilities@0.4.0
node Scripts/material-palettes.mjs "$tools"
node Scripts/material-palettes.mjs "$tools" --check
```

### iOS and HarmonyOS

Grouped pages use `colorCanvas` for drawn families. Omarchy keeps its original
`colorSurface` to preserve contrast. Filled cards and grouped rows use
`colorSurfaceGrouped`, while elevated cards use `colorSurfaceOverlay`.
Outlined cards have a transparent fill. Dividers and outlines use
`colorBorder`. Theme swatches show the
action colour, its foreground and the page. ArkUI uses a translucent brand
background for list icons and selected tabs.
In the example, open Themes to compare swatches and preview a native sheet.

On Apple platforms, `.mobileTheme` applies the selected action colour through
SwiftUI's `.tint` and publishes the palette and variant through
`@Environment(\.mobilePalette)` and `@Environment(\.mobileThemeVariant)`.
Existing overloads (`mobileTheme(_:colorScheme:variant:)` and
`mobileTheme(_:mode:variant:)`) remain supported alongside the cross-platform
`mobileTheme(_:isDark:variant:iconPack:)` modifier.

On iOS, use `.mobileGroupedList()` with `List(spacing:)` or `SearchableList`
to apply the theme to inset grouped rows and native separators. On iOS 18
and later the rows share one outline per section.
`.mobileBackground()` paints a custom surface and hides the scroll background
when explicitly desired.

## Icons

`DazzUIMobile` uses a zero-dependency vector icon system with no SF Symbols or
UIKit dependency:

- **Cross-platform icons**: `Icon(_:size:tone:description:)` and
  `Icon(glyph:size:tone:description:)` render embedded Phosphor (filled
  256×256) or Lucide (stroked 24×24) vector paths switched via `IconPack` on
  iOS, Android, and HarmonyOS.
- **SwiftUI chrome icon provider**: `SystemIcon`, `IconGlyph`, `IconSet`,
  `IconProvider`, and `.icons(...)` share the same unified `Icon` type for
  Apple hosts that override individual chrome glyphs or plug in custom SwiftUI
  views. Pass `Icon(SystemIcon.search)` or `Icon(.semantic(.search))` to opt
  into the `IconProvider` registry; bare `Icon(.search)` resolves to `IconName`
  consistently on all three platforms.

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
The Android backend requires SwiftCompose `NavigationBar(containerColor:)`.
See [the tested CrossSwift revision](MIGRATION.md#required-merge--release-order-for-remote-ci).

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
