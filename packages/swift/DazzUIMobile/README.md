# DazzUI Mobile

Native SwiftUI controls with the `ds` colour schemes. iOS 16+ (iPhone
and iPad), with macOS 13+ support for package tests and previews. The Swift
module and library product are both `DazzUIMobile`; there are no external
dependencies and zero UIKit usage.

Add this directory as a local Swift package in Xcode and link its library to
your app target:

```swift
import SwiftUI
import DazzUIMobile

struct ContentView: View {
  var body: some View {
    NavigationStack {
      Form {
        Button("Continue") { }
          .buttonStyle(.borderedProminent)
      }
      .navigationTitle("Welcome")
    }
    .mobileTheme(.lime, mode: .system, variant: .tinted)
  }
}
```

`mobileTheme` applies the selected action colour through SwiftUI's `.tint`
and publishes the palette and variant through `@Environment(\.mobilePalette)`
and `@Environment(\.mobileThemeVariant)`. SwiftUI chooses the foreground
hierarchy, materials, list backgrounds and control geometry.

Cobalt (`.cobalt`), Lime (`.lime`), Frost (`.frost`), Graphite (`.graphite`),
Ember (`.ember`), and Nocturne (`.nocturne`) each have light and dark palettes,
alongside imported Omarchy theme families. The modifier follows the system
appearance by default; pass `colorScheme:` or `mode:` (via ``AppearanceMode``)
to override light or dark, and `variant:` (via ``ThemeVariant``) to choose
between `.tinted` (family-tinted surfaces) and `.minimal` (neutral surfaces
with family accents). Place `.mobileTheme` on the scene's root view so
navigation and presentations inherit it.

On iOS, apply `.mobileGroupedList()` to a `List` for inset groups with system
row backgrounds and separators. Tinted uses a family canvas behind the
groups, limiting dark canvas brightness so rows remain distinct. Minimal
keeps the system list background.

Use the palette for app-owned content such as colour samples and status
indicators. The optional `.mobileBackground()` modifier explicitly paints a
custom surface and hides the scroll background. Leave it off standard lists
and forms to retain the platform appearance.

Buttons, toggles, pickers, lists, forms, navigation, menus and sheets are
pure SwiftUI components. Use their native styles, roles and accessibility APIs.
System typography, spacing, geometry, materials, disabled states and destructive
colours stay system-owned. Tint support varies by native component and style.
There are no replacement controls, custom control styles, UIKit wrappers or
external icon dependencies.

## Icons

`DazzUIMobile` uses the same zero-dependency icon system as desktop `DazzUI`.
Semantic chrome icons are referenced through `SystemIcon` and default to
embedded Phosphor Icons (regular weight, MIT License) vector paths rendered
with pure SwiftUI `Shape` / `Path` (inheriting the ambient `.foregroundStyle`
and `@Environment(\.iconSize)`, which defaults to 16 pt).

Hosts can replace all or any subset of icons through `.icons(...)` or
`IconProvider` (nested scopes merge with their parent), and pass any icon
source to `Icon` through `IconGlyph`:

- Built-in semantic chrome icon: `Icon(.search)` or `IconGlyph.semantic(.search)`
- Filled or stroked vector paths: `IconGlyph.vector(...)` / `IconGlyph.stroke(...)`
- Any SwiftUI `Image` (asset catalog or custom bundle): `IconGlyph.image(Image(...))`
- Arbitrary SwiftUI views: `IconGlyph.view { MyCustomGlyph() }`

```swift
ContentView()
  .icons([
    .search: .stroke(viewBox: 24, lineWidth: 2, commands: [
      .move(21, 21),
      .line(16.66, 16.66),
    ]),
  ])
```

For app-owned content, read semantic colours such as
`palette.colorContent`, `palette.accentText`, `palette.accentSurface`,
`palette.dangerSurface`, `palette.dangerHairline`, `palette.warnSurface`,
`palette.successSurface`, `palette.separator`, `palette.grouped`, and
`palette.cell` (plus `palette.fill(for:)`, `palette.onFill(for:)`,
`palette.ink(for:)`, `palette.surface(for:)`, `palette.hairline(for:)` for
``MobileTone``, and `family.swatchColors(for:systemColorScheme:variant:)`
for swatch colour roles) and apply them with standard SwiftUI modifiers
(`foregroundStyle`, `background`, `listRowBackground`).

## Unified Cross-Platform API & Native Renderers

`DazzUIMobile` also ships a pure-Swift semantic mobile DSL (`Sources/DazzUIMobile/Unified/`)
with three native platform renderers that dispatch directly to each OS's stock
controls using `ds`-generated color schemes (`Palette`, `MobileMaterialColorScheme`,
and `MobileArkUIColorScheme`):

- `DazzMobileDSL.swift` — pure Swift (zero `SwiftUI` or `Foundation` imports)
  declarative tree (`DazzMobileNode`, `@DazzMobileBuilder`, `DazzMobileThemeScope`,
  `DazzMobileTabs`, `DazzMobileNavigationPage` / `DazzMobileScreen` with back
  navigation, title mode, and native toast/snackbar support, `DazzMobileList`,
  `DazzMobileSection`, `DazzMobileListItem`, `DazzMobilePullToRefresh`,
  `DazzMobileSwipeRow`, `DazzMobileButton`, `DazzMobileSwitch`,
  `DazzMobileCheckbox`, `DazzMobileRadioGroup`, `DazzMobileSlider`,
  `DazzMobileTextInput` / `DazzMobileTextField` with validation and IME submit,
  `DazzMobileTextEditor` with multiline editing and focus events,
  `DazzMobileFlow` for wrapping tags, `DazzMobileSearchField`, `DazzMobileSelect`, `DazzMobileDatePicker`,
  `DazzMobileSegmented`, `DazzMobileChip`, `DazzMobileBadge`,
  `DazzMobileProgress`, `DazzMobileCard`, `DazzMobileGrid`,
  `DazzMobileAdaptiveGrid`, `DazzMobileSheet`, `DazzMobileAlert`,
  `DazzMobileActionSheet`, and `DazzMobileIcon` with embedded Phosphor and
  Lucide vector SVG paths).
- `DazzMobileSwiftUIRenderer.swift` (`#if canImport(SwiftUI)`) — renders
  `DazzMobileNode` into stock Apple SwiftUI views (`DazzMobileSwiftUIView` /
  `renderDazzMobileToSwiftUI`) with `.mobileTheme` and pure-SwiftUI `Path`
  vectors (zero UIKit, zero SF Symbols).
- `DazzMobileComposeRenderer.swift` (`#if canImport(SwiftCompose)`) — renders
  `DazzMobileNode` into `SwiftCompose` Material 3 elements
  (`renderDazzMobileToCompose`) fed directly from
  `ThemeFamily.materialColorScheme(isDark:variant:)`.
- `DazzMobileArkUIRenderer.swift` (`#if canImport(SwiftArkUI)`) — renders
  `DazzMobileNode` into `SwiftArkUI` HarmonyOS ArkUI elements
  (`renderDazzMobileToArkUI`) fed directly from
  `ThemeFamily.arkUIColorScheme(isDark:variant:)`.

`Example/UnifiedGallery.swift` is a single-codebase gallery importing only
`DazzUIMobile` (zero `import SwiftUI`, zero `#if os(...)`) that runs natively
on iOS (inside `Example.xcodeproj`), Android (via `SwiftCompose` -> Jetpack
Compose Material 3), and HarmonyOS (via `SwiftArkUI` -> ArkUI `WithTheme`).

## Generation and validation

`pnpm tokens` at the repository root regenerates the committed `Generated/`
sources. The SwiftUI generator shares colour conversion, ramp resolution and
mode composition with the desktop port; mobile receives only colours and the
ds filled action's shade. It does not import `DazzUI` or desktop geometry.
Never edit generated files directly.

```sh
cd packages/swift/DazzUIMobile
swift test
xcodebuild -scheme DazzUIMobile -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

React geometry conformance does not apply: native component rendering is
deliberately owned by the OS.

## Example

`Example/Example.xcodeproj` is a runnable pure-SwiftUI iPhone and iPad gallery
app authored directly with native SwiftUI controls (no code generator and zero
UIKit), already linked to this local package. From the repository root:

```sh
open packages/swift/DazzUIMobile/Example/Example.xcodeproj
```

Select the **Example** scheme and an iPhone or iPad simulator, then press
**⌘R**. No package setup or signing team is needed for the simulator.

The interactive gallery covers 26 native SwiftUI component examples across six
categories (Actions, Inputs, Selection, Navigation, Presentation, Display),
all drawn and imported theme families, system/light/dark appearance modes,
both `.tinted` and `.minimal` variants, and a live **Phosphor / Lucide** icon
pack switcher rendered purely with `DazzUIMobile`'s `Icon` vector system. See
[Example/README.md](Example/README.md) for CLI build, launch, and test commands.

## Mobile builds with CrossXcodeBuild

`Example/UnifiedGallery.swift` contains the shared model and UI. The iOS example uses SwiftUI.
`Entry.Android.swift` and `Entry.Harmony.swift` create a new model per session and connect
state changes to the SwiftCompose and SwiftArkUI renderers. CrossXcodeBuild selects the entry
by destination. From this package, with the CrossSwift CLI installed, run:

```sh
crossxcodebuild -project Example/Example.xcodeproj -scheme Example -destination generic/platform=Android build
crossxcodebuild -project Example/Example.xcodeproj -scheme Example -destination generic/platform=HarmonyOS build
```

Each renderer imports its own framework and uses unprefixed component names. Run `swift test`
for the shared Swift tests and build both destinations to exercise the platform renderers.
