/**
 * BP1: Property-based invariant suite over the full 60-theme × 6-tint ×
 * 6-variant × 4-state design-token matrix.
 *
 * Parses the live token graph directly (never trusting stale snapshots) and
 * checks universal mathematical invariants across every theme and control:
 *  1. Surface-ladder directionality (light vs dark polarity & separation).
 *  2. Disabled flat-groove invariant (no translucent-ghost double-dimming).
 *  3. Transition midpoint contrast at t ∈ {0.25, 0.5, 0.75} for all drawn
 *     enabled state transitions (normal -> hovered, hovered -> pressed).
 *  4. Cross-theme numeric & structural type stability.
 *  5. Radius monotonicity & swatch/panel cap (no accidental 9999px pilling).
 *  6. D2 (Harmony Mobile status fills) & D5 (Compose + Omarchy field-error).
 */
import assert from 'node:assert/strict'
import fs from 'node:fs/promises'
import test from 'node:test'
import { Logger, parse } from '@terrazzo/parser'
import YAML from 'yaml'
import yamlToMomoa from 'yaml-to-momoa'
import config, { modeSelectors } from '../terrazzo.config.mjs'
import { expandRecipes } from '../scripts/recipes.mjs'
import { expandThemes } from '../scripts/themes.mjs'
import { paintBytes, tints } from '../scripts/tints.mjs'
import {
  collectThemeModes,
  compositeBytes,
  contrastRatio,
  lightness,
} from './color-math.mjs'
import { roles as composeRoles } from './compose.mjs'
import { mobileColors, mobileFamilies } from './harmony-mobile.mjs'
import { resolveThemes } from './resolve.mjs'

const VARIANTS = ['normal', 'recessed', 'filled', 'tinted', 'outlined', 'plain']
const HOSTS = ['surface', 'surface-muted', 'surface-column', 'surface-overlay']

async function loadGraph() {
  const logger = new Logger()
  const dsRoot = new URL('../', import.meta.url)
  const sources = await Promise.all(
    config.tokens.map(async entry => {
      const text = String(entry)
      const rel = text.slice(text.lastIndexOf('tokens/'))
      const filename = new URL(rel, dsRoot)
      const src = await fs.readFile(filename, 'utf8')
      const doc = YAML.parse(src)
      const expanded = expandThemes(expandRecipes(doc))
      return { filename, src: expanded !== doc ? expanded : src }
    })
  )
  const { tokens } = await parse(sources, { config, logger, yamlToMomoa })
  return { tokens, resolved: resolveThemes(tokens, modeSelectors) }
}

const graphPromise = loadGraph()

const rgbOf = bytes => [bytes[1] / 255, bytes[2] / 255, bytes[3] / 255]
const lerpRgb = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t)
const pxOf = d => (d.unit === 'rem' ? d.value * 16 : d.value)

test('BP1.1: surface-ladder directionality holds across all 60 themes', async () => {
  const { resolved } = await graphPromise
  const names = Object.keys(resolved)
  assert.equal(names.length, 60)

  for (const [name, snap] of Object.entries(resolved)) {
    const dark = name.endsWith('-dark')
    const lSurface = lightness(rgbOf(snap['color.surface']))
    const lInset = lightness(rgbOf(snap['color.surface-inset']))
    const lSunken = lightness(rgbOf(snap['color.surface-sunken']))
    const lRaised = lightness(rgbOf(snap['color.surface-raised']))
    const lMuted = lightness(rgbOf(snap['color.surface-muted']))
    const lInk = lightness(rgbOf(snap['color.content']))

    if (dark) {
      assert.ok(
        lInk > lSurface,
        `${name}: dark ink must be lighter than surface`
      )
      assert.ok(
        lMuted > lSurface,
        `${name}: dark surface-muted must lift above surface`
      )
      assert.ok(
        lRaised > lSurface,
        `${name}: dark surface-raised must lift above surface`
      )
      assert.ok(
        lSunken > lSurface,
        `${name}: dark surface-sunken steps toward ink`
      )
    } else {
      assert.ok(
        lInk < lSurface,
        `${name}: light ink must be darker than surface`
      )
      assert.ok(
        lInset < lSurface,
        `${name}: light surface-inset must step darker than surface`
      )
      assert.ok(
        lSunken < lInset,
        `${name}: light surface-sunken must step deeper than surface-inset`
      )
      assert.ok(
        lRaised >= lSurface - 0.5,
        `${name}: light surface-raised must not sink below surface`
      )
    }
  }
})

test('BP1.2: disabled flattens to the groove without translucent double-dimming across all 60×6×6 cells', async () => {
  const { resolved } = await graphPromise

  for (const [name, snap] of Object.entries(resolved)) {
    const grooveSurface = snap['color.surface-sunken']
    const grooveContent = snap['color.content-faint']

    for (const variant of VARIANTS) {
      for (const tint of tints) {
        const surfId = `control.color.${variant}.surface.disabled`
        const contId = `control.color.${variant}.content.disabled`
        const bordId = `control.color.${variant}.border.disabled`

        const surfBytes = paintBytes(snap, surfId, tint)
        const surfAlpha = snap[`${surfId}.alpha`] ?? 1
        const contBytes = paintBytes(snap, contId, tint)
        const contAlpha = snap[`${contId}.alpha`] ?? 1
        const bordBytes = paintBytes(snap, bordId, tint)
        const bordAlpha = snap[`${bordId}.alpha`] ?? 1

        // Every variant uses either transparent (plain/outlined/tinted/etc.) or
        // opaque surface-sunken — never a translucent dimmed live accent.
        const isTransparentSurface = surfBytes[0] === 0 || surfAlpha === 0
        if (!isTransparentSurface) {
          assert.deepEqual(
            surfBytes,
            grooveSurface,
            `${name}/${variant}/${tint}: disabled surface must be surface-sunken`
          )
          assert.equal(
            surfAlpha,
            1,
            `${name}/${variant}/${tint}: disabled surface must not double-dim via alpha`
          )
        }
        assert.deepEqual(
          contBytes,
          grooveContent,
          `${name}/${variant}/${tint}: disabled content must be content-faint`
        )
        assert.equal(
          contAlpha,
          1,
          `${name}/${variant}/${tint}: disabled content must not double-dim via alpha`
        )
        assert.equal(
          bordBytes[0] * bordAlpha,
          0,
          `${name}/${variant}/${tint}: disabled border must be undrawn`
        )
      }
    }
  }
})

test('BP1.3: transition midpoints (t ∈ {0.25, 0.5, 0.75}) preserve WCAG AA 4.5:1 across all drawn themes', async () => {
  const { resolved } = await graphPromise
  const drawn = Object.entries(resolved).filter(([, snap]) =>
    Boolean(snap['control.color.tints'])
  )
  assert.equal(drawn.length, 12)

  const paintOn = (snap, variant, part, state, tint, ground) => {
    const id = `control.color.${variant}.${part}.${state}`
    return compositeBytes(
      paintBytes(snap, id, tint),
      ground,
      snap[`${id}.alpha`] ?? 1
    )
  }

  for (const [name, snap] of drawn) {
    for (const host of HOSTS) {
      const ground = rgbOf(snap[`color.${host}`])
      for (const tint of tints) {
        for (const variant of VARIANTS) {
          for (const [from, to] of [
            ['normal', 'hovered'],
            ['hovered', 'pressed'],
          ]) {
            const bg0 = paintOn(snap, variant, 'surface', from, tint, ground)
            const bg1 = paintOn(snap, variant, 'surface', to, tint, ground)
            const fg0 = paintOn(snap, variant, 'content', from, tint, bg0)
            const fg1 = paintOn(snap, variant, 'content', to, tint, bg1)
            for (const t of [0.25, 0.5, 0.75]) {
              const bg = lerpRgb(bg0, bg1, t)
              const fg = lerpRgb(fg0, fg1, t)
              const ratio = contrastRatio(fg, bg)
              assert.ok(
                ratio >= 4.5,
                `${name}/${host}/${variant}/${tint} ${from}->${to}@${t}: ${ratio.toFixed(3)} < 4.5`
              )
            }
          }
        }
      }
    }
  }
})

test('BP1.4: numeric and structural token types are stable across all 60 themes', async () => {
  const { resolved } = await graphPromise
  const names = Object.keys(resolved)
  const base = resolved['lime-light']

  const kindOf = val => {
    if (typeof val === 'number') return 'number'
    if (typeof val === 'string') return 'string'
    if (Array.isArray(val)) {
      if (val.length === 4 && val.every(v => typeof v === 'number'))
        return 'vec4'
      if (val.every(v => typeof v === 'string')) return 'string[]'
      if (val[0]?.offsetX) return 'shadow[]'
      return 'array'
    }
    if (val && typeof val === 'object') {
      if ('unit' in val && 'value' in val) return `dim:${val.unit}`
      if ('fontFamily' in val) return 'typography'
      return 'object'
    }
    return typeof val
  }

  for (const [id, baseVal] of Object.entries(base)) {
    if (id === 'control.color.tints') continue
    const expectedKind = kindOf(baseVal)
    for (const name of names) {
      const val = resolved[name][id]
      assert.notEqual(val, undefined, `${name} missing token ${id}`)
      const actualKind = kindOf(val)
      // px and rem are both length dimensions
      const norm = k => (k === 'dim:px' || k === 'dim:rem' ? 'dim:len' : k)
      assert.equal(
        norm(actualKind),
        norm(expectedKind),
        `${name}/${id}: kind ${actualKind} != ${expectedKind}`
      )
      if (typeof val === 'number') {
        assert.ok(Number.isFinite(val), `${name}/${id} is not finite`)
      }
    }
  }
})

test('BP1.5: finite radius steps are monotonic and container/panel/swatch roles never pill to radius.full', async () => {
  const { resolved } = await graphPromise
  const ladder = [
    'radius.none',
    'radius.tiny',
    'radius.small',
    'radius.medium',
    'radius.large',
    'radius.big',
  ]
  const finiteRoles = [
    'radius.tiny',
    'radius.large',
    'radius.big',
    'control.container.radius',
    'checkbox.radius',
    'frame.window-radius',
  ]

  for (const [name, snap] of Object.entries(resolved)) {
    const full = pxOf(snap['radius.full'])
    assert.equal(pxOf(snap['radius.none']), 0, name)
    assert.ok(full >= 9999, `${name}: radius.full must be pill sentinel`)

    // Every non-pill step in the radius ladder is monotonically non-decreasing.
    const finiteLadder = ladder
      .map(id => [id, pxOf(snap[id])])
      .filter(([, v]) => v < full)
    for (let i = 1; i < finiteLadder.length; i++) {
      assert.ok(
        finiteLadder[i][1] >= finiteLadder[i - 1][1],
        `${name}: ${finiteLadder[i][0]} (${finiteLadder[i][1]}) < ${finiteLadder[i - 1][0]} (${finiteLadder[i - 1][1]})`
      )
    }

    // Container, chip, checkbox and window roles must stay capped well below pill sentinel.
    for (const id of finiteRoles) {
      if (snap[id]) {
        assert.ok(
          pxOf(snap[id]) < 100,
          `${name}: ${id} (${pxOf(snap[id])}px) must not pill`
        )
      }
    }
  }
})

test('BP1.6: D2 (Harmony Mobile) & D5 (Compose + field-error) clear WCAG across all 60 themes', async () => {
  const { tokens, resolved } = await graphPromise
  const modesMap = collectThemeModes(modeSelectors)

  // D5: field-error across all 60 themes
  for (const [name, snap] of Object.entries(resolved)) {
    const dark = name.endsWith('-dark')
    assert.deepEqual(
      snap['color.field-error'],
      snap[dark ? 'color.danger.300' : 'color.danger.700'],
      `${name}: field-error shade`
    )
    const ground = rgbOf(snap['color.surface'])
    const ratio = contrastRatio(
      compositeBytes(snap['color.field-error'], ground),
      ground
    )
    assert.ok(
      ratio >= 4.5,
      `${name}: color.field-error on surface ${ratio.toFixed(3)} < 4.5`
    )
  }

  // D5: Compose Material 3 contrast across ALL 60 themes
  const m3Pairs = [
    ['onPrimary', 'primary', 3],
    ['onPrimaryContainer', 'primaryContainer', 4.5],
    ['onSecondary', 'secondary', 4.5],
    ['onSecondaryContainer', 'secondaryContainer', 4.5],
    ['onTertiary', 'tertiary', 4.5],
    ['onTertiaryContainer', 'tertiaryContainer', 4.5],
    ['onError', 'error', 4.5],
    ['onErrorContainer', 'errorContainer', 4.5],
    ['onBackground', 'background', 4.5],
    ['onSurface', 'surface', 4.5],
    ['onSurfaceVariant', 'surfaceVariant', 4.5],
    ['onSurfaceVariant', 'surfaceContainerHighest', 4.5],
    ['inverseOnSurface', 'inverseSurface', 4.5],
  ]
  for (const [name, modes] of modesMap) {
    const scheme = composeRoles(tokens, modes, name)
    for (const [fg, bg, min] of m3Pairs) {
      const ratio = contrastRatio(scheme[fg], scheme[bg])
      assert.ok(
        ratio >= min,
        `Compose ${name} ${fg} on ${bg}: ${ratio.toFixed(3)} < ${min}`
      )
    }
  }

  // D2: Harmony Mobile status fills across all paired themes
  const parseArgb = argb => [
    parseInt(argb.slice(3, 5), 16) / 255,
    parseInt(argb.slice(5, 7), 16) / 255,
    parseInt(argb.slice(7, 9), 16) / 255,
    parseInt(argb.slice(1, 3), 16) / 255,
  ]
  for (const family of mobileFamilies(resolved)) {
    for (const half of ['light', 'dark']) {
      const colors = mobileColors(resolved[`${family}-${half}`])
      const fg = parseArgb(colors.fontOnPrimary)
      for (const role of ['warning', 'alert', 'confirm']) {
        const ratio = contrastRatio(fg, parseArgb(colors[role]))
        assert.ok(
          ratio >= 4.5,
          `HarmonyMobile ${family}-${half} ${role}: ${ratio.toFixed(3)} < 4.5`
        )
      }
    }
  }
})
