# Migrating DazzUIMobile to the Compositional `View` API

`DazzUIMobile` replaced the centralized `DazzMobileNode` AST and its three
centralized renderers (`Sources/DazzUIMobile/Unified/`) with a compositional
`View` architecture built on `Exports.swift` (`View`, `ViewBuilder`, `State`,
`Binding`), `Theme/`, and per-type `Views/<Type>/` components.

## Non-breaking (retained) APIs

The following public APIs remain compatible:

- Theme token types and resolvers: `ThemeFamily`, `ThemeFamily.drawn`,
  `ThemeFamily.isDrawn`, `ThemeVariant`, `AppearanceMode`, `Tone`,
  `Palette`, `ColorSwatch`, `Colors`, `ThemeSwatchColors`,
  `MaterialColorScheme`, `ArkUIColorScheme`,
  `materialColorScheme(isDark:variant:)`, `arkUIColorScheme(isDark:variant:)`.
- Apple SwiftUI theme modifiers & environment values:
  `.mobileTheme(_:colorScheme:variant:)`, `.mobileTheme(_:mode:variant:)`,
  `.mobileGroupedList()`, `.mobileBackground()`, `@Environment(\.mobilePalette)`,
  `@Environment(\.mobileThemeVariant)`.
- Apple SwiftUI chrome icon provider: `SystemIcon`, `VectorCommand`,
  `IconGlyph`, `IconSet`, `IconSizeKey`, `IconProvider`, `Icon`, `.icons(...)`.

## Removed `Mobile` prefix from public types

All 26 `Mobile`-prefixed public types and components have been renamed to
unprefixed names. `Exports.swift` continues to `@_exported import SwiftUI` on
Apple platforms, so single-import code (`import DazzUIMobile`) uses every
unprefixed name bare.

| Former API | Unprefixed API | Dual-import note (`import SwiftUI` + `import DazzUIMobile`) |
| --- | --- | --- |
| `MobileMaterialColorScheme` | `MaterialColorScheme` | — |
| `MobileArkUIColorScheme` | `ArkUIColorScheme` | — |
| `MobileSystemTheme` | `SystemTheme` | — |
| `MobileTone` | `Tone` | — |
| `MobileButtonStyle` | `ButtonStyle` | Qualify `DazzUIMobile.ButtonStyle` / `SwiftUI.ButtonStyle` |
| `MobileButtonShape` | `ButtonShape` | — |
| `MobileFeedbackAction` | `FeedbackAction` | — |
| `MobileColorPicker` | `ColorPicker` | Qualify `DazzUIMobile.ColorPicker` / `SwiftUI.ColorPicker` |
| `MobileDateCodec` | `DateCodec` | — |
| `MobileDatePicker` | `DatePicker` | Qualify `DazzUIMobile.DatePicker` / `SwiftUI.DatePicker` |
| `MobileIconPack` | `IconPack` | — |
| `MobileIconName` | `IconName` | — |
| `MobilePathCommand` | `PathCommand` | — |
| `MobileVectorGlyph` | `VectorGlyph` | — |
| `MobileIcon` | `Icon` | Unified with SwiftUI chrome `Icon` (see below) |
| `MobileListRows` | `ListRows` | — |
| `MobileSheetDetent` | `SheetDetent` | — |
| `MobileSheetAction` | `SheetAction` | — |
| `MobileProgressStyle` | `ProgressStyle` | — |
| `MobileTabDestination` | `TabDestination` | — |
| `MobileTabBadge` | `TabBadge` | — |
| `MobileTab` | `Tab` | Qualify `DazzUIMobile.Tab` / `SwiftUI.Tab` (iOS 18+) |
| `MobileTabBuilder` | `TabBuilder` | — |
| `MobileTabs` | `Tabs` | — |
| `MobileTextStyle` | `TextStyle` | — |
| `MobileSubmitAction` | `SubmitAction` | — |

### Unified `Icon` type

`MobileIcon` has been merged into `Views/Icon/Icon.swift`. Its public
properties are unified across SwiftUI, Compose, and ArkUI (`name: IconName?`,
`glyph: VectorGlyph?`, `size: Double`, `tone: Tone?`, `description: String?`),
replacing the former SwiftUI-only `glyph: IconGlyph` and `size: CGFloat?`
stored properties. All initializer families remain available:

- Cross-platform: `init(_ name: IconName, size: Double = 20, tone: Tone? = nil, description: String? = nil)` and `init(glyph: VectorGlyph, size: Double = 20, tone: Tone? = nil, description: String? = nil)`.
- SwiftUI-only: `init(_ glyph: IconGlyph, size: CGFloat? = nil)`, `init(_ icon: SystemIcon, size: CGFloat? = nil)`, and `init(_ image: SwiftUI.Image, size: CGFloat? = nil)`.

`init(_ icon: SystemIcon, size: CGFloat? = nil)` is marked
`@_disfavoredOverload` so implicit-member calls like `Icon(.search)` resolve
consistently to `IconName` on all three platforms. Pass
`Icon(SystemIcon.search)` or `Icon(.semantic(.search))` to opt into the
SwiftUI `IconProvider` registry.

### Retained view modifier names

View modifiers intentionally keep their `.mobile*` prefix to avoid colliding
with `SwiftUI.View` extension methods: `.mobileTheme`, `.mobileGroupedList`,
`.mobileBackground`, `.mobileButtonStyle`, `.mobileSheet`, `.mobileAlert`,
`.mobileActionSheet`, `.mobileStyle`, and `.mobileTone`.

## Generated token directory change

- **Before**: `Sources/DazzUIMobile/Generated/`
- **After**: `Sources/DazzUIMobile/Theme/Generated/`
- Generator scripts (`ds/scripts/build.mjs`) and token parity tests
  (`ds/plugins/mobile-native-schemes.test.mjs`) have been updated to match.

## Removed centralized DSL & renderers

The following types and functions under `Sources/DazzUIMobile/Unified/` have
been removed:

- `DazzMobileNode`, `@DazzMobileBuilder`, `@DazzMobileTabBuilder`
- `DazzMobileSwiftUIView`, `renderDazzMobileToSwiftUI(_:)`
- `renderDazzMobileToCompose(_:)`, `renderDazzMobileToArkUI(_:)`
- `DazzMobile*` node-constructor functions

## Component & API mapping

Import only `DazzUIMobile` in cross-platform views and compose structs
conforming to `View` with `@State` and `@Binding`.

| Legacy `DazzMobileNode` API | New Compositional API | Apple Type |
| --- | --- | --- |
| `DazzMobileThemeScope(...) { ... }` | `.mobileTheme(_:isDark:variant:iconPack:)` (optional) | `SwiftUI.View` modifier |
| `DazzMobileTabs` / `DazzMobileTab` | `Tabs` / `Tab` / `TabDestination` | `Tabs` -> `SwiftUI.TabView` + `NavigationStack` |
| `DazzMobileNavigationPage` / `DazzMobileScreen` | `NavigationPage` | `NavigationPage` -> `NavigationStack` |
| `DazzMobileList` | `List(spacing:scrollKey:) { ... }.mobileGroupedList()` | `SwiftUI.List` (typealias) |
| `DazzMobileSection` | `Section("Header", footer: "Footer") { ... }` | `SwiftUI.Section` (typealias) |
| `DazzMobileListItem` | `ListRow(title:subtitle:leadingIcon:trailingText:trailingBadge:onTap:)` | `ListRow` |
| `DazzMobileColumn` / `DazzMobileRow` | `VStack` / `HStack` | `SwiftUI.VStack` / `SwiftUI.HStack` (typealias) |
| `DazzMobileFlow` | `Flow(horizontalSpacing:verticalSpacing:)` | `Flow` |
| `DazzMobileSpacer` / `DazzMobileDivider` | `Spacer()` / `Divider()` | `SwiftUI.Spacer` / `SwiftUI.Divider` (typealias) |
| `DazzMobileText(_:role:tone:maxLines:)` | `Text(_:).mobileStyle(_:).mobileTone(_:).lineLimit(_:)` | `SwiftUI.Text` (typealias) |
| `DazzMobileButton(_:role:enabled:onTap:)` | `Button(_:role:action:).mobileButtonStyle(_:).disabled(!enabled)` | `SwiftUI.Button` (typealias) |
| `DazzMobileSwitch(_:isOn:enabled:onChange:)` | `Toggle(_:isOn:).disabled(!enabled)` | `SwiftUI.Toggle` (typealias) |
| `DazzMobileCheckbox` | `Checkbox(_:isChecked:)` | `Checkbox` |
| `DazzMobileSlider` | `Slider(value:in:step:)` | `SwiftUI.Slider` (typealias) |
| `DazzMobileStepper` | `Stepper(_:value:in:)` | `SwiftUI.Stepper` (typealias) |
| `DazzMobileColorPicker` | `ColorPicker(_:selection:)` | `ColorPicker` -> `SwiftUI.ColorPicker` |
| `DazzMobileDisclosure` | `DisclosureGroup(_:isExpanded:)` | `SwiftUI.DisclosureGroup` (typealias) |
| `DazzMobileTextInput` / `DazzMobileTextField` | `TextInput(_:text:placeholder:isSecure:errorText:supportingText:submitAction:onSubmit:)` | `TextInput` -> `SwiftUI.TextField` / `SecureField` |
| `DazzMobileTextEditor` | `TextArea(_:text:onFocusChange:)` | `TextArea` -> `SwiftUI.TextEditor` |
| `DazzMobileSearchField` | `SearchField(text:placeholder:onSubmit:)` | `SearchField` |
| `DazzMobileSegmented` | `SegmentedPicker(options:selection:)` | `SegmentedPicker` -> `SwiftUI.Picker(.segmented)` |
| `DazzMobileRadioGroup` | `RadioGroup(_:options:selection:)` | `RadioGroup` -> `SwiftUI.Picker` |
| `DazzMobileSelect` | `Select(_:options:selection:)` (owns dropdown open state) | `Select` -> `SwiftUI.Picker(.menu)` |
| `DazzMobileDatePicker` / `DazzMobileDateCodec` | `DatePicker(_:isoDate:compact:)` / `DateCodec` | `DatePicker` -> `SwiftUI.DatePicker` |
| `DazzMobileChip` | `FilterChip(_:isSelected:icon:action:)` | `FilterChip` -> `SwiftUI.Toggle(.button)` |
| `DazzMobileBadge` | `Badge(_:tone:containerColor:contentColor:)` | `Badge` |
| `DazzMobileProgress` | `ProgressIndicator(_:value:total:style:tone:)` | `ProgressIndicator` -> `ProgressView` / `Gauge` |
| `DazzMobileCard` | `Card(variant:selected:accent:onTap:)` | `Card` -> `GroupBox` |
| `DazzMobileGrid` / `DazzMobileAdaptiveGrid` | `ColumnGrid` / `AdaptiveGrid` | `LazyVGrid` |
| `DazzMobileActionMenu` | `ActionMenu(_:items:contextual:onSelect:)` | `ActionMenu` -> `SwiftUI.Menu` |
| `DazzMobileInfoPopover` | `InfoPopover(_:message:)` (owns popover state) | `InfoPopover` -> `.popover` |
| `DazzMobileWebLink` | `WebLink(_:url:share:)` | `WebLink` -> `SwiftUI.Link` / `ShareLink` |
| `DazzMobilePullToRefresh` | `PullToRefresh(isRefreshing:onRefresh:)` | `.refreshable` |
| `DazzMobileSwipeRow` | `SwipeRow(startLabel:endLabel:onStart:onEnd:)` | `.swipeActions` |
| `DazzMobileSheet` / `Alert` / `ActionSheet` | `.mobileSheet(...)` / `.mobileAlert(...)` / `.mobileActionSheet(...)` | `.sheet` / `.alert` / `.confirmationDialog` |
| `DazzMobileIcon` / `IconName` / `IconPack` | `Icon` / `IconName` / `IconPack` / `VectorGlyph` | Pure SwiftUI `Shape` + CoreGraphics tab images |
| `DazzMobileTone` | `Tone` | `Tone` |

## Host entry points

- **iOS (`ExampleApp.swift`)**: mount `UnifiedGallery()` directly inside `WindowGroup` (no `ObservableObject` bridge or `DazzMobileSwiftUIView`).
- **Android (`Entry.Android.swift`)**: `ComposeSession { UnifiedGallery() }` (requires CrossSwift with `CrossUICore` + `SwiftCompose.View` / `ViewBuilder` / `State` / `Binding`).
- **HarmonyOS (`Entry.Harmony.swift`)**: `ArkUISession { UnifiedGallery() }` (requires CrossSwift with `CrossUICore` + `SwiftArkUI.View` / `ViewBuilder` / `State` / `Binding`).

## Testing notes

`Scripts/test-renderers.sh <crossswift-path>` validates that
`<crossswift-path>/Sources/CrossUICore` exists and builds `SwiftCompose` and
`SwiftArkUI` in separate isolated packages (`DAZZ_PROBE_COMPOSE` and
`DAZZ_PROBE_ARKUI`) so the two native frameworks are never imported into the
same `DazzUIMobile` module. Apple SwiftUI is verified separately via
`swift test` (package tests) and `xcodebuild test` in `Example/` (iOS
Simulator + `UnifiedGallery`).

## CI, CrossSwift Pinning, and Merge Order

`.github/workflows/swift-mobile-ci.yml` checks out `crossswift/crossswift`
into `.native-contracts` with `sparse-checkout` covering:

- `Sources/CrossUICore`
- `Sources/CrossUIBridge`
- `Sources/SwiftCompose/Runtime` and `Sources/SwiftCompose/Generated`
- `Sources/SwiftArkUI/Runtime` and `Sources/SwiftArkUI/Generated`

The checkout stays pinned to an immutable 40-character commit SHA (`ref`). Do
not change `ref` to a floating branch (such as `main`) or a placeholder SHA,
and do not downgrade, skip, or bypass the isolated Compose/ArkUI contract
tests.

### Required merge / release order for remote CI

`.github/workflows/swift-mobile-ci.yml` is pinned to the published
`crossswift/crossswift` commit `f0d621798e89e62aead9922079024781a3d8a075` on
`main`. It includes the compositional SwiftCompose and SwiftArkUI APIs
and the SwiftCompose `NavigationBar(containerColor:)` parameter used by
`Tabs`. Build the matching `crossxcodebuild` executable to supply
`ComposeSystemTheme` when creating or resuming an Android Activity.
For HarmonyOS, use the matching SwiftArkUI host so native buttons apply
the theme's on-primary and emphasis text colours.

- Publishing CrossSwift changes to any fetchable remote commit is sufficient
  for `Swift Mobile CI`; merging into the default branch first is not required.
- If the CrossSwift branch is later squash-merged, re-verify that the pinned
  commit remains reachable before deleting the branch ref, and update `ref:` in
  `.github/workflows/swift-mobile-ci.yml` to the resulting commit SHA if
  needed.

To verify the dual-backend contracts locally against a local CrossSwift
checkout, run:

```bash
bash Scripts/test-renderers.sh /path/to/local/CrossSwift
```
