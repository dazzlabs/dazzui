# DazzUI Mobile Example

A runnable pure-SwiftUI iPhone and iPad component gallery authored directly
with native SwiftUI controls over the adjacent `DazzUIMobile` package, with
zero UIKit dependencies and no code generator. The Xcode project and shared
**Example** scheme are committed, so Xcode is all you need to run it.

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

- `ExampleApp.swift` — Pure-SwiftUI `@main` application entry point.
- `ExampleContentView.swift` — Two-tab gallery (**Components** and **Themes**)
  with search, categorized component listings, live `ThemeFamily` (drawn and
  imported), `AppearanceMode` (System / Light / Dark), `ThemeVariant`
  (Tinted / Minimal), and `IconPack` (Phosphor / Lucide) switching, plus
  semantic `MobileTone` previews.
- `ExampleRegistry.swift` — Registry of all 26 hand-authored native SwiftUI
  component examples across Actions, Inputs, Selection, Navigation,
  Presentation, and Display, each paired with a pure-SwiftUI `ExampleIcon`.
- `IconPacks.swift` — Pure-SwiftUI Phosphor (default) and Lucide vector icon
  packs wired into `DazzUIMobile`'s `IconProvider` (`.icons(_:)`) and
  `.exampleIconPack(_:)`, replacing SF Symbols across the entire gallery.
- `Examples/*.swift` — Interactive native SwiftUI examples styled with
  `@Environment(\.mobilePalette)`, `.mobileTheme(_:mode:variant:)`, and
  `ExampleIconView` / `ExampleLabel` / `Icon`:
  `ActionsExamples.swift`, `InputsExamples.swift`, `SelectionExamples.swift`,
  `NavigationExamples.swift`, `PresentationExamples.swift`, and
  `DisplayExamples.swift`.
- `Tests/ExampleTests.swift` — Pure-SwiftUI unit tests using `ImageRenderer`
  to verify registry integrity and rendering across all 26 examples, both
  `.phosphor` and `.lucide` icon packs, drawn theme families, light/dark
  colour schemes, and `.tinted`/`.minimal` variants.

## Tests

Build and run the unit test suite against an available simulator UUID from
`xcrun simctl list devices available`:

```sh
xcodebuild -project Example.xcodeproj -scheme Example \
  -destination 'platform=iOS Simulator,id=<UUID>' \
  -derivedDataPath .build/xcode CODE_SIGNING_ALLOWED=NO test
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
