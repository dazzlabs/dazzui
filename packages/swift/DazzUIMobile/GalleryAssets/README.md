# GalleryAssets

Canonical design-system assets owned by `DazzUIMobile` and synced into
self-contained CrossSwift example apps so those examples build offline without
requiring a sibling `dazzui` checkout at build time.

## Contents

- `phosphor-icons.json` — Canonical Phosphor SVG path catalog. Entries that
  match `Sources/DazzUIMobile/Views/Icon/Icon.swift` reference it directly via
  `iconSwift` to avoid duplicating path data; example-only paths are stored
  inline.
- `material-themes.json` — Paired Light/Dark Material 3 role palettes for
  `SwiftComposeGallery`.
- `arkui-themes.json` — Paired Light/Dark HarmonyOS ArkUI role palettes for
  `SwiftArkUIGallery`.
- `SwiftUI/MobileUIGalleryComponents.swift` — Reusable `GalleryIconBadge`,
  `GalleryPillBadge`, and `GallerySurfaceColors` views.
- `SwiftUI/UIKitDemoComponents.swift` — Reusable `GalleryTabPillButton` and
  `SectionCard` views.

## Usage

From `dazzui/packages/swift/DazzUIMobile`:

```bash
# Sync managed sections into a CrossSwift checkout
python3 Scripts/sync-gallery-assets.py --crossswift /path/to/crossswift

# Verify that CrossSwift is up to date (exits non-zero on drift)
python3 Scripts/sync-gallery-assets.py --crossswift /path/to/crossswift --check
```

Only regions delimited by `// BEGIN DAZZUI GALLERY ASSETS ...` and
`// END DAZZUI GALLERY ASSETS ...` markers are updated; app-specific wrappers,
localization, tabs, and adapters remain local to CrossSwift.
