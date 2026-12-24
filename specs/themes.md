# Themes

DazzUI combines six drawn families with the synced Omarchy
families. Each family has a light and a dark appearance. All plugins
read the same mode selectors from `terrazzo.config.mjs`.

The drawn themes use these modes.

| `data-theme`     | modes applied                                 |
| ---------------- | --------------------------------------------- |
| *(none)*         | — Lime Light, `:root`                       |
| `cobalt-light`   | `cobalt`, `cobalt-light`                      |
| `cobalt-dark`    | `cobalt`, `dark`, `cobalt-dark`               |
| `lime-dark`      | `dark`, `lime-dark`                         |
| `frost-light`    | `cobalt`, `frost`                             |
| `frost-dark`     | `cobalt`, `frost`, `dark`, `frost-dark`       |
| `graphite-light` | `cobalt`, `graphite`                          |
| `graphite-dark`  | `cobalt`, `graphite`, `dark`, `graphite-dark`  |
| `ember-light`    | `cobalt`, `ember`                             |
| `ember-dark`     | `cobalt`, `ember`, `dark`, `ember-dark`        |
| `nocturne-light` | `cobalt`, `nocturne`                          |
| `nocturne-dark`  | `cobalt`, `nocturne`, `dark`, `nocturne-dark`  |

**Lime** (`lime-light`, `lime-dark`) pairs navy with lime green,
swapping their roles on the dark canvas. **Cobalt** keeps its blue
action and uses cyan for information. **Frost** has a cool teal accent,
**Graphite** uses neutral ink, **Ember** pairs red copper with warm
paper, and **Nocturne** uses blue-violet on white or midnight.
Each sidebar has a distinct fill from its cards.

The workbench uses `surface-column` for the main sidebar, `surface-chrome`
for the pane titlebar and `surface` for the document. A pinned secondary
navigation column takes a 50% sRGB mix of the sidebar and document.
Cobalt, Graphite, Frost and Ember match the titlebar to the sidebar in
both appearances. Lime keeps its white bar over warm paper and its lifted
navy bar at night. Nocturne has a separate chrome step in dark mode.

Lime Light takes the token defaults from `:root`, so it needs no theme
attribute. Lime Dark adds its own overrides. Every other family inherits
the shared `cobalt` baseline before applying its family and appearance
overrides. Cobalt's own light and dark palette changes stay in its final
two modes to keep them local to that family.

Frost and Nocturne reuse one accent ramp across appearances. Their dark
modes set the surfaces and text. The order in the config matters because
selectors have equal specificity. The shared baseline comes first,
followed by family modes, `dark` and the appearance-specific overrides.

Graphite and Nocturne are the two families that move geometry: `radius.small`
through `radius.big` and both `frame` corners step down one rung of the same
ladder. Graphite does it to draw a crisper monochrome corner; Nocturne because
the mockups round a row at 7 and a card at 8, which is exactly where that rung
lands.

**Omarchy themes** come from [Omarchy](https://github.com/basecamp/omarchy)'s
`colors.toml` files. `ds/themes/omarchy.yaml` records the title, scheme,
background, foreground, accent and other six-digit hex colours. Hyprland
border expressions are specific to the compositor and are skipped.
The build derives the other appearance by swapping foreground and
background and adjusting the accent for legibility. Each pair uses `omarchy-<name>-light` and `omarchy-<name>-dark`.

All Omarchy palettes share the shell's square corners, control sizes and
type scale. Each theme applies the shared `omarchy` metrics mode, then
`dark` for dark appearances, then its own palette. The build checks that
each metrics path names an existing token.

Run `pnpm omarchy:sync` at the repository root to fetch the official
`themes/*/colors.toml` files and regenerate tokens and example catalogs.
`pnpm omarchy:sync /path/to/omarchy` or `OMARCHY_PATH` selects a local
checkout. The script validates the input before replacing the palette
section. It leaves the shell metrics in place. Ordinary builds use the
committed snapshot and work offline.

The React gallery, mobile gallery and website load the selected family
through `@dazzlabs/dazzui/omarchy`. `dynamic.css` includes the drawn themes,
shared metrics and swatch colours. Each imported family has a separate
stylesheet containing both appearances. `THEME_FAMILY_META[family].sourceAppearance`
identifies the original. Its `--omarchy-*` variables use the source names
with underscores converted to hyphens. For example, `--omarchy-accent`
sets the filled control colour. The other appearance is derived.

In the React gallery, choose **Omarchy → Load local CSS** to apply a
trusted Web stylesheet directly in the current tab. **Remove CSS** restores
the built-in styles. Use a self-contained file with browser selectors and
absolute asset URLs. GTK directives such as `@define-color` and application
templates require their respective renderers.

Glyphs use the shared 12/16/20px `icon.small / medium / large` scale.
Auxiliary glyphs (chevrons, checks, dismiss) use small;
leading and navigation glyphs use medium. Sized controls bind their icon
through `control.<size>.icon-size`: small and medium use
medium, large uses large. Marks inside constrained boxes fit that box.
React's `Icon` defaults to its enclosing slot's size, or `icon.medium` when
standalone. An explicit `size` or inline width/height overrides the default.
Slots size raw SVGs as well, without changing avatars or spinners.
Flutter installs the medium default through `IconTheme` and scopes each slot;
SwiftUI's `Icon` reads an inherited slot size before falling back to the theme.
Both preserve explicit sizes and share the same control profiles. The
generated Dart and Swift icon sizes follow the corresponding spacing tokens.

Everything else is derived by `scripts/themes.mjs` before the graph is
parsed, alongside the recipe expansion and in the same spirit: nothing is
written back. `surface` is the background exactly; the rest of the surface
ladder steps off it towards the foreground (a dark column steps under it) by
the CIE L* intervals `plugins/contrast.mjs` guards, a little above the
floors; the quieter inks are the foreground mixed back into the paper and
pushed up to 4.5:1; hairlines use the foreground at 13% in light mode and
16% in dark mode. The floating edge is four percentage points stronger.
The control outline mixes 38% foreground into the paper. The script picks
paper or ink for `on-accent` to clear 3:1. The primary ramp is written into
`base.color` under the theme's name — OKLCH through the accent, with the
accent itself at the step `filled` picks (600 on paper, 500 on a dark
ground), so a filled button is the source's accent to the digit — and the
text steps a recipe reads are pushed to 4.5:1 on the paper. The contrast
guard then holds every imported theme exactly as it holds a drawn one.
The face stays the design's own; the scale is the platform's.

**Flutter and SwiftUI also read the Omarchy theme a machine is wearing now, at
run time.** The palettes in `omarchy.yaml` are the built-in ones; a user's own
theme, or one installed from a repository, is known only to the machine. So
`packages/dart/dazzui/lib/src/omarchy/derive.dart` and
`packages/swift/DazzUI/Sources/DazzUI/Omarchy/Derive.swift` transcribe `derive`
and `bothModes` step for step. Each lays the derived colours over a generated
Omarchy instance of the same scheme, because everything that is not a colour
is the same for every Omarchy theme of one scheme. `test/src/omarchy_test.dart`
and `Example/Tests/ExampleTests/OmarchyTests.swift` check them against every
generated `omarchy-*` instance in both halves, to the digit, so a change to
`scripts/themes.mjs` that is not carried into the Dart and Swift files fails
those tests. `OmarchyPalette` reads `background`, `foreground`,
`accent` and `mode` out of `colors.toml`. `readOmarchyPalette` finds the file
under `$XDG_STATE_HOME/omarchy/current/theme/`, or under the older
`~/.config/omarchy/current/theme/`. The palette also carries an
`OmarchyShellStyle`, which holds the sizes the shell sets its text and
controls at. It is read the way the shell reads it: the `[font]` and
`[spacing]` sections of the theme's `shell.toml`, then of
`~/.config/omarchy/shell.toml`, whose keys win. Every type step is
`round(base-size × multiplier)` unless it is pinned. Every stored length
(the spacing ladder, which DazzUI derives its paddings, gaps and boxes from,
plus control heights, a button's side inset, icons, frame and component
widths) is scaled as the shell's `space(px)` scales one: by `[spacing] scale`,
and by `base-size / 12` while `scale-with-font` is on. `control-height` and
`control-padding-x` can be pinned. Corners, strokes and the focus ring stay.
At the defaults this moves nothing from what `omarchy.yaml` gives the
generated themes, and a test checks the two against each other.
`watchOmarchyPalette` watches the `current/` directory, which
`omarchy theme set` swaps whole, and `~/.config/omarchy/` as well. It emits
again on every switch and every edit to the user's `shell.toml`. `OmarchyTheme`
(and SwiftUI's `.omarchyTheme(...)` modifier) does both and falls back to a
given theme off Omarchy. On the web these return nothing. Both the Flutter and
SwiftUI examples wear the machine's theme by default when there is one, offered
as the first tile under *This machine*, until another tile is picked.

**macOS system sizing is a separate SwiftUI theme axis.** The default is
`ThemeSizing.design`. With `.theme(name, sizing: .system)`, obtain live
metrics through [SwiftUI or NativeAPI](swiftui.md) where available. The
preferred body font sets the layout scale, while native mini,
small, regular and large font sizes and measured rounded-button heights supply
the control profiles. The Swift generator emits the dimension/typography copy,
preserving semantic aliases without scaling ratios, colors, corners, strokes,
focus or timings. Mobile Swift output remains color-only. Refresh the scope
on activation and when font or accessibility settings change. Environment
updates retain view identity and editing state. The macOS gallery defaults
to system sizing and exposes an independent switch. Conformance retains
design metrics.

**Desktop SwiftUI user scaling** applies a positive, finite `CGFloat` to the
resolved theme. It defaults to 1, independently of appearance and sizing.
`.theme(.cobaltLight, sizing: .system, scaling: 1.15)` resolves the live
control profiles first. The Swift generator scales stored dimensions and
type styles once, including control fonts and heights. Aliases continue to
read their stored source. Ordinary corners scale with the UI while full
corners, strokes, focus, the one-point step, ratios, colors and timings stay
fixed. `Theme.scaled(to:)` replaces the previous scale using the original
snapshot. Invalid factors restore 100%. The environment propagates changes
to existing views and portals. Conformance uses 100%.

**WinUI system sizing is independent from color.** `ThemeSizing.Design` is
the library default and the conformance mode. `ThemeSizing.System` reads
WinUI's text size and control minimum-height resources, falling back to a
14px font and a 32px control height. It follows `UISettings.TextScaleFactor`
changes.
Typography and layout dimensions resolve in logical pixels; XAML retains
monitor DPI scaling, while the resolved text suppresses a second accessibility
scale. Corners, strokes, focus and timing roles retain their design values.
Loaded components and `Appearance.Follow` host panels refresh on their UI
dispatcher without reconstructing the scene. The interactive WinUI gallery
starts in system sizing and exposes a switch in its theme panel.

**HarmonyOS system sizing is a separate runtime axis.** Desktop
`DazzTheme.sizing` defaults to `design`; `system` reads UIAbility font
configuration and public ArkUI typography/button/text-field resources. It
resolves sizes through the current UIContext, measures text to accommodate
larger fonts, and scales spacing and icons with the effective body-font scale.
It does not select a color family or change color recipes. Configuration changes
refresh the scope; resolved sizes use vp to avoid applying the font scale twice.
ArkUI resolves the selected face and applies the system weight scale. Configured
generic font families are metadata, not a guessed selected family.

Both HarmonyOS hosts opt into system font following through their app
configuration profile (`fontSizeScale: "followSystem"`), independently from the
palette. Mobile continues to use native fp typography and stock controls;
`DazzMobileTheme` remains color-only. `readSystemFontSettings` exposes a snapshot
for host UI, without setting an application font scale. The native scale setter
is confined to test pages because it stops following system font changes.

Two things a theme re-sizes needed the native generators to store what they
used to compute, following the rule a re-picked recipe shade already had: a
type style that carries a mode keeps `<style>FontSize` and
`<style>LineHeight` as stored members in Dart (the style stays a getter
over them), and a length that carries a mode but aliases a semantic step
(`control.medium.padding.inline` → `spacing.4`) is stored at its resolved
default in Dart and Swift, so a theme instance has a parameter to pass.
That is only sound while no theme moves the step it aliases — a theme that
did would leave the stored field behind — so both generators fail the build
when a themed length aliases a themed token; such a role is stated against
`base` with a mode per family, as `control.container.radius` is.

The HarmonyOS mobile HAR also carries only these paired families. Its
`DazzMobileTheme` installs ArkUI `WithTheme` colors and follows system appearance
unless a local override is supplied. It observes configuration changes and
resolves the effective palette for both native controls and theme callbacks;
it never changes the host's color-mode policy. Nested scopes remain independent.
Typography, geometry, state treatment and motion remain native ArkUI.

The mobile packages expose all families as light/dark pairs and let
the OS select the appearance by default. The React mobile package carries a theme the web's way:
`plugins/mobile-css.mjs` writes each family's two halves as
`[data-family]` blocks, the dark one both under `[data-appearance='dark']`
and under a `prefers-color-scheme: dark` media rule fenced to
`:not([data-appearance='light'])`, so `MobileTheme` follows the OS unless
told otherwise, exactly as `mobileTheme` and `DazzTheme` do; all three
default to the Lime family. Each block also sets `color-scheme`, which is
what lets the glass material pick its highlight with `light-dark()` rather
than carry a dark block of its own. The React playground picks a theme in
two steps, *family* then *mode* (`FAMILY_GROUPS` and `MODES` in `themes.ts`;
the URL carries one `theme`). The Flutter playground does the same with a
grouped `Select` and a brightness (`themeFamilyGroups` in
`example/lib/lib/themes.dart`), reading each theme off the generated
`themeVariablesByName` map — every theme by its `data-theme` name — rather
than a case per theme; a test holds that list to the map both ways, and
draws the control pages under every imported theme. The imported styles stay
out of `THEMES` and `PlaygroundTheme`, and so out of the conformance
reference, the golden suite and the every-story test: the ports are held to
the drawn families.

Lime Light sets **no attribute at all** — selecting it means removing
`data-theme`, not writing `lime-light`. Writing it would leave the page
looking right for the wrong reason, since none of the theme blocks would
match. Cobalt Light has a dedicated block (`cobalt-light`), so
`cobalt-light` is written like any other theme. The React playground does
exactly this; see `packages/js/dazzui/example/src/lib/themes.ts`.

The website's nested previews pair `data-theme-preview` with an explicit
`data-theme`, including `lime-light`. The React token and control sheets
apply the root defaults at this boundary before the selected theme's
overrides, so the surrounding page cannot tint a preview.

**Theme variant (`data-theme-variant`) is an orthogonal axis** shared across
Web and every desktop toolkit. The two variants are `tinted` (default,
represented by omitting `data-theme-variant`) and `minimal`. `tinted` keeps
each family's authored surfaces, ink and borders; `minimal` overrides only
neutral surfaces, inks and borders (light `#ffffff` paper/cards/chrome over
`#fafafa` sidebars and `#f4f4f5` tracks; dark `#09090b` paper/chrome over
`#0c0c0f` sidebars, `#0e0e11` cards and `#18181b` tracks) while preserving
each family's primary accent, status ramps, corners and metrics. The values
live inline under the `minimal-light` and `minimal-dark` modes in
`ds/tokens/global/color.yaml` and are checked by `plugins/contrast.mjs` across
every drawn theme. Every desktop toolkit exposes `ThemeVariant` (`tinted` /
`minimal`) alongside its theme scope without duplicating the theme catalog.

SwiftUI supports two control surface materials independently of theme and
variant. `standard` is the default. `glass` uses Liquid Glass on macOS 26+
and falls back to `standard` elsewhere or when Reduce Transparency is enabled.

Flutter has no cascade, so `plugins/flutter.mjs` collapses each theme's mode
chain into a whole `ThemeVariables` instance — `themeVariablesCobaltLight`,
`themeVariablesCobaltDark`, `themeVariablesLimeDark` — beside the default
`themeVariables`, which is Lime Light. It reads the themes back out of the
same `modeSelectors`, so adding a theme reaches Dart without the plugin being
touched. Swift does the same thing in its own idiom, an initialiser with
defaults and computed properties. Rust has struct update syntax in a `const`,
so `plugins/gpui.mjs` resolves every theme whole — by the walk WinUI's
snapshot takes, shared in `plugins/resolve.mjs` — and writes each as the
fields that differ from Lime Light's over `..LIME_LIGHT`. Only the tint
is left open: a recipe cell that picks a shade off the control's ramp stays a
`Paint::Shade`, resolved where it is drawn.

The Dart class also carries a generated `copyWith` over every stored field,
and each type *face* is one of those fields — `fontUi`, `fontDisplay`, built
from `base.font.*` and read by every style set in them. A design drawn to the
platform's own UI face is `fontFamily: null`, which is right on a Mac and
nothing at all on Windows or in a `flutter test`, so a host has to be able to
say what the kit is set in without re-typing a hundred-parameter constructor.
The components meet it halfway: every ambient style they set is a
`DefaultTextStyle.merge`, never a replacement, so a family set above them
reaches a `Badge`'s label as well as a `Text`'s. The styles read a face's
`resolvedFamily` rather than its `family`, because Flutter on Linux never
consults the fallback list for a glyph the default face lacks: Chinese comes
out of whatever fontconfig picks, a Japanese or a serif cut. There, a face
that asks for the platform's own is set in the last family its stack names
(Noto Sans CJK SC), and its Latin with it.

A recipe that names a semantic role in any state (every variant's
`disabled` does, through `$defaults`) is a computed member on those three
platforms, since it reads roles of the same instance. A *shade* on it that a
theme re-picks cannot be baked into a computed member, so each such shade is
a stored member of its own — `controlColorTintedContentNormalShade`,
`control_color_filled_surface_normal_shade` — which the theme instance
re-points and the computed descriptor reads. Only shades that carry a mode
get one; the rest stay literal. This is what the reference tests caught first:
every dark-theme control colour on Swift and in the first Rust port was one
step off.
