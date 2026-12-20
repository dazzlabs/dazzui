# @dazzlabs/dazzui-html

Zero-JS semantic HTML + CSS stylesheet for DazzUI desktop prototypes, offline reports, technical documentation, native forms, and embedded snippets.

- **Six drawn theme families** (`bright`, `cobalt`, `frost`, `graphite`, `ember`, `nocturne`) in both light and dark modes (12 themes total).
- **Scoped to `[data-dazzui]`**: writes nothing onto `:root`, supports multiple themed islands on one page, and skips host subtrees marked with `[data-dazzui-ignore]`.
- **Standalone Agent Skill**: `skills/dazzui-html/` stays synced with `dist/` on every build.

## Build & Test

Run from the repository root:

```bash
pnpm tokens        # regenerate src/generated/{tokens.css,control.css} from ds
pnpm html:build    # compile dist/ and sync skills/dazzui-html/{assets,references}
pnpm html:test     # verify scoping, 6-theme boundary, manifest, and skill sync
```
