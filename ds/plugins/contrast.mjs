import {
  compositeBytes,
  contrastRatio,
  lightness,
  luminance,
} from './color-math.mjs'
import { resolveThemes } from './resolve.mjs'
import { applyMinimalSnapshot, resolveMinimalOverrides } from './variants.mjs'
import { paintBytes, tints } from '../scripts/tints.mjs'
/**
 * Terrazzo plugin that holds the ink ladder to WCAG 2 contrast, and the
 * surface ladder to a minimum step, in every theme.
 *
 * Terrazzo's own `a11y/min-contrast` rule cannot do this job here: 0.10
 * lints each token file with only that file's tokens, and it reads default
 * values only. This plugin runs on the merged graph after every mode is
 * parsed, so one table of pairs is checked for each theme
 * and a re-pointed role that lands below the floor stops the build instead
 * of shipping.
 *
 * Omarchy palettes use the ink and surface checks above.
 * The drawn families also check all enabled control states,
 * field text, keyboard rings and empty selection controls on each ground.
 *
 * The second table is about the surfaces themselves. Two fills that sit on
 * each other — a card on the paper, a hover on the card, a table header on
 * its body — have to differ by enough to be seen, and WCAG has no number
 * for that: a ratio of 1.1:1 is what every one of those pairs measures. So
 * the surface ladder is held to a CIE L* difference instead, the closest
 * thing to a perceptual step. The floors are not an ideal: they are the
 * steps the BeyondTranslate artboards (4a, 4c, 4b, 4e) draw between those
 * fills, rounded down a little, so that a theme can be re-pointed without
 * two rungs collapsing onto each other or trading places — which is what
 * had happened to Lime Light's hover before this table existed — while a
 * value the design itself sets a hair apart is never failed for being what
 * the design drew.
 */

/** { fg, bg, min } — token ids, and the ratio the pair must clear. */
const PAIRS = [
  { fg: 'color.content', bg: 'color.surface', min: 4.5 },
  { fg: 'color.content', bg: 'color.canvas', min: 4.5 },
  { fg: 'color.content', bg: 'color.surface-muted', min: 4.5 },
  { fg: 'color.content', bg: 'color.surface-grouped', min: 4.5 },
  { fg: 'color.content', bg: 'color.surface-chrome', min: 4.5 },
  { fg: 'color.content-secondary', bg: 'color.surface', min: 4.5 },
  { fg: 'color.content-nav', bg: 'color.surface', min: 4.5 },
  { fg: 'color.content-muted', bg: 'color.surface', min: 4.5 },
]

/**
 * { a, b, light, dark } — two surface roles that sit on each other, and the
 * least L* between them under a light and a dark theme. A translucent role
 * (`surface-subtle`, the hover wash) is composited over the other first.
 */
const LADDER = [
  { a: 'color.surface', b: 'color.surface-muted', light: 1.5, dark: 1.5 },
  { a: 'color.surface', b: 'color.surface-column', light: 0.8, dark: 0.8 },
  { a: 'color.surface', b: 'color.surface-chrome', light: 1.5, dark: 1.5 },
  { a: 'color.surface', b: 'color.surface-subtle', light: 4, dark: 5 },
  {
    a: 'color.surface-muted',
    b: 'color.surface-subtle',
    light: 3.5,
    dark: 4.5,
  },
  {
    a: 'color.surface-column',
    b: 'color.surface-subtle',
    light: 3.5,
    dark: 4.5,
  },
  {
    a: 'color.surface-overlay',
    b: 'color.surface-subtle',
    light: 4,
    dark: 4.5,
  },
  { a: 'color.surface', b: 'color.surface-inset', light: 3.5, dark: 5 },
  { a: 'color.surface-muted', b: 'color.surface-inset', light: 1, dark: 1 },
  { a: 'color.surface', b: 'color.surface-sunken', light: 7, dark: 8 },
  { a: 'color.surface-inset', b: 'color.surface-raised', light: 4.5, dark: 9 },
  { a: 'color.surface-sunken', b: 'color.surface-raised', light: 8, dark: 6 },
  { a: 'color.canvas', b: 'color.surface', light: 5, dark: 1 },
  { a: 'color.surface', b: 'color.surface-overlay', light: 0, dark: 1.5 },
]

/**
 * Minimal variant relies on crisp hairlines to separate paper, cards and
 * chrome, while keeping tracks, grooves, thumbs and hover washes distinct.
 */
const MINIMAL_LADDER = [
  { a: 'color.surface', b: 'color.surface-column', light: 1, dark: 0.8 },
  { a: 'color.surface', b: 'color.surface-subtle', light: 4, dark: 5 },
  {
    a: 'color.surface-muted',
    b: 'color.surface-subtle',
    light: 4,
    dark: 4.5,
  },
  {
    a: 'color.surface-column',
    b: 'color.surface-subtle',
    light: 3.5,
    dark: 4.5,
  },
  {
    a: 'color.surface-overlay',
    b: 'color.surface-subtle',
    light: 4,
    dark: 4.5,
  },
  { a: 'color.surface', b: 'color.surface-inset', light: 2.5, dark: 4 },
  { a: 'color.surface', b: 'color.surface-sunken', light: 7, dark: 8 },
  { a: 'color.surface-inset', b: 'color.surface-raised', light: 2.5, dark: 8 },
  { a: 'color.surface-sunken', b: 'color.surface-raised', light: 7, dark: 6 },
  { a: 'color.canvas', b: 'color.surface', light: 2.5, dark: 1 },
  { a: 'color.surface', b: 'color.surface-overlay', light: 0, dark: 1.5 },
]

class ContrastPlugin {
  constructor(options = {}) {
    this.modeSelectors = options.modeSelectors ?? []
  }

  get name() {
    return '@dazzlabs/dazzui-ds-plugin-contrast'
  }

  async build({ tokens }) {
    const themes = collectThemes(this.modeSelectors)
    const failures = []

    for (const [theme, modes] of themes) {
      for (const { fg, bg, min } of PAIRS) {
        check(tokens, theme, modes, fg, bg, min, failures)
      }

      const scheme = modes.includes('dark') ? 'dark' : 'light'
      for (const pair of LADDER) {
        step(tokens, theme, modes, pair.a, pair.b, pair[scheme], failures)
      }

      // The filled control's label over the fill it is printed on. The fill
      // is a recipe — a shade off the primary ramp, re-picked per theme —
      // so the pair is assembled the way a platform assembles it.
      const shade = valueFor(
        tokens['control.color.filled.surface.normal.shade'],
        modes
      )
      if (shade !== undefined) {
        check(
          tokens,
          theme,
          modes,
          'color.on-accent',
          `color.primary.${shade}`,
          3,
          failures
        )
      }
    }

    const minimalOverrides = resolveMinimalOverrides(tokens)
    const hasMinimal =
      Object.keys(minimalOverrides.light).length > 0 &&
      Object.keys(minimalOverrides.dark).length > 0

    for (const [name, snapshot] of Object.entries(
      resolveThemes(tokens, this.modeSelectors)
    )) {
      if (snapshot['control.color.tints']) {
        failures.push(...controlFailures(name, snapshot))
        if (hasMinimal) {
          const dark = name.endsWith('-dark')
          const minimal = applyMinimalSnapshot(snapshot, dark, minimalOverrides)
          failures.push(
            ...minimalVariantFailures(`${name} [minimal]`, minimal, dark)
          )
        }
      } else if (snapshot['color.field-error']) {
        failures.push(...omarchyFieldFailures(name, snapshot))
      }
    }

    if (failures.length > 0) {
      throw new Error(`Contrast guard failed:\n  ${failures.join('\n  ')}`)
    }
  }
}

export default function contrastPlugin(options) {
  return new ContrastPlugin(options)
}

/**
 * The themes as ['name', [modes…]] in config order, the default first. The
 * same collapse every platform plugin performs: a theme selected by several
 * modeSelectors applies them in config order, later winning.
 */
function collectThemes(modeSelectors) {
  const themes = new Map([['default', []]])
  for (const { mode, selectors = [] } of modeSelectors) {
    for (const selector of selectors) {
      if (!themes.has(selector)) themes.set(selector, [])
      themes.get(selector).push(mode)
    }
  }
  return themes
}

/** The token's value under a theme's mode chain, later modes winning. */
function valueFor(token, modes) {
  if (!token) return undefined
  let value = token.$value
  for (const mode of modes) {
    if (token.mode?.[mode]) value = token.mode[mode].$value
  }
  return value
}

function check(tokens, theme, modes, fgId, bgId, min, failures) {
  const fg = toRgba(valueFor(tokens[fgId], modes), fgId)
  const bg = toRgba(valueFor(tokens[bgId], modes), bgId)
  const ratio = contrast(fg, bg)
  if (ratio < min) {
    failures.push(
      `${fgId} on ${bgId} under "${theme}": ${ratio.toFixed(2)}, needs ${min}`
    )
  }
}

/**
 * The L* step between two surfaces, the translucent one (if either is)
 * composited over the other. Fails when the step is under the floor; a
 * floor of 0 is a pair the scheme does not separate at all.
 */
function step(tokens, theme, modes, aId, bId, min, failures) {
  if (min === 0) return
  let a = toRgba(valueFor(tokens[aId], modes), aId)
  let b = toRgba(valueFor(tokens[bId], modes), bId)
  if (a.a < 1) [a, b] = [b, a]
  const over = b.c.map((v, i) => v * b.a + a.c[i] * (1 - b.a))
  const delta = Math.abs(lightness(over) - lightness(a.c))
  if (delta < min) {
    failures.push(
      `${aId} vs ${bId} under "${theme}": ΔL* ${delta.toFixed(1)}, needs ${min}`
    )
  }
}

/** Normalized color value (hex string or srgb object) -> { c: [r,g,b], a }. */
function toRgba(value, id) {
  if (typeof value === 'string' && value.startsWith('#')) {
    const hex = value.slice(1)
    const c = [0, 2, 4].map(i => parseInt(hex.slice(i, i + 2), 16) / 255)
    const a = hex.length === 8 ? parseInt(hex.slice(6, 8), 16) / 255 : 1
    return { c, a }
  }
  if (value && typeof value === 'object' && Array.isArray(value.components)) {
    if (value.colorSpace && value.colorSpace !== 'srgb') {
      throw new Error(
        `${id} is in ${value.colorSpace}; the contrast guard only reads ` +
          'srgb. Write the token in hex, the precision the design ships at.'
      )
    }
    return { c: value.components.slice(0, 3), a: value.alpha ?? 1 }
  }
  throw new Error(
    `${id} did not resolve to a color the contrast guard can read.`
  )
}

/** WCAG 2.1 contrast, the translucent ink composited over its ground first. */
function contrast(fg, bg) {
  return contrastRatio([...fg.c, fg.a], bg.c)
}

/**
 * Field-error and raised-field contrast checks for imported (Omarchy) themes,
 * ensuring dark themes never regress onto light-mode `danger.700` or weak
 * `content-muted` on `surface-raised`.
 */
export function omarchyFieldFailures(name, snapshot) {
  const failures = []
  const checkPair = (role, fg, bg, floor) => {
    const ratio = contrastRatio(fg, bg)
    if (!(ratio >= floor))
      failures.push(`${name} ${role}: ${ratio.toFixed(3)}, needs ${floor}`)
  }
  const groundOf = role => snapshot['color.' + role].slice(1).map(v => v / 255)
  for (const [host, floor] of [
    ['surface', 4.5],
    ['surface-muted', 4.2],
    ['surface-column', 4.2],
    ['surface-overlay', 4.2],
  ]) {
    const ground = groundOf(host)
    const fg = compositeBytes(snapshot['color.field-error'], ground)
    checkPair(`color.field-error on ${host}`, fg, ground, floor)
  }
  return failures
}

// Match the paint order in a control: first the surface over its host,
// then the text over that composite, each with the recipe's own opacity.
export function controlFailures(
  name,
  snapshot,
  { requireColumnCardGap = true, dark = name.endsWith('-dark') } = {}
) {
  const failures = []
  const composite = compositeBytes
  const checkPair = (role, fg, bg, floor) => {
    const [lo, hi] = [luminance(fg), luminance(bg)].sort((a, b) => a - b)
    const ratio = (hi + 0.05) / (lo + 0.05)
    if (!(ratio >= floor))
      failures.push(`${name} ${role}: ${ratio.toFixed(3)}, needs ${floor}`)
  }
  const groundOf = role => snapshot['color.' + role].slice(1).map(v => v / 255)
  const checkInk = (role, host, floor) => {
    const bg = groundOf(host)
    checkPair(`${role} on ${host}`, composite(snapshot[role], bg), bg, floor)
  }

  // HTML and filled Material fields rest on the raised surface.
  checkInk(
    dark ? 'color.content-secondary' : 'color.content-muted',
    'surface-raised',
    4.5
  )
  checkInk('color.content-muted', 'surface-sunken', 3) // off switch thumb
  checkInk('color.content-subtle', 'surface-chrome', 4.5)
  checkInk('color.content-subtle', 'surface-grouped', 4.5)
  checkInk('color.content-nav', 'surface-column', 4.5)
  const sidebar = groundOf('surface-column')
  const rail = groundOf('surface').map((v, i) => (v + sidebar[i]) / 2)
  for (const role of ['color.content-nav', 'color.content-subtle'])
    checkPair(
      role + ' on secondary sidebar',
      composite(snapshot[role], rail),
      rail,
      4.5
    )

  if (requireColumnCardGap) {
    const column = lightness(sidebar)
    const card = lightness(groundOf('surface-muted'))
    const gap = Math.abs(column - card)
    if (gap < 1)
      failures.push(
        `${name} surface-column vs surface-muted: ΔL* ${gap.toFixed(2)}, needs 1`
      )
  }

  for (const host of [
    'surface',
    'surface-muted',
    'surface-column',
    'surface-overlay',
  ]) {
    const ground = groundOf(host)
    // Captions, inactive tabs and enabled placeholders are still text.
    checkInk('color.content-subtle', host, 4.5)
    checkInk('color.content-muted', host, 4.5)
    checkInk('color.status-success', host, 3)
    checkInk('color.status-warning', host, 3)
    const primary = paintBytes(snapshot, 'control.color.filled.surface.normal')
    checkPair(
      'primary status on ' + host,
      composite(primary, ground),
      ground,
      3
    )
    checkInk('color.danger.500', host, 3)
    for (const role of [
      'color.field-label',
      'color.field-error',
      'color.border-muted',
      'focus.ring',
    ]) {
      const ring = role === 'focus.ring'
      const rgba = ring ? paintBytes(snapshot, role) : snapshot[role]
      const fg = composite(
        rgba,
        ground,
        ring ? snapshot['focus.ring.alpha'] : 1
      )
      checkPair(
        `${role} on ${host}`,
        fg,
        ground,
        role.startsWith('color.field-') ? 4.5 : 3
      )
    }

    for (const tint of tints) {
      for (const variant of [
        'normal',
        'recessed',
        'filled',
        'tinted',
        'outlined',
        'plain',
      ]) {
        for (const state of ['normal', 'hovered', 'pressed']) {
          const paint = (part, bg) => {
            const id = `control.color.${variant}.${part}.${state}`
            return composite(
              paintBytes(snapshot, id, tint),
              bg,
              snapshot[id + '.alpha']
            )
          }
          const bg = paint('surface', ground)
          checkPair(
            `${variant}.${tint}.${state} on ${host}`,
            paint('content', bg),
            bg,
            4.5
          )
        }
      }
    }
  }
  return failures
}

export function minimalVariantFailures(name, snapshot, dark) {
  const failures = []
  const toRgb = bytes => ({
    c: bytes.slice(1).map(v => v / 255),
    a: bytes[0] / 255,
  })
  for (const { fg, bg, min } of PAIRS) {
    const ratio = contrast(toRgb(snapshot[fg]), toRgb(snapshot[bg]))
    if (ratio < min) {
      failures.push(
        `${fg} on ${bg} under "${name}": ${ratio.toFixed(2)}, needs ${min}`
      )
    }
  }
  const scheme = dark ? 'dark' : 'light'
  for (const pair of MINIMAL_LADDER) {
    const min = pair[scheme]
    if (min === 0) continue
    let a = toRgb(snapshot[pair.a])
    let b = toRgb(snapshot[pair.b])
    if (a.a < 1) [a, b] = [b, a]
    const over = b.c.map((v, i) => v * b.a + a.c[i] * (1 - b.a))
    const delta = Math.abs(lightness(over) - lightness(a.c))
    if (delta < min) {
      failures.push(
        `${pair.a} vs ${pair.b} under "${name}": ΔL* ${delta.toFixed(1)}, needs ${min}`
      )
    }
  }
  failures.push(
    ...controlFailures(name, snapshot, { requireColumnCardGap: false, dark })
  )
  return failures
}
