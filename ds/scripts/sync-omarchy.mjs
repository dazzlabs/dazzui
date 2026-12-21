import { execFileSync } from 'node:child_process'
import { mkdtemp, readFile, readdir, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const repository = 'https://github.com/basecamp/omarchy.git'
const snapshot = new URL('../themes/omarchy.yaml', import.meta.url)

// Omarchy's palette is a flat list of quoted sRGB colours, plus a mode.
// Keep only literal colours. No TOML text is interpolated into a stylesheet.
export function parsePalette(source, name) {
  const values = new Map()
  for (const line of source.split(/\r?\n/)) {
    if (/^\s*\[/.test(line)) break
    const match =
      /^\s*([a-z][a-z0-9_]*)\s*=\s*(["'])(#[\da-fA-F]{6}|light|dark)\2\s*(?:#.*)?$/.exec(
        line
      )
    if (!match) continue
    const [, key, , value] = match
    if (values.has(key)) throw new Error(name + ': duplicate ' + key)
    values.set(key, value.toLowerCase())
  }
  for (const key of ['background', 'foreground', 'accent']) {
    if (!values.get(key)?.startsWith('#'))
      throw new Error(name + ': missing or invalid ' + key)
  }
  const { mode, background, foreground, accent, ...palette } =
    Object.fromEntries(values)
  if (mode !== 'light' && mode !== 'dark')
    throw new Error(name + ': missing or invalid mode')
  const title =
    name === 'rose-pine'
      ? 'Rosé Pine'
      : name
          .split('-')
          .map(word => word[0].toUpperCase() + word.slice(1))
          .join(' ')
  return { title, scheme: mode, background, foreground, accent, palette }
}

export async function syncOmarchy(root, destination = snapshot) {
  const dir = join(root, 'themes')
  const names = (await readdir(dir, { withFileTypes: true }))
    .filter(entry => entry.isDirectory() && !entry.name.startsWith('.'))
    .map(entry => entry.name)
    .sort()
  if (!names.includes('tokyo-night'))
    throw new Error('Expected an Omarchy checkout with themes/tokyo-night')
  // Keep the native runtime's reference palette first.
  names.unshift(...names.splice(names.indexOf('tokyo-night'), 1))
  const previous = await readFile(destination, 'utf8')
  const marker = '\nthemes:\n'
  if (!previous.includes(marker)) throw new Error('Missing themes section')
  let text = previous.split(marker)[0] + marker
  for (const name of names) {
    if (!/^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$/.test(name))
      throw new Error('Invalid theme name: ' + name)
    const file = join(dir, name, 'colors.toml')
    const { title, scheme, background, foreground, accent, palette } =
      parsePalette(await readFile(file, 'utf8'), name)
    text +=
      '  omarchy-' +
      name +
      ':\n    title: ' +
      title +
      '\n    scheme: ' +
      scheme +
      '\n'
    for (const [key, value] of Object.entries({
      background,
      foreground,
      accent,
    })) {
      text += '    ' + key + ': "' + value + '"\n'
    }
    const colors = Object.entries(palette).filter(([, value]) =>
      value.startsWith('#')
    )
    if (colors.length) text += '    palette:\n'
    for (const [key, value] of colors)
      text += '      ' + key + ': "' + value + '"\n'
  }
  // Never replace the last good snapshot with a partially downloaded tree.
  if (text !== previous) await writeFile(destination, text)
  return names.length
}

async function main() {
  const local = process.argv[2] ?? process.env.OMARCHY_PATH
  const root = local
    ? resolve(local)
    : await mkdtemp(join(tmpdir(), 'dazzui-omarchy-'))
  try {
    if (!local) {
      const git = (...args) => execFileSync('git', args, { stdio: 'inherit' })
      git(
        'clone',
        '--depth=1',
        '--filter=blob:none',
        '--no-checkout',
        repository,
        root
      )
      git(
        '-C',
        root,
        'restore',
        '--source=HEAD',
        '--worktree',
        '--',
        ':(glob)themes/*/colors.toml'
      )
    }
    console.log('Synced ' + (await syncOmarchy(root)) + ' Omarchy palettes')
    for (const command of ['tokens', 'codegen']) {
      execFileSync('pnpm', [command], { stdio: 'inherit' })
    }
  } finally {
    if (!local) await rm(root, { recursive: true, force: true })
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) await main()
