# Conformance

How closely each implementation draws what React draws. The rules are in
[`specs/conformance.md`](../../specs/conformance.md); this package is the
contract, the run, the viewer, the shared verdict module, and the fixtures
the viewer is developed against.

```sh
pnpm conformance         # from the repository root: a run, into data/
pnpm conformance:check --metrics-only   # readings and expectations only
pnpm conformance:view    # the viewer on :5183
pnpm --filter @dazzlabs/dazzui-conformance fixtures   # regenerate fixtures/
```

## Screenshot acceptance

Keep the reviewed run in a separate directory. Collect the same matrix on
the candidate revision. These commands run from the repository root with the
examples built. Supply the directory of an independently reviewed capture in
`APPROVED`. The checker never writes to that directory.

```sh
OUT="$(mktemp -d)/current"
node tools/conformance/scripts/collect.mjs --out "$OUT" \
  --platforms react,swiftui --themes cobalt-light,cobalt-dark \
  --scenes button,checkbox,menu,text-field
pnpm conformance:check --data "$OUT" --against "$APPROVED"
```

- `--against` checks every platform against its own earlier scene and crop
  PNGs, then checks the candidate ports against React. Add `--history-only`
  to isolate temporal changes. A React-only run needs history. A second
  independent capture of identical code tests reproducibility only.
- Keep the OS, display, renderer and font environment fixed. `--profile` on
  collection defaults to the host OS, architecture and release. Give it a
  stable, more specific name for remote runners or pinned browser builds.
  Scale and font labels must also match. History must cover the selected
  platforms, themes and scene contracts. Reusing the same revision of the
  capture fails. A change of run revision during verification fails too.
- Without a common named face and equal scale, cross-platform bitmap
  comparison is marked unverified. The CLI checks unambiguous solid fills
  separately and requires history for pixel acceptance. `--metrics-only`
  opts into readings alone, including for a `--no-images` collection.
  The viewer's meters describe property checks. Use the CLI for pixels.
- Collect fresh data for runs predating the scope manifest. The checker
  validates the last requested matrix and its React reference, including
  image decoding and snapshot provenance. Increments retain other scenes
  for the viewer. Include React in updates to compare a new commit.
  Explicitly select available collectors if a host is unavailable.
- A failed check leaves expectation files unchanged. `--prune` requires
  actual passing measurements. Wildcards require coverage of the drawn
  themes. Neither `--prune` nor `--baseline` updates screenshot history.

## Layout

```
src/
  components/   the window: the list, the document, the lens
  lib/          the run's shape, how it is loaded, how a verdict is derived
  styles/       the viewer's own ground
scenes.json     the contract — written by `pnpm codegen`, never by hand
scripts/        the run (collect.mjs), the check (check.ts), the fixture generator
tests/          the check's own tests — `pnpm --filter @dazzlabs/dazzui-conformance test`
fixtures/       a made-up run, served when data/ has none
expectations/   what each platform fails today — committed, only shrinks
data/           a real run — gitignored
```

The window is the React example's, put to a different use: the same three
columns, drawn from the kit alone, with `shell.css` only placing things.

## Incremental collection

```sh
pnpm conformance --incremental --platforms react,winui --themes cobalt-light --scenes table/preview
```

`--incremental` updates only the requested platforms, themes and scenes.
`--platforms` selects collectors; `--scenes` accepts story IDs (`table`) or
exact scene IDs (`table/preview`, `button/0`). Both accept comma-separated
lists. Omit `--incremental` for a replacement run. GTK4 is available explicitly
with `--platforms react,gtk4`; its mapping gaps remain outside the default run.

A collector writes into isolation. If any selected collector fails or cannot
produce readings, the previous run stays published. A successful update
replaces the whole selected scene, including specimens that stopped drawing,
while retaining other themes, scenes and platforms. Screenshot URLs follow
their contents, so unchanged images are reused and new images cannot be
confused with browser-cached old captures. `--no-images` clears outdated
screenshots in the updated scope. Each scene records its own collection time
and commit; retained scenes keep their original provenance.

The open viewer notices a published update, reloads changed platforms and
recomputes the differences without losing the selected page or lens. Hover
a scene caption to see when that scene was collected. Verdicts are still
derived from readings, never persisted. Expectations and tolerances are not
changed by collection.

Incremental merging requires the same scale and shared font. If the specimen
contract changes, include every affected scene and retained platform, or make
a full run. Concurrent collections to the same output are rejected to avoid
lost updates. `--out <directory>` chooses a separate run; set
`DAZZUI_CONFORMANCE_DATA=<directory>` when starting the viewer to inspect it.

`pnpm --filter @dazzlabs/dazzui-conformance test:collect` exercises real React
screenshots, scoped updates and capture-failure recovery. It uses the example's
Playwright browser; `DAZZUI_CHROMIUM_EXECUTABLE` can select an installed Chrome.

## Desktop typography

The Typography gallery story uses toolkit-specific APIs. Its dedicated
collector shares the text and row geometry in [typography.json](typography.json)
without changing the portable scene contract or screenshot history.

Run from the workspace root with dependencies installed. The full run uses
macOS, a logged-in desktop, Arial, Chromium (Playwright), Xcode, Flutter with
macOS enabled, Cargo and GTK 4.16+. Native windows can briefly appear.

```sh
pnpm typography:test
pnpm typography:test --platforms html,react,swiftui --out /tmp/typography
pnpm typography:test --platforms flutter --strict-digits
pnpm typography:test --strict-digits
```

Each run prints its fresh output directory. It contains the resolved fixture,
the original two-column sheets, separate `*-default.png` and `*-arial.png`
crops, platform measurements where available, and `results.json`. Use the
same OS version, font collection and display scale for comparisons. SwiftUI
runs design and system sizing separately. Its tests also exercise Arial
at three scales on text and headings. GTK uses the pill count's CSS on
a body label. The Flutter test runs in the macOS
embedder to use its native font collection. The Rust examples draw through
GPUI, NSH and GTK4. The HTML case inherits the body style and uses a table
for tabular digits. React uses its exported Text component.

- Bounds are [left, top, width, height] in logical units relative to each
  sample. The pixel reader compares identical painted lines of Agypqj so
  the common ascent cancels. The expected pitch is 20, with one device
  pixel of rounding tolerance. Empty samples, row collisions, a missing
  colour emoji, broken unit wrapping and out-of-bounds filenames fail.
- The vertical bar after each clock or amount marks the end of the run.
  The pairs are `11:11` / `00:00` and `1,111.11` / `2,408.00`.
  Inspect `shift` and `amountShift` for each column in `results.json`. Any movement
  beyond one device pixel is reported in `differences`. `--strict-digits`
  also fails the command on those differences, including in the Arial
  control. The unmarked clock is measured separately on Flutter and in
  the SwiftUI component tests. A successful collection alone does not
  certify stable digits.
- Flutter draws both clocks with the same `tabularSpan` used in date
  summaries. The macOS system face uses the theme's code stack for
  ASCII digits only. Arial stays in Arial. In `flutter.json`,
  `clock-tabular-0` and `clock-tabular-1` are the unmarked advances.
  The raw `clock-<family>-<kern>` pairs are diagnostic controls.
  The integration test also checks repeated digits 0–9, the pill,
  summary, calendar days and selected times to 0.01 logical pixels.
  `flutter-widgets.png` shows the two pill and summary pairs.
- Chromium records used fonts via CDP and GTK records Pango runs.
  SwiftUI saves a separate Core Text shaping probe. GPUI records the
  families selected before platform shaping. Flutter compares sample
  pixels against named fonts, which may themselves fall back. NSH
  provides a backing-store image only. A requested family alone cannot
  identify the final glyph provider.

WinUI and ArkUI use their own device harnesses. On Windows set
`DAZZUI_SMOKE_SUITES=system-sizing` and run
`pnpm winui3:test`. On the installed HarmonyOS desktop gallery run
`node tools/harmony/gallery-test.mjs --checks font-metrics`.
Both record native geometry and screenshots. Device-specific results are
separate from the macOS matrix.
