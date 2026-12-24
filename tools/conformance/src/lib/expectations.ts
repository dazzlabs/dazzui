import type { Readings, Scenes, Tolerances } from './model'
import { checks } from './verdict.ts'

/*
 * The checks a platform fails today, as `expectations/<platform>.txt` lists
 * them, and how a run is held to that list. See specs/conformance.md.
 *
 * A line is `theme address property`. Two shorthands keep the file an
 * account a person can read: `*` for the theme is every theme the run
 * measured — which is what nearly every structural difference is — and `*`
 * for the property is a specimen missing as a whole.
 */

export const EVERY = '*'

export interface Line {
  theme: string
  address: string
  property: string
}

const key = ({ theme, address, property }: Line) =>
  `${theme} ${address} ${property}`

export function parse(text: string): Line[] {
  const lines: Line[] = []
  for (const raw of text.split('\n')) {
    const line = raw.replace(/#.*/, '').trim()
    if (!line) continue
    const [theme, address, property, ...rest] = line.split(/\s+/)
    if (!theme || !address || !property || rest.length)
      throw new Error(`Not an expectation: ${raw}`)
    lines.push({ theme, address, property })
  }
  return lines
}

/** What a run measured of one implementation, and every check it failed. */
export interface Measured {
  themes: readonly string[]
  /** Addresses the reference read, by theme: what could be held to. */
  held: ReadonlyMap<string, ReadonlySet<string>>
  /** `theme address property` for every off check, `theme address *` for every missing specimen. */
  failing: ReadonlySet<string>
  /** Only positive evidence can retire an expectation. */
  passed: ReadonlySet<string>
  unread: ReadonlySet<string>
}

export function measure(
  reference: Readings,
  implementation: Readings,
  tolerances: Tolerances
): Measured {
  const themes = Object.keys(implementation.themes).filter(
    theme => reference.themes[theme]
  )
  if (!themes.length) throw new Error('No shared themes')
  const passed = new Set<string>()
  const unread = new Set<string>()
  const held = new Map<string, Set<string>>()
  const failing = new Set<string>()
  for (const theme of themes) {
    const addresses = Object.keys(reference.themes[theme]!)
    if (!addresses.length) throw new Error(`No reference specimens in ${theme}`)
    held.set(theme, new Set(addresses))
    for (const address of addresses) {
      const list = checks(theme, address, reference, implementation, tolerances)
      if (list[0]?.verdict === 'missing') {
        failing.add(key({ theme, address, property: EVERY }))
        continue
      }
      passed.add(key({ theme, address, property: EVERY }))
      for (const check of list) {
        const id = key(check)
        if (check.verdict === 'off') failing.add(id)
        else if (check.verdict === 'match' || check.verdict === 'within')
          passed.add(id)
        else unread.add(id)
      }
    }
  }
  return { themes, held, failing, passed, unread }
}

/** Every specimen address defined by the shared scene contract. */
export function contractAddresses(scenes: Scenes): Set<string> {
  const addresses = new Set<string>()
  for (const story of scenes.stories)
    for (const scene of story.scenes)
      for (const specimen of scene.specimens) addresses.add(specimen.address)
  return addresses
}

/** Expectation lines whose address does not exist in the scene contract. */
export function deadLines(
  lines: readonly Line[],
  knownAddresses: ReadonlySet<string>
): Line[] {
  return lines.filter(line => !knownAddresses.has(line.address))
}

export interface Held {
  /** Failing checks no line lists. */
  unexpected: string[]
  /** Lines that no longer fail, with what now passes. */
  stale: { line: Line; passes: string[] }[]
  /** Lines naming specimen addresses absent from `scenes.json`. */
  unknown?: Line[]
}

/** A run held to a platform's lines: what fails unlisted, and what is listed and passes. */
export function hold(
  lines: readonly Line[],
  measured: Measured,
  knownAddresses?: ReadonlySet<string>
): Held {
  const listed = new Set(lines.map(key))
  const unexpected = [...measured.failing].filter(failure => {
    const [, address, property] = failure.split(' ')
    return (
      !listed.has(failure) &&
      !listed.has(key({ theme: EVERY, address: address!, property: property! }))
    )
  })
  const stale: Held['stale'] = []
  const unknown: Line[] = []
  for (const line of lines) {
    if (knownAddresses && !knownAddresses.has(line.address)) {
      unknown.push(line)
      continue
    }
    // A line about something this run did not measure says nothing either way.
    const themes = (
      line.theme === EVERY ? measured.themes : [line.theme]
    ).filter(theme => measured.held.get(theme)?.has(line.address))
    const passes = themes.filter(theme =>
      measured.passed.has(key({ ...line, theme }))
    )
    if (passes.length) stale.push({ line, passes })
  }
  return knownAddresses
    ? { unexpected: unexpected.sort(), stale, unknown }
    : { unexpected: unexpected.sort(), stale }
}

/** Lines for every failing check, `*` where a check fails in every measured theme. */
export function baseline(measured: Measured): Line[] {
  const themesOf = new Map<string, string[]>()
  for (const failure of measured.failing) {
    const [theme, address, property] = failure.split(' ')
    const at = `${address} ${property}`
    themesOf.set(at, [...(themesOf.get(at) ?? []), theme!])
  }
  const lines: Line[] = []
  for (const [at, themes] of themesOf) {
    const [address, property] = at.split(' ') as [string, string]
    if (measured.themes.length > 1 && themes.length === measured.themes.length)
      lines.push({ theme: EVERY, address, property })
    else for (const theme of themes) lines.push({ theme, address, property })
  }
  return sort(lines)
}

/**
 * What a line that now passes gives way to. Usually nothing; but a
 * specimen that stops being missing is now read, and its `*` line gives way
 * to the properties it is read to be off in, in the themes it is now read
 * in — the one way a pruned file gains lines, and one a review reads as
 * such. A `*`-theme line that still fails in some themes keeps a line for
 * each of them.
 */
export function replacing(
  line: Line,
  measured: Measured,
  knownAddresses?: ReadonlySet<string>
): Line[] {
  if (knownAddresses && !knownAddresses.has(line.address)) return []
  const [held] = hold([line], measured).stale
  if (!held) return [line]
  const still =
    line.theme === EVERY
      ? measured.themes
          .filter(theme => !held.passes.includes(theme))
          .map(theme => ({ ...line, theme }))
      : []
  if (line.property !== EVERY) return still
  const found: Line[] = []
  const failingIn = new Map<string, string[]>()
  for (const theme of held.passes)
    for (const failure of measured.failing) {
      const [t, address, property] = failure.split(' ')
      if (t !== theme || address !== line.address || property === EVERY)
        continue
      failingIn.set(property!, [...(failingIn.get(property!) ?? []), theme])
    }
  for (const [property, themes] of failingIn) {
    const everywhere =
      line.theme === EVERY &&
      measured.themes.length > 1 &&
      themes.length === measured.themes.length
    if (everywhere)
      found.push({ theme: EVERY, address: line.address, property })
    else
      for (const theme of themes)
        found.push({ theme, address: line.address, property })
  }
  return [...still, ...sort(found)]
}

/** The lines left once what now passes is taken out. */
export function prune(
  lines: readonly Line[],
  measured: Measured,
  knownAddresses?: ReadonlySet<string>
): Line[] {
  return lines.flatMap(line => replacing(line, measured, knownAddresses))
}

/** Addresses in the order a story reads — `button/2/10` after `button/2/9`. */
function sort(lines: Line[]): Line[] {
  const collator = new Intl.Collator('en', { numeric: true })
  return lines.sort(
    (a, b) =>
      collator.compare(a.address, b.address) ||
      (a.property === b.property
        ? 0
        : a.property === EVERY
          ? -1
          : b.property === EVERY
            ? 1
            : a.property.localeCompare(b.property)) ||
      (a.theme === b.theme
        ? 0
        : a.theme === EVERY
          ? -1
          : b.theme === EVERY
            ? 1
            : a.theme.localeCompare(b.theme))
  )
}

/** A platform's file: its header, then the lines, aligned. */
export function format(header: readonly string[], lines: Line[]): string {
  const width = Math.max(0, ...lines.map(line => line.theme.length))
  const addressWidth = Math.max(0, ...lines.map(line => line.address.length))
  const body = sort([...lines]).map(
    line =>
      `${line.theme.padEnd(width)}  ${line.address.padEnd(addressWidth)}  ${line.property}`
  )
  return [...header, ...(body.length ? ['', ...body] : [])].join('\n') + '\n'
}
