import assert from 'node:assert/strict'
import { mkdtemp, mkdir, readFile, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import test from 'node:test'
import postcss from 'postcss'
import { parsePalette, syncOmarchy } from '../scripts/sync-omarchy.mjs'
import { palettes } from '../scripts/themes.mjs'

const sample = [
  'mode = "dark"',
  "foreground = '#F0F0F0'",
  'background = "#123456" # paper',
  'accent = "#abcdef"',
  'bright_red = "#ff0000"',
].join('\n')

test('sync validates palettes before replacing the last good snapshot', async t => {
  const root = await mkdtemp(join(tmpdir(), 'omarchy-sync-test-'))
  t.after(() => rm(root, { recursive: true, force: true }))
  const snapshot = join(root, 'omarchy.yaml')
  const folder = join(root, 'themes', 'tokyo-night')
  await mkdir(folder, { recursive: true })
  await writeFile(snapshot, 'metrics: {}\nthemes:\n  stale: {}\n')
  await writeFile(join(folder, 'colors.toml'), sample)
  assert.equal(await syncOmarchy(root, snapshot), 1)
  const result = await readFile(snapshot, 'utf8')
  assert.match(result, /^metrics: \{\}\nthemes:\n  omarchy-tokyo-night:/)
  assert.match(result, /bright_red: "#ff0000"/)
  assert.doesNotMatch(result, /stale/)
  await mkdir(join(root, 'themes', 'broken'))
  await writeFile(
    join(root, 'themes', 'broken', 'colors.toml'),
    sample.replace('#abcdef', 'red')
  )
  await assert.rejects(syncOmarchy(root, snapshot), /invalid accent/)
  assert.equal(await readFile(snapshot, 'utf8'), result)
  assert.throws(
    () => parsePalette(sample + '\nmode = "light"', 'duplicate'),
    /duplicate mode/
  )
})

test('both Web packages ship the original palette in separate family sheets', async () => {
  for (const pkg of ['dazzui', 'dazzui-mobile']) {
    const base = new URL(
      '../../packages/js/' + pkg + '/src/generated/',
      import.meta.url
    )
    const dynamic = await readFile(new URL('dynamic.css', base), 'utf8')
    assert.doesNotMatch(dynamic, /--base-color-omarchy-|--omarchy-accent/)
    for (const {
      name,
      scheme,
      background,
      foreground,
      accent,
      palette,
    } of palettes) {
      const path = 'omarchy/' + name.slice('omarchy-'.length) + '.css'
      const sheet = postcss.parse(await readFile(new URL(path, base), 'utf8'))
      const modes = []
      sheet.walkRules(rule => {
        assert.ok(
          rule.selector.includes("'" + name + (pkg === 'dazzui' ? '-' : "'"))
        )
        const props = Object.fromEntries(
          rule.nodes.map(node => [node.prop, node.value])
        )
        const mode = props['color-scheme']
        modes.push(mode)
        if (scheme !== mode) return
        for (const [key, value] of Object.entries({
          background,
          foreground,
          accent,
          ...palette,
        })) {
          assert.equal(
            props['--omarchy-' + key.replaceAll('_', '-')],
            value,
            path
          )
        }
        assert.equal(props['--color-surface'], 'var(--omarchy-background)')
        assert.equal(props['--color-content'], 'var(--omarchy-foreground)')
        const primary =
          pkg === 'dazzui'
            ? '--color-primary-' + (mode === 'dark' ? 500 : 600)
            : '--color-accent'
        assert.equal(props[primary], 'var(--omarchy-accent)')
      })
      assert.deepEqual(
        modes,
        pkg === 'dazzui' ? ['light', 'dark'] : ['light', 'dark', 'dark']
      )
    }
  }
})
