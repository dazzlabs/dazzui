# SwiftUI example

The DazzUI SwiftUI gallery uses one Xcode project across all three desktops.
Set up the [desktop dependencies](../README.md#desktop-dependencies) first.
Run the commands below from this `Example/` directory.

## macOS

Open it in Xcode and press ⌘R:

```bash
open Example.xcodeproj
```

That is the intended way in. The project builds a real `.app` bundle, so the
example runs, debugs and profiles like any other Mac app.

From the command line, the same scheme:

```bash
xcodebuild -project Example.xcodeproj -scheme Example -destination 'platform=macOS' -derivedDataPath .build/xcode build
open .build/xcode/Build/Products/Debug/Example.app
```

Sources are picked up from `Sources/Example` by a synchronised folder
reference, so a new file in that directory joins the target with no project
edit.

The app resolves `DazzUI` by path, so it always builds the working copy
beside it rather than a published version.

In the theme panel, **Scaling** switches the entire gallery between 85%,
100% (default), 110% and 115%. The selection survives changes to palette, appearance
and sizing mode while the window is open.

The gallery starts with system sizing: AppKit's preferred typography and native
control measurements, independent from the selected palette. **Follow system
sizing** in the theme panel switches back to the shared design geometry. Pass
`-design-sizing` to start with design metrics. **Use native menus** in the same
panel switches ordinary menus to AppKit while keeping their triggers and
fields in the gallery's layout. Search suggestions remain custom. On macOS 26+,
**Use Liquid Glass** enables `.surfaceMaterial(.glass)` for **Button**,
**IconButton**, **SegmentedControl**, **Switch**, **Slider**, **Toggle**,
**ToggleGroup**, **PillTabs**, **SplitButton**, interactive **Tag** controls,
**Checkbox**, **Radio**, **SearchField**, **NumberField**, single-line
**TextField**, **Select**, **Combobox**, **DateRangePicker**, **DatePicker**,
**TimePicker**, **PasswordField**, **ShortcutRecorder**, **OtpField**,
**TokenField**, **InputGroup** and **EditableText**.
The Toggle page also shows ToggleGroup. DatePicker includes TimePicker and
Calendar. Search by component name or example title to find a specific state,
or launch with `-page notification-center` to try the notification history.
Pass `-glass` to start with it enabled. Try changing segments or dragging a
range slider. The window background and layout stay the same. Reduce
Transparency keeps the controls solid.

## Windows

Use the [Windows launch script](../README.md#windows-through-crossswift)
to build the same scheme and open the gallery.

```powershell
..\scripts\run-windows.ps1
```

## Linux

The gallery uses CrossSwift and NativeAPI with GTK 4 on Wayland or X11.
On an Omarchy machine it follows the machine's current
Omarchy theme and `shell.toml` sizes by default (offered under **This
machine** in the theme panel) unless `-theme` is passed.

Install Swift and the development packages. On Ubuntu use `build-essential`,
`pkg-config`, `libgtk-4-dev`, `libsqlite3-dev`, `libx11-dev` and `libxi-dev`.
On Arch use `base-devel`, `pkgconf`, `gtk4`, `sqlite`, `libx11` and `libxi`.

```bash
export CROSS_SWIFTUI_PATH=/path/to/crossswift
export NATIVEAPI_SWIFT_PATH=/path/to/nativeapi/bindings/swift
swift run --package-path "$CROSS_SWIFTUI_PATH" crossxcodebuild \
  -project Example.xcodeproj -scheme Example -configuration Release \
  -derivedDataPath .build/linux CODE_SIGNING_ALLOWED=NO build
.build/linux/Build/Products/Release/Example/Example -page calendar -theme cobalt-dark
```

Pass `--smoke` to open the window and exit after three seconds.

## WebAssembly

Build the SwiftUI gallery from `Example.xcodeproj` via CrossSwiftUI's
`xcodebuild` driver with the Swift.org Swift 6.4.2 toolchain, its matching
[WebAssembly SDK](https://www.swift.org/documentation/articles/wasm-getting-started.html),
and Node.js with npm. The build script finds the sibling
`libnativeapi/crossswift` checkout or uses `CROSS_SWIFTUI_PATH` if set.

Run these commands from the Example directory.

```bash
./tool/build-web.sh
python3 -m http.server 8766 --bind 127.0.0.1 --directory .build/web
```

Pass `debug` (`./tool/build-web.sh debug`) for a faster unoptimised build.
Open [the gallery](http://127.0.0.1:8766/) or start on a specific page
with [`?page=button&theme=ember-dark`](http://127.0.0.1:8766/?page=button&theme=ember-dark).
The static output includes the compiled Swift app, browser runtime, and
tree-shaken Fluent SVG icons. It uses design sizing and custom menus.

## How it is organised

The React example's window, drawn with this package: the component list,
the document under its toolbar, the theme panel. The gallery combines the
portable stories compiled by `pnpm codegen` with native SwiftUI demos for
desktop components and interactions outside the shared story format.

```
Sources/Example/
  Main.swift        the app; `-page button -theme ember-dark` opens a page
  App.swift         the page and the theme, and the window that shows them
  Stories/          generated portable stories and Index.swift
  NativeStories/    SwiftUI pages and additions to portable pages
  Views/            the window: shell, theme panel, theme preview, resizer,
                    brand, the stage stories arrange with (React's components/)
  Lib/
    GalleryStories.swift  combines native and generated pages for the shell
    Story.swift     the story type, decoded from what codegen wrote
    Scene.swift     draws a compiled scene: its slots, its events, its tree
    Mapping.swift   how each React component a story uses is drawn here
    Themes.swift    generated — the theme list, as React groups it
    Glyphs.swift    generated — the Fluent glyphs the stories name
    Location.swift  the page and theme the app was launched on
Tests/ExampleTests/
  StoriesTests.swift    every preview and example, in light and dark
```

Change a portable story in the React example and regenerate it. A component or
prop a story uses that SwiftUI does not map fails generation; map it in
`Lib/Mapping.swift` and list it in `tools/codegen/swiftui.mjs`.

For a React story marked `portable = false`, match its ID, preview, example
titles and order in `NativeStories/` and register the page in
`NativeStoriesIndex.swift`. Add examples to an existing page through
`NativeStories.extensions`. Keep macOS-only controls inside `#if os(macOS)`.

The tests run from the same scheme:

```bash
xcodebuild -project Example.xcodeproj -scheme Example -destination 'platform=macOS' -derivedDataPath .build/xcode test
```

`SystemSizingTests` verifies native measurements, all-theme scaling at 100%,
150% and 225%, unchanged color/recipe/stroke/timing values, and notification-driven
updates preserving the native editor and its selection. It also renders all native and generated
story previews in light and dark at 225%. These scale fixtures do not modify
system preferences.

`MenuPresentationTests` verifies default and nested scopes, live propagation
through dialogs and floating panels, native item conversion, selection and
cancellation in real AppKit tracking loops, keyboard dispatch, menubar switching,
mode changes and teardown. It also checks that native mode preserves trigger
geometry and leaves Combobox and Autocomplete suggestions custom and editable.
Run just these checks with `-only-testing:ExampleTests/MenuPresentationTests`.

## Conformance

`tool/conformance.sh --out <dir>` is the SwiftUI collector `pnpm conformance`
runs: `Tests/ExampleTests/ConformanceCollector.swift` draws every scene of
`tools/conformance/scenes.json` and writes what it can read of them — their
boxes and pictures. See [`specs/conformance.md`](../../../../specs/conformance.md).
Run without it, the test skips itself.
