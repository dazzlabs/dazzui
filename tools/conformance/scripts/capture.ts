import { availableParallelism } from 'node:os'
import { isAbsolute, relative, resolve } from 'node:path'
import sharp from 'sharp'
import type { Readings, Scenes, Scope } from '../src/lib/model.ts'

export const DEFAULT_CONCURRENCY = Math.max(1, availableParallelism())

/** Run async work over `items` with bounded concurrency, preserving order. */
export async function mapPool<T, R>(
  items: readonly T[],
  concurrency: number,
  fn: (item: T, index: number) => Promise<R>
): Promise<R[]> {
  if (!items.length) return []
  const limit = Math.max(1, Math.min(concurrency, items.length))
  const results = Array.from<R>({ length: items.length })
  let next = 0
  await Promise.all(
    Array.from({ length: limit }, async () => {
      while (true) {
        const index = next++
        if (index >= items.length) return
        results[index] = await fn(items[index]!, index)
      }
    })
  )
  return results
}

export function imagePath(root: string, file: string) {
  const path = resolve(root, file)
  const rel = relative(root, path)
  if (
    isAbsolute(file) ||
    rel.startsWith('..') ||
    isAbsolute(rel) ||
    !file.endsWith('.png')
  )
    throw new Error(`Invalid PNG path: ${file}`)
  return path
}

/** Validate PNG header metadata without decompressing RGBA pixels. */
export async function verifyImageHeader(file: string) {
  const meta = await sharp(file, { failOn: 'warning' }).metadata()
  if (
    meta.format !== 'png' ||
    (meta.pages ?? 1) !== 1 ||
    !meta.width ||
    !meta.height
  )
    throw new Error(`Expected one PNG: ${file}`)
  return meta
}

export async function decode(file: string) {
  const image = sharp(file, { failOn: 'warning' })
  const meta = await image.metadata()
  if (meta.format !== 'png' || (meta.pages ?? 1) !== 1)
    throw new Error(`Expected one PNG: ${file}`)
  return image
    .toColourspace('srgb')
    .ensureAlpha()
    .raw()
    .toBuffer({ resolveWithObject: true })
}

export type Raster = Awaited<ReturnType<typeof decode>>

/** Bounded-byte LRU cache for decoded PNG buffers so shared references decode once. */
export class DecodeCache {
  private readonly maxBytes: number
  private bytes = 0
  private readonly entries = new Map<string, { size: number; raster: Raster }>()
  private readonly inflight = new Map<string, Promise<Raster>>()

  constructor(maxBytes = 256 * 1024 * 1024) {
    this.maxBytes = maxBytes
  }

  async get(file: string): Promise<Raster> {
    const cached = this.entries.get(file)
    if (cached) {
      // Refresh LRU recency.
      this.entries.delete(file)
      this.entries.set(file, cached)
      return cached.raster
    }
    let pending = this.inflight.get(file)
    if (!pending) {
      pending = decode(file)
      this.inflight.set(file, pending)
    }
    try {
      const raster = await pending
      const size = raster.data.byteLength
      if (size <= this.maxBytes && !this.entries.has(file)) {
        while (this.bytes + size > this.maxBytes && this.entries.size > 0) {
          const oldestKey = this.entries.keys().next().value!
          const oldest = this.entries.get(oldestKey)!
          this.entries.delete(oldestKey)
          this.bytes -= oldest.size
        }
        this.entries.set(file, { size, raster })
        this.bytes += size
      }
      return raster
    } finally {
      this.inflight.delete(file)
    }
  }
}

export interface ValidateOptions {
  /** Decode full RGBA pixels instead of validating PNG headers only. */
  fullDecode?: boolean
  concurrency?: number
}

/** Enforce the requested matrix before publishing and again before checking.
 * Increments may retain more data. Only return the requested slice. */
export async function validateCapture(
  root: string,
  platform: string,
  source: Readings,
  contract: Scenes,
  scope: Scope,
  commit: string,
  published = false,
  options: ValidateOptions = {}
): Promise<Readings> {
  const fail = (reason: string): never => {
    throw new Error(`${platform}: ${reason}`)
  }
  if (
    source.platform !== platform ||
    source.role !== (platform === 'react' ? 'reference' : 'implementation')
  )
    fail('wrong platform or role')
  if (!Number.isFinite(source.scale) || source.scale <= 0) fail('invalid scale')
  if (!commit || commit === 'unknown' || source.commit !== commit)
    fail('capture commit mismatch')
  const scenes = new Map(
    contract.stories.flatMap(s => s.scenes.map(c => [c.id, c] as const))
  )
  const pendingImages = new Map<string, string>()
  function queueVerify(file: string | undefined, context: string) {
    if (!scope.images) return
    if (!file) return fail(`${context}: missing image`)
    if (!pendingImages.has(file)) pendingImages.set(file, context)
  }
  const result: Readings = { ...source, themes: {}, scenes: {} }
  for (const theme of scope.themes) {
    const entries = source.themes[theme] ?? fail(`missing theme ${theme}`)
    const readings: Readings['themes'][string] = {}
    const images: Record<string, string> = {}
    for (const id of scope.scenes) {
      const scene = scenes.get(id) ?? fail(`unknown scene ${id}`)
      const label = theme + ' ' + id
      if (published) {
        const snapshot = source.snapshots?.[theme]?.[id]
        if (
          !snapshot ||
          snapshot.commit !== commit ||
          snapshot.collected !== source.collected
        )
          fail(`${label}: stale or missing scene snapshot`)
      }
      const file = source.scenes[theme]?.[id]
      queueVerify(file, label)
      if (file) images[id] = file
      let count = 0
      for (const specimen of scene.specimens) {
        const address = specimen.address
        const reading = entries[address]
        if (!reading) {
          if (
            source.role === 'reference' &&
            !source.undrawn?.[theme]?.includes(address)
          )
            fail(`${theme} ${address}: missing reference specimen`)
          // Missing implementation specimens are held against explicit * lines.
          continue
        }
        if (
          ![reading.box.width, reading.box.height].every(
            n => Number.isFinite(n) && n >= 0
          )
        )
          fail(`${theme} ${address}: invalid box`)
        queueVerify(reading.image, theme + ' ' + address)
        readings[address] = reading
        count++
      }
      if (!count) fail(`${label}: no measured specimens`)
    }
    result.themes[theme] = readings
    result.scenes[theme] = images
  }
  if (pendingImages.size) {
    const check = options.fullDecode ? decode : verifyImageHeader
    const concurrency = options.concurrency ?? DEFAULT_CONCURRENCY
    await mapPool(
      [...pendingImages.entries()],
      concurrency,
      async ([file, context]) => {
        try {
          await check(imagePath(root, file))
        } catch (error) {
          fail(`${context}: unreadable image ${file} (${error})`)
        }
      }
    )
  }
  return result
}
