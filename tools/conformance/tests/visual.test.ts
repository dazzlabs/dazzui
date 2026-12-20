import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import {
  mkdirSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { test, type TestContext } from 'node:test'
import sharp from 'sharp'

import { decode } from '../scripts/capture.ts'
import { similarity } from '../scripts/visual.ts'
import type { Readings, Run } from '../src/lib/model.ts'

const address = 'button/preview/0'
const scene = 'button/preview'
const stamp = { collected: '2026-01-02', commit: 'example' }
function folder(t: TestContext) {
  const root = mkdtempSync(join(tmpdir(), 'dazzui-visual-'))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  return root
}
function png(file: string, background: string, width = 96) {
  return sharp({ create: { width, height: 64, channels: 4, background } })
    .png()
    .toFile(file)
}
function check(dir: string, ...args: string[]) {
  const p = spawnSync(
    process.execPath,
    ['scripts/check.ts', '--data', dir, ...args],
    { cwd: join(import.meta.dirname, '..'), encoding: 'utf8' }
  )
  return { status: p.status, log: p.stdout + p.stderr }
}
async function fixture(t: TestContext) {
  const dir = folder(t)
  const platforms = ['react', 'probe']
  const scope = {
    platforms,
    themes: ['light'],
    scenes: [scene],
    images: true,
    profile: 'test',
  }
  const run: Run = {
    ...stamp,
    revision: dir,
    scope,
    platforms,
    snapshots: { react: stamp, probe: stamp },
  }
  const save = (name: string, data: unknown) =>
    writeFileSync(join(dir, name + '.json'), JSON.stringify(data))
  save('run', run)
  save('scenes', {
    stories: [{ scenes: [{ id: scene, specimens: [{ address }] }] }],
  })
  save('tolerances', {
    image: 0.98,
    colour: 0.02,
    length: 0.5,
    kinds: { fill: 'colour' },
  })
  const readings: Record<string, Readings> = {}
  for (const platform of platforms) {
    const root = join(dir, platform)
    mkdirSync(root)
    await png(join(root, 'button.png'), '#2563eb')
    const data: Readings = {
      ...stamp,
      platform,
      role: platform === 'react' ? 'reference' : 'implementation',
      title: platform,
      scale: 2,
      font: 'Shared',
      snapshots: { light: { [scene]: stamp } },
      scenes: { light: { [scene]: 'button.png' } },
      themes: {
        light: {
          [address]: {
            box: { width: 48, height: 32 },
            values: { fill: '#2563eb' },
            image: 'button.png',
          },
        },
      },
    }
    save(platform + '/readings', data)
    readings[platform] = data
  }
  return { dir, run, save, probe: readings.probe!, react: readings.react! }
}

test('the CLI reads pixels even with identical measurements and file names', async t => {
  const { dir, probe, save } = await fixture(t)
  const ok = check(dir)
  assert.equal(ok.status, 0, ok.log)
  await png(join(dir, 'probe/button.png'), '#50a2ff')
  const wrong = check(dir)
  assert.equal(wrong.status, 1)
  assert.match(wrong.log, /button\/preview\/0 image/)
  await png(join(dir, 'probe/button.png'), '#2563eb')
  probe.themes.light![address]!.values.fill = '#50a2ff'
  save('probe/readings', probe)
  assert.match(check(dir).log, /button\/preview\/0 fill/)
})

test('the CLI rejects missing, undecodable and stale artifacts and an empty intersection', async t => {
  const { dir, probe, run, save } = await fixture(t)
  function rejects(error: RegExp) {
    save('probe/readings', probe)
    const result = check(dir)
    assert.equal(result.status, 1, result.log)
    assert.match(result.log, error)
  }
  const entry = probe.themes.light![address]!
  delete entry.image
  rejects(/missing image/)
  entry.image = 'absent.png'
  rejects(/unreadable image/)
  writeFileSync(join(dir, 'probe/absent.png'), 'broken')
  rejects(/unreadable image/)
  entry.image = 'button.png'
  delete probe.scenes.light![scene]
  rejects(/missing image/)
  probe.scenes.light![scene] = 'button.png'
  probe.snapshots!.light![scene] = { ...stamp, commit: 'stale' }
  rejects(/stale or missing scene/)
  probe.snapshots!.light![scene] = stamp
  probe.themes = { dark: probe.themes.light! }
  rejects(/missing theme light/)
  save('run', { ...run, platforms: ['react'] })
  rejects(/Requested platforms/)
})

test('historical screenshots detect shared drift and lost readings without updating the source', async t => {
  const prior = await fixture(t)
  const { dir, save, probe, run } = await fixture(t)
  const against = ['--against', prior.dir, '--history-only']
  assert.equal(check(dir, ...against).status, 0)
  assert.match(check(dir, '--against', dir).log, /itself/)
  const file = join(prior.dir, 'probe/button.png')
  const original = readFileSync(file)
  for (const p of run.platforms)
    await png(join(dir, p, 'button.png'), '#50a2ff')
  const drift = check(dir, ...against)
  assert.equal(drift.status, 1)
  assert.match(drift.log, /react history: 2 image pairs, 2 differences/)
  assert.deepEqual(readFileSync(file), original)
  probe.themes.light![address]!.values.fill = null
  save('probe/readings', probe)
  assert.match(check(dir, ...against).log, /fill became unread/)
  save('run', { ...run, scope: { ...run.scope, profile: 'different' } })
  assert.match(check(dir, ...against).log, /profiles differ/)
})

test('no image evidence cannot be reported as visual acceptance', async t => {
  const { dir, run, probe, save } = await fixture(t)
  probe.font = null
  save('probe/readings', probe)
  assert.equal(check(dir).status, 1)
  save('run', { ...run, scope: { ...run.scope, images: false } })
  assert.equal(check(dir).status, 1)
  const metrics = check(dir, '--metrics-only')
  assert.equal(metrics.status, 0, metrics.log)
  assert.match(metrics.log, /METRICS ONLY/)
})

test('a shifted edge or missing thin focus line survives averaging. Transparent RGB does not', async t => {
  const root = folder(t)
  const base = join(root, 'base.png')
  const changed = join(root, 'changed.png')
  await png(base, '#ffffff', 640)
  const a = await decode(base)
  await png(changed, '#ffffff', 639)
  assert.equal(similarity(a, await decode(changed)), 0)
  const line = async (x: number) => {
    await sharp(base)
      .composite([
        {
          input: {
            create: {
              width: 1,
              height: 64,
              channels: 4,
              background: '#2563eb',
            },
          },
          left: x,
          top: 0,
        },
      ])
      .toFile(changed)
    return decode(changed)
  }
  const ring = await line(30)
  assert.ok(similarity(a, ring) < 0.98)
  assert.ok(similarity(ring, await line(31)) < 0.98)
  await png(base, '#ffffff00')
  await png(changed, '#00000000')
  assert.equal(similarity(await decode(base), await decode(changed)), 1)
})

test('a changed flat fill is detected even with system fonts and identical readings', async t => {
  const { dir, probe, save } = await fixture(t)
  probe.font = null
  save('probe/readings', probe)
  await png(join(dir, 'probe/button.png'), '#50a2ff')
  const result = check(dir)
  assert.equal(result.status, 1)
  assert.match(result.log, /background #2563eb vs #50a2ff/)
})

test('the approved version must cover every requested scene and use the same scale', async t => {
  const prior = await fixture(t)
  const { dir, probe, save } = await fixture(t)
  probe.scale = 1
  save('probe/readings', probe)
  const args = ['--against', prior.dir, '--history-only']
  assert.match(check(dir, ...args).log, /incompatible scale/)
  save('scenes', {
    stories: [
      {
        scenes: [
          {
            id: scene,
            specimens: [{ address, component: 'a-different-control' }],
          },
        ],
      },
    ],
  })
  assert.match(check(dir, ...args).log, /contract differs/)
})
