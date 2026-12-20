// Sparse exceptions to the shared recipe. Each entry names a token, so the
// shade follows the theme's ramp and pressed still takes the recipe alpha.
import { DRAWN_FAMILIES } from '../plugins/catalog.mjs'

export const tints = [
  'primary',
  'neutral',
  'info',
  'success',
  'warning',
  'danger',
]
const families = new Set([...DRAWN_FAMILIES.map(f => f.family), 'spotify'])

export function tintSources(name) {
  const family = name.replace(/-(light|dark)$/, '')
  if (!families.has(family)) return null
  const dark = name.endsWith('-dark')
  const result = {}
  function grades(variant, part, tint, normal, hovered = normal) {
    for (const state of ['normal', 'hovered', 'pressed']) {
      const source = state === 'normal' ? normal : hovered
      result[`${variant}.${part}.${state}.${tint}`] =
        typeof source === 'number' ? `color.${tint}.${source}` : source
    }
  }

  for (const tint of tints.slice(1)) {
    const neutral = tint === 'neutral'
    const warning = tint === 'warning'
    if (dark) {
      grades('filled', 'surface', tint, neutral ? 400 : 500, 300)
      grades('filled', 'content', tint, 'color.surface')
    } else {
      grades(
        'filled',
        'surface',
        tint,
        neutral || warning ? 600 : 700,
        neutral ? 700 : warning ? 500 : 800
      )
      if (!neutral) grades('tinted', 'content', tint, 800, 900)
      grades(
        'filled',
        'content',
        tint,
        warning ? 'base.color.ink.600' : 'base.color.white'
      )
    }
  }
  if (!dark) {
    if (family === 'cobalt' || family === 'nocturne')
      grades('tinted', 'content', 'primary', 800, 900)
    for (const variant of ['plain', 'outlined']) {
      grades(variant, 'content', 'warning', 800, 900)
      if (family === 'nocturne') grades(variant, 'content', 'primary', 800, 900)
    }
  }
  return result
}

export function paintBytes(snapshot, id, tint = 'primary') {
  const key = id.replace(/^control\.color\./, '') + '.' + tint
  const shade = snapshot[id + '.shade']
  return (
    snapshot['control.color.tints']?.[key] ??
    (shade === undefined
      ? snapshot[id + '.color']
      : snapshot[`color.${tint}.${shade}`])
  )
}
