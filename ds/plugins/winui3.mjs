import { resolveThemes } from './resolve.mjs'
import { resolveMinimalOverrides } from './variants.mjs'
import { tints } from '../scripts/tints.mjs'

const BASE = 'lime-light'

/**
 * Compact a full `resolveThemes()` map into diff-over-`lime-light` form.
 * Keys present in `lime-light` but absent in another theme (such as
 * `control.color.tints` on Omarchy) are encoded as `null` tombstones.
 */
export function compactThemes(resolved) {
  const base = resolved[BASE]
  if (!base) return resolved
  const baseJson = Object.fromEntries(
    Object.entries(base).map(([key, value]) => [key, JSON.stringify(value)])
  )
  const result = { [BASE]: base }
  for (const [name, snapshot] of Object.entries(resolved)) {
    if (name === BASE) continue
    const diff = {}
    for (const [key, value] of Object.entries(snapshot)) {
      if (!(key in baseJson) || JSON.stringify(value) !== baseJson[key]) {
        diff[key] = value
      }
    }
    for (const key of Object.keys(base)) {
      if (!(key in snapshot)) diff[key] = null
    }
    result[name] = diff
  }
  return result
}

/** Reconstruct full per-theme snapshots from a compact diff-over-`lime-light` object. */
export function expandThemes(compact) {
  const base = compact[BASE]
  if (!base) return compact
  const result = { [BASE]: base }
  for (const [name, diff] of Object.entries(compact)) {
    if (name === BASE) continue
    const merged = { ...base }
    for (const [key, value] of Object.entries(diff)) {
      if (value === null) delete merged[key]
      else merged[key] = value
    }
    result[name] = merged
  }
  return result
}

/** One line per theme: compact on disk while keeping theme-scoped git diffs readable. */
export function serializeThemes(compact) {
  const lines = Object.entries(compact).map(
    ([name, values]) => `  ${JSON.stringify(name)}: ${JSON.stringify(values)}`
  )
  return `{\n${lines.join(',\n')}\n}\n`
}

/** Resolved theme snapshots embedded in the standalone WinUI assembly. */
export default function winUI3Plugin({ modeSelectors = [] } = {}) {
  return {
    name: '@dazzlabs/dazzui-ds-plugin-winui3',
    build({ tokens, outputFile }) {
      const resolved = resolveThemes(tokens, modeSelectors)
      outputFile('winui3/tokens.json', serializeThemes(compactThemes(resolved)))
      const minimal = resolveMinimalOverrides(tokens)
      if (
        Object.keys(minimal.light).length > 0 &&
        Object.keys(minimal.dark).length > 0
      ) {
        const darkTints = {}
        if (minimal.dark['color.surface']) {
          for (const tint of tints.slice(1)) {
            for (const state of ['normal', 'hovered', 'pressed']) {
              darkTints[`filled.content.${state}.${tint}`] =
                minimal.dark['color.surface']
            }
          }
        }
        const variants = {
          minimal: {
            light: minimal.light,
            dark: {
              ...minimal.dark,
              'control.color.tints': darkTints,
            },
          },
        }
        outputFile(
          'winui3/variants.json',
          `${JSON.stringify(variants, null, 2)}\n`
        )
      }
    },
  }
}
