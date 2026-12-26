import assert from 'node:assert/strict'
import test from 'node:test'
import sharp from 'sharp'
import {
  digitDifferences,
  inspectSheet,
} from '../scripts/typography-pixels.mjs'

// Known rectangles exercise the reader independently of installed fonts.
const suite = {
  height: 170,
  rows: [
    { id: 'ones', top: 5, width: 80 },
    { id: 'zeros', top: 35, width: 80 },
    { id: 'amountOnes', top: 115, width: 80 },
    { id: 'amountMixed', top: 145, width: 80 },
    { id: 'two', top: 65, width: 80, lines: 2 },
  ],
}
async function raster({ gap = 20, delta = 0, amount = 0, empty = false } = {}) {
  const pixels = Buffer.alloc(576 * 170, 255)
  for (const x of [8, 296]) {
    for (const [top, width] of [
      [10, 28],
      [40, 28 + delta],
      [70, 32],
      [70 + gap, 32],
      [120, 45],
      [150, 45 + (x === 296 ? amount : 0)],
    ]) {
      if (empty && top === 40) continue
      for (let y = top; y < top + 10; y++)
        pixels.fill(0, y * 576 + x, y * 576 + x + width)
    }
  }
  return sharp(pixels, { raw: { width: 576, height: 170, channels: 1 } })
    .png()
    .toBuffer()
}
test('Typography reader measures painted boxes and detects moving clocks', async () => {
  const baseline = await inspectSheet(await raster(), suite)
  assert.deepEqual(baseline.variants[0].metrics.two, {
    bounds: [0, 5, 32, 30],
    gaps: [20],
  })
  assert.deepEqual(digitDifferences('host', baseline), [])
  const shifted = await inspectSheet(await raster({ delta: 2 }), suite)
  assert.equal(digitDifferences('host', shifted).length, 2)
})
test('Typography reader rejects missing glyph rows and incorrect pitch', async () => {
  await assert.rejects(
    inspectSheet(await raster({ empty: true }), suite),
    /missing ink/
  )
  await assert.rejects(
    inspectSheet(await raster({ gap: 16 }), suite),
    /baseline gap 16/
  )
})

test('Arial amounts fail independently of clocks, allowing one device pixel', async () => {
  const read = async amount =>
    digitDifferences(
      'host',
      await inspectSheet(await raster({ amount }), suite)
    )
  assert.deepEqual(await read(1), [])
  assert.deepEqual(await read(-2), ['host: Arial amount moved -2'])
})
