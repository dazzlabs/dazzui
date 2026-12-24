import assert from 'node:assert/strict'
import test from 'node:test'
import winUI3Plugin, { compactThemes, expandThemes } from './winui3.mjs'
import { parse } from '@terrazzo/parser'
import config from '../terrazzo.config.mjs'

test('preserves semantic radius modes through real Terrazzo alias flattening', async () => {
  const { tokens } = await parse(
    [
      {
        src: {
          base: { $type: 'dimension', corner: { $value: '8px' } },
          radius: {
            $type: 'dimension',
            small: {
              $value: '{base.corner}',
              $extensions: { mode: { cobalt: '9999px' } },
            },
          },
          control: { $type: 'dimension', radius: { $value: '{radius.small}' } },
        },
      },
    ],
    { config }
  )
  const themes = generate(tokens, [
    { mode: 'cobalt', selectors: ["[data-theme='cobalt-light']"] },
  ])
  assert.equal(themes['lime-light']['control.radius'].value, 8)
  assert.equal(themes['cobalt-light']['control.radius'].value, 9999)
})

function generate(tokens, modeSelectors = []) {
  let result
  winUI3Plugin({ modeSelectors }).build({
    tokens,
    outputFile(name, contents) {
      assert.equal(name, 'winui3/tokens.json')
      result = expandThemes(JSON.parse(contents))
    },
  })
  return result
}

test('theme aliases follow the last applicable mode, including referenced roles', () => {
  const themes = generate(
    {
      'base.size': { $value: { value: 8, unit: 'px' } },
      'radius.small': {
        aliasOf: 'base.size',
        mode: {
          family: { $value: { value: 7, unit: 'px' } },
          dark: { $value: { value: 6, unit: 'px' } },
          corner: { $value: { value: 5, unit: 'px' } },
        },
      },
      'control.small.radius': {
        aliasOf: 'base.size',
        aliasChain: ['radius.small', 'base.size'],
      },
    },
    ['family', 'dark', 'corner'].map(mode => ({
      mode,
      selectors: ["[data-theme='family-dark']"],
    }))
  )
  assert.deepEqual(themes['lime-light']['control.small.radius'], {
    value: 8,
    unit: 'px',
  })
  assert.equal(themes['family-dark']['control.small.radius'].value, 5)
  assert.equal('base.size' in themes['lime-light'], false)
})

test('exports sRGB alpha and converts OKLCH without treating it as sRGB', () => {
  const themes = generate({
    'color.surface': {
      $value: { colorSpace: 'srgb', components: [1, 0.5, 0], alpha: 0.5 },
    },
    'color.content': {
      $value: { colorSpace: 'oklch', components: [0.5, 0, 0], alpha: 1 },
    },
  })
  assert.deepEqual(themes['lime-light']['color.surface'], [128, 255, 128, 0])
  assert.deepEqual(themes['lime-light']['color.content'], [255, 99, 99, 99])
})

test('fails on missing aliases and cycles instead of silently emitting a value', () => {
  assert.throws(() => generate({ a: { aliasOf: 'missing' } }), /Missing token/)
  assert.throws(
    () => generate({ a: { aliasOf: 'b' }, b: { aliasOf: 'a' } }),
    /Circular token/
  )
})

test('compact diff-over-lime-light preserves tombstones and round-trips cleanly', () => {
  const full = {
    'lime-light': { a: 1, b: [255, 1, 2, 3], onlyBase: { x: 1 } },
    'cobalt-dark': { a: 1, b: [255, 4, 5, 6], extra: 'ok' },
  }
  const compact = compactThemes(full)
  assert.deepEqual(compact['cobalt-dark'], {
    b: [255, 4, 5, 6],
    extra: 'ok',
    onlyBase: null,
  })
  assert.deepEqual(expandThemes(compact), full)
})
