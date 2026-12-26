// A focused native matrix for the non-portable Typography story.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import {
  copyFileSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  writeFileSync,
} from 'node:fs'
import { release } from 'node:os'
import { resolve, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'
import sharp from 'sharp'
import { digitDifferences, inspectSheet } from './typography-pixels.mjs'
import { captureWeb } from './typography-web.mjs'

const repo = fileURLToPath(new URL('../../../', import.meta.url))
const all = ['html', 'react', 'swiftui', 'flutter', 'gpui', 'gtk4', 'nsh']
const { values: options } = parseArgs({
  options: {
    out: {
      type: 'string',
      default: join(repo, 'tools/conformance/data/typography'),
    },
    platforms: { type: 'string', default: all.join(',') },
    'strict-digits': { type: 'boolean' },
  },
})
const selected = options.platforms.split(',')
for (const id of selected) assert.ok(all.includes(id), 'Unknown platform ' + id)
const root = resolve(options.out)
mkdirSync(root, { recursive: true })
// Each capture is independent. A failed process can never reuse an older PNG.
const out = mkdtempSync(join(root, 'run-'))
console.log('Typography output:', out)
const rows = JSON.parse(
  readFileSync(join(repo, 'tools/conformance/typography.json'), 'utf8')
)
let height = 0
for (const row of rows) {
  row.width ??= 272
  row.top = height + 5
  height += 10 + 20 * (row.lines ?? 1)
}
const suite = { height, rows }
writeFileSync(join(out, 'suite.json'), JSON.stringify(suite))

function run(cwd, cmd, args, env = {}) {
  try {
    return execFileSync(cmd, args, {
      cwd: join(repo, cwd),
      env: { ...process.env, ...env },
      encoding: 'utf8',
      timeout: 600000,
      maxBuffer: 32 * 1024 * 1024,
    })
  } catch (error) {
    console.error(error.stdout?.slice(-2500))
    throw error
  }
}
async function collect(name) {
  if (name === 'html' || name === 'react') {
    run('.', 'pnpm', [
      '--filter',
      name === 'html' ? '@dazzlabs/dazzui-html' : '@dazzlabs/dazzui',
      'build',
    ])
    await captureWeb({ repo, out, suite }, name)
  } else if (name === 'swiftui') {
    run(
      'packages/swift/DazzUI/Example',
      'xcodebuild',
      [
        'test',
        '-quiet',
        '-project',
        'Example.xcodeproj',
        '-scheme',
        'Example',
        '-skipPackageUpdates',
        '-destination',
        'platform=macOS,arch=' +
          (process.arch === 'x64' ? 'x86_64' : process.arch),
        '-derivedDataPath',
        process.env.DAZZUI_DERIVED_DATA ?? '.build/xcode',
        'CODE_SIGNING_ALLOWED=NO',
        '-only-testing:ExampleTests/TypographyCollector',
        '-only-testing:ExampleTests/TypographyTests',
      ],
      { TEST_RUNNER_DAZZUI_TYPOGRAPHY: out }
    )
  } else if (name === 'flutter') {
    const encoded = Buffer.from(JSON.stringify(suite)).toString('base64')
    const log = run('packages/dart/dazzui/example', 'flutter', [
      'test',
      '-r',
      'expanded',
      '-d',
      'macos',
      '--dart-define=TYPOGRAPHY_SUITE=' + encoded,
      'integration_test/typography_test.dart',
    ])
    const path = log.match(/DAZZUI_CAPTURE=([^\r\n]+)/)?.[1]
    assert.ok(path, 'Flutter did not export a desktop render')
    for (const file of ['flutter.png', 'flutter-widgets.png', 'flutter.json'])
      copyFileSync(join(path, file), join(out, file))
  } else {
    const crate = name === 'gpui' ? 'dazzui' : 'dazzui-' + name
    run(
      'packages/rust/' + crate,
      'cargo',
      [
        'run',
        '--locked',
        '--quiet',
        '-p',
        crate + '-example',
        ...(name === 'gpui' ? ['--features', 'runtime-shaders'] : []),
        '--example',
        'typography',
        '--',
        out,
      ],
      { CARGO_PROFILE_DEV_DEBUG: '0', CARGO_INCREMENTAL: '0' }
    )
  }
}

const results = {},
  failures = [],
  differences = []
for (const platform of selected) {
  try {
    await collect(platform)
    for (const name of platform === 'swiftui'
      ? ['swiftui', 'swiftui-system']
      : [platform]) {
      const file = join(out, name + '.png')
      const result = await inspectSheet(file, suite)
      results[name] = result
      const [base, control] = result.variants
      assert.notDeepEqual(
        base.metrics.latin.bounds,
        control.metrics.latin.bounds,
        name + ' has indistinguishable font controls'
      )
      const width = 288 * result.scale
      for (const [index, column] of ['default', 'arial'].entries()) {
        await sharp(file)
          .extract({
            left: index * width,
            top: 0,
            width,
            height: Math.round(height * result.scale),
          })
          .png()
          .toFile(join(out, name + '-' + column + '.png'))
      }
      console.log(
        name,
        'baseline gaps:',
        base.metrics.three.gaps,
        'clock shift:',
        base.shift,
        'Arial:',
        control.shift,
        'amount shift:',
        base.amountShift,
        'Arial:',
        control.amountShift
      )
      // Measure disagreement even on hosts without tabular figure support.
      // The strict gate applies exactly the same tolerance to every engine.
      const issues = digitDifferences(name, result)
      differences.push(...issues)
      if (options['strict-digits']) failures.push(...issues)
      if (name === 'flutter') {
        const metrics = JSON.parse(
          readFileSync(join(out, 'flutter.json'), 'utf8')
        )
        for (const [i, variant] of result.variants.entries()) {
          const [ones, zeros] = metrics['clock-tabular-' + i]
          assert.ok(
            Math.abs(variant.shift - (zeros - ones)) * result.scale <= 1,
            'Flutter marker disagrees with the unmarked clock advances in column ' +
              i
          )
        }
      }
    }
  } catch (error) {
    failures.push(platform + ': ' + error.message.slice(0, 500))
  }
}
writeFileSync(
  join(out, 'results.json'),
  JSON.stringify(
    {
      capturedAt: new Date().toISOString(),
      strictDigits: !!options['strict-digits'],
      os: process.platform,
      release: release(),
      arch: process.arch,
      selected,
      results,
      differences,
      failures,
    },
    null,
    2
  )
)
if (differences.length)
  console.warn(
    'Unstable tabular digits (use --strict-digits to fail):\n' +
      differences.join('\n')
  )
if (failures.length) throw new Error(failures.join('\n'))
