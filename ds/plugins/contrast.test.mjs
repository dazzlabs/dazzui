import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import test from 'node:test'
import {
  controlFailures,
  minimalVariantFailures,
  omarchyFieldFailures,
} from './contrast.mjs'
import { applyMinimalSnapshot } from './variants.mjs'
import { paintBytes } from '../scripts/tints.mjs'
import { buildCatalog } from './catalog.mjs'
import { modeSelectors } from '../terrazzo.config.mjs'
import { expandThemes } from './winui3.mjs'

const themes = expandThemes(
  JSON.parse(
    readFileSync(
      new URL(
        '../../packages/csharp/DazzUI/src/DazzUI/Generated/tokens.json',
        import.meta.url
      )
    )
  )
)
const variants = JSON.parse(
  readFileSync(
    new URL(
      '../../packages/csharp/DazzUI/src/DazzUI/Generated/variants.json',
      import.meta.url
    )
  )
)
test('only drawn palettes opt into tint-specific recipes', () => {
  const { families } = buildCatalog(modeSelectors)
  for (const { family, group } of families) {
    for (const half of ['light', 'dark']) {
      const name = family + '-' + half
      const values = themes[name]
      const optedIn = group === 'drawn'
      assert.equal('control.color.tints' in values, optedIn, name)
      if (optedIn) assert.deepEqual(controlFailures(name, values), [])
      else {
        assert.equal(values['focus.ring.shade'], 600)
        assert.equal(values['focus.ring.alpha'], half === 'dark' ? 0.5 : 0.45)
        assert.deepEqual(
          values['color.field-label'],
          values['color.content-subtle'],
          name
        )
        assert.deepEqual(
          values['color.field-error'],
          values[half === 'dark' ? 'color.danger.300' : 'color.danger.700'],
          name
        )
        assert.deepEqual(omarchyFieldFailures(name, values), [], name)
      }
    }
  }
})
test('a weak pressed state and a weak field label fail independently', () => {
  const snapshot = structuredClone(themes['frost-dark'])
  snapshot['control.color.filled.surface.pressed.shade'] = 600
  snapshot['color.field-label'] = snapshot['color.surface']
  const failures = controlFailures('frost-dark', snapshot)
  assert.ok(failures.some(f => f.includes('filled.primary.pressed')))
  assert.ok(failures.some(f => f.includes('color.field-label')))
})
test('semantic fills choose their own ink and retain the shared press alpha', () => {
  const dark = themes['cobalt-dark']
  const id = 'control.color.filled.content.pressed'
  assert.deepEqual(paintBytes(dark, id, 'warning'), dark['color.surface'])
  assert.deepEqual(paintBytes(dark, id, 'primary'), dark['color.on-accent'])
  assert.equal(dark[id + '.alpha'], 0.9)
})

test('Cobalt resolves both appearance IDs and pairs blue actions with their own ink', () => {
  const { families } = buildCatalog(modeSelectors)
  const cobalt = families.find(entry => entry.family === 'cobalt')
  assert.equal(cobalt.title, 'Cobalt')
  assert.equal(cobalt.light, 'cobalt-light')
  assert.equal(cobalt.dark, 'cobalt-dark')
  const id = 'control.color.filled.surface.'
  const argb = rgb => [255, rgb >> 16, (rgb >> 8) & 255, rgb & 255]
  for (const [name, normal, hovered, fill, hover, ink] of [
    [cobalt.light, 600, 700, 0x2563eb, 0x1d4ed8, 0xffffff],
    [cobalt.dark, 400, 300, 0x50a2ff, 0x8ec5ff, 0x061d3b],
  ]) {
    const snapshot = themes[name]
    assert.deepEqual(paintBytes(snapshot, id + 'normal'), argb(fill))
    assert.deepEqual(paintBytes(snapshot, id + 'hovered'), argb(hover))
    assert.deepEqual(
      paintBytes(snapshot, 'control.color.filled.content.normal'),
      argb(ink)
    )
    for (const [state, grade] of [
      ['normal', normal],
      ['hovered', hovered],
      ['pressed', hovered],
    ]) {
      assert.deepEqual(
        paintBytes(snapshot, id + state),
        snapshot['color.primary.' + grade]
      )
    }
    assert.deepEqual(
      snapshot['progress.gradient.from'],
      paintBytes(snapshot, id + 'normal')
    )
  }
})

test('Cobalt titlebar matches the sidebar in both appearances', () => {
  for (const name of ['cobalt-light', 'cobalt-dark']) {
    const theme = themes[name]
    assert.deepEqual(
      theme['color.surface-chrome'],
      theme['color.surface-column'],
      name
    )
  }
})

test('drawn themes guard quiet text, resting marks and sidebar cards', () => {
  for (const [name, role, host, expected] of [
    ['graphite-light', 'content-nav', 'secondary sidebar', '4.5'],
    ['lime-dark', 'content-subtle', 'surface-chrome', '4.5'],
    ['lime-light', 'content-subtle', 'surface-muted', '4.5'],
    ['lime-light', 'content-muted', 'surface-raised', '4.5'],
    ['cobalt-dark', 'content-secondary', 'surface-raised', '4.5'],
    ['graphite-dark', 'content-muted', 'surface-sunken', '3'],
    ['ember-light', 'status-warning', 'surface-column', '3'],
    ['frost-light', 'status-success', 'surface-overlay', '3'],
    ['nocturne-dark', 'danger.500', 'surface', '3'],
  ]) {
    const snapshot = structuredClone(themes[name])
    // Retain the original RGB but make the ink almost transparent.
    snapshot['color.' + role][0] = 1
    const failures = controlFailures(name, snapshot)
    assert.ok(
      failures.some(
        f =>
          f.includes(`color.${role} on ${host}:`) &&
          f.endsWith('needs ' + expected)
      ),
      `${name}: ${role} on ${host}`
    )
  }
  const snapshot = structuredClone(themes['nocturne-light'])
  snapshot['color.surface-column'] = snapshot['color.surface-muted']
  snapshot['color.primary.700'] = snapshot['color.surface']
  const failures = controlFailures('nocturne-light', snapshot)
  assert.ok(failures.some(f => f.includes('surface-column vs surface-muted')))
  assert.ok(failures.some(f => f.includes('primary status on surface:')))
})

test('minimal variant preserves every drawn theme contrast floor in light and dark', () => {
  const { families } = buildCatalog(modeSelectors)
  for (const { family, group } of families) {
    if (group !== 'drawn') continue
    for (const half of ['light', 'dark']) {
      const name = `${family}-${half}`
      const dark = half === 'dark'
      const minimal = applyMinimalSnapshot(themes[name], dark, variants.minimal)
      assert.deepEqual(
        minimalVariantFailures(`${name} [minimal]`, minimal, dark),
        [],
        name
      )
      assert.deepEqual(
        minimal['color.surface'],
        dark ? [255, 9, 9, 11] : [255, 255, 255, 255]
      )
      assert.deepEqual(
        minimal['color.surface-chrome'],
        minimal['color.surface']
      )
      assert.deepEqual(
        minimal['color.primary.600'],
        themes[name]['color.primary.600']
      )
    }
  }
})
