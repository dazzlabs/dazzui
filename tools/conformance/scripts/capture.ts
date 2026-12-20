import { isAbsolute, relative, resolve } from 'node:path'
import sharp from 'sharp'
import type { Readings, Scenes, Scope } from '../src/lib/model.ts'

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

/** Enforce the requested matrix before publishing and again before checking.
 * Increments may retain more data. Only return the requested slice. */
export async function validateCapture(
  root: string,
  platform: string,
  source: Readings,
  contract: Scenes,
  scope: Scope,
  commit: string,
  published = false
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
  const seen = new Set<string>()
  async function verify(file: string | undefined, context: string) {
    if (!scope.images) return
    if (!file) return fail(`${context}: missing image`)
    if (seen.has(file)) return
    try {
      await decode(imagePath(root, file))
    } catch (error) {
      fail(`${context}: unreadable image ${file} (${error})`)
    }
    seen.add(file)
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
      await verify(file, label)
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
        await verify(reading.image, theme + ' ' + address)
        readings[address] = reading
        count++
      }
      if (!count) fail(`${label}: no measured specimens`)
    }
    result.themes[theme] = readings
    result.scenes[theme] = images
  }
  return result
}
