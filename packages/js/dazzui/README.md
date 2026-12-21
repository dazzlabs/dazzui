# @dazzlabs/dazzui

The React implementation of DazzUI. Every value it draws with is decided
in `ds`, which generates `src/generated/` into this package; those
files are committed, so this package builds and installs on its own with no
dependency on the design system.

## Using it

Import both stylesheets — the token sheet is separate on purpose, because it is
the contract, not an implementation detail:

```ts
import '@dazzlabs/dazzui/style.css'
import '@dazzlabs/dazzui/components.css'
```

```tsx
import { Button, FormField, TextField } from '@dazzlabs/dazzui'

<FormField label="Endpoint">
  <TextField mono defaultValue="https://api.example.com" />
</FormField>
<Button variant="filled">Save</Button>
```

There is no Tailwind here, and no icon set: `Icon` takes any component that
renders an `<svg>`.

## Loading Omarchy on demand

Use `dynamic.css` in place of `style.css` when your bundler supports dynamic
CSS imports. The full `style.css` entry remains available for CSS-only use.

```ts
import '@dazzlabs/dazzui/dynamic.css'
import '@dazzlabs/dazzui/components.css'
import { THEME_FAMILY_META } from '@dazzlabs/dazzui'
import { loadOmarchy } from '@dazzlabs/dazzui/omarchy'

const family = 'omarchy-tokyo-night'
await loadOmarchy(family)
const mode = THEME_FAMILY_META[family].sourceAppearance
document.documentElement.dataset.theme = family + '-' + mode
```

The mobile package exposes its own `dynamic.css` and `omarchy` entries.
The [theme guide](../../../specs/themes.md) covers palette sync and local CSS.

## Building

```bash
pnpm build
```

`dist/` is not committed. `prepare` runs the same build, so installing the
package from git — pnpm, for example, with
`github:dazzlabs/dazzui#<commit>&path:/packages/js/dazzui` — builds it
on install; pnpm runs that script only for a git dependency listed in the
consumer's `allowBuilds`.

After editing a token, regenerate first — from the workspace root, `pnpm
packages` does both in order.

## Conventions

- One `<name>.tsx` / `<name>.css` pair per component, both listed in their
  registries (`src/components/index.ts`, `src/styles/components.css`).
- Variants are `data-*` attributes, so a selector names the axis it varies.
- A value with no token behind it is a missing token: add it to
  `ds` rather than writing a literal into the CSS.
- Never hand-edit `src/generated/`; the next generator run overwrites it.

See [`specs/components.md`](../../../specs/components.md) for the rules on
tinting and the shared control state machine.
