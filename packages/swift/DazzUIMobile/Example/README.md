# DazzUI Mobile Example

iOS, Android and HarmonyOS open the same Unified Gallery. The platform
entry points use SwiftUI, Jetpack Compose and ArkUI to render the shared
model and screens in `UnifiedGallery.swift`. Each window or session has its
own state. Use the [mobile build commands](../README.md#mobile-builds-with-crossxcodebuild)
for Android and HarmonyOS.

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

- **Catalog** includes search, seven component modules, an interactive
  inspector, and examples of validation and modal presentation.
- **Flows** includes a release form and a queue with loading, empty,
  error and populated states.
- **Adaptive** shows responsive grids and a choice of column widths.
- **Themes** switches light and dark appearance, Tinted and Minimal
  surfaces, theme families, and Phosphor and Lucide icons.

Add screens and interactions to `UnifiedGallery.swift`. Keep the host
entry points (`ExampleApp.swift`, `Entry.Android.swift`, and
`Entry.Harmony.swift`) focused on session lifetime and rendering.

## Tests

Use an iPhone simulator UUID from `xcrun simctl list devices available` to
run the unit tests and the launch test. The launch test checks that the app
opens the shared Catalog, displays all four tabs and returns from Buttons.

```sh
xcodebuild -project Example.xcodeproj -scheme Example \
  -destination 'platform=iOS Simulator,id=<UUID>' \
  -derivedDataPath .build/xcode -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

## Project configuration

`project.yml` is the XcodeGen source for `Example.xcodeproj`. After changing
project configuration or adding/removing source files, regenerate the
checked-in project with:

```sh
xcodegen generate
```

XcodeGen (2.46+) is only needed when modifying `project.yml` or the file layout;
opening, building, and running the committed project requires only Xcode.
