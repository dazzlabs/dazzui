import assert from 'node:assert/strict'
import fs from 'node:fs'
import test from 'node:test'
import postcss from 'postcss'
import YAML from 'yaml'
import {
  color,
  paint,
  fontStack,
  generateCSS,
  TINTS,
  VARIANTS,
  STATES,
} from './gtk4.mjs'
import { expandThemes } from './winui3.mjs'

const snapshots = expandThemes(
  JSON.parse(
    fs.readFileSync(
      new URL(
        '../../packages/csharp/DazzUI/src/DazzUI/Generated/tokens.json',
        import.meta.url
      )
    )
  )
)
const codeFont = YAML.parse(
  fs.readFileSync(
    new URL('../tokens/global/_base.yaml', import.meta.url),
    'utf8'
  )
).base.font.code.$value
const css = fs.readFileSync(
  new URL(
    '../../packages/rust/dazzui-gtk4/src/generated/tokens.css',
    import.meta.url
  ),
  'utf8'
)
const rustThemes = fs.readFileSync(
  new URL(
    '../../packages/rust/dazzui-gtk4/src/generated/themes.rs',
    import.meta.url
  ),
  'utf8'
)
const components = fs.readFileSync(
  new URL(
    '../../packages/rust/dazzui-gtk4/src/components.css',
    import.meta.url
  ),
  'utf8'
)

/** Resolve the GTK CSS variable cascade for (theme, tint, variant). */
function parseGtkCascade(stylesheet) {
  const root = postcss.parse(stylesheet)
  const scope = new Map()
  const themeOverrides = new Map()
  const tintRules = new Map()
  const variantRules = new Map()

  root.walkRules(rule => {
    const decls = []
    rule.walkDecls(d => {
      if (d.prop.startsWith('--')) decls.push([d.prop, d.value])
    })
    for (const sel of rule.selectors) {
      if (sel === '.dz-scope') {
        for (const [k, v] of decls) scope.set(k, v)
      } else if (sel.startsWith('.dz-theme-')) {
        const name = sel.slice('.dz-theme-'.length)
        if (!themeOverrides.has(name)) themeOverrides.set(name, new Map())
        const map = themeOverrides.get(name)
        for (const [k, v] of decls) map.set(k, v)
      } else if (sel.startsWith('.dz-tint-')) {
        const tint = sel.slice('.dz-tint-'.length)
        if (!tintRules.has(tint)) tintRules.set(tint, new Map())
        for (const [k, v] of decls) tintRules.get(tint).set(k, v)
      } else if (sel.startsWith('.dz-variant-')) {
        const variant = sel.slice('.dz-variant-'.length)
        if (!variantRules.has(variant)) variantRules.set(variant, new Map())
        for (const [k, v] of decls) variantRules.get(variant).set(k, v)
      }
    }
  })

  return {
    resolve(theme, prop, { tint, variant } = {}) {
      const merged = new Map(scope)
      for (const [k, v] of themeOverrides.get(theme) ?? []) merged.set(k, v)
      if (tint) for (const [k, v] of tintRules.get(tint) ?? []) merged.set(k, v)
      if (variant)
        for (const [k, v] of variantRules.get(variant) ?? []) merged.set(k, v)
      let current = merged.get(prop)
      for (let i = 0; i < 8 && current; i++) {
        const ref = /^var\((--[a-z0-9-]+)\)$/.exec(current)
        if (!ref) return current
        current = merged.get(ref[1])
      }
      return current
    },
  }
}

const cascade = parseGtkCascade(css)

test('every committed theme resolves the same control recipes and focus glow per tint', () => {
  for (const [name, snapshot] of Object.entries(snapshots)) {
    assert.equal(
      cascade.resolve(name, '--color-surface'),
      color(snapshot['color.surface']),
      name
    )
    for (const tint of TINTS) {
      assert.equal(
        cascade.resolve(name, '--focus-glow', { tint }),
        paint(snapshot, 'focus.glow', tint),
        `${name}/${tint}/focus-glow`
      )
      for (const variant of VARIANTS) {
        for (const part of ['surface', 'content', 'border']) {
          for (const state of STATES) {
            assert.equal(
              cascade.resolve(name, `--control-${part}-${state}`, {
                tint,
                variant,
              }),
              paint(
                snapshot,
                `control.color.${variant}.${part}.${state}`,
                tint
              ),
              `${name}/${tint}/${variant}/${part}/${state}`
            )
          }
        }
      }
    }
  }
})

test('every variable in the GTK sheets has a declaration', () => {
  const sheets = css + components
  const declarations = new Set(
    [...sheets.matchAll(/(--[a-z0-9-]+):/g)].map(m => m[1])
  )
  for (const [, reference] of sheets.matchAll(/var\((--[a-z0-9-]+)\)/g))
    assert.ok(declarations.has(reference), reference)
})

test('translates the web system font generic before the CJK fallback', () => {
  const generated = generateCSS(
    { 'lime-light': snapshots['lime-light'] },
    codeFont
  )
  assert.match(
    generated,
    /--body-medium-font-family: ".AppleSystemUIFont", "SF Pro Text", sans-serif, "PingFang SC"/
  )
  assert.ok(!generated.includes('"system-ui"'))
  assert.match(
    generated,
    /--base-font-code: monospace, "SF Mono", "Menlo", monospace/
  )
})

test('recipe alpha multiplies the source alpha and missing paints fail', () => {
  assert.equal(
    paint({ 'x.color': [128, 1, 2, 3], 'x.alpha': 0.5 }, 'x'),
    'rgba(1, 2, 3, 0.25098)'
  )
  assert.throws(() => paint({}, 'missing'), /Missing GTK paint/)
})

test('symbol fallback follows the primary UI generic and complete CJK stack', () => {
  assert.equal(
    fontStack(['system-ui', 'Noto Sans CJK SC', 'sans-serif']),
    'sans-serif, "Noto Sans CJK SC", monospace, sans-serif'
  )
  assert.equal(
    fontStack(['Custom UI', 'sans-serif']),
    '"Custom UI", sans-serif'
  )
  assert.equal(
    fontStack(['ui-monospace', 'SF Mono', 'monospace']),
    'monospace, "SF Mono", monospace'
  )
})

test('native menu search uses the React primitive search-session duration', () => {
  const source = fs.readFileSync(
    new URL(
      '../../packages/js/dazzui/node_modules/@base-ui/react/internals/constants.mjs',
      import.meta.url
    ),
    'utf8'
  )
  const milliseconds = Number(source.match(/TYPEAHEAD_RESET_MS = (\d+)/)[1])
  for (const theme of Object.values(snapshots))
    assert.deepEqual(theme['menu.typeahead-reset-duration'], {
      value: milliseconds,
      unit: 'ms',
    })
})

test('native slider shadow resolves the shared lift, including flat Omarchy knobs', () => {
  for (const [name, snapshot] of Object.entries(snapshots)) {
    const resolved = cascade.resolve(name, '--slider-thumb-shadow')
    assert.ok(resolved, name)
    const lift = snapshot['slider.thumb.lift']
    if (lift === 0) assert.equal(resolved, 'none', name)
    else assert.notEqual(resolved, 'none', name)
  }
})

test('generated themes.rs exposes O(1) static Rust token lookups without inner attributes', () => {
  assert.match(rustThemes, /pub const THEMES: &\[&str\]/)
  assert.match(
    rustThemes,
    /pub fn lookup_dimension\(theme: &str, name: &str\) -> Option<f64>/
  )
  assert.match(
    rustThemes,
    /pub fn lookup_duration_ms\(theme: &str, name: &str\) -> Option<u64>/
  )
  assert.match(
    rustThemes,
    /pub fn lookup_color\(theme: &str, name: &str\) -> Option<\[f32; 4\]>/
  )
  assert.match(
    rustThemes,
    /pub fn lookup_number\(theme: &str, name: &str\) -> Option<f64>/
  )
  assert.match(rustThemes, /pub fn lookup_easing\(/)
  assert.doesNotMatch(rustThemes, /#!\[/)
})
