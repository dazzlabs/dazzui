# DazzUI Mobile Example

iOS, Android and HarmonyOS open the same `UnifiedGallery: View` from
`UnifiedGallery.swift`, which imports only `DazzUIMobile` and uses `@State` /
`@Binding` with zero platform conditionals. The host entry points mount
`UnifiedGallery()` directly into SwiftUI (`ExampleApp.swift`),
`ComposeSession` (`Entry.Android.swift`), and `ArkUISession`
(`Entry.Harmony.swift`). Each window or session owns its own independent state.
Use the [mobile build commands](../README.md#example--crossxcodebuild) for
Android and HarmonyOS.

## Run on iOS

From this directory:

```sh
open Example.xcodeproj
```

Select the **Example** scheme, choose an iPhone or iPad simulator, and press
**⌘R**. To run on a physical device, select your development team in the app
target's Signing & Capabilities settings.

## Command line

Build for the simulator:

```sh
xcodebuild -project Example.xcodeproj -scheme Example \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build CODE_SIGNING_ALLOWED=NO build
```

With one simulator booted, install and launch the app:

```sh
open -a Simulator
xcrun simctl install booted .build/Build/Products/Debug-iphonesimulator/DazzUIMobileExample.app
xcrun simctl launch booted dev.dazzlabs.dazzui.mobile.example
```

If no simulator is booted, choose a device from Simulator's **File → Open
Simulator** menu first. If several are booted, replace `booted` with the desired
device UUID from `xcrun simctl list devices booted`.

## Contents

- **Catalog** keeps the search query and list position when returning from
  a module. The ten modules share a collapsible inspector. On iOS, swipe
  from the leading edge or tap the system back button to return.
- **Flows** includes a release form and a queue with loading, empty,
  error and populated states. Tap Ship Date for the native picker.
  Select & Date retains the standalone picker example.
- **Adaptive** shows responsive grids and a choice of column widths.
- **Themes** switches light and dark appearance, Tinted and Minimal
  surfaces, theme families, and Phosphor and Lucide icons.

Add screens and interactions to `UnifiedGallery.swift`. Keep the host
entry points (`ExampleApp.swift`, `Entry.Android.swift`, and
`Entry.Harmony.swift`) minimal: each one simply mounts `UnifiedGallery()`.

### Component coverage

The 26 former iOS examples map to the shared surfaces below. Each host
renders the same values and actions using its own controls.

| Example topics | Shared location |
| --- | --- |
| Buttons | Catalog → Buttons |
| Menus, Context Menus, Links & Share | Catalog → Menus & Links |
| Text Fields | Catalog → Text Input |
| Search | Catalog search field |
| Sliders, Progress & Gauges | Catalog → Slider & Progress |
| Steppers, Color Pickers | Catalog → Stepper & Color |
| Date Pickers, Pickers | Catalog → Select & Date |
| Toggles | Catalog → Toggles & Radio |
| Multi-Selection | Catalog → Segmented & Chips |
| Navigation, Tab View | Catalog detail pages and the four tabs |
| Disclosure, Typography | Catalog → Disclosure & Type |
| Sheets, Alerts, Confirmation Dialogs, Popovers | Catalog → Sheets & Dialogs |
| Lists & Forms, Empty States | Flows and Catalog search results |
| Badges & Status, Grids & Cards | Adaptive |

The color sample uses an opaque sRGB value. SwiftUI presents the system
color picker. Compose and ArkUI expose each RGB channel on a native slider.
Changing the sample does not modify the gallery theme. The link opens
the DazzUI repository and sharing opens the system chooser.

## Tests

Use an iPhone simulator UUID from `xcrun simctl list devices available` to
run unit and UI tests. These check launch, all four tabs, navigation back
from Buttons and both tap and long-press menu selection.

```sh
xcodebuild -project Example.xcodeproj -scheme Example \
  -destination 'platform=iOS Simulator,id=<UUID>' \
  -derivedDataPath .build/xcode -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

From the package root, run these checks against a CrossSwift checkout with
`CrossUICore` (`View` / `ViewBuilder` / `State` / `Binding`) and installed
builds. The Python tests start a fresh app session on the specified device,
confirm window ownership and use the accessibility tree to find each target.
They leave the system share chooser closed.

```sh
bash Scripts/test-renderers.sh /path/to/crossswift
python3 Scripts/test-gallery.py android --device <adb-serial>
python3 Scripts/test-gallery.py harmony --device <hdc-target>
```

The renderer suite compiles Compose and ArkUI in separate isolated packages,
loads each application entry point (`makeComposeSession()` /
`makeArkUISession()`), opens all ten modules and verifies that native event
updates match the shared views and state.

## Project configuration

`project.yml` is the XcodeGen source for `Example.xcodeproj`. After changing
project configuration or adding/removing source files, regenerate the
checked-in project with:

```sh
xcodegen generate
```

XcodeGen (2.46+) is only needed when modifying `project.yml` or the file layout;
opening, building, and running the committed project requires only Xcode.
