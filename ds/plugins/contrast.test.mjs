import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import test from 'node:test'
import { controlFailures } from './contrast.mjs'
import { paintBytes } from '../scripts/tints.mjs'
import { buildCatalog } from './catalog.mjs'
import { modeSelectors } from '../terrazzo.config.mjs'

const themes = JSON.parse(
  readFileSync(
    new URL(
      '../../packages/csharp/DazzUI/src/DazzUI/Generated/tokens.json',
      import.meta.url
    )
  )
)
test('only drawn and application palettes opt into tint-specific recipes', () => {
  const { families } = buildCatalog(modeSelectors)
  for (const { family, group } of families) {
    for (const half of ['light', 'dark']) {
      const name = family + '-' + half
      const values = themes[name]
      const optedIn = group === 'drawn' || group === 'applications'
      assert.equal('control.color.tints' in values, optedIn, name)
      if (optedIn) assert.deepEqual(controlFailures(name, values), [])
      else {
        assert.equal(values['focus.ring.shade'], 600)
        assert.equal(values['focus.ring.alpha'], half === 'dark' ? 0.5 : 0.45)
        assert.equal('color.field-label' in values, false)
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
