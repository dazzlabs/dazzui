# Optional content and data views

## Delivery

Ship the React entry `@dazzlabs/dazzui/extras` and its separate
`@dazzlabs/dazzui/extras.css` stylesheet in the existing package. Load the
theme and core component CSS first. SwiftPM clients select `DazzUIExtras`.
These entry points use the package version and the host theme. No parser,
syntax grammar, chart dependency or global token is added to core.

React source lives in `src/extras.tsx` and `src/extras.css`. The Swift target
lives in `Sources/DazzUIExtras`. The flat extras story opts out of portable
generation. Run `node --test packages/js/dazzui/example/scripts/extras.test.mjs`
after building the React package. Review light and dark renders separately
from the core conformance suite.

## Markdown

`Markdown` is now a first-class core component in `@dazzlabs/dazzui` and
`DazzUI` (see `specs/components.md`). `@dazzlabs/dazzui/extras` re-exports
`Markdown` for compatibility, while its styles ship with `components.css`.

## DiffViewer

The host supplies aligned old and new text lines. A missing side denotes an
insertion or deletion. An empty string is a real line. Number each side from
one, counting only present lines. Unified mode draws a replacement as a
deletion followed by an insertion. Split mode keeps matched rows aligned.
Use the danger and success ramps and explicit minus and plus signs. Preserve
whitespace. Calculating a diff and collapsing large files belong to the host.

## Timeline

The caller orders events and formats their timestamps. Draw one vertical
sequence with tabular time, a title and a neutral, success or danger marker.
Connect consecutive markers only. Convey the outcome in the title as well
as the marker.

## Stat and Sparkline

Show a label, a host-formatted value with tabular digits and the signed
percentage as direction and magnitude. Zero omits the arrow. Positive trends
use success and negative trends danger. Supply samples oldest first.
Distribute finite samples evenly, scaling their minimum and maximum to the
plot height. A single point or constant series draws a centered line.
Omit the plot when the series is empty. Expose the data to assistive tools.
