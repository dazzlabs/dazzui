# DazzUI

The DazzUI design system for SwiftUI — the platform sibling of
`packages/js/dazzui` and `packages/dart/dazzui`. Same tokens, same themes,
same components.

**`packages/js/dazzui` is the standard.** Every name, prop and metric here is
read off the React source; where the two disagree, the React file wins.

## Using it

A host depends on it by the repository's URL, pinned to a commit — the root
`Package.swift` re-exports this package (and `DazzUIMobile`), since SwiftPM
reads a manifest only at a repository's root:

```swift
.package(url: "https://github.com/dazzlabs/dazzui.git", revision: "<commit>")
```

```swift
import DazzUI

struct ContentView: View {
  var body: some View {
    Button("Translate", variant: .filled) {}
      .theme(.cobaltLight)
  }
}
```

`theme(_:)` scopes a token set to a subtree, the way React's `data-theme`
attribute does. Themes are per-subtree, so several can sit on screen at once.

## Desktop dependencies

All three platforms build `Example/Example.xcodeproj` from local sources.
macOS uses Xcode and Apple's SwiftUI. Windows and Linux use CrossSwift's
`crossxcodebuild` driver. To reproduce the desktop gallery build, use these
revisions in the directories selected by the environment variables below.

| Dependency | Revision | Path |
| --- | --- | --- |
| NativeAPI | [`7c5525a9`](https://github.com/libnativeapi/nativeapi/commit/7c5525a9f9109ba908bb3ade10010d7c0e6b725f) | `NATIVEAPI_SWIFT_PATH` points to `nativeapi/bindings/swift` |
| CrossSwift | [`f0d6217`](https://github.com/crossswift/crossswift/commit/f0d621798e89e62aead9922079024781a3d8a075) | `CROSS_SWIFTUI_PATH` points to `crossswift` on Windows and Linux |

Run `git submodule update --init core` in the NativeAPI checkout after
selecting its revision. This checks out the matching core (`af20d90f`).
By default the DazzUI package looks for `libnativeapi/nativeapi` alongside
`dazzlabs/dazzui`.

## Windows through CrossSwift

Use Swift 6.4.2 or newer, Visual Studio C++ build tools and the Windows SDK.
The launch script runs NativeAPI's `prepare-windows.ps1` to repair core
links that Git checked out as text. Run these commands from the repository root.

```powershell
$env:CROSS_SWIFTUI_PATH = 'C:/src/crossswift'
$env:NATIVEAPI_SWIFT_PATH = 'C:/src/nativeapi/bindings/swift'
pnpm swiftui:windows:build
pnpm swiftui:windows                 # opens the native window
pnpm swiftui:windows -Smoke          # opens and exits after three seconds
```

Without pnpm, run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
packages/swift/DazzUI/scripts/run-windows.ps1` with `-BuildOnly`, `-Smoke`,
`-Configuration debug|release`, `-CrossSwiftUIPath` or `-NativeApiSwiftPath` as
needed. Defaults assume sibling `dazzlabs/dazzui` and
`libnativeapi/{crossswift,nativeapi}` checkouts. Pass `-Page calendar -Theme
cobalt-dark` to open a specific page.

Windows currently uses design sizing, including when `.system` is requested;
it does not subscribe to Windows text-size settings. DPI scaling is native.
The compatibility layer draws text with Windows fonts, approximates shadows
and supports basic rotation/scale/opacity/offset animations. See CrossSwiftUI's
compatibility and divergence documents for details. Windows uses custom menus
and in-window popovers by default. Native menus are available on all three
desktop platforms.

## Linux through CrossSwift

`Example/Example.xcodeproj` builds the full SwiftUI library and gallery on Linux
through `crossxcodebuild` with GTK 4 by default. On an Omarchy machine,
`readOmarchyPalette`, `watchOmarchyPalette` and `OmarchyTheme` (or
`.omarchyTheme(fallback:)`) read `$XDG_STATE_HOME/omarchy/current/` (falling
back to `~/.config/omarchy/current/`) and `shell.toml`, derive the full token
table and shell typography/spacing at run time, and follow live theme switches
and `shell.toml` edits, falling back off Omarchy. See the
[Gallery instructions](Example/README.md#linux) for dependencies and build
commands.

## System sizing on macOS

Use `.theme(.cobaltLight, sizing: .system)` to follow AppKit typography and
control sizes independently from the color family. `ThemeSizing.design` remains
the library default and the geometry used by conformance tests.

System sizing reads `NSFont.preferredFont(forTextStyle: .body, options: [:])`
and `NSFont.systemFontSize(for:)`, then measures rounded native buttons in the
mini, small, regular and large control sizes. Those measurements supply the
four shared control profiles. Typography, line height, spacing, icons and layout
lengths follow the preferred body-font scale. Colors, recipes, corners, strokes,
focus rings, ratios and animation timings retain their design values. AppKit
and SwiftUI handle display scaling separately.

The modifier refreshes on application activation, font-set and accessibility
display notifications. While its scene is active it also checks the preferred
body font size once per second on one shared timer, since AppKit has no
dedicated preferred-text-size change notification; native buttons are measured
again only when that size or one of those notifications says the reading is
stale, and the reading is shared by every modifier in the process. Equal themes
share one resolved token table, so an unchanged theme does not invalidate the
views that read it. It updates the environment in place, preserving view identity and
editing state. It reads the metrics reported by AppKit; it does not read private
preference keys or change the user's system settings.

`Theme(name, sizing: .system)` creates a snapshot on the main actor. Use the view
modifier for automatic updates. A nested `.theme(name)` retains design sizing.
The interactive gallery starts in system sizing and offers **Follow system
sizing** in its theme panel; `-design-sizing` starts it in design mode.

## UI scaling

Apply one scale to the root of a window. Bind it to a setting to update the
layout in place, including open DazzUI dialogs and floating panels.

```swift
struct WindowContent: View {
  @State private var scale: CGFloat = 1

  var body: some View {
    VStack {
      SwiftUI.Slider(value: $scale, in: 0.85...1.15)
      DazzUI.Button(action: { scale = 1 }) { Text("Reset size") }
    }
    .theme(.cobaltLight, sizing: .system, scaling: scale)
    .overlayHost()
  }
}
```

Use `.theme(.cobaltLight, scaling: 1.15)` for design sizing or
`.theme(family: .cobalt, mode: .system, scaling: 1.15)` to follow the system
appearance. The default is 1. The factor applies once, after resolving the
selected sizing mode. It changes text, line heights, icons, spacing, controls,
panel dimensions and ordinary corners. Full-radius shapes, one-point rules,
focus rings, colors, ratios and timings keep their original values. Explicit
SwiftUI frames and OS-drawn menus remain under their owner's control.

Read `@Environment(\.theme)` for already scaled `theme.vars`. For a custom
length in points, multiply the original length by `theme.scaling` once.
Use `.theme(theme.scaled(to: 0.85))` to give a subtree its own absolute
scale, even if the parent already uses 1.15. Passing 1, a nonpositive value
or a nonfinite value restores the original sizing snapshot.

## Multiline TextField

`DazzUI.TextField` extends multiline editing across macOS, Windows and Linux using only `SwiftUI` and `NativeAPI`:

- **`maxRows` / `maxLines`**: cap `autoGrow` at an upper row limit before transitioning to internal scrolling (clamped so `maxRows >= rows`).
- **`submitOnReturn` & `submitOnMetaReturn`**: submit on plain Return (Shift+Return inserts a newline) or Cmd+Return / Ctrl+Return, always suppressed while `window.isTextComposing` is true so CJK IME candidate confirmation is never interrupted.
- **`onEscape`**: handle Escape when focused and not composing.
- **`focusToken` & `focused`**: move keyboard focus programmatically by incrementing `focusToken` or passing an external `@FocusState<Bool>.Binding`.
- **`tabEscapesFocus` & `onTabEscape`**: let Tab / Shift+Tab leave a multiline editor without trapping keyboard focus while keeping Option/Alt+Tab available to insert a literal tab character.
- **IME-aware placeholder**: hides the placeholder as soon as `window.isTextComposing` reports marked text, even before the SwiftUI text binding updates.
- **`lineHeight`**: specify an explicit line height in points (falling back to `typeStyle?.lineHeight` and then `1.6x` prose leading) with half-leading vertical centering in each line box.
- **`onPaste`**: intercept Cmd/Ctrl+V and window-level `textViewPasteRequested` events with `NativeAPI.Clipboard.shared`; return `true` to consume or `false` to fall through to default paste.

## Multiline Toast & WindowToastHost

- **`DazzUI.Toast(..., multiline: true, maxWidth: ...)`**: allows long warning, permission, or error notices to wrap cleanly across multiple lines while hugging short text to its natural single-line width (`ToastOptions` carries matching `multiline` and `maxWidth` fields).
- **`DazzUI.WindowToastHost`**: hosts a `Toaster` in a non-activating floating `NativeAPI.NativeOverlay` that never steals focus from the parent window, tracks parent move/resize/close events, dismisses on `Escape` via `NativeAPI.WindowShortcutRecorder`, announces new toasts through `AccessibilityAnnouncement.post`, and falls back automatically to `ToasterViewport` when floating overlays are unavailable (such as Web / WASI).

## Desktop Layouts, Declarative Dialog Host, Reorderable Lists & Window Chrome

- **Generic `SwiftUI.Layout` primitives** (`Layout/Layouts.swift`):
  - `WrappingLayout`: flows items left-to-right across wrapped runs with configurable horizontal/vertical spacing and vertical alignment.
  - `MaxWidthLayout`: shrinks a child to its natural single-line width when it fits inside `maxWidth` and wraps at `min(proposedWidth, maxWidth)` once wider.
  - `FillHeightLayout`: proposes at least `minHeight` to a single child inside a `ScrollView` so stretching blocks fill the viewport while taller content still expands and scrolls.
- **Declarative window modal host** (`Views/Dialog.swift`):
  - `.dialogSheet(item:dismissible:content:)` / `.dialogSheet(isPresented:dismissible:content:)` and `.dialogHost()` center modal dialogs over the window root with built-in `ModalFocusRestorer` focus capture/restore, a `reduceTransparency`-aware `DialogScrim`, background interaction disabling, `\.closeOverlay` injection, and IME-safe `Escape` dismissal.
- **Reorderable list primitives** (`Views/ReorderHandle.swift`):
  - `ReorderHandle`, `ReorderableList`, and `ReorderList` provide pure-`SwiftUI` keyboard `↑`/`↓` and pointer-drag reordering with `SystemIcon.dotsSixVertical`, accessible increment/decrement actions, and zero platform drag-and-drop dependencies.
- **Unified `Sidebar` header slot & capability-driven `DesktopWindowChrome`**:
  - `Sidebar(..., header: { ... }, content: { ... })` provides a pinned top chrome header band aligned to `frameTitlebarSize` / `WindowToolbar` on Windows and Linux while preserving uninterrupted macOS traffic-light clearance when collapsed to its icon rail.
  - `DesktopWindowChrome` resolves `PlatformWindowCaptionButtons` dynamically from `NativeAPI.Window.isCloseSupported()` (keeping native traffic lights on macOS, enabling caption buttons on Windows, Linux, and desktop-capable hosts such as Web desktop mode, and staying inactive when closing windows is unsupported).

## SelectableText, Accessibility Helpers, sRGB Color Components & KeyCap Formatting

- **`SelectableText`** (`Views/SelectableText.swift`): read-only selectable text supporting custom `typeStyle`, explicit `lineHeight` or `lineHeightMultiple` with half-leading centering, optional `mono` code font, native drag selection, and programmatic `selectAllTrigger` / `⌘A` (`Ctrl+A`) + `⌘C` (`Ctrl+C`) copy via `NativeAPI.Clipboard.shared`.
- **Accessibility helpers & high-contrast focus** (`Foundation/AccessibilityPreferences.swift`, `Foundation/Interaction.swift`, `Views/Switch.swift`):
  - `withAccessibleAnimation(_:reduceMotion:_:)` and `.accessibleMotion(_:value:)` gate animations on Reduce Motion.
  - `.accessibleModalBackdrop(isPresented:)` disables interaction and hides background content behind modal overlays, and `.accessibleBackdropFill(_:opacity:reducedOpacity:)` / `AccessibilityDisplayPreferences.resolvedBackdropOpacity(...)` lift translucent scrims when Reduce Transparency is enabled.
  - `Switch` exposes built-in toggle traits, `accessibilityLabel`, and customizable `accessibilityOnValue` / `accessibilityOffValue`.
  - `.focusRing(...)` automatically thickens its stroke when Increase Contrast is active.
- **Public `Color.srgbComponents(in:)`** (`Foundation/NativeColor.swift`): exposes normalized `0...1` sRGB RGBA components (`color.srgbComponents` / `color.srgbComponents(in:)`) reusing the cached `NativeColor` and SwiftUI color resolution pipeline.
- **Cross-platform `KeyCap` formatting** (`Views/KeyCap.swift`): `KeyCapPlatform`, `KeyCapModifier`, `KeyCapFormatter`, and `KeyCap(shortcut:platform:)` / `KeyCap(modifiers:key:platform:)` resolve the active platform via `NativeAPI.DeviceInfo` to format macOS (`⌘`/`⌥`/`⌃`/`⇧`) vs. Windows/Linux (`Ctrl`/`Alt`/`Shift`/`Win`/`Super`) chords automatically.

## File selection

`FilePicker.pick()`, `FileTrigger` and `FileDropzone` now return paths as
`[String]`. Callers that previously used file URLs can convert local paths in
the host app. NativeAPI handles the dialog and file type filtering.

```swift
let images = FilePicker(multiple: true, extensions: ["png", "jpg"])
FileTrigger("Choose images", picker: images) { paths in
  selectedPaths = paths
}
```

Use `FilePicker(directory: true)` for a single folder. Check
`picker.isSupported` before presenting a custom trigger. The built-in trigger
disables unsupported modes, including selection of multiple folders.
Dropping multiple folders onto a configured macOS dropzone still works.
Cancellation and failures return an empty array and do not invoke `onSelect`.

## Menu presentation

Set `.menuPresentation(.native)` at the app's root to use NativeAPI menus on
macOS, Windows and Linux for `Menu`, `Select`, `ContextMenu` and the in-window
`Menubar`. The default is `.custom`. A nested `.menuPresentation(.custom)`
overrides its ancestors. The preference crosses dialog, drawer and floating-panel
boundaries. Changing it closes any open menu and preserves the trigger layout.

The explicit `.nativeMenu(isPresented:entries:)` modifier requests a native menu
independently of the surrounding preference. Both paths use the owning window
and client coordinates so GTK can anchor the menu without a global screen
position. If the native backend is unsupported, controls use the custom sheet.

`NativeMenuBuilder.menu(_:)` now returns `NativeAPI.Menu?` in place of
`NSMenu`. Call it on the main actor and retain the result until the menu
closes. The builder and the view modifier share the same row conversion
for submenus, separators, disabled items and checkmarks.

Windows uses WinUI 3 or Win32 menus depending on the build. Linux uses GTK menus.
Menubar labels remain inside the application window, with pointer switching
between their native popups.

String shortcuts passed to `MenuItem("Open", shortcut: "Ctrl+O")` are display hints,
not registered accelerators. Arbitrary SwiftUI shortcut views remain a custom-mode
feature. macOS rasterizes icon slots into native row images; Windows/Linux native
rows currently omit SwiftUI icon slots. Searchable Combobox and Autocomplete
suggestions, rich popovers and DateRangePicker calendars remain custom.
Web, iOS and HarmonyOS retain custom menu presentation.

With the [desktop dependencies](#desktop-dependencies) in place, CrossSwift
provides `nativeWindow` and `onSecondaryClick` on Windows and Linux.
`NativeAPI.RunLoopTimer` drives popup tracking on all three platforms. The
example's theme panel offers **Use native menus** for live comparison.

Run `swift test --filter NativeMenuPositionTests` from this package on macOS to
check the owning window and client offsets for trigger and context menus.
The Example Xcode project's `MenuPresentationTests` cover native menu tracking.
On Linux and Windows, move the gallery window away from the screen origin,
enable native menus, then open a menu, dismiss it with Escape and reopen it
to select an item. Check that a context menu opens at the pointer.

## Control material (macOS 26+)

Set `.surfaceMaterial(.glass)` on a view or window to enable Liquid Glass.
The default is `.standard`. A nested scope can opt out with
`.surfaceMaterial(.standard)`. The setting follows controls into dialogs,
floating panels and toasts while their backgrounds stay solid.

- Standalone `Button` and `IconButton` use glass. Plain actions show it on
  hover or press. Joined buttons and input groups keep their shared edges.
- `SegmentedControl` moves one glass highlight to the selected segment.
  The filled style keeps its tint.
- `Switch` and `Slider` use glass thumbs. Only the thumb being dragged grows
  on a range slider. Reduce Motion suppresses this enlargement and the
  animated travel of the selection.
- A selected standalone `Toggle` uses its tinted recipe on glass.
  `ToggleGroup` highlights each selection over one shared glass surface.
- `SplitButton` draws one glass surface behind the action and menu trigger.
  Its divider, focus rings and menu presentation stay independent.
- `PillTabs` moves a tinted glass highlight between filters. Selectable and
  removable `Tag` controls use glass while static labels stay solid.
- `Checkbox` and `Radio` apply glass and press feedback to the indicator.
  The label stays still. A mixed checkbox keeps its dash.
- Single-line `TextField`, `SearchField`, `NumberField` and `Combobox` place
  glass behind the editor. Clear buttons, stepper arrows and the combobox
  chevron respond independently. Multiline and borderless fields and
  validation errors keep their usual surfaces.
- `InputGroup` draws one glass surface and focus ring across the row.
  Pressing a selector or action lifts the group with its dividers intact.
- `OtpField` gives each digit its own glass cell. The active cell lifts
  and carries the focus ring as the code fills in.
- `TokenField` wraps the tags and editor in one glass surface. Tags keep
  their own tint and remove buttons.
- `EditableText` shows glass only while editing, keeping the same line height.
- `Select` and `DateRangePicker` lift the trigger on press and retain the
  focus ring while open. Menu and calendar panels keep their solid backgrounds.
  Inline preference selectors retain their compact appearance.
- `DatePicker` and `TimePicker` share one glass surface across their segments.
  The focus ring follows editing and the calendar or preset menu.
- `PasswordField` keeps its glass surface while switching editors. The eye
  button highlights when the password is visible.
- `ShortcutRecorder` tints the glass while listening. Stored conflicts keep
  their solid error surface and rejected keys still flash the danger ring.

Pressing a glass button or pill lifts it briefly. Joined controls scale as
one piece. Reduce Motion disables this effect without hiding the material.

Disabled and loading controls have no interactive glass response. Earlier
macOS versions, other platforms and Reduce Transparency use standard surfaces.

## Naming

Names match the React export **exactly**, with no prefix — `Button` is
`Button`, `Divider` is `Divider`, `Table` is `Table`. Where a name is also
SwiftUI's, the module qualifies it at the use site (`SwiftUI.Button`) rather
than the package renaming its own component: a design system whose button is
called `DesignButton` teaches the wrong name for the thing.

The colour axis is `tint` (`Tint.primary`), never `kind` or `secondary` — the
ds vocabulary is the API here as much as it is in Flutter.

## Tokens

`Generated/` holds what `ds` wrote and is committed, so the package
builds and ships on its own — there is no dependency edge to the design
system and so no build order to get wrong. **Never hand-edit it**: a value a
component needs belongs in `ds`, and anything written here is
overwritten on the next `pnpm tokens`.

Two files come out of the generator:

- `Generated/Colors.swift` — the base ramps as `ColorSwatch` constants
- `Generated/ThemeVariables.swift` — the semantic and component layers as one
  struct, plus one instance per theme

Swift has no cascade, so a theme is not a block of overrides layered on at
render time: `plugins/swiftui.mjs` collapses each theme's mode chain into a
whole `ThemeVariables` value — `.cobaltLight`, `.cobaltDark`, `.limeDark` —
beside the `.limeLight` default. It reads the themes back out of the same
`modeSelectors` the stylesheets use, so adding a theme reaches Swift without
the plugin being touched.

`ThemeName` names every theme the token graph carries — the twelve drawn
ones below and the imported ones — and is generated with the variables, so
a theme added to ds reaches it without an edit here.

| `ThemeName`    | Feel |
| -------------- | ---- |
| `.limeLight` | Warm paper, ink navy, acid-green marker, pill controls. **The default** |
| `.cobaltLight` | Cobalt Light · White cards and blue actions on a pale blue-grey canvas |
| `.cobaltDark`  | Cobalt Dark · Sky blue actions on navy |
| `.limeDark`  | Ink-navy canvas, with acid green as the accent itself |

## Layout

```
Sources/DazzUI/
  Views/       the components
  Foundation/  the types they are written against
  Theme/       the theme value and its environment key
  Omarchy/     run-time Omarchy palette, shell style and watcher
  Generated/   what ds wrote
```

`Views/` rather than `Components/` because each platform package speaks its
own dialect: React has `components/`, Flutter has `widgets/`, and the SwiftUI
word for a piece of interface is `View`. The
*names* inside follow React exactly; the folder follows the platform.

## Foundation

The hand-written half of the vocabulary — the types the generated file is
written against, and the interaction primitives CSS gets from pseudo-classes:

- `ColorSwatch`, `ColorDescriptor`, `TypeStyle`, `TokenShadow`, `BezierCurve`
- `Tint`, `ControlVariant`, `ControlSize`, `ControlState`, and the
  `controlColors(variant:tint:state:)` resolution every interactive component
  reads — the Swift half of `data-control` plus `data-variant`
- `Pressable`, `HoverRegion`, `focusRing(visible:color:cornerRadius:width:)`

Interactive colours are stored as *recipes* rather than finished colours: a
shade to pick off a ramp plus an alpha to apply, resolved against whichever
ramp the control is tinted with. A component names a state, never a shade.

## Known divergences

Shared token values do not imply identical rendering. The current alignment
pass uses circular corners to match CSS, includes border widths in intrinsic
Button, Badge and Toast sizes, and gives Badge, KeyCap and a Toast's message
explicit single-line boxes. Dialog header and Toast minimum heights include
their padding, as they do with CSS `border-box`, and a Toast is `width:
max-content` capped at its maximum — a `maxWidth` frame alone would take
whatever width the viewport offered. Text controls are edged with the same
hairline as separators.

Remaining visual work includes multiline text metrics, independent shadow
layers, and shared popup presentation: Menu and Tooltip use overlays without
collision avoidance. These need side-by-side rendering checks across every
theme; a successful build is not a visual conformance check.

| What | Why |
| --- | --- |
| A per-theme *shade* on a recipe naming a semantic role | Such a recipe is a computed property reading this instance's roles, so the descriptor itself has no initialiser parameter. The shades a theme re-picks on it (`tinted` reads 700 on paper and 300 on a dark canvas) are stored members of their own — `controlColorTintedContentNormalShade` — which the theme re-points and the computed descriptor reads. |
| Hairlines | A separator is one point at every display scale: `@Environment(\.hairline)` is `strokeHairline` drawn as written, the way `base.css` reads `--stroke-hairline`. Drawn control outlines read `strokeControl` and stay put. |
| A control that flattens resizes over the motion token | SwiftUI animates a subtree's layout inside the transaction that carries its colours, so a filled label giving up its weight takes the box with it. CSS transitions only `background-color`, `border-color` and `color` and lands the weight in one frame. The layout is left to the motion: taking it back would leave the box landed while its fill was still crossing over, which reads as a clipping fault. |
| The mono face resolves rather than being named | `text-field.css` reaches for `--base-font-code`, whose stack leads with `ui-monospace` — on this platform a request for the system monospaced face rather than a family to look up, so a mono field takes `Font.Design.monospaced`. The same argument as `-apple-system` resolving to `.system` in `TypeStyle`. (`base.font.code` has no semantic token in front of it; a component reaching a `base.*` primitive is the graph's own rule being bent, and it is a `ds` decision to unbend.) |

## Icons

`DazzUI` carries **zero external icon dependencies**. Built-in component chrome
icons (chevrons, checkmarks, dismiss buttons, search, eye, status glyphs, etc.)
are referenced semantically through `SystemIcon` and default to embedded
Phosphor Icons (regular weight, MIT License) vector geometry rendered with pure
SwiftUI `Shape` / `Path`.

Hosts can replace all or any subset of chrome icons through `.icons(...)` or
`IconProvider` (nested scopes merge with their parent), and pass any icon source
to components through `IconGlyph`:

- SF Symbols: `IconGlyph.system("magnifyingglass")`
- Any SwiftUI `Image` (asset catalog, FluentIcons, PhosphorSwift, etc.): `IconGlyph.image(Image(...))`
- Built-in semantic chrome icon: `IconGlyph.semantic(.search)` or `Icon(.search)`
- Filled or stroked vector paths: `IconGlyph.vector(...)` / `IconGlyph.stroke(...)`
- Arbitrary SwiftUI views: `IconGlyph.view { MyCustomGlyph() }`

```swift
ContentView()
  .icons([
    .search: .system("magnifyingglass"),
    .close: .system("xmark"),
  ])
```

The `Example/` gallery includes a live **Lucide / Phosphor** switcher in its
theme panel (`-icons lucide|phosphor`).

## Building

Build the library with SwiftPM or Xcode:

```bash
swift build
```

or:

```bash
xcodebuild -scheme DazzUI -destination 'platform=macOS' build
```

## Playground

`Example/` holds the shared gallery app — 53 component stories and theme controls
for comparing every component in light and dark palettes:

```bash
open Example/Example.xcodeproj
```

⌘R runs it. The project builds a real `.app`, so it debugs and profiles like
any other Mac app; its README carries the command-line equivalent and what
each page is for.
