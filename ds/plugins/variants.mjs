import { colorBytes } from './resolve.mjs'
import { tints } from '../scripts/tints.mjs'

/**
 * Orthogonal theme variants carried alongside every theme family and
 * appearance (`data-theme-variant`):
 *
 * - `tinted` (default): each family's authored surfaces, ink and borders.
 * - `minimal`: neutral paper and crisp borders across light and dark, while
 *   keeping each family's primary accent, status ramps, corners and metrics.
 */
export const THEME_VARIANTS = ['tinted', 'minimal']
export const DEFAULT_THEME_VARIANT = 'tinted'

/**
 * Mode selectors emitted into CSS token sheets after all `data-theme` blocks.
 * Kept separate from `modeSelectors` so theme catalogs, Omarchy splitting and
 * mobile plugins only see concrete `data-theme` pairs.
 */
export const minimalModeSelectors = [
  {
    mode: 'minimal-light',
    selectors: [
      "[data-theme-variant='minimal']",
      "[data-theme][data-theme-variant='minimal']",
      "[data-theme-variant='minimal'] [data-theme$='-light']:not([data-theme-variant='tinted'])",
    ],
    scheme: 'light',
  },
  {
    mode: 'minimal-dark',
    selectors: [
      "[data-theme$='-dark'][data-theme-variant='minimal']",
      "[data-theme$='-dark'] [data-theme-variant='minimal']:not([data-theme$='-light'])",
      "[data-theme-variant='minimal'] [data-theme$='-dark']:not([data-theme-variant='tinted'])",
    ],
    scheme: 'dark',
  },
]

/**
 * Direct token overrides authored under `minimal-light` / `minimal-dark`, as
 * resolved `[a, r, g, b]` bytes keyed by token id.
 */
export function resolveMinimalColors(tokens) {
  const result = { light: {}, dark: {} }
  for (const [id, token] of Object.entries(tokens)) {
    if (id.startsWith('base.')) continue
    for (const [half, mode] of [
      ['light', 'minimal-light'],
      ['dark', 'minimal-dark'],
    ]) {
      const entry = token.mode?.[mode]
      if (!entry) continue
      result[half][id] = colorBytes(entry.$value)
    }
  }
  return result
}

/**
 * Resolve every snapshot key that changes under `minimal` for a light or dark
 * theme, including literal control recipes referencing overridden surface,
 * content or border roles, plus `color.field-label` and dark semantic button
 * ink (`color.surface`).
 */
export function resolveMinimalOverrides(tokens) {
  const direct = resolveMinimalColors(tokens)
  const result = { light: {}, dark: {} }

  for (const half of ['light', 'dark']) {
    const colors = direct[half]
    const overrides = { ...colors }

    // Follow any literal `*.color` leaf (control recipes, dialog.scrim.color,
    // etc.) whose alias targets a token overridden by the minimal variant.
    for (const [id, token] of Object.entries(tokens)) {
      if (id.startsWith('base.') || !id.endsWith('.color')) continue
      const target = token.aliasChain?.[0] ?? token.aliasOf
      if (target && target in colors) {
        overrides[id] = colors[target]
      }
    }

    if ('color.content-muted' in colors) {
      overrides['color.field-label'] = colors['color.content-muted']
    }

    result[half] = overrides
  }

  return result
}

/**
 * Return a copy of a resolved theme snapshot with `minimal` overrides applied.
 * Used by the contrast guard and native generators so every platform agrees to
 * the byte.
 */
export function applyMinimalSnapshot(snapshot, dark, overrides) {
  const half = dark ? 'dark' : 'light'
  const patch = overrides[half]
  const next = { ...snapshot, ...patch }
  if (!('color.field-label' in snapshot)) {
    delete next['color.field-label']
  }
  if (snapshot['control.color.tints']) {
    const updatedTints = { ...snapshot['control.color.tints'] }
    if (dark && patch['color.surface']) {
      for (const tint of tints.slice(1)) {
        for (const state of ['normal', 'hovered', 'pressed']) {
          const key = `filled.content.${state}.${tint}`
          if (key in updatedTints) updatedTints[key] = patch['color.surface']
        }
      }
    }
    next['control.color.tints'] = updatedTints
  }
  return next
}
