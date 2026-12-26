import assert from 'node:assert/strict'
import sharp from 'sharp'

// The same glyphs on adjacent lines have the same ascent. Subtracting the
// first painted scanlines cancels it and gives the baseline distance.
export async function inspectSheet(file, suite) {
  const {
    data,
    info: { width, height },
  } = await sharp(file)
    .flatten({ background: 'white' })
    .removeAlpha()
    .toColourspace('srgb')
    .raw()
    .toBuffer({ resolveWithObject: true })
  const scale = width / 576
  assert.ok(Number.isInteger(width / 2) && scale >= 1, 'Invalid capture width')
  assert.equal(height, Math.round(suite.height * scale), file)
  const variants = []
  for (let column = 0; column < 2; column++) {
    const origin = (column * width) / 2
    const metrics = {}
    for (const row of suite.rows) {
      const y0 = Math.round((row.top - 5) * scale)
      const y1 = Math.round((row.top + 5 + 20 * (row.lines ?? 1)) * scale)
      let hasEmoji = false
      let left = width,
        right = 0
      const bands = []
      for (let y = y0; y < y1; y++) {
        let first = width,
          last = 0
        for (let x = origin; x < origin + width / 2; x++) {
          const offset = (y * width + x) * 3
          const r = data[offset],
            g = data[offset + 1],
            b = data[offset + 2]
          if (r > 180 && g > 70 && r - b > 100) hasEmoji = true
          if (r * 0.2126 + g * 0.7152 + b * 0.0722 >= 220) continue
          left = Math.min(left, x)
          right = Math.max(right, x + 1)
          first = Math.min(first, x)
          last = x + 1
        }
        if (!last) continue
        if (!bands.length || y - bands.at(-1).end >= 3 * scale)
          bands.push({ start: y, left: width, right: 0 })
        bands.at(-1).end = y + 1
        bands.at(-1).left = Math.min(first, bands.at(-1).left)
        bands.at(-1).right = Math.max(last, bands.at(-1).right)
      }
      const key =
        (typeof file === 'string' ? file : 'sheet') +
        ' ' +
        column +
        '-' +
        row.id
      assert.ok(bands.length, key + ' missing ink')
      if (row.id === 'emoji') assert.ok(hasEmoji, key + ' missing colour emoji')
      const start = bands[0].start
      const end = bands.at(-1).end
      assert.ok(start > y0 && end < y1, key + ' touches adjacent row')
      const bounds = [
        (left - origin) / scale - 8,
        start / scale - row.top,
        (right - left) / scale,
        (end - start) / scale,
      ]
      assert.ok(
        bounds[0] >= -2 && bounds[0] + bounds[2] <= row.width + 1,
        key + ' overflow ' + bounds
      )
      const gaps = bands
        .slice(1)
        .map((band, i) => (band.start - bands[i].start) / scale)
      if (row.lines) {
        assert.equal(bands.length, row.lines, key + ' wrong line count')
        if (row.id !== 'unit')
          for (const gap of gaps)
            assert.ok(
              Math.abs(gap - 20) <= 1 / scale,
              key + ' baseline gap ' + gap
            )
      }
      if (row.id === 'unit') {
        // If the non-breaking space is replaced, only GB fits on the last line.
        const [first, last] = bands.map(b => b.right - b.left)
        assert.ok(last > first * 0.65, key + ' split the value from its unit')
      }
      if (row.id === 'file')
        assert.ok(bounds[2] > row.width * 0.7, key + ' truncated too early')
      metrics[row.id] = { bounds, gaps }
    }
    const edge = id => metrics[id].bounds[0] + metrics[id].bounds[2]
    const shift = edge('zeros') - edge('ones')
    const amountShift = edge('amountMixed') - edge('amountOnes')
    variants.push({ metrics, shift, amountShift })
  }
  return { scale, variants }
}

// A single device pixel can be the rounding of either trailing edge.
export function digitDifferences(name, result) {
  return result.variants.flatMap(({ shift, amountShift }, index) => {
    const font = index === 0 ? 'default' : 'Arial'
    return Object.entries({ clock: shift, amount: amountShift })
      .filter(([, delta]) => Math.abs(delta) * result.scale > 1)
      .map(([sample, delta]) => `${name}: ${font} ${sample} moved ${delta}`)
  })
}
