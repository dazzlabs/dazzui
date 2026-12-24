import { tintSources } from '../scripts/tints.mjs'
import { collectThemeModes, tokenColorToArgbBytes } from './color-math.mjs'

const themesCache = new WeakMap()

/**
 * Every theme resolved whole: `{ [theme]: { [token id]: value } }`.
 *
 * The platforms without a cascade and without a generator of their own
 * idiom — WinUI's embedded JSON, the GPUI crate's `const`s — read a theme as
 * a finished snapshot rather than a base plus overrides, so each theme's mode
 * chain is walked here once for every non-`base` token. Colours come out as
 * `[a, r, g, b]` bytes, dimensions as Terrazzo's `{ value, unit }`.
 *
 * Memoized by `(tokens, modeSelectors)` so multi-plugin Terrazzo builds
 * compute the resolved graph once rather than once per plugin.
 */
export function resolveThemes(tokens, modeSelectors) {
  let bySelectors = themesCache.get(tokens)
  if (bySelectors && Array.isArray(modeSelectors)) {
    const hit = bySelectors.get(modeSelectors)
    if (hit) return hit
  }

  const publicIds = Object.keys(tokens)
    .filter(id => !id.startsWith('base.'))
    .sort()
  const hasRecipes = Boolean(
    tokens['control.color.filled.surface.normal.shade']
  )
  const result = {}

  for (const [name, modes] of themeModes(modeSelectors)) {
    const memo = new Map()
    const visiting = new Set()

    const resolve = id => {
      if (memo.has(id)) return memo.get(id)
      if (visiting.has(id)) throw new Error(`Circular token: ${id}`)
      const token = tokens[id]
      if (!token) throw new Error(`Missing token: ${id}`)

      visiting.add(id)
      let picked = token
      for (const mode of modes) {
        if (token.mode?.[mode]) picked = token.mode[mode]
      }
      // Terrazzo's aliasOf is the final primitive, not the authored edge.
      // Follow the first hop so intermediate semantic roles keep their modes.
      const alias = picked.aliasChain?.[0] ?? picked.aliasOf
      let resolved
      if (alias) {
        resolved = resolve(alias)
      } else {
        const expand = value => {
          if (typeof value === 'string') {
            const ref = /^\{(.+)\}$/.exec(value)
            return ref ? resolve(ref[1]) : value
          }
          if (Array.isArray(value)) return value.map(expand)
          if (value && typeof value === 'object') {
            if (value.colorSpace) return colorBytes(value)
            return Object.fromEntries(
              Object.entries(value).map(([key, entry]) => [key, expand(entry)])
            )
          }
          return value
        }
        resolved = expand(picked.$value)
      }
      visiting.delete(id)
      memo.set(id, resolved)
      return resolved
    }

    const snapshot = {}
    for (const id of publicIds) snapshot[id] = resolve(id)
    result[name] = snapshot

    const sources = tintSources(name)
    if (hasRecipes) {
      if (sources) {
        snapshot['control.color.tints'] = Object.fromEntries(
          Object.entries(sources).map(([key, id]) => [key, resolve(id)])
        )
      }
      // Drawn themes use content-muted for field labels; Omarchy uses content-subtle.
      // Every dark theme (drawn and Omarchy alike) lifts field-error to danger.300.
      snapshot['color.field-label'] =
        snapshot[sources ? 'color.content-muted' : 'color.content-subtle']
      snapshot['color.field-error'] =
        snapshot[
          modes.includes('dark') ? 'color.danger.300' : 'color.danger.700'
        ]
    }
  }

  if (tokens && typeof tokens === 'object' && Array.isArray(modeSelectors)) {
    if (!bySelectors) {
      bySelectors = new WeakMap()
      themesCache.set(tokens, bySelectors)
    }
    bySelectors.set(modeSelectors, result)
  }
  return result
}

/** Each theme's mode chain, in the order the config applies it. */
export function themeModes(modeSelectors) {
  return collectThemeModes(modeSelectors)
}

/** Same clipped sRGB conversion used by the native platform generators. */
export function colorBytes(value) {
  return tokenColorToArgbBytes(value)
}
