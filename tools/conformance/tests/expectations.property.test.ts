import assert from 'node:assert/strict'
import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { test } from 'node:test'

import {
  baseline,
  contractAddresses,
  deadLines,
  EVERY,
  format,
  hold,
  type Line,
  measure,
  parse,
  prune,
} from '../src/lib/expectations.ts'
import type { Readings, Scenes, Tolerances } from '../src/lib/model.ts'
import { similarity } from '../scripts/visual.ts'

/** Deterministic PRNG (Mulberry32) so property tests are fast and reproducible. */
function mulberry32(seed: number) {
  let state = seed >>> 0
  return () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = Math.imul(state ^ (state >>> 15), 1 | state)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

const pick = <T>(rng: () => number, items: readonly T[]): T =>
  items[Math.floor(rng() * items.length)]!

const tolerances: Tolerances = {
  length: 0.5,
  colour: 0.02,
  image: 0.98,
  kinds: {
    width: 'length',
    height: 'length',
    corner: 'length',
    fill: 'colour',
    shadow: 'discrete',
  },
}

const THEMES = [
  'lime-light',
  'lime-dark',
  'cobalt-light',
  'cobalt-dark',
  'ember-light',
]
const ADDRESSES = [
  'button/preview/0',
  'button/0/1',
  'button/2/9',
  'button/2/10',
  'select/1/1',
  'toast/0/7',
]
const PROPS = ['width', 'height', 'corner', 'fill', 'shadow', EVERY]

function makeReadings(
  role: Readings['role'],
  themes: Readings['themes']
): Readings {
  return {
    platform: role === 'reference' ? 'react' : 'probe',
    title: role,
    role,
    collected: '2026-01-01',
    commit: 'abc1234',
    scale: 2,
    font: null,
    themes,
    scenes: {},
  }
}

function makeRaster(
  width: number,
  height: number,
  fill: [number, number, number, number]
) {
  const data = Buffer.alloc(width * height * 4)
  for (let i = 0; i < data.length; i += 4) {
    data[i] = fill[0]
    data[i + 1] = fill[1]
    data[i + 2] = fill[2]
    data[i + 3] = fill[3]
  }
  return {
    data,
    info: {
      width,
      height,
      channels: 4 as const,
      format: 'raw',
      premultiplied: false,
      size: data.length,
      hasAlpha: true,
    },
  }
}

test('BP5: parse(format(lines)) round-trips and is idempotent over 100 random tables', () => {
  const rng = mulberry32(0x5eed0001)
  const header = ['# generated test', '# second comment line']
  for (let trial = 0; trial < 100; trial++) {
    const count = Math.floor(rng() * 25)
    const seen = new Set<string>()
    const lines: Line[] = []
    for (let i = 0; i < count; i++) {
      const line: Line = {
        theme: rng() < 0.4 ? EVERY : pick(rng, THEMES),
        address: pick(rng, ADDRESSES),
        property: pick(rng, PROPS),
      }
      const id = `${line.theme} ${line.address} ${line.property}`
      if (seen.has(id)) continue
      seen.add(id)
      lines.push(line)
    }
    const serialized = format(header, lines)
    const reparsed = parse(serialized)
    assert.equal(reparsed.length, lines.length)
    assert.deepEqual(
      new Set(reparsed.map(l => `${l.theme} ${l.address} ${l.property}`)),
      seen
    )
    assert.equal(format(header, reparsed), serialized)
  }
})

test('BP5: hold(baseline(m), m) always yields zero unexpected and zero stale over 100 random runs', () => {
  const rng = mulberry32(0x5eed0002)
  for (let trial = 0; trial < 100; trial++) {
    const themeCount = 1 + Math.floor(rng() * 4)
    const selectedThemes = THEMES.slice(0, themeCount)
    const refThemes: Readings['themes'] = {}
    const implThemes: Readings['themes'] = {}
    const known = new Set<string>()
    for (const theme of selectedThemes) {
      refThemes[theme] = {}
      implThemes[theme] = {}
      for (const address of ADDRESSES) {
        known.add(address)
        refThemes[theme]![address] = {
          box: { width: 80, height: 32 },
          values: {
            corner: 6,
            fill: '#2563eb',
            shadow: 'none',
          },
        }
        const roll = rng()
        if (roll < 0.15) continue // missing specimen
        implThemes[theme]![address] = {
          box: {
            width: rng() < 0.3 ? 84 : 80.2,
            height: rng() < 0.2 ? 36 : 32,
          },
          values: {
            corner: rng() < 0.2 ? null : rng() < 0.4 ? 10 : 6.1,
            fill: rng() < 0.2 ? null : rng() < 0.3 ? '#ef4444' : '#2563eb',
            shadow: rng() < 0.25 ? '0 1px 2px #000' : 'none',
          },
        }
      }
    }
    const m = measure(
      makeReadings('reference', refThemes),
      makeReadings('implementation', implThemes),
      tolerances
    )
    const base = baseline(m)
    assert.deepEqual(hold(base, m, known), {
      unexpected: [],
      stale: [],
      unknown: [],
    })
    assert.deepEqual(prune(base, m, known), base)
  }
})

test('BP5: prune monotonicity — null, omitted, or missing measurements never retire an expectation', () => {
  const rng = mulberry32(0x5eed0003)
  for (let trial = 0; trial < 80; trial++) {
    const refThemes: Readings['themes'] = {}
    const implThemes: Readings['themes'] = {}
    const known = new Set(ADDRESSES)
    for (const theme of THEMES.slice(0, 3)) {
      refThemes[theme] = {}
      implThemes[theme] = {}
      for (const address of ADDRESSES) {
        refThemes[theme]![address] = {
          box: { width: 64, height: 28 },
          values: { corner: 6, fill: '#2563eb', shadow: 'none' },
        }
        implThemes[theme]![address] = {
          box: { width: 64, height: 28 },
          values: {
            corner: rng() < 0.5 ? null : 6,
            fill: rng() < 0.5 ? null : '#2563eb',
            shadow: rng() < 0.5 ? null : 'none',
          },
        }
        // Randomly omit some properties completely or drop the specimen.
        if (rng() < 0.3) delete implThemes[theme]![address]!.values.corner
        if (rng() < 0.3) delete implThemes[theme]![address]!.values.fill
        if (rng() < 0.2) delete refThemes[theme]![address]!.values.shadow
        if (rng() < 0.15) delete implThemes[theme]![address]
      }
    }
    const m = measure(
      makeReadings('reference', refThemes),
      makeReadings('implementation', implThemes),
      tolerances
    )
    for (const theme of THEMES.slice(0, 3)) {
      for (const address of ADDRESSES) {
        for (const property of ['corner', 'fill', 'shadow']) {
          const refVal = refThemes[theme]![address]?.values[property]
          const implEntry = implThemes[theme]![address]
          const implVal = implEntry?.values[property]
          const unmeasured =
            implEntry === undefined ||
            implVal === undefined ||
            implVal === null ||
            refVal === undefined ||
            refVal === null
          if (!unmeasured) continue
          const line: Line = { theme, address, property }
          const held = hold([line], m, known)
          assert.deepEqual(
            held.stale,
            [],
            `Unmeasured ${theme} ${address} ${property} must not be stale`
          )
          assert.deepEqual(
            prune([line], m, known),
            [line],
            `Unmeasured ${theme} ${address} ${property} must not be pruned`
          )
        }
      }
    }
  }
})

test('BP5: D15 dead addresses are flagged in hold() and removed by prune(), and committed expectations have 0 dead lines', () => {
  const scenes: Scenes = {
    stories: [
      {
        id: 'button',
        name: 'Button',
        summary: 'Button',
        scenes: [
          {
            id: 'button/2',
            title: 'Sizes',
            specimens: [
              { address: 'button/2/0', component: 'button', axes: {} },
              { address: 'button/2/1', component: 'button', axes: {} },
            ],
          },
        ],
      },
    ],
  }
  const known = contractAddresses(scenes)
  const ref = makeReadings('reference', {
    'lime-light': {
      'button/2/0': { box: { width: 40, height: 24 }, values: { corner: 6 } },
      'button/2/1': { box: { width: 40, height: 24 }, values: { corner: 6 } },
    },
  })
  const impl = makeReadings('implementation', {
    'lime-light': {
      'button/2/0': { box: { width: 48, height: 24 }, values: { corner: 6 } },
      'button/2/1': { box: { width: 40, height: 24 }, values: { corner: 6 } },
    },
  })
  const m = measure(ref, impl, tolerances)
  const lines = parse(
    '* button/2/0 width\n* button/2/3 width\nlime-light button/5/6 width\n'
  )
  assert.deepEqual(deadLines(lines, known), [
    { theme: '*', address: 'button/2/3', property: 'width' },
    { theme: 'lime-light', address: 'button/5/6', property: 'width' },
  ])
  const held = hold(lines, m, known)
  assert.deepEqual(held.unexpected, [])
  assert.deepEqual(held.stale, [])
  assert.deepEqual(held.unknown, [
    { theme: '*', address: 'button/2/3', property: 'width' },
    { theme: 'lime-light', address: 'button/5/6', property: 'width' },
  ])
  assert.deepEqual(prune(lines, m, known), [
    { theme: '*', address: 'button/2/0', property: 'width' },
  ])

  // Real repository invariant: zero dead expectation addresses across every platform file.
  const root = join(import.meta.dirname, '..')
  const realScenes = JSON.parse(
    readFileSync(join(root, 'scenes.json'), 'utf8')
  ) as Scenes
  const realKnown = contractAddresses(realScenes)
  const expectationsDir = join(root, 'expectations')
  for (const file of readdirSync(expectationsDir).filter(f =>
    f.endsWith('.txt')
  )) {
    const parsed = parse(readFileSync(join(expectationsDir, file), 'utf8'))
    assert.deepEqual(
      deadLines(parsed, realKnown),
      [],
      `${file} contains dead expectation addresses absent from scenes.json`
    )
  }
})

test('BP5: visual similarity invariants (symmetry, identity, 1px border survives averaging, alpha=0 invariance)', () => {
  const rng = mulberry32(0x5eed0004)
  for (let trial = 0; trial < 30; trial++) {
    const width = 64 + Math.floor(rng() * 576) // up to 640px
    const height = 32 + Math.floor(rng() * 96)
    const r = Math.floor(rng() * 256)
    const g = Math.floor(rng() * 256)
    const b = Math.floor(rng() * 256)
    const a = makeRaster(width, height, [r, g, b, 255])
    const copy = makeRaster(width, height, [r, g, b, 255])
    assert.equal(similarity(a, copy), 1)

    // Different dimensions always score 0.
    const narrower = makeRaster(width - 1, height, [r, g, b, 255])
    assert.equal(similarity(a, narrower), 0)
    assert.equal(similarity(narrower, a), 0)

    // A 1px contrasting vertical border across the canvas must never average away.
    const withLine = makeRaster(width, height, [r, g, b, 255])
    const lineX = Math.floor(rng() * width)
    const lr = (r + 128) & 255
    const lg = (g + 128) & 255
    const lb = (b + 128) & 255
    for (let y = 0; y < height; y++) {
      const idx = (y * width + lineX) * 4
      withLine.data[idx] = lr
      withLine.data[idx + 1] = lg
      withLine.data[idx + 2] = lb
    }
    const score = similarity(a, withLine)
    assert.equal(score, similarity(withLine, a), 'similarity must be symmetric')
    assert.ok(
      score < 0.98,
      `1px border at x=${lineX} on ${width}x${height} averaged away: score=${score}`
    )

    // Alpha=0 invariance: arbitrary RGB bytes under alpha=0 are indistinguishable.
    const t1 = makeRaster(48, 32, [0, 0, 0, 0])
    const t2 = makeRaster(48, 32, [0, 0, 0, 0])
    for (let i = 0; i < t1.data.length; i += 4) {
      t1.data[i] = Math.floor(rng() * 256)
      t1.data[i + 1] = Math.floor(rng() * 256)
      t1.data[i + 2] = Math.floor(rng() * 256)
      t1.data[i + 3] = 0
      t2.data[i] = Math.floor(rng() * 256)
      t2.data[i + 1] = Math.floor(rng() * 256)
      t2.data[i + 2] = Math.floor(rng() * 256)
      t2.data[i + 3] = 0
    }
    assert.equal(similarity(t1, t2), 1)
  }
})
