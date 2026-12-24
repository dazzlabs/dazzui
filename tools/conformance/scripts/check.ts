/*
 * `pnpm conformance:check`: holds the run in data/ to expectations/. Fails
 * on a check that is off or missing and not listed, and on a line that is
 * listed and now passes — so a fix deletes its lines in the same change,
 * and each file stays an honest account of what is left. See
 * specs/conformance.md.
 *
 *   node scripts/check.ts --data current --against approved
 *   node scripts/check.ts --metrics-only   explicitly check readings only
 *   node scripts/check.ts --prune       delete the lines that now pass
 *   node scripts/check.ts --baseline p  write p's first file from the run —
 *                                       refused once the file lists anything
 */
import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

import {
  baseline,
  contractAddresses,
  EVERY,
  format,
  hold,
  type Line,
  measure,
  type Measured,
  parse,
  replacing,
} from '../src/lib/expectations.ts'
import {
  compareFills,
  compareImages,
  checkHistory,
  loadCapture,
} from './visual.ts'
import { FAMILY_GROUPS, MODES } from '../src/lib/themes.ts'

const here = fileURLToPath(new URL('..', import.meta.url))

const { values: args } = parseArgs({
  options: {
    data: { type: 'string' },
    against: { type: 'string' },
    'history-only': { type: 'boolean' },
    'metrics-only': { type: 'boolean' },
    prune: { type: 'boolean', default: false },
    baseline: { type: 'string' },
  },
})

const pathOf = (path: string) =>
  resolve(process.env.INIT_CWD ?? process.cwd(), path)
if (args['history-only'] && !args.against)
  throw new Error('--history-only requires --against')
if (
  (args.against && args['metrics-only']) ||
  (args['history-only'] && (args.prune || args.baseline)) ||
  (args.prune && args.baseline)
)
  throw new Error('Incompatible check modes')
const capture = await loadCapture(
  args.data ? pathOf(args.data) : join(here, 'data')
)
const { run, scope, tolerances } = capture
const knownAddresses = contractAddresses(capture.scenes)
const readings = Object.values(capture.readings)
const reference = capture.readings.react!
if (!scope.images && !args['metrics-only'])
  throw new Error(
    'No images collected. Use --metrics-only to check readings explicitly.'
  )
if (!args.against && readings.length < 2)
  throw new Error(
    'No implementation to compare. Supply --against for historical checks.'
  )
if (
  args.baseline &&
  !readings.some(r => r !== reference && r.platform === args.baseline)
)
  throw new Error('Baseline platform not measured')
const previous = args.against
  ? await loadCapture(pathOf(args.against))
  : undefined
if (previous) checkHistory(previous, capture)
const drawn = FAMILY_GROUPS[0]!.families.flatMap(f =>
  MODES.map(m => f.value + '-' + m.value)
)
const allDrawn = drawn.every(t => scope.themes.includes(t))
if (args['metrics-only'])
  console.log('METRICS ONLY: screenshot comparison disabled')
if (previous)
  console.log(
    `Read-only history: ${previous.run.commit} -> ${run.commit} (${scope.profile})`
  )
const fileOf = (platform: string) =>
  join(here, 'expectations', `${platform}.txt`)
const SHOWN = 20
let failed = false

const pending = new Map<string, string>()
if (previous)
  for (const r of readings) {
    if (!(await compareImages(previous, capture, r.platform))) failed = true
  }
for (const implementation of readings) {
  if (args['history-only']) break
  if (implementation === reference) continue
  const platform = implementation.platform
  if (args.baseline && args.baseline !== platform) continue
  const file = fileOf(platform)
  const text = existsSync(file) ? readFileSync(file, 'utf8') : ''
  const lines = parse(text)
  const measured = measure(reference, implementation, tolerances)
  const comparable =
    measured.passed.size -
    [...measured.passed].filter(id => id.endsWith(' *')).length
  console.log(
    `${platform}: ${comparable} matching or within tolerance, ${measured.unread.size} unread properties excluded`
  )
  if (!args['metrics-only']) {
    if (
      reference.font &&
      reference.font === implementation.font &&
      reference.scale === implementation.scale
    ) {
      if (!(await compareImages(capture, capture, platform))) failed = true
    } else {
      if (!(await compareFills(capture, platform))) failed = true
      console.log(
        `${platform}: cross-platform pixels unverified (no common named font at the same scale)`
      )
      if (!previous) {
        console.error(
          'Supply --against for same-platform screenshots or --metrics-only for an explicit readings check.'
        )
        failed = true
      }
    }
  }
  const themes = `${measured.themes.length} theme${measured.themes.length === 1 ? '' : 's'}`

  if (args.baseline === platform) {
    if (lines.length) {
      console.error(
        `${platform}: expectations/${platform}.txt already lists ${lines.length} checks; a line may only be deleted`
      )
      failed = true
      continue
    }
    const header = text.split('\n').filter(line => line.startsWith('#'))
    const written = baseline(measured)
    pending.set(
      file,
      format(
        [
          ...header,
          `# Written from the run at ${run.commit} over ${measured.themes.join(', ')}.`,
          `# \`*\` for the theme is every theme a run measures; for the property, a specimen missing as a whole.`,
        ],
        written
      )
    )
    console.log(`${platform}: prepared ${written.length} lines over ${themes}`)
    continue
  }

  const held = hold(lines, measured, knownAddresses)
  const { stale } = held
  const unknown = held.unknown ?? []
  // A missing specimen that appeared may expose new property differences.
  // Validate the proposed replacement before writing any platform's file.
  const next =
    args.prune && (stale.length || unknown.length)
      ? pruned(text, measured, knownAddresses)
      : undefined
  const unexpected =
    next === undefined
      ? held.unexpected
      : hold(parse(next), measured, knownAddresses).unexpected
  const unresolved = lines.filter(line =>
    measured.themes.some(theme => {
      if (
        (line.theme !== EVERY && line.theme !== theme) ||
        !measured.held.get(theme)?.has(line.address)
      )
        return false
      const id = `${theme} ${line.address} ${line.property}`
      return !measured.passed.has(id) && !measured.failing.has(id)
    })
  )
  if (unresolved.length) {
    console.error(
      `${platform}: ${unresolved.length} expectations unverified, preserving them`
    )
    failed = true
  }
  if (
    args.prune &&
    !allDrawn &&
    stale.some(({ line }) => line.theme === EVERY)
  ) {
    console.error('Cannot prune wildcard expectations without all drawn themes')
    failed = true
  }
  if (next !== undefined) {
    pending.set(file, next)
    console.log(
      `${platform}: prepared to prune ${stale.length + unknown.length} lines that now pass or no longer exist`
    )
  }
  const staleNow = args.prune ? [] : stale
  const unknownNow = args.prune ? [] : unknown
  if (!unexpected.length && !staleNow.length && !unknownNow.length) {
    console.log(
      `${platform}: ${measured.failing.size} failing checks over ${themes}, all listed`
    )
    continue
  }
  failed = true
  if (unexpected.length) {
    console.error(
      `${platform}: ${unexpected.length} failing checks not listed in expectations/${platform}.txt — fix them in the port, or in the collector if it reads the wrong thing:`
    )
    for (const failure of unexpected.slice(0, SHOWN))
      console.error(`  ${failure}`)
    if (unexpected.length > SHOWN)
      console.error(`  … and ${unexpected.length - SHOWN} more`)
  }
  if (unknownNow.length) {
    console.error(
      `${platform}: ${unknownNow.length} expectations name addresses absent from scenes.json — delete them from expectations/${platform}.txt:`
    )
    for (const line of unknownNow.slice(0, SHOWN))
      console.error(`  ${line.theme} ${line.address} ${line.property}`)
    if (unknownNow.length > SHOWN)
      console.error(`  … and ${unknownNow.length - SHOWN} more`)
  }
  if (staleNow.length) {
    console.error(
      `${platform}: ${staleNow.length} listed checks pass in the measured scope. Verify all drawn themes before --prune.`
    )
    for (const { line, passes } of staleNow.slice(0, SHOWN))
      console.error(
        `  ${line.theme} ${line.address} ${line.property}${line.theme === EVERY ? ` (passes in ${passes.join(', ')})` : ''}`
      )
    if (staleNow.length > SHOWN)
      console.error(`  … and ${staleNow.length - SHOWN} more`)
  }
}

capture.unchanged()
previous?.unchanged()
if (failed) {
  process.exitCode = 1
  if (pending.size) console.error('Check failed. No expectations changed.')
} else
  for (const [file, text] of pending) {
    writeFileSync(file, text)
    console.log(`Updated ${file}`)
  }

/**
 * The file with what now passes taken out, in place: comments stay where
 * they stand, and a line that passes gives way to what `replacing` says —
 * nothing, the themes a `*` line still fails in, or the properties a
 * specimen that stopped being missing is now off in.
 */
function pruned(
  text: string,
  measured: Measured,
  knownAddresses?: ReadonlySet<string>
): string {
  const out: string[] = []
  for (const raw of text.split('\n')) {
    const [line] = parse(raw) as (Line | undefined)[]
    if (!line) {
      out.push(raw)
      continue
    }
    const lines = replacing(line, measured, knownAddresses)
    if (lines.length === 1 && lines[0] === line) {
      out.push(raw)
      continue
    }
    // Keep the file's columns: each field as wide as it stands in this line.
    const [, theme = '', address = ''] = /^(\S+\s+)(\S+\s+)/.exec(raw) ?? []
    for (const next of lines)
      out.push(
        `${next.theme.padEnd(theme.length - 1)} ${next.address.padEnd(address.length - 1)} ${next.property}`
      )
  }
  return out.join('\n')
}
