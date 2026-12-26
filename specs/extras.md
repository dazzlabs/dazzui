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

Render a read-only CommonMark + GFM document with zero external parser or
highlighter dependencies.

Blocks: ATX headings (`#`–`######`), Setext headings (`===` / `---`), paragraphs
(joining soft-wrapped lines and respecting hard breaks), fenced code blocks
(`` ``` `` and `~~~`, tolerant of unclosed streaming fences, rendered with
`CodeBlock` and copy enabled by default), indented code blocks (4 spaces or
tab), nested blockquotes and GitHub Alerts (`[!NOTE]`, `[!TIP]`,
`[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`), nested unordered, ordered and task
lists (read-only checkboxes), GFM pipe tables (delimiter rows with one or more
dashes per column, column alignment, escaped pipes, horizontal scrolling when
wider than the container, plus pipe-bordered headerless rows for compatibility),
thematic breaks, and GFM footnotes (`[^id]` and `[^id]: ...`).

Inlines: strong, emphasis, combined strong emphasis, strikethrough, single- and
multi-backtick inline code, inline and reference-style links, angle-bracket and
GFM bare URL/email autolinks, inline and reference-style images, backslash
punctuation escapes, common named and numeric HTML entities, and `<br>` line
breaks. Other raw HTML stays plain text.

Security: only `http`, `https` and `mailto` URLs become interactive links
(opening via the host browser/OS or an optional `onOpenLink` callback), and
only `http` and `https` URLs load remote images (falling back to alt text on
failure); other schemes degrade to plain text.

Layout: preserve opt-in `reading` long-form measure (wide code blocks and
tables stay full width), and provide a `compact` density for embedded surfaces
without dropping code copy buttons unless `copyableCode` is disabled.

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
