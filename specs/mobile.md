# Mobile

How `DazzUIMobile` delivers DazzUI's color system across mobile platforms
while keeping native controls, typography, geometry, and motion owned by each
operating system.

## Core contract

Desktop DazzUI draws every control to a shared geometry specification. Mobile
follows the opposite rule: **only color and chrome icons cross from the design
system into a mobile app**. Each operating system draws its own controls, type
ramp, spacing, touch targets, corner radii, materials, haptics, focus and
accessibility semantics, and state transitions.

Desktop geometry conformance ([Conformance](conformance.md)) and desktop story
codegen ([Playgrounds](playgrounds.md)) do not apply to mobile packages.
Mobile apps are verified for color-scheme parity, contrast compliance,
appearance following, variant switching, and native control behavior on each
target platform.

## Three-platform native dispatch architecture

`DazzUIMobile` exposes one semantic mobile surface in Swift and dispatches to
the host operating system's native UI toolkit rather than emulating one
platform's widgets on another:

| Target OS | Native UI toolkit | Color scheme delivered by `DazzUIMobile` |
| --- | --- | --- |
| iOS (and macOS previews/tests) | Native SwiftUI controls (zero UIKit dependency) | `Palette` (`SwiftUI.Color` roles, ramps, `MobileTone`, `.mobileTheme`) |
| Android | Native Jetpack Compose Material 3 controls via Swift-to-Compose native bindings | `MobileMaterialColorScheme` (35 `UInt32` ARGB Material 3 roles) |
| HarmonyOS | Native ArkUI controls via Swift-to-ArkUI native bindings | `MobileArkUIColorScheme` (45 `UInt32` ARGB ArkUI `CustomColors` roles) |

The shared token core in `DazzUIMobile` (`ThemeFamily`, `ThemeVariant`,
`MobileMaterialColorScheme`, `MobileArkUIColorScheme`, and their
`isDark:variant:` resolvers) is pure Swift with `UInt32` ARGB values and no
required `SwiftUI` or `Foundation` dependency. Convenience overloads that accept
`SwiftUI.ColorScheme` or produce `Palette` are guarded behind
`#if canImport(SwiftUI)`, so the same generated color tables compile cleanly on
iOS, macOS, Android (`aarch64-unknown-linux-android28`), and HarmonyOS
(`aarch64-swift-linux-musl`).

The three example apps mount `UnifiedGallery` from
`packages/swift/DazzUIMobile/Example/UnifiedGallery.swift` directly into
SwiftUI, `ComposeSession`, and `ArkUISession`. Keep the tab order, catalog
entries, search, and interactions in this shared source using `@State` and
`@Binding` with zero platform conditionals. Each host session owns its own
independent state.

## Unified mobile semantic component surface

Applications describe screen intent with platform-neutral semantic roles while
the active platform backend maps each role to its native control:

- **Actions**: primary/prominent, secondary/bordered, plain, and destructive
  buttons; pull-down menus and submenus; long-press context menus; links and
  share triggers.
- **Inputs**: single-line and secure text fields with inline validation
  (`errorText`, `supportingText`), IME return/submit actions (`done`, `next`,
  `search`, `send`) and submit callbacks; searchable scopes; continuous and
  stepped range sliders; increment steppers; and native ISO-8601 date, time,
  and color pickers.
- **Selection**: switches and toggles, single-choice pickers (segmented, menu
  select, inline, wheel, and navigation pickers), checkboxes, filter chips,
  single-choice radio groups, and multi-selection lists.
- **Navigation & Feedback**: hierarchical navigation pages with large/inline
  title modes, explicit back-bar navigation (`showBack`, `onBack`), and native
  transient toast/snackbar overlays (`toastMessage`, `toastRevision`); bottom
  or floating tab bars; pull-to-refresh containers; row swipe actions (leading
  and trailing); toolbars; and expandable disclosure groups.
- **Presentation**: modal sheets with native detents, alerts with
  default/cancel/destructive roles, confirmation action sheets, and anchored
  popovers.
- **Display**: grouped lists and forms, cards, semantic badges and status
  indicators (`MobileTone`: `neutral`, `accent`, `info`, `success`, `warning`,
  `danger`), labelled determinate linear and indeterminate circular progress
  indicators, gauges, dynamic-type text styles paired with the content ink
  ladder, fixed and responsive adaptive grids (`minColumnWidth`), and
  structured empty states.

### Compositional cross-platform view surface

`DazzUIMobile` re-exports `View`, `ViewBuilder`, `State`, and `Binding` in
`Sources/DazzUIMobile/Exports.swift` (from system `SwiftUI` on Apple platforms,
`SwiftCompose` on Android, and `SwiftArkUI` on HarmonyOS), so shared app code
only writes `import DazzUIMobile`. Theme tokens and surfaces live under
`Sources/DazzUIMobile/Theme/` (with `ds` output in `Theme/Generated/`), and
components are organized by type under `Sources/DazzUIMobile/Views/<Type>/`
with platform adaptations (`+SwiftUI`, `+Compose`, `+ArkUI`):

- **Scoping & navigation**: `.mobileTheme(_:isDark:variant:iconPack:)`
  (optional; controls default to system styling), `MobileTabs` / `MobileTab` /
  `MobileTabDestination`, `NavigationPage` (supporting `showBack`, `onBack`,
  `largeTitle`, `toastMessage`, `toastRevision`).
- **Layout & containers**: `List`, `SearchableList`, `Section`, `ListRow`, `PullToRefresh`,
  `SwipeRow`, `VStack`, `HStack`, `Flow`, `Spacer`, `Card`, `ColumnGrid`,
  `AdaptiveGrid` (`minColumnWidth`), `ForEach`, `Group`, `Divider`,
  `DisclosureGroup` (with Apple aliasing native `SwiftUI` types directly for
  `VStack`, `HStack`, `Spacer`, `Divider`, `Group`, `ForEach`, `List`,
  `Section`, and `DisclosureGroup`).
- **Controls & inputs**: `Button` + `.mobileButtonStyle(...)`, `ActionMenu`,
  `WebLink` (open or share HTTPS), `Stepper`, `MobileColorPicker` (opaque
  sRGB), `Toggle`, `Checkbox`, `RadioGroup`, `Slider`, `TextInput`
  (`errorText`, `supportingText`, `submitAction`, `onSubmit`), `TextArea`
  (multiline input, `onFocusChange`), `SearchField`, `Select` (owning its
  platform dropdown state), `MobileDatePicker` (ISO `YYYY-MM-DD` backed by
  pure-Swift `MobileDateCodec`), `SegmentedPicker`, `FilterChip`, `.disabled(...)`.
- **Display & presentation**: `Text` + `.mobileStyle(...)` / `.mobileTone(...)`,
  `Badge`, `ProgressIndicator` (determinate linear or circular/gauge when
  `value != nil`, indeterminate spinner when `value == nil`, with optional
  label), `MobileIcon`, `InfoPopover`, and `.mobileSheet(...)`,
  `.mobileAlert(...)`, `.mobileActionSheet(...)` view modifiers.

Across every category, `DazzUIMobile` supplies theme colors, semantic tones,
and chrome icons. Control heights, paddings, font families, dynamic font
scaling, scroll physics, ripple or glass highlights, and disabled opacities
remain native to SwiftUI, Material 3, or ArkUI.

### Native appearance

A theme change selects colors. Keep the controls, their layout, system type
and motion stable when switching family, appearance or variant. Per-platform
role mapping may adapt foreground contrast and surface hierarchy. Icon pack
selection is independent of the color scheme.

- `SearchableList` binds a single query to SwiftUI's system search or to
  a native SearchBar or Search at the top of the Compose or ArkUI list.
  Keep the field mounted as results change. The catalog hides the theme
  summary for nonblank queries so the keyboard leaves room for matches.
  Clearing the query restores the summary and all categories.
- SwiftUI and ArkUI use the desktop page surface, muted surface for grouped
  rows and filled cards, and border colour for group outlines and dividers.
  These roles are the same for light and dark themes and for both variants.
  Elevated cards use the desktop page surface and outlined cards have a
  transparent fill. Selection uses the accent stroke.
- SwiftUI supplies action tint and publishes the palette for app content.
  Preserve native inset grouped rows and separator alignment. On iOS 18
  and later use section boundaries to draw a single outline per group.
  Themed filled buttons use the on-accent foreground.
  Tab images use the chosen vector pack at display scale and share the
  action tint. Use Label to align list icons and
  separators. Grouped form rows use plain text fields without a second
  border. Standalone inputs keep their rounded border.
- Material 3 owns top app bar, navigation label and list item typography.
  Its built-in card variants and button styles own shapes and elevation.
  Use the Pixel Settings hierarchy. In light mode, Scaffold uses the
  surfaceContainer role and rows use surface. In dark mode, use surface
  for the canvas and surfaceContainerHigh for raised rows. Separate native
  ListItems with a narrow gap and clip the group at its outer corners.
  Keep headings outside. Use secondaryContainer for list icons, the selected
  indicator and tonal controls. The bottom navigation bar and gesture
  inset share surfaceContainerHigh in light mode and surfaceContainer
  in dark mode. Keep this override local to the navigation bar. The expanded
  app bar shares the page background. A tappable row reserves trailing
  space only for explicit metadata. Search uses the Material input slots
  for the magnifier and clear action.
- ArkUI uses WithTheme colors, system button styles and native card
  geometry. Map tonal and outlined actions to the normal style. Selection
  stays visible through a checkmark independently of accent hue.
  Plain sections draw the muted surface and border on the ListItemGroup
  with the title and footer outside its card. Use the generated divider,
  emphasis text and translucent brand colours for separators, highlighted
  labels and icon backgrounds.
  Keep all tab labels and icon sizes stable.

On Android, the Gallery follows system appearance by default. When the
host supplies dynamic Material colours, use its light and dark roles
directly and apply the same page, row and navigation hierarchy. The Android
Gallery omits the variant picker and variant label. The library still
supports both variants, and iOS and HarmonyOS keep the picker. Choosing any of the six
families switches off system colours independently of appearance. Preserve
the selection and current page across system colour changes. When dynamic
colours are unavailable, hide the switch and start with Lime.

The six Gallery families have explicit light and dark Tinted palettes for
each renderer. Minimal uses neutral surfaces while preserving action colour.
For manual Android families use SPRITZ (`SchemeNeutral`, Material 2025
phone, standard contrast). Derive all colour roles from the family seed.
Keep the original neutral tones even when several families share the same
surface colour. The system palette always follows the device's own style.
Lime uses its yellow-green dark primary as the seed. The theme
picker shows the seed alongside the resolved action and container colours.
Status badges pair a soft background
with a matching foreground. Sections containing cards, grids, nested lists
or swipe rows do not add a second surface.

### Shared interaction rules

- Tabs, radio groups, segmented controls and menu pickers display the nearest valid index. Empty pickers have
  no selection and are disabled. Rendering never writes a correction back to
  the model. Only a changed, in-range choice invokes `onSelect`.
- Disabling a text or search field covers editing, submission and the clear
  button. Late events from an earlier enabled render cannot change the model
  once the disabled render has been applied.
- A positive slider `steps` value counts intervals. For four intervals, SwiftUI
  and ArkUI use a quarter of the range as the step. Compose receives three
  interior positions. Zero requests a continuous slider, approximated on
  ArkUI with 100 intervals. Empty or inverted ranges disable input.
- Date pickers use ISO calendar dates. Both bridge renderers pass UTC calendar
  days and the enabled state through to their hosts. Disabled controls and
  unchanged dates produce no model update.

### SwiftUI presentations

- A dialog action and SwiftUI resetting its presentation binding can occur
  during the same turn. Deliver the explicit action once. A passive dismissal
  calls `onDismiss` once. A sheet uses its binding for user dismissal.
- On iOS, lists and sheet content allow interactive keyboard dismissal. Sheets
  use an inline navigation title. Ordinary content scrolls within the chosen
  detent, while lists, grids and navigation containers own their viewport.

Run `swift test` in `packages/swift/DazzUIMobile` for selection and callback
ordering tests. Verify presentation and keyboard behavior in the iOS example.

### Renderer parity checks

From `packages/swift/DazzUIMobile` on macOS, run
`bash Scripts/test-renderers.sh /path/to/crossswift`. The script builds the
`SwiftCompose` and `SwiftArkUI` backends in separate isolated temporary Swift
packages (`DAZZ_PROBE_COMPOSE` and `DAZZ_PROBE_ARKUI`) against a CrossSwift
checkout providing `CrossUICore`, `CrossUIBridge`, `SwiftCompose`, and
`SwiftArkUI`. It exercises shared selection and slider rules, `@State` /
`@Binding` write-back, session isolation, native node properties, and full
`UnifiedGallery` navigation and callback dispatch for both bridge backends.
The published package has no additional dependencies.

Check the same Toggles & Radio example on each device. Change icon pack and
toggle Auto-Sync. Check that the group selection and switch persist when the
page updates. OS input methods and native presentation need device checks.

## Color scheme distribution

`ds` ([Tokens](tokens.md), [Themes](themes.md)) is the single source of truth.
Running `pnpm tokens` compiles all paired theme families into committed sources
inside each mobile package, so every mobile library builds standalone with no
runtime dependency on `ds`.

### Theme matrix

Every mobile target receives the full paired theme matrix:

- **30 theme families**: the 6 drawn families (`lime`, `cobalt`, `frost`,
  `graphite`, `ember`, `nocturne`) plus the 24 synced Omarchy families, each
  carrying a light and a dark half. Single-appearance imports stay out of the
  mobile family registry.
- **Appearance**: follows the OS appearance by default (`system`), with
  explicit `light` or `dark` local overrides that never mutate host-wide OS
  policy.
- **Orthogonal theme variant (`ThemeVariant`)**:
  - `tinted` (default): keeps each family's authored surfaces, ink ladder, and
    borders.
  - `minimal`: replaces neutral surfaces, ink, and borders with neutral light
    (`#ffffff` surface, `#fafafa` column, `#f4f4f5` inset/canvas) or dark
    (`#09090b` surface, `#0c0c0f` column, `#0e0e11` card, `#18181b` inset)
    values while preserving each family's primary accent, `on-accent`, and
    status ramps.

### Native color role projections

All three mobile projections are derived from the same resolved token graph:

1. **SwiftUI `Palette`**: carries the semantic `color.*` roles, six 11-step
   `ColorSwatch` ramps, `nativeTintShade`, `accent`, `MobileTone` surface/ink
   helpers, `ThemeSwatchColors`, and `withVariant(_:colorScheme:)`.
2. **Material 3 `MobileMaterialColorScheme`**: reuses the exact Material 3 role
   mapping from `ds/plugins/compose.mjs` (`roles()`), emitting 35 `UInt32` ARGB
   roles (`primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`,
   `secondary`, `onSecondary`, `secondaryContainer`, `onSecondaryContainer`,
   `tertiary`, `onTertiary`, `tertiaryContainer`, `onTertiaryContainer`,
   `error`, `onError`, `errorContainer`, `onErrorContainer`, `background`,
   `onBackground`, `surface`, `onSurface`, `surfaceVariant`,
   `onSurfaceVariant`, `surfaceTint`, `inverseSurface`, `inverseOnSurface`,
   `outline`, `outlineVariant`, `scrim`, `surfaceBright`, `surfaceContainer`,
   `surfaceContainerHigh`, `surfaceContainerHighest`, `surfaceContainerLow`,
   `surfaceContainerLowest`, `surfaceDim`). Translucent tinted containers are
   alpha-composited over the effective surface (family paper in `tinted`,
   neutral paper in `minimal`), and container labels enforce WCAG AA 4.5:1
   contrast.
3. **ArkUI `MobileArkUIColorScheme`**: reuses the exact ArkUI `CustomColors`
   role mapping from `ds/plugins/harmony-mobile.mjs` (`mobileColors()`),
   emitting 45 `UInt32` ARGB roles (`brand`, `warning`, `alert`, `confirm`,
   font roles, icon roles, background roles, and component surface/divider/focus
   roles). Status fills (`warning`, `alert`, `confirm`) adjust along their ramp
   when needed to clear WCAG AA 4.5:1 against `fontOnPrimary`, and translucent
   accent washes preserve recipe alpha in the high byte.

No desktop control metrics, corner radii, spacing scales, typography tables, or
motion curves are emitted into `DazzUIMobile`.

## Icons (`IconProvider` and vector packs)

`DazzUIMobile` uses a zero-dependency vector icon system with no reliance on
OS-specific symbol fonts:

- **`SystemIcon`**: the semantic chrome icon vocabulary (`arrowUpRight`,
  `calendar`, `check`, chevrons, `clear`, `clearAll`, `close`, `copy`,
  `danger`, `eye`, `eyeOff`, `file`, `folder`, `info`, `minus`,
  `moreHorizontal`, `neutral`, `panelLeft`, `search`, `success`, `sync`,
  `warning`).
- **`IconGlyph`**: renders either a semantic chrome icon, a template image, a
  filled vector path (`viewBox: 256`), a stroked vector path (`viewBox: 24`,
  scaled `lineWidth`), or a custom host view.
- **`VectorCommand`**: pure geometric path primitives (`move`, `line`, `curve`,
  `close`) that translate directly to native vector renderers across iOS,
  Android, and HarmonyOS.
- **`IconProvider` / `.icons(...)`**: installs a full or partial `IconSet` in
  a subtree; nested scopes merge with their parent so apps can swap an entire
  icon pack globally and override individual glyphs locally.
- **Built-in and swappable packs**: defaults to embedded Phosphor Icons
  (regular weight, filled vector paths) and supports live pack switching (for
  example, stroked Lucide vector paths) without external packages or asset
  bundles. Icons inherit ambient foreground color and `@Environment(\.iconSize)`
  (default 16 pt).

## Boundaries across mobile packages

This repository maintains four mobile packages with distinct host ecosystems
and zero overlap in ownership:

| Package | Host language / runtime | Native controls | Role |
| --- | --- | --- | --- |
| `packages/swift/DazzUIMobile` | Swift (iOS, Android, HarmonyOS) | Dispatches to SwiftUI, Compose Material 3, and ArkUI | Unified cross-platform Swift mobile library carrying `Palette`, `MobileMaterialColorScheme`, `MobileArkUIColorScheme`, and `IconProvider`. |
| `packages/kotlin/dazzui-mobile` | Kotlin / Gradle (Android) | Stock AndroidX Compose Material 3 | Standalone Kotlin-first Android library (`DazzTheme`, `DazzColorSchemes.kt`); shares the same `ds/plugins/compose.mjs` Material 3 role mapping with `DazzUIMobile`. |
| `packages/arkts/dazzui-mobile` | ArkTS / Hvigor (HarmonyOS) | Stock ArkUI `WithTheme` | Standalone ArkTS-first HarmonyOS HAR (`DazzMobileTheme`, `DazzThemes.ets`); shares the same `ds/plugins/harmony-mobile.mjs` `CustomColors` mapping with `DazzUIMobile`. |
| `packages/js/dazzui-mobile` | TypeScript / React (Web) | Draws iOS and Android controls in CSS over Base UI | Web mobile package (`@dazzlabs/dazzui-mobile`) for browsers and interactive galleries where no native mobile OS exists to delegate control drawing to. |

`DazzUIMobile` does not replace `packages/kotlin/dazzui-mobile` or
`packages/arkts/dazzui-mobile` for native Kotlin or ArkTS host apps, and none
of the three native packages inherit CSS or desktop geometry from
`packages/js/dazzui-mobile` or desktop `packages/swift/DazzUI`
([SwiftUI](swiftui.md)).

## Why not

- **Why not port desktop DazzUI control geometry to mobile?** Mobile platforms
  enforce strict native ergonomics — touch-target sizes, Dynamic Type / system
  font scaling, Liquid Glass, Material 3 Expressive motion, and ArkUI
  accessibility semantics. Re-drawing desktop metrics on mobile degrades native
  feel without improving brand recognition, whereas coloring native controls
  with `ds` preserves both brand identity and OS fidelity.
- **Why not emulate SwiftUI controls on Android and HarmonyOS?** Emulated iOS
  controls feel foreign on Android and HarmonyOS and drift behind OS releases.
  Dispatching semantic components to native Compose Material 3 and native ArkUI
  gives each platform its own controls while keeping Swift application code and
  `ds` themes unified.
- **Why not depend on OS symbol fonts for chrome icons?** Relying on SF Symbols
  locks icons to Apple platforms and breaks cross-platform parity. Embedded
  `VectorCommand` paths keep chrome icons identical across iOS, Android, and
  HarmonyOS with zero external dependencies while still letting hosts plug in
  any icon pack through `IconProvider`.
- **Why not emit `SwiftUI.Color` in `NativeColorSchemes.swift`?** Android and
  HarmonyOS Swift toolchains do not ship `SwiftUI`. Representing Material 3 and
  ArkUI color schemes as pure-Swift `UInt32` ARGB structs lets the exact same
  generated source compile on all three mobile targets without platform-specific
  token generators.

## Open questions

- **Kotlin and ArkTS standalone `minimal` variant API**: `DazzUIMobile` and
  `@dazzlabs/dazzui-mobile` expose `ThemeVariant` (`tinted` / `minimal`) for
  Material 3 and ArkUI color schemes; whether `packages/kotlin/dazzui-mobile`
  and `packages/arkts/dazzui-mobile` should also expose a `variant` parameter on
  `DazzTheme` / `DazzMobileTheme` remains open.
