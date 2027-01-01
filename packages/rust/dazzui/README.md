# dazzui (GPUI)

The DazzUI design system for [GPUI](https://gpui.rs): the same tokens, the
same seventy themes and the same components as `@dazzlabs/dazzui`, drawn to
its geometry.

**`packages/js/dazzui` is the standard.** Every name, prop and length here is
read off the React source; where the two disagree, React wins, and
`pnpm conformance` measures by how much.

## Using it

```rust
use dazzui::{Button, Theme, Variant};
use gpui::{App, Application};

fn main() {
    Application::new()
        .with_assets(dazzui::Assets)
        .run(|cx: &mut App| {
            dazzui::init(cx);
            Theme::set("cobalt-dark", cx);
            // … open a window whose views build with the components:
            // Button::new("save").variant(Variant::Filled).child("Save")
        });
}
```

`dazzui::init` installs the theme and the key bindings the kit's controls
answer to. `dazzui::Assets` serves the glyphs the kit draws; an app with
glyphs of its own serves them and falls through to it, as the example's
`lib/assets.rs` does.

A component is a builder named as React exports it: `Button::new(id)` then
`.variant(…)`, `.tint(…)`, `.size(…)`, `.on_click(…)`, and `.child(…)` where
React takes children. The id is GPUI's — an element that answers the
pointer needs one to keep its state between frames. A prop React leaves to
the component (`defaultValue`, `defaultChecked`) is held by the component;
`value` with its change handler makes it the caller's.

A date is `chrono`'s: `Calendar` takes and gives back a `NaiveDate`, and
`DateRangePicker` a `DateRangeValue` of two `NaiveDateTime`s, civil and
local, since the kit draws a calendar and does not do calendars. The crate
is re-exported as `dazzui::chrono`, so an app reads the same version.

Controls prepare plain string children with the shared font stack and
display-pixel measurement. For text drawn directly with GPUI, use
`dazzui::foundation::text_child`; rich elements pass through unchanged.

## Themes

`Theme::set(name, cx)` sets the app's theme by the name React selects it with
(`data-theme`); `themed(entry, child)` draws a subtree in another, the way
`data-theme` on an element does. A component reads the theme in force with
`cx.theme()`, a `&'static ThemeTokens` whose fields are the CSS custom
properties by name: `--control-medium-size` is `t.control_medium_size`.

`src/generated/theme_tokens.rs` is what `ds/plugins/gpui.mjs` wrote. Every
theme is a `const` naming only what differs from Lime Light's, over
`..LIME_LIGHT`, so nothing is derived at run time except the tint: a
recipe cell that picks a shade off the control's ramp stays a
`Paint::Shade`, resolved against the ramp where the control is drawn.
`src/glyphs.rs` is written by `pnpm codegen` from the Fluent icons the
React components import. **Never hand-edit either.**

## Native menus

`MenuPresentation::Native` hands a dropdown's list to the desktop OS — the
trigger keeps its DazzUI drawing, and the OS draws the rows, the way the
SwiftUI and Flutter packages do. The preference scopes like a theme:
`provide_menu_presentation(presentation, child)` puts it in force for the
`Menu`, `ContextMenu`, `Menubar` and `Select` inside; a nearer scope
overrides the root, and changing it dismisses an open menu. Searchable
Combobox and Autocomplete suggestions and the date-range picker keep their
drawn panels.

```rust
use dazzui::{MenuPresentation, provide_menu_presentation};

provide_menu_presentation(MenuPresentation::Native, shell)
```

It is the `native-menus` cargo feature, off by default; without it — or on a
platform the backend cannot present on — every dropdown keeps its drawn
sheet. Cargo fetches NativeAPI's Rust binding and the matching core
submodule from Git. The binding builds core with CMake (Linux needs the gtk3, x11 and xi development
packages installed). A native row carries the label, the check state, the
disabled state and a group heading; the shortcut hint is display text in the
row, never an accelerator registered with the OS, and an item's element
slots — an icon, a `KeyCap` — are dropped, since gpui cannot rasterize an
element into the bitmap a native row wears.

Verified on macOS. Windows compiles and follows the same path but is
unverified here. Linux presents from the pointer rather than the trigger,
since a Wayland compositor declines to hand out global window coordinates,
and runs a thread of its own to iterate the GLib context no gpui app
iterates. In native mode the Menubar's left and right arrows do not walk the
bar — the OS owns the keyboard — and the pointer's slide onto the next menu
happens when one closes, between the OS's own menus.

## Building

Cargo fetches the public submodules of NativeAPI, including leanflutter
repositories with SSH URLs. Without a GitHub SSH key, use HTTPS for this fetch
from the package directory.

```bash
GIT_CONFIG_COUNT=1 \
GIT_CONFIG_KEY_0=url.https://github.com/leanflutter/.insteadOf \
GIT_CONFIG_VALUE_0=git@github.com:leanflutter/ \
CARGO_NET_GIT_FETCH_WITH_CLI=true cargo fetch --locked
```

```bash
cargo build --features runtime-shaders
```

```bash
cargo test --workspace --features runtime-shaders
```

GPUI compiles its Metal shaders in a build script, which needs the Metal
toolchain (`xcodebuild -downloadComponent MetalToolchain`). Without it,
`runtime-shaders` compiles them at launch instead; what is drawn is the
same.

On Windows and Linux, use `cargo build --workspace` and
`cargo test --workspace` without the Metal feature. Input tests use the
platform's own selection, word movement and clipboard shortcuts. Linux's
UI and code fonts follow the host's Fontconfig generic-family settings.

On macOS, `compat/font-kit` keeps GPUI's system UI font instances at the
CSS weights React uses. Core Text's native Medium and Semibold instances
have variable weights 510 and 590; matching their names alone does not
produce CSS 500 and 600. The adapter changes the native fonts used for
both shaping and painting, leaving other families and platforms upstream.
It wraps the exact upstream commit shipped as `0.14.1-zed`, pinned in
`Cargo.lock`. Cargo applies patches
only from the workspace root; an app embedding this crate from another
workspace must include the same patch, with the path adjusted:

```toml
[patch.crates-io]
zed-font-kit = { path = "path/to/dazzui/compat/font-kit" }
gpui = { path = "path/to/dazzui/compat/gpui" }
taffy = { path = "path/to/dazzui/compat/taffy" }
```

Collection reads native boxes, observed surface styles and submitted text
and SVG runs across components. Layout-only control wrappers report their
inner painted field. Custom vector shapes without a styled surface,
non-solid fills, unknown shadows and ambiguous font weights remain unread;
interaction needs separate checks.
`foundation::inline_context` marks components embedded in prose: Link uses
the font's content height there, while retaining inherited glyph leading.
Code likewise separates its inline chip height from text leading, aligning
its smaller mono face against the surrounding font's baseline.
Inline flex containers use baseline alignment and retain a font strut beside
each run, so icons and chips preserve the surrounding line's descent. Text
layout and glyph paint share the same baseline, including fractional leading;
the conformance collector reads the actual painted baseline and box origin.
Ellipsis fitting uses shaped advances at the same layout precision, preserving
kerning, ligatures and complete grapheme clusters. A fitted label therefore
retains its full text even when isolated glyph widths would appear too wide.
On macOS the GPUI adapter caches the available font families, invalidating
the list when embedded fonts are registered. Fallback labels reuse that list
instead of repeatedly enumerating Core Text's full font collection. Pooled
line wrappers also retain bounded shaped-width measurements for ellipsis,
scoped to the wrapper's font and size. Native shaping, grapheme boundaries,
kerning and suffix fitting are preserved across redraws.

Plain labels refresh their cached foreground at paint time so hover ink
reaches the glyphs. Shadows translate CSS blur lengths to GPUI's Gaussian sigma,
and Slider reads the theme's thumb ink, edge, lift and hover scale. Popup
type-ahead, hover delays, feedback timers and text leading use the generated
tokens rather than copies of their current values.

Unhandled Tab and Shift-Tab traverse GPUI's native tab order; a host can
consume them first. Dialog focuses the first eligible control; Drawer
initially focuses its panel. Both contain traversal and restore the previous
focus after the exit finishes, including nested sheets and dropdowns.
Kit portals enqueue nested layers together rather than
nesting SDK deferred draws; detached layout preserves namespaces, providers
and subtree themes. Slider pointer changes push neighbouring thumbs while
keyboard changes stop at them, and a drag retains its initial grab offset.

Button, IconButton and standalone Toggle follow native web button timing: Enter activates on
keydown, including repeats; Space holds the pressed recipe and activates
once on release. Losing focus, becoming disabled or preventing the key's
default cancels the pending activation. Keyboard clicks carry the actual
control bounds. Dialog and Drawer trigger/close wrappers share that timing,
so releasing an opening Enter cannot click the newly focused close button.
Hover, focus and pressed ink merge with the control's base text properties;
they keep its face, size, weight and leading instead of inheriting the page's
typography and changing the control's width.
Grouped toggles follow Base UI's composite timing: Space activates on
keydown, including repeats, and keyup does not activate again. Switch uses
Base UI's non-native button timing: Enter activates on keydown, while Space
activates on keyup without a retained keydown latch. Checkbox and Radio
continue to ignore Enter. Switch track and thumb backgrounds transition over
the theme's motion; its thumb position changes immediately with the checked
state, matching React's `justify-content` switch.
Button, IconButton and Toggle interpolate their surface, border and inherited
ink over the theme's motion duration and easing. Interruptions start at the
current paint; reversals use CSS's shortened return duration. Legacy colors
interpolate in sRGB, while recipe `color-mix()` values opt into Oklab; both
premultiply alpha. Reduced motion settles immediately. The deterministic
clock can sample these transitions without scheduling more frames.

TextField, SearchField, NumberField, Select, Combobox, Autocomplete,
DateRangePicker and OTP cells transition their background, border and entire
focus shadow. Retargeting a shadow changes its spread and color together;
ink updates immediately, and text and caret geometry stay fixed. SearchField
retains its focus wash while its clear button holds focus.
`FieldValue::new(id).child(value)` reports a value in the same field box,
with `.size(...)` and `.mono(...)`. Its block text starts at the padding,
including at large size; it creates neither an editor nor a Tab stop.

`CheckboxGroup::new(id)` shares controlled `.value(...)` or uncontrolled
`.default_value(...)` among value-bearing Checkbox children. Supplying
`.all_values(...)` enables a `.parent(true)` checkbox: a mixed selection
cycles through all, none and its remembered subset, preserving disabled
children. Group disabling applies to its own children; nested groups retain
their own scope. Direct children indent to the parent's label, including
through providers and collection wrappers. Checkbox `.read_only(true)` keeps
its focus and drawing while refusing changes.

Skeleton sweeps, Spinner turns and Progress sweeps share a loading clock and
the CSS cubic Bézier curves. Determinate progress transitions over twice the
theme's motion duration and reverses from its current painted width. Give
progress bars built at the same call site in a loop a distinct `.id(...)`.

`MotionPreference::System` follows system Reduce Motion, including changes
while the window is idle — via `nativeapi` on supported platforms (macOS and
Windows) when the `native-menus` feature is enabled, and directly via macOS
`NSWorkspace` otherwise. Other hosts can forward their accessibility setting
with `Motion::set_preference(MotionPreference::Reduced, cx)`.
Reduced motion settles Skeleton's highlight, slows Spinner and the
indeterminate bar, and jumps directly to a determinate value.
`Motion::freeze_at(duration, cx)` fixes loading at an exact time and settles
value transitions; `Motion::resume(cx)` resumes the loading clock. The
native and React collectors accept `--motion-ms 400` and optionally
`--reduced-motion` for matching animation snapshots when called directly.

Drawer translates its measured sheet and hitboxes from the selected edge;
the scrim fades independently. Closing sheets stay mounted and retain focus
until the last frame. Reopening during exit preserves the original return
focus. Interrupted transitions use the
[CSS reversal shortening rule](https://www.w3.org/TR/css-transitions-1/#reversing).
An initially open sheet starts at rest. `Motion::seek(time, cx)` pauses a
transition timeline without settling its values.

The committed GPUI compatibility patch gives the Metal renderer isolated
subtree opacity and rounded overflow clipping. Dialog's header, body and
footer compose before fading, and its child backgrounds stay inside the
rounded padding edge. Cached views retain their original paint ranges.
Dialog scales the whole sheet around its centre from `dialog.transition-scale`
to one. Hitboxes and pointer coordinates follow that transform, including
nested scales and cached views; input-method rectangles and character probes
map between the same coordinates. Detached menus anchor to painted trigger
boxes. Other renderer backends still use upstream opacity, rectangular
clipping and unscaled layout. See
[`compat/gpui/DAZZUI-PATCH.md`](compat/gpui/DAZZUI-PATCH.md).
The pinned Taffy layout engine also has a committed compatibility patch:
auto margins absorb free space while preserving gaps, so trailing controls
reach the row's edge. See
[`compat/taffy/DAZZUI-PATCH.md`](compat/taffy/DAZZUI-PATCH.md).

## The example

`example/` is the React example's window, drawn with this package: the
component list, the document, the theme panel. Its stories are compiled from
the React ones by `pnpm codegen` into `example/src/stories/`; see
[`specs/playgrounds.md`](../../../specs/playgrounds.md).

The shell constrains all three columns to the window's height. Each owns its
scroll handle; the theme panel uses SidebarContent's scroll container. A
SidebarContent host may pass `.scroll_handle(handle)` to retain or control a
column's position.

```bash
cargo run -p dazzui-example --features runtime-shaders
```

`--story <id>` opens on a component, `--theme <name>` in a theme.
`example/tool/conformance.sh` is its conformance collector; see
[`specs/conformance.md`](../../../specs/conformance.md).
On Linux and Windows, run the example executable with `--conformance`,
`--out <directory>`, `--contract <repo>/tools/conformance/scenes.json`, and
`--no-images`. It needs the signed-in user's desktop session. The readings
record the actual display scale; screenshot capture currently uses macOS's
`screencapture`.
