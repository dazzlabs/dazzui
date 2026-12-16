# DockArea RFC · v1

## Distribution

The optional React entry `@dazzlabs/dazzui/dock` uses the usual theme and
component sheets plus `@dazzlabs/dazzui/dock.css`. SwiftPM clients link
`DazzUIDock`. Importing the core alone never registers this workspace.
The prototype has its own example and tests outside portable conformance.

## Storage

A host owns the layout and a registry of DockPanel values. Each stable panel
ID resolves to a title and live content. Save document state separately by ID
because moving a tab may remount its view. The optional terminal occupies a
fixed bottom slot outside the document tree. Store only layout data.

```json
{
  "version": 1,
  "root": {
    "axis": "horizontal",
    "percent": 50,
    "first": { "tabs": ["index", "readme"], "active": "index" },
    "second": { "tabs": ["app"], "active": "app" }
  },
  "bottomOpen": true,
  "bottomPercent": 30
}
```

A SplitNode divides the run between two children. Horizontal places the first
child at the left, vertical at the top. Percent is the first child's share
of available space after the seam. bottomPercent measures the lower panel.
Both accept 15 through 85. A TabGroupNode holds ordered string IDs, with
active naming one member. Each registered document occurs exactly once.

Encode with JSON.stringify or JSONEncoder. Validate with restoreDock or
DockLayout.restore before replacing the current layout. Reject unknown
versions, incomplete or duplicate IDs, stale selections, invalid shares and
trees deeper than 32 edges. Keep the last good layout on failure. Change
the workspace key (SwiftUI .id) on restore so Splitter takes the restored
sizes. Persist on the host's own schedule, outside pointer handling.

## Interactions

Select a tab, then drag its strip. Only the originating DockArea can receive
the drop. Normalize coordinates inside the target group. If the distance
to the nearest edge is below 0.25, split there with equal initial shares.
Resolve ties left, right, top, bottom. Otherwise append to the target group
and select the moved tab. Removing the last tab promotes the sibling.
Dropping a lone tab on itself leaves the tree unchanged. The move menu
also offers the four directions and merge. The terminal toggle preserves
the previous height. Independent sidebar rails and floating windows are
future work.

## Portability assessment

Flutter could decode the same tagged-by-shape tree with sealed classes and
map DragTarget offsets into local coordinates. GPUI could use an untagged
serde enum, pane entities keyed by document ID and drag listeners on groups.
Both ports should share the JSON above and test removal of a single-tab
group before adapting their splitters. No additional binding is required
for the React and SwiftUI prototype.
