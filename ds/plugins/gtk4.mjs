import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { paintBytes } from '../scripts/tints.mjs'
import { resolveThemes } from './resolve.mjs'
import { applyMinimalSnapshot, resolveMinimalOverrides } from './variants.mjs'

export const TINTS = [
  'primary',
  'neutral',
  'info',
  'success',
  'warning',
  'danger',
]
export const VARIANTS = [
  'filled',
  'tinted',
  'outlined',
  'normal',
  'recessed',
  'plain',
]
export const STATES = ['normal', 'hovered', 'pressed', 'disabled']
const PARTS = ['surface', 'content', 'border']
const BASE = 'lime-light'

export const fontStack = families => {
  const stack = families.map(family =>
    family === '-apple-system'
      ? JSON.stringify('.AppleSystemUIFont')
      : family === 'system-ui' || family === 'sans-serif'
        ? 'sans-serif'
        : family === 'ui-monospace' || family === 'monospace'
          ? 'monospace'
          : JSON.stringify(family)
  )
  // Exhaust the authored UI and CJK faces before last-resort symbol fonts.
  // Pango otherwise chooses a wide proportional return arrow where Chromium
  // chooses a monospaced one. Keep the primary sans generic ahead of this.
  if (
    stack.at(-1) === 'sans-serif' &&
    stack.slice(0, -1).includes('sans-serif') &&
    !stack.includes('monospace')
  )
    stack.splice(-1, 0, 'monospace')
  return stack.join(', ')
}

const cssKey = id =>
  id
    .replace(/([a-z])([A-Z])/g, '$1-$2')
    .replaceAll('.', '-')
    .toLowerCase()

const px = d => {
  if (d.unit === 'px') return d.value
  if (d.unit === 'rem') return d.value * 16
  throw new Error(`Unsupported GTK dimension: ${JSON.stringify(d)}`)
}

export const color = ([a, r, g, b], alpha = 1) =>
  `rgba(${r}, ${g}, ${b}, ${Math.round((a / 255) * alpha * 1e6) / 1e6})`

const rgbaFloats = ([a, r, g, b], alpha = 1) => [
  r / 255,
  g / 255,
  b / 255,
  Math.round((a / 255) * alpha * 1e6) / 1e6,
]

/** Resolve the authored recipe, including literal colours and baked alpha. */
export function paint(snapshot, id, tint = 'primary') {
  const value = paintBytes(snapshot, id, tint)
  if (!value) throw new Error(`Missing GTK paint: ${id} / ${tint}`)
  return color(value, snapshot[`${id}.alpha`] ?? 1)
}

function paintRgba(snapshot, id, tint = 'primary') {
  const value = paintBytes(snapshot, id, tint)
  if (!value) throw new Error(`Missing GTK paint: ${id} / ${tint}`)
  return rgbaFloats(value, snapshot[`${id}.alpha`] ?? 1)
}

function values(snapshot, dark = false) {
  const result = new Map()
  for (const [id, value] of Object.entries(snapshot)) {
    if (
      id.startsWith('control.color.') ||
      /^(focus\.(ring|glow)|dialog\.scrim)\./.test(id)
    )
      continue
    const key = cssKey(id)
    if (value?.unit)
      result.set(
        key,
        `${value.unit === 'ms' ? value.value : px(value)}${value.unit === 'ms' ? 'ms' : 'px'}`
      )
    else if (value?.fontFamily) {
      result.set(`${key}-font-family`, fontStack(value.fontFamily))
      result.set(`${key}-font-size`, `${px(value.fontSize)}px`)
      result.set(`${key}-font-weight`, String(value.fontWeight))
      result.set(`${key}-line-height`, `${px(value.lineHeight)}px`)
    } else if (typeof value === 'number') result.set(key, String(value))
    else if (Array.isArray(value) && value[0]?.offsetX) {
      result.set(
        key,
        value
          .map(
            s =>
              `${s.inset ? 'inset ' : ''}${px(s.offsetX)}px ${px(s.offsetY)}px ${px(s.blur)}px ${px(s.spread)}px ${color(s.color)}`
          )
          .join(', ')
      )
    } else if (id.startsWith('motion.') && id.endsWith('easing'))
      result.set(key, `cubic-bezier(${value.join(', ')})`)
    else if (
      Array.isArray(value) &&
      value.length > 0 &&
      value.every(v => typeof v === 'string')
    )
      result.set(key, fontStack(value))
    else if (
      Array.isArray(value) &&
      value.length === 4 &&
      value.every(v => typeof v === 'number')
    )
      result.set(key, color(value))
    else throw new Error(`Unsupported GTK token: ${id}`)
  }
  if (!result.has('color-field-label'))
    result.set('color-field-label', color(snapshot['color.content-subtle']))
  if (!result.has('color-field-error'))
    result.set(
      'color-field-error',
      color(snapshot[dark ? 'color.danger.300' : 'color.danger.700'])
    )
  // GTK has no ::after layer on the native thumb. Resolve the shared lift
  // into its shadow colour; the authored themes currently choose 0 or 1.
  const lift = snapshot['slider.thumb.lift']
  result.set(
    'slider-thumb-shadow',
    lift === 0
      ? 'none'
      : snapshot['shadow.xs']
          .map(
            s =>
              `${s.inset ? 'inset ' : ''}${px(s.offsetX)}px ${px(s.offsetY)}px ${px(s.blur)}px ${px(s.spread)}px ${color(s.color, lift)}`
          )
          .join(', ')
  )
  for (const id of ['focus.ring', 'dialog.scrim'])
    result.set(cssKey(id), paint(snapshot, id))
  for (const tint of TINTS) {
    result.set(`focus-glow-${tint}`, paint(snapshot, 'focus.glow', tint))
  }
  result.set('focus-glow', 'var(--focus-glow-primary)')
  for (const tint of TINTS) {
    for (const variant of VARIANTS) {
      for (const part of PARTS) {
        for (const state of STATES) {
          result.set(
            `recipe-${tint}-${variant}-${part}-${state}`,
            paint(snapshot, `control.color.${variant}.${part}.${state}`, tint)
          )
        }
      }
    }
  }
  return result
}

const GTK4_ROOT = fileURLToPath(
  new URL('../../packages/rust/dazzui-gtk4', import.meta.url)
)

/** Collect CSS custom property names directly referenced in GTK4 sources. */
function scanReferencedCssVars(rootDir = GTK4_ROOT) {
  if (!fs.existsSync(rootDir)) return null
  const refs = new Set()
  const walk = dir => {
    if (!fs.existsSync(dir)) return
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name)
      if (entry.isDirectory()) {
        if (entry.name === 'generated' || entry.name === 'target') continue
        walk(full)
      } else if (entry.name.endsWith('.css')) {
        const text = fs.readFileSync(full, 'utf8')
        for (const match of text.matchAll(/var\(--([a-z0-9-]+)\)/g)) {
          refs.add(match[1])
        }
      }
    }
  }
  walk(path.join(rootDir, 'src'))
  walk(path.join(rootDir, 'example'))
  return refs
}

export function generateCSS(themes, codeFontFamily, options = {}) {
  const isMinimalObj =
    options &&
    typeof options === 'object' &&
    ('light' in options || 'dark' in options)
  const referencedVars = isMinimalObj
    ? scanReferencedCssVars()
    : options?.referencedVars !== undefined
      ? options.referencedVars
      : scanReferencedCssVars()
  const minimalOverrides = isMinimalObj
    ? options
    : (options?.minimalOverrides ?? null)
  const themeNames = Object.keys(themes)
  const baseName = BASE in themes ? BASE : themeNames[0]
  const resolved = new Map(
    themeNames.map(theme => [
      theme,
      values(themes[theme], theme.endsWith('-dark')),
    ])
  )

  // Identify recipe cells whose resolved value is identical across all 6 tints
  // in every theme (e.g. disabled, normal, recessed, transparent borders).
  // Emitting those once as `--recipe-<v>-<p>-<s>` instead of 6× per tint
  // eliminates hundreds of redundant declarations without changing any colour.
  const invariantRecipes = new Set()
  for (const variant of VARIANTS) {
    for (const part of PARTS) {
      for (const state of STATES) {
        const suffix = `${variant}-${part}-${state}`
        const directTintRef = TINTS.some(
          tint => referencedVars?.has(`recipe-${tint}-${suffix}`) ?? false
        )
        if (directTintRef) continue
        const allSame = [...resolved.values()].every(map => {
          const first = map.get(`recipe-${TINTS[0]}-${suffix}`)
          return TINTS.every(
            tint => map.get(`recipe-${tint}-${suffix}`) === first
          )
        })
        if (allSame) invariantRecipes.add(suffix)
      }
    }
  }

  for (const map of resolved.values()) {
    for (const suffix of invariantRecipes) {
      const shared = map.get(`recipe-${TINTS[0]}-${suffix}`)
      map.set(`recipe-${suffix}`, shared)
      for (const tint of TINTS) map.delete(`recipe-${tint}-${suffix}`)
    }
  }

  // Build utility blocks first so we can compute exact transitive CSS var usage.
  const utilityBlocks = []
  const varDeps = new Map()
  const addDep = (lhs, rhs) => {
    let set = varDeps.get(lhs)
    if (!set) {
      set = new Set()
      varDeps.set(lhs, set)
    }
    set.add(rhs)
  }

  // Compute which utility vars are actually reachable when pruning is active.
  const directNeeded = referencedVars ? new Set(referencedVars) : null
  if (directNeeded) {
    // Utility classes (.dz-type-*, .dz-gap-*) are attached dynamically by Rust.
    for (const [id, value] of Object.entries(themes[baseName])) {
      if (id.startsWith('spacing.') && value?.unit) directNeeded.add(cssKey(id))
      if (value?.fontFamily) {
        const k = cssKey(id)
        directNeeded.add(`${k}-font-family`)
        directNeeded.add(`${k}-font-size`)
        directNeeded.add(`${k}-font-weight`)
        directNeeded.add(`${k}-line-height`)
      }
    }
    // Keep core semantic anchors and slider shadow always available.
    for (const k of ['color-surface', 'slider-thumb-shadow', 'focus-glow'])
      directNeeded.add(k)
  }

  const sizeBindings = size => ({
    size: `control-${size}-size`,
    gap: `control-${size}-gap`,
    'icon-size': `control-${size}-icon-size`,
    radius: `control-${size}-radius`,
    'padding-block': `control-${size}-padding-block`,
    'padding-inline': `control-${size}-padding-inline`,
    'font-family': `control-${size}-content-font-family`,
    'font-size': `control-${size}-content-font-size`,
    'font-weight': `control-${size}-content-font-weight`,
    'line-height': `control-${size}-content-line-height`,
  })

  // Record dependency edges across utility rules before emitting them.
  for (const tint of TINTS) {
    addDep('focus-glow', `focus-glow-${tint}`)
    for (const s of [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950]) {
      addDep(`tint-${s}`, `color-${tint}-${s}`)
    }
    for (const v of VARIANTS) {
      for (const p of PARTS) {
        for (const s of STATES) {
          const suffix = `${v}-${p}-${s}`
          if (!invariantRecipes.has(suffix))
            addDep(`recipe-${suffix}`, `recipe-${tint}-${suffix}`)
        }
      }
    }
  }
  for (const v of VARIANTS) {
    for (const p of PARTS) {
      for (const s of STATES) {
        addDep(`control-${p}-${s}`, `recipe-${v}-${p}-${s}`)
      }
    }
  }
  for (const size of ['small', 'medium', 'large']) {
    for (const [bound, source] of Object.entries(sizeBindings(size))) {
      addDep(`control-${bound}`, source)
    }
  }

  const neededVars = directNeeded ? new Set(directNeeded) : null
  if (neededVars) {
    for (const key of neededVars) {
      for (const dep of varDeps.get(key) ?? []) {
        neededVars.add(dep)
      }
    }
  }
  const keepVar = key => !neededVars || neededVars.has(key)

  const baseEntries = resolved.get(baseName)
  const scopeDecls = [
    ...(keepVar('base-font-code')
      ? [`  --base-font-code: ${fontStack(codeFontFamily)};`]
      : []),
    ...[...baseEntries]
      .filter(([key]) => keepVar(key))
      .map(([key, value]) => `  --${key}: ${value};`),
  ]

  // Group identical `(key, value)` overrides across themes that differ from base.
  // Because `.dz-scope` sets every kept base var first with specificity (0,1,0),
  // any nested `.dz-scope.dz-theme-*` resets outer theme vars back to base and
  // then applies only the grouped rules listing its own `.dz-theme-<name>`.
  const overrideBuckets = new Map()
  for (const key of baseEntries.keys()) {
    if (!keepVar(key)) continue
    const baseVal = baseEntries.get(key)
    const byValue = new Map()
    for (const theme of themeNames) {
      const value = resolved.get(theme).get(key)
      if (value === baseVal) continue
      let list = byValue.get(value)
      if (!list) {
        list = []
        byValue.set(value, list)
      }
      list.push(theme)
    }
    for (const [value, matchingThemes] of byValue) {
      const selectorKey = matchingThemes.join(',')
      let decls = overrideBuckets.get(selectorKey)
      if (!decls) {
        decls = []
        overrideBuckets.set(selectorKey, decls)
      }
      decls.push(`  --${key}: ${value};`)
    }
  }

  for (const tint of TINTS) {
    const lines = [
      `  --focus-glow: var(--focus-glow-${tint});`,
      ...[50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950]
        .filter(s => keepVar(`tint-${s}`))
        .map(s => `  --tint-${s}: var(--color-${tint}-${s});`),
      ...VARIANTS.flatMap(v =>
        PARTS.flatMap(p =>
          STATES.filter(s => {
            const suffix = `${v}-${p}-${s}`
            return !invariantRecipes.has(suffix) && keepVar(`recipe-${suffix}`)
          }).map(
            s =>
              `  --recipe-${v}-${p}-${s}: var(--recipe-${tint}-${v}-${p}-${s});`
          )
        )
      ),
    ]
    utilityBlocks.push(`.dz-tint-${tint} {\n${lines.join('\n')}\n}`)
  }

  for (const variant of VARIANTS) {
    const lines = PARTS.flatMap(p =>
      STATES.filter(s => keepVar(`control-${p}-${s}`)).map(
        s => `  --control-${p}-${s}: var(--recipe-${variant}-${p}-${s});`
      )
    )
    if (lines.length > 0) {
      utilityBlocks.push(`.dz-variant-${variant} {\n${lines.join('\n')}\n}`)
    }
  }

  for (const size of ['small', 'medium', 'large']) {
    const lines = Object.entries(sizeBindings(size))
      .filter(([bound]) => keepVar(`control-${bound}`))
      .map(([bound, source]) => `  --control-${bound}: var(--${source});`)
    if (lines.length > 0) {
      utilityBlocks.push(`.dz-size-${size} {\n${lines.join('\n')}\n}`)
    }
  }

  for (const [id, value] of Object.entries(themes[baseName])) {
    if (id.startsWith('spacing.') && value?.unit)
      utilityBlocks.push(
        `.dz-gap-${cssKey(id.slice(8))} { border-spacing: var(--${cssKey(id)}); }`
      )
    if (value?.fontFamily)
      utilityBlocks.push(
        `.dz-type-${cssKey(id)} { font-family: var(--${cssKey(id)}-font-family); font-size: var(--${cssKey(id)}-font-size); font-weight: var(--${cssKey(id)}-font-weight); line-height: var(--${cssKey(id)}-line-height); }`
      )
  }

  const blocks = [
    '/* Generated by ds/plugins/gtk4.mjs. Do not edit. */',
    `.dz-scope {\n${scopeDecls.join('\n')}\n}`,
  ]
  for (const [selectorKey, decls] of overrideBuckets) {
    const selectors = selectorKey
      .split(',')
      .map(theme => `.dz-theme-${theme}`)
      .join(', ')
    blocks.push(`${selectors} {\n${decls.join('\n')}\n}`)
  }
  if (
    minimalOverrides &&
    Object.keys(minimalOverrides.light).length > 0 &&
    Object.keys(minimalOverrides.dark).length > 0
  ) {
    for (const [half, sampleName] of [
      ['light', 'cobalt-light'],
      ['dark', 'cobalt-dark'],
    ]) {
      const sample = themes[sampleName] ?? Object.values(themes)[0]
      if (!sample) continue
      const dark = half === 'dark'
      const patch = minimalOverrides[half]
      const minimalSnapshot = applyMinimalSnapshot(
        sample,
        dark,
        minimalOverrides
      )
      const minimalEntries = values(minimalSnapshot, dark)
      for (const suffix of invariantRecipes) {
        const shared = minimalEntries.get(`recipe-${TINTS[0]}-${suffix}`)
        minimalEntries.set(`recipe-${suffix}`, shared)
        for (const tint of TINTS)
          minimalEntries.delete(`recipe-${tint}-${suffix}`)
      }
      const keys = new Set()
      for (const id of Object.keys(patch)) {
        if (id.startsWith('control.color.')) {
          const match =
            /^control\.color\.([^.]+)\.([^.]+)\.([^.]+)\.color$/.exec(id)
          if (match) {
            const [, variant, part, state] = match
            const suffix = `${variant}-${part}-${state}`
            if (invariantRecipes.has(suffix)) {
              keys.add(`recipe-${suffix}`)
            } else {
              for (const tint of TINTS) {
                keys.add(`recipe-${tint}-${suffix}`)
              }
            }
          }
        } else if (id === 'dialog.scrim.color') {
          keys.add('dialog-scrim')
        } else {
          keys.add(cssKey(id))
        }
      }
      if (dark && patch['color.surface']) {
        for (const tint of TINTS.slice(1)) {
          for (const state of ['normal', 'hovered', 'pressed']) {
            keys.add(`recipe-${tint}-filled-content-${state}`)
          }
        }
      }
      const declarations = [...minimalEntries].filter(
        ([k]) => keys.has(k) && keepVar(k)
      )
      blocks.push(
        `.dz-scope.dz-theme-variant-minimal-${half} {\n${declarations.map(([k, v]) => `  --${k}: ${v};`).join('\n')}\n}`
      )
    }
  }
  blocks.push(...utilityBlocks)

  return `${blocks.join('\n\n')}\n`
}

const rustFloat = value => {
  const rounded = Math.round(value * 1e6) / 1e6
  const text = String(rounded)
  return text.includes('.') || text.includes('e') ? text : `${text}.0`
}

function extractRustMaps(snapshot, dark = false) {
  const dimensions = new Map()
  const durations = new Map()
  const colors = new Map()
  const numbers = new Map()
  let easing = [0.2, 0, 0, 1]

  for (const [id, value] of Object.entries(snapshot)) {
    if (
      id.startsWith('control.color.') ||
      /^(focus\.(ring|glow)|dialog\.scrim)\./.test(id)
    )
      continue
    const key = cssKey(id)
    if (value?.unit === 'ms') {
      durations.set(key, Math.round(value.value))
    } else if (value?.unit === 'px' || value?.unit === 'rem') {
      dimensions.set(key, px(value))
    } else if (value?.fontFamily) {
      dimensions.set(`${key}-font-size`, px(value.fontSize))
      dimensions.set(`${key}-line-height`, px(value.lineHeight))
      numbers.set(`${key}-font-weight`, value.fontWeight)
    } else if (typeof value === 'number') {
      numbers.set(key, value)
    } else if (id === 'motion.easing') {
      easing = value
    } else if (
      Array.isArray(value) &&
      value.length === 4 &&
      value.every(v => typeof v === 'number')
    ) {
      colors.set(key, rgbaFloats(value))
    }
  }

  if (!colors.has('color-field-label') && snapshot['color.content-subtle']) {
    colors.set(
      'color-field-label',
      rgbaFloats(snapshot['color.content-subtle'])
    )
  }
  if (!colors.has('color-field-error')) {
    const err = snapshot[dark ? 'color.danger.300' : 'color.danger.700']
    if (err) colors.set('color-field-error', rgbaFloats(err))
  }
  for (const id of ['focus.ring', 'focus.glow', 'dialog.scrim']) {
    if (snapshot[`${id}.shade`] !== undefined || snapshot[`${id}.color`]) {
      colors.set(cssKey(id), paintRgba(snapshot, id))
    }
  }
  if (
    snapshot['focus.glow.shade'] !== undefined ||
    snapshot['focus.glow.color']
  ) {
    for (const tint of TINTS) {
      colors.set(`focus-glow-${tint}`, paintRgba(snapshot, 'focus.glow', tint))
    }
  }

  return { dimensions, durations, colors, numbers, easing }
}

/**
 * Emit a compact, O(1) Rust lookup function backed by `base_<fn>` plus
 * grouped `match theme` diff arms.
 */
function emitLookupFn(
  fnName,
  retType,
  themeMaps,
  formatVal,
  eqVal = (a, b) => a === b
) {
  const names = [...themeMaps.keys()]
  const baseName = BASE in Object.fromEntries(themeMaps) ? BASE : names[0]
  const base = themeMaps.get(baseName)
  const baseArms = [...base]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(
      ([key, val]) =>
        `        ${JSON.stringify(key)} => Some(${formatVal(val)}),`
    )

  // Group themes that have the exact same diff map over base.
  const diffGroups = new Map()
  for (const name of names) {
    const map = themeMaps.get(name)
    const diffs = []
    for (const [key, val] of [...map].sort(([a], [b]) => a.localeCompare(b))) {
      if (!base.has(key) || !eqVal(val, base.get(key))) {
        diffs.push([key, formatVal(val)])
      }
    }
    if (diffs.length === 0) continue
    const sig = JSON.stringify(diffs)
    let group = diffGroups.get(sig)
    if (!group) {
      group = { themes: [], diffs }
      diffGroups.set(sig, group)
    }
    group.themes.push(name)
  }

  const lines = [
    `#[allow(clippy::all)]`,
    `fn base_${fnName}(name: &str) -> Option<${retType}> {`,
    '    match name {',
    ...baseArms,
    '        _ => None,',
    '    }',
    '}',
    '',
    `#[allow(clippy::all)]`,
    `pub fn lookup_${fnName}(theme: &str, name: &str) -> Option<${retType}> {`,
  ]
  if (diffGroups.size === 0) {
    lines.push(
      '    if THEMES.contains(&theme) {',
      `        base_${fnName}(name)`,
      '    } else {',
      '        None',
      '    }',
      '}'
    )
  } else {
    lines.push('    match theme {')
    for (const { themes, diffs } of diffGroups.values()) {
      const pat = themes.map(t => JSON.stringify(t)).join(' | ')
      lines.push(
        `        ${pat} => match name {`,
        ...diffs.map(
          ([k, v]) => `            ${JSON.stringify(k)} => Some(${v}),`
        ),
        `            _ => base_${fnName}(name),`,
        '        },'
      )
    }
    lines.push(
      `        t if THEMES.contains(&t) => base_${fnName}(name),`,
      '        _ => None,',
      '    }',
      '}'
    )
  }
  return lines.join('\n')
}

export function generateRust(themes, minimalOverrides = null) {
  const names = Object.keys(themes)
  const extracted = new Map(
    names.map(name => [
      name,
      extractRustMaps(themes[name], name.endsWith('-dark')),
    ])
  )
  const pick = field => new Map(names.map(n => [n, extracted.get(n)[field]]))
  const eqRgba = (a, b) =>
    a[0] === b[0] && a[1] === b[1] && a[2] === b[2] && a[3] === b[3]
  const fmtRgba = ([r, g, b, a]) =>
    `[${rustFloat(r)}, ${rustFloat(g)}, ${rustFloat(b)}, ${rustFloat(a)}]`

  const minimalArms = half => {
    const patch = minimalOverrides?.[half]
    if (!patch || Object.keys(patch).length === 0) return []
    const dark = half === 'dark'
    const sample =
      themes[dark ? 'cobalt-dark' : 'cobalt-light'] ?? Object.values(themes)[0]
    if (!sample) return []
    const after = extractRustMaps(
      applyMinimalSnapshot(sample, dark, minimalOverrides),
      dark
    ).colors
    const keys = new Set()
    for (const id of Object.keys(patch)) {
      if (id.startsWith('control.color.')) continue
      keys.add(id === 'dialog.scrim.color' ? 'dialog-scrim' : cssKey(id))
    }
    return [...keys]
      .filter(k => after.has(k))
      .sort()
      .map(
        k =>
          `            ${JSON.stringify(k)} => Some(${fmtRgba(after.get(k))}),`
      )
  }
  const minimalDarkArms = minimalArms('dark')
  const minimalLightArms = minimalArms('light')
  const minimalColorFn = [
    '#[allow(clippy::all)]',
    'pub fn lookup_minimal_color(dark: bool, name: &str) -> Option<[f32; 4]> {',
    '    if dark {',
    '        match name {',
    ...minimalDarkArms,
    '            _ => None,',
    '        }',
    '    } else {',
    '        match name {',
    ...minimalLightArms,
    '            _ => None,',
    '        }',
    '    }',
    '}',
  ].join('\n')

  const baseName = BASE in themes ? BASE : names[0]
  const baseEasing = extracted.get(baseName).easing
  const easingDiffs = new Map()
  for (const name of names) {
    const e = extracted.get(name).easing
    if (e.some((v, i) => v !== baseEasing[i])) {
      const key = JSON.stringify(e)
      if (!easingDiffs.has(key)) easingDiffs.set(key, { themes: [], easing: e })
      easingDiffs.get(key).themes.push(name)
    }
  }
  const fmtEasing = e => `[${e.map(rustFloat).join(', ')}]`
  const easingFn =
    easingDiffs.size === 0
      ? `pub fn lookup_easing(_theme: &str) -> [f64; 4] {\n    ${fmtEasing(baseEasing)}\n}`
      : [
          'pub fn lookup_easing(theme: &str) -> [f64; 4] {',
          '    match theme {',
          ...[...easingDiffs.values()].map(
            ({ themes: ts, easing }) =>
              `        ${ts.map(t => JSON.stringify(t)).join(' | ')} => ${fmtEasing(easing)},`
          ),
          `        _ => ${fmtEasing(baseEasing)},`,
          '    }',
          '}',
        ].join('\n')

  return [
    '// Generated by ds/plugins/gtk4.mjs. Do not edit.',
    '',
    'pub const THEMES: &[&str] = &[',
    ...names.map(n => `    ${JSON.stringify(n)},`),
    '];',
    '',
    emitLookupFn('dimension', 'f64', pick('dimensions'), rustFloat),
    '',
    emitLookupFn('duration_ms', 'u64', pick('durations'), v => String(v)),
    '',
    emitLookupFn('color', '[f32; 4]', pick('colors'), fmtRgba, eqRgba),
    '',
    minimalColorFn,
    '',
    emitLookupFn('number', 'f64', pick('numbers'), rustFloat),
    '',
    easingFn,
    '',
  ].join('\n')
}

export default function gtk4Plugin({ modeSelectors = [] } = {}) {
  return {
    name: '@dazzlabs/dazzui-ds-plugin-gtk4',
    build({ tokens, outputFile }) {
      const themes = resolveThemes(tokens, modeSelectors)
      const minimalOverrides = resolveMinimalOverrides(tokens)
      outputFile(
        'gtk4/tokens.css',
        generateCSS(
          themes,
          (tokens['font.code'] ?? tokens['base.font.code']).$value,
          { minimalOverrides }
        )
      )
      outputFile('gtk4/themes.rs', generateRust(themes, minimalOverrides))
    },
  }
}
