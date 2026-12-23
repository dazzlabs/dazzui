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
const name = id =>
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

/** Resolve the authored recipe, including literal colours and baked alpha. */
export function paint(snapshot, id, tint = 'primary') {
  const value = paintBytes(snapshot, id, tint)
  if (!value) throw new Error(`Missing GTK paint: ${id} / ${tint}`)
  return color(value, snapshot[`${id}.alpha`] ?? 1)
}

function values(snapshot) {
  const result = new Map()
  for (const [id, value] of Object.entries(snapshot)) {
    if (
      id.startsWith('control.color.') ||
      /^(focus\.(ring|glow)|dialog\.scrim)\./.test(id)
    )
      continue
    const key = name(id)
    if (value?.unit)
      result.set(
        key,
        `${value.unit === 'ms' ? value.value : px(value)}${value.unit === 'ms' ? 'ms' : 'px'}`
      )
    else if (value?.fontFamily) {
      result.set(
        `${key}-font-family`,
        // Translate browser generics into Pango's native names. In particular,
        // CoreText knows .AppleSystemUIFont rather than -apple-system; Linux
        // resolves sans-serif through its font map before the CJK fallbacks.
        fontStack(value.fontFamily)
      )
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
  if (!snapshot['control.color.tints']) {
    result.set('color-field-label', color(snapshot['color.content-subtle']))
    result.set('color-field-error', color(snapshot['color.danger.700']))
  }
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
  for (const id of ['focus.ring', 'focus.glow', 'dialog.scrim'])
    result.set(name(id), paint(snapshot, id))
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

export function generateCSS(themes, codeFontFamily, minimalOverrides = null) {
  const blocks = [
    '/* Generated by ds/plugins/gtk4.mjs. Do not edit. */',
    `.dz-scope { --base-font-code: ${fontStack(codeFontFamily)}; }`,
  ]
  for (const [theme, snapshot] of Object.entries(themes)) {
    const entries = values(snapshot)
    // The base is inherited by every scope; a nested theme resets all base
    // values before its overrides so it cannot inherit the outer palette.
    blocks.push(
      `.dz-theme-${theme} {\n${[...entries].map(([k, v]) => `  --${k}: ${v};`).join('\n')}\n}`
    )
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
      const minimalEntries = values(minimalSnapshot)
      const keys = new Set()
      for (const id of Object.keys(patch)) {
        if (id.startsWith('control.color.')) {
          const match =
            /^control\.color\.([^.]+)\.([^.]+)\.([^.]+)\.color$/.exec(id)
          if (match) {
            const [, variant, part, state] = match
            for (const tint of TINTS) {
              keys.add(`recipe-${tint}-${variant}-${part}-${state}`)
            }
          }
        } else if (id === 'dialog.scrim.color') {
          keys.add('dialog-scrim')
        } else {
          keys.add(name(id))
        }
      }
      if (dark && patch['color.surface']) {
        for (const tint of TINTS.slice(1)) {
          for (const state of ['normal', 'hovered', 'pressed']) {
            keys.add(`recipe-${tint}-filled-content-${state}`)
          }
        }
      }
      const declarations = [...minimalEntries].filter(([k]) => keys.has(k))
      blocks.push(
        `.dz-scope.dz-theme-variant-minimal-${half} {\n${declarations.map(([k, v]) => `  --${k}: ${v};`).join('\n')}\n}`
      )
    }
  }
  for (const tint of TINTS) {
    blocks.push(
      `.dz-tint-${tint} {\n${[50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950].map(s => `  --tint-${s}: var(--color-${tint}-${s});`).join('\n')}\n${VARIANTS.flatMap(v => PARTS.flatMap(p => STATES.map(s => `  --recipe-${v}-${p}-${s}: var(--recipe-${tint}-${v}-${p}-${s});`))).join('\n')}\n}`
    )
  }
  for (const variant of VARIANTS) {
    blocks.push(
      `.dz-variant-${variant} {\n${PARTS.flatMap(p => STATES.map(s => `  --control-${p}-${s}: var(--recipe-${variant}-${p}-${s});`)).join('\n')}\n}`
    )
  }
  for (const size of ['small', 'medium', 'large']) {
    const bindings = {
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
    }
    blocks.push(
      `.dz-size-${size} {\n${Object.entries(bindings)
        .map(([bound, source]) => `  --control-${bound}: var(--${source});`)
        .join('\n')}\n}`
    )
  }
  for (const [id, value] of Object.entries(themes['lime-light'])) {
    if (id.startsWith('spacing.') && value?.unit)
      blocks.push(
        `.dz-gap-${name(id.slice(8))} { border-spacing: var(--${name(id)}); }`
      )
    if (value?.fontFamily)
      blocks.push(
        `.dz-type-${name(id)} { font-family: var(--${name(id)}-font-family); font-size: var(--${name(id)}-font-size); font-weight: var(--${name(id)}-font-weight); line-height: var(--${name(id)}-line-height); }`
      )
  }
  return `${blocks.join('\n\n')}\n`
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
          minimalOverrides
        )
      )
      outputFile(
        'gtk4/themes.rs',
        `// Generated by ds/plugins/gtk4.mjs. Do not edit.\npub const THEMES: &[&str] = &[\n${Object.keys(
          themes
        )
          .map(n => `  ${JSON.stringify(n)},`)
          .join('\n')}\n];\n`
      )
    },
  }
}
