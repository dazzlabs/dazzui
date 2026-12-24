import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { isDeepStrictEqual } from 'node:util'

import type { Readings, Run, Scenes, Tolerances } from '../src/lib/model.ts'
import { colourDistance } from '../src/lib/verdict.ts'
import {
  DecodeCache,
  DEFAULT_CONCURRENCY,
  imagePath,
  mapPool,
  type Raster,
  validateCapture,
} from './capture.ts'

const json = <T>(path: string): T => JSON.parse(readFileSync(path, 'utf8'))

export async function loadCapture(dir: string) {
  const run = json<Run>(join(dir, 'run.json'))
  const scope = run.scope
  if (
    !scope ||
    !run.revision ||
    !scope.profile?.trim() ||
    typeof scope.images !== 'boolean'
  )
    throw new Error(
      `${dir}: missing capture manifest. Recollect with scripts/collect.mjs.`
    )
  const scenes = json<Scenes>(join(dir, 'scenes.json'))
  const tolerances = json<Tolerances>(join(dir, 'tolerances.json'))
  if (!(tolerances.image > 0 && tolerances.image <= 1))
    throw new Error('Invalid image threshold')
  for (const list of [
    scope.platforms,
    scope.themes,
    scope.scenes,
    run.platforms,
  ])
    if (
      !Array.isArray(list) ||
      !list.length ||
      new Set(list).size !== list.length ||
      list.some(id => !id)
    )
      throw new Error('Empty or duplicate capture selection')
  if (
    !run.platforms.includes('react') ||
    !scope.platforms.every(p => run.platforms.includes(p)) ||
    (!run.incremental && !isDeepStrictEqual(scope.platforms, run.platforms))
  )
    throw new Error('Requested platforms do not match the published run')
  const platforms = [...new Set(['react', ...scope.platforms])]
  for (const platform of platforms)
    if (!/^[a-z][a-z0-9-]*$/.test(platform))
      throw new Error('Invalid platform name')
  const readings: Record<string, Readings> = {}
  const perPlatformConcurrency = Math.max(
    1,
    Math.floor(DEFAULT_CONCURRENCY / platforms.length)
  )
  await Promise.all(
    platforms.map(async platform => {
      const root = join(dir, platform)
      const r = json<Readings>(join(root, 'readings.json'))
      const stamp = run.snapshots?.[platform]
      if (
        !stamp ||
        stamp.collected !== r.collected ||
        stamp.commit !== r.commit
      )
        throw new Error(`${platform}: stale snapshot`)
      readings[platform] = await validateCapture(
        root,
        platform,
        r,
        scenes,
        scope,
        run.commit,
        true,
        { fullDecode: false, concurrency: perPlatformConcurrency }
      )
    })
  )
  function unchanged() {
    if (json<Run>(join(dir, 'run.json')).revision !== run.revision)
      throw new Error(`${dir}: run changed during verification`)
  }
  unchanged()
  return {
    dir,
    run,
    scope,
    readings,
    scenes,
    tolerances,
    unchanged,
    cache: new DecodeCache(),
    majorityCache: new Map<string, Promise<string | null>>(),
  }
}

type Capture = Awaited<ReturnType<typeof loadCapture>>

/** Compare at native resolution. A thin outline must not disappear in the
 * average of a large canvas. Ignore rounding and hidden RGB under alpha. */
export function similarity(a: Raster, b: Raster) {
  const { width, height } = a.info
  if (width !== b.info.width || height !== b.info.height) return 0
  if (a.data.equals(b.data)) return 1
  const size = 32
  const columns = Math.ceil(width / size)
  const tiles = new Uint16Array(columns * Math.ceil(height / size))
  let changed = 0,
    peak = 0
  for (let y = 0, i = 0; y < height; y++) {
    for (let x = 0; x < width; x++, i += 4) {
      const alpha = a.data[i + 3]!,
        beta = b.data[i + 3]!
      let different = Math.abs(alpha - beta) > 2
      for (let c = 0; c < 3 && !different; c++)
        different =
          Math.abs(a.data[i + c]! * alpha - b.data[i + c]! * beta) > 2 * 255
      if (!different) continue
      changed++
      const tile = Math.floor(y / size) * columns + Math.floor(x / size)
      peak = Math.max(peak, ++tiles[tile]!)
    }
  }
  return 1 - Math.max(changed / (width * height), peak / (size * size))
}

export function checkHistory(before: Capture, after: Capture) {
  if (before.run.revision === after.run.revision)
    throw new Error('Cannot compare a capture to itself')
  if (!before.scope.images || !after.scope.images)
    throw new Error('History requires screenshots in both runs')
  if (before.scope.profile !== after.scope.profile)
    throw new Error('Capture profiles differ')
  for (const field of ['platforms', 'themes', 'scenes'] as const)
    for (const id of after.scope[field])
      if (!before.scope[field].includes(id))
        throw new Error(`Historical run lacks ${field}: ${id}`)
  const selected = (capture: Capture) =>
    capture.scenes.stories
      .flatMap(s => s.scenes)
      .filter(s => after.scope.scenes.includes(s.id))
  if (!isDeepStrictEqual(selected(before), selected(after)))
    throw new Error('Historical scene contract differs')
}

/** Cross-platform checks compare crops with a shared face. History also
 * checks the whole scene, including whitespace, shadows and focus rings. */
export async function compareImages(
  before: Capture,
  after: Capture,
  platform: string
) {
  const history = before !== after
  const a = before.readings[history ? platform : 'react']!
  const b = after.readings[platform]!
  const label = platform + (history ? ' history' : ' vs React')
  if (!a || a.font !== b.font || a.scale !== b.scale || (!history && !a.font))
    throw new Error(`${label}: incompatible scale or font`)
  const structuralDifferences: string[] = []
  const pairs: { id: string; left: string; right: string }[] = []
  const leftRoot = join(before.dir, a.platform)
  const rightRoot = join(after.dir, b.platform)
  for (const theme of after.scope.themes) {
    if (history)
      for (const id of after.scope.scenes)
        pairs.push({
          id: theme + ' ' + id,
          left: imagePath(leftRoot, a.scenes[theme]![id]!),
          right: imagePath(rightRoot, b.scenes[theme]![id]!),
        })
    const left = a.themes[theme]!,
      right = b.themes[theme]!
    const addresses = history
      ? new Set([...Object.keys(left), ...Object.keys(right)])
      : Object.keys(left)
    for (const address of addresses) {
      const id = theme + ' ' + address
      const prior = left[address],
        current = right[address]
      if (!prior || !current) {
        if (history)
          structuralDifferences.push(`${id} specimen coverage changed`)
        continue
      }
      if (history)
        for (const [property, value] of Object.entries(prior.values))
          if (value != null && current.values[property] == null)
            structuralDifferences.push(`${id} ${property} became unread`)
      pairs.push({
        id,
        left: imagePath(leftRoot, prior.image!),
        right: imagePath(rightRoot, current.image!),
      })
    }
  }
  const compared = pairs.length
  if (!compared) throw new Error(`${label}: no comparable images`)
  const pixelDifferences = (
    await mapPool(pairs, DEFAULT_CONCURRENCY, async ({ id, left, right }) => {
      const [expected, actual] = await Promise.all([
        before.cache.get(left),
        after.cache.get(right),
      ])
      const score = similarity(expected, actual)
      if (score < after.tolerances.image) {
        const dims = (r: Raster) => `${r.info.width}x${r.info.height}`
        return `${id} image ${score.toFixed(4)} < ${after.tolerances.image} (${dims(expected)} vs ${dims(actual)})`
      }
      return null
    })
  ).filter((diff): diff is string => diff !== null)
  const differences = [...structuralDifferences, ...pixelDifferences]
  console.log(
    `${label}: ${compared} image pairs, ${differences.length} differences`
  )
  for (const diff of differences.slice(0, 20)) console.error('  ' + diff)
  return differences.length === 0
}

/** A majority of opaque pixels is unambiguous for a flat surface. Do not
 * infer text, translucent washes or strokes from the background. */
function majority(capture: Capture, root: string, file: string) {
  const full = imagePath(root, file)
  let pending = capture.majorityCache.get(full)
  if (!pending) {
    pending = (async () => {
      const { data } = await capture.cache.get(full)
      let candidate = 0,
        count = 0
      for (let i = 0; i < data.length; i += 4) {
        const pixel = data.readUInt32BE(i)
        if (count === 0) candidate = pixel
        count += pixel === candidate ? 1 : -1
      }
      if ((candidate & 255) !== 255) return null
      let matches = 0
      for (let i = 0; i < data.length; i += 4)
        if (data.readUInt32BE(i) === candidate) matches++
      return matches > data.length / 8
        ? '#' + (candidate >>> 8).toString(16).padStart(6, '0')
        : null
    })()
    capture.majorityCache.set(full, pending)
  }
  return pending
}

/** An independent colour probe when text rasterization is not comparable. */
export async function compareFills(capture: Capture, platform: string) {
  const { dir, readings, scope, tolerances } = capture
  const ref = readings.react!,
    impl = readings[platform]!
  const jobs: {
    theme: string
    address: string
    fill: string
    refImage: string
    implImage: string
  }[] = []
  for (const theme of scope.themes) {
    for (const [address, entry] of Object.entries(ref.themes[theme]!)) {
      const fill = entry.values.fill
      const other = impl.themes[theme]![address]
      if (!other || typeof fill !== 'string' || !/^#[0-9a-f]{6}$/i.test(fill))
        continue
      jobs.push({
        theme,
        address,
        fill,
        refImage: entry.image!,
        implImage: other.image!,
      })
    }
  }
  const refRoot = join(dir, 'react')
  const implRoot = join(dir, platform)
  const outcomes = await mapPool(
    jobs,
    DEFAULT_CONCURRENCY,
    async ({ theme, address, fill, refImage, implImage }) => {
      const expected = await majority(capture, refRoot, refImage)
      if (!expected || colourDistance(expected, fill)! >= tolerances.colour)
        return { kind: 'skip' as const }
      const actual = await majority(capture, implRoot, implImage)
      if (!actual) return { kind: 'unknown' as const }
      if (colourDistance(expected, actual)! >= tolerances.colour)
        return {
          kind: 'diff' as const,
          diff: `${theme} ${address} background ${expected} vs ${actual}`,
        }
      return { kind: 'match' as const }
    }
  )
  const differences: string[] = []
  let compared = 0,
    unknown = 0
  for (const outcome of outcomes) {
    if (outcome.kind === 'unknown') unknown++
    else if (outcome.kind === 'match') compared++
    else if (outcome.kind === 'diff') {
      compared++
      differences.push(outcome.diff)
    }
  }
  console.log(
    `${platform}: ${compared} flat fills compared, ${unknown} inconclusive, ${differences.length} differences`
  )
  for (const diff of differences.slice(0, 20)) console.error('  ' + diff)
  return differences.length === 0
}
